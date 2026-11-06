import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_client.dart';
import '../core/network/api_constants.dart';
import '../models/class_model.dart';
import '../models/enrollment_model.dart';

class ClassesApiService {
  final ApiClient _apiClient;
  final SharedPreferences _prefs;

  static const String _keyUserClassEnrollments = 'rc_user_enrolled_classes';

  ClassesApiService(this._apiClient, this._prefs);

  /// Helper to get locally stored user enrollment IDs
  Set<String> _getEnrolledClassIds() {
    final list = _prefs.getStringList(_keyUserClassEnrollments) ?? [];
    return list.toSet();
  }

  /// Fetches classes/batches from backend API (/course/get-approved-course)
  Future<List<ClassModel>> getClasses({
    String? category,
    String? search,
  }) async {
    try {
      dynamic response;
      try {
        response = await _apiClient.get(ApiConstants.coursesApproved);
      } catch (_) {
        final query = <String, dynamic>{};
        if (category != null && category != 'All') query['category'] = category;
        if (search != null && search.isNotEmpty) query['search'] = search;
        response = await _apiClient.get(
          ApiConstants.classes,
          queryParameters: query,
        );
      }

      List<dynamic> data = [];
      if (response is Map && response['courses'] != null) {
        data = response['courses'];
      } else if (response is Map && response['data'] != null) {
        data = response['data'];
      } else if (response is List) {
        data = response;
      }

      final enrolledIds = _getEnrolledClassIds();
      var list = data
          .map((e) => ClassModel.fromJson(Map<String, dynamic>.from(e)))
          .map((c) => c.copyWith(isEnrolled: enrolledIds.contains(c.id)))
          .toList();

      if (category != null && category.isNotEmpty && category != 'All') {
        list = list
            .where((c) => c.category.toLowerCase().contains(category.toLowerCase()))
            .toList();
      }
      if (search != null && search.isNotEmpty) {
        final q = search.toLowerCase();
        list = list
            .where((c) => c.title.toLowerCase().contains(q) || c.description.toLowerCase().contains(q))
            .toList();
      }

      // An empty list means the institute has no courses matching this
      // filter. It used to mean "show the seven hand-written ones instead",
      // so an admin who deleted every course still saw them live in the app.
      return list;
    } catch (_) {
      // Let the controller decide what to tell the student. Swallowing this
      // and returning a canned catalogue is what made the app look populated
      // while the server was unreachable.
      rethrow;
    }
  }

  /// Fetches class details with syllabus, lectures, materials (/course/get-course-by-id)
  Future<ClassModel> getClassById(String classId) async {
    try {
      dynamic response;
      try {
        response = await _apiClient.post(
          ApiConstants.courseDetailsById,
          body: {'courseId': classId},
        );
      } catch (_) {
        final endpoint = ApiConstants.classDetails.replaceAll('{id}', classId);
        response = await _apiClient.get(endpoint);
      }

      Map<String, dynamic> data = {};
      if (response is Map && response['course'] != null) {
        data = Map<String, dynamic>.from(response['course']);
      } else if (response is Map && response['data'] != null) {
        data = Map<String, dynamic>.from(response['data']);
      } else if (response is Map) {
        data = Map<String, dynamic>.from(response);
      }

      final enrolledIds = _getEnrolledClassIds();
      final model = ClassModel.fromJson(data);
      return model.copyWith(isEnrolled: enrolledIds.contains(classId));
    } catch (_) {
      // This used to hand back whatever course happened to be first in the
      // hand-written catalogue, so a failed load silently showed the student
      // a different course than the one they tapped.
      rethrow;
    }
  }

  /// Records locally that this class is unlocked.
  ///
  /// IMPORTANT: this is only a cache so the screen updates straight away. It
  /// must only ever be called AFTER the server has verified a payment (see
  /// PaymentService.verifyPayment) or for a genuinely free class.
  ///
  /// It used to POST to /classes/{id}/enroll - a route the backend does not
  /// have - swallow the 404 and grant access anyway.
  ///
  /// TODO(backend): the real source of truth is /payment/get-my-course. Until
  /// entitlements are re-read from there on launch, a student who reinstalls
  /// loses paid access and a tampered device keeps it.
  Future<bool> enrollClass(String classId, {String? paymentMethod}) async {
    final enrolled = _getEnrolledClassIds();
    enrolled.add(classId);
    await _prefs.setStringList(_keyUserClassEnrollments, enrolled.toList());
    return true;
  }

  /// The student's enrolments, as recorded by the server.
  ///
  /// This used to make them up: it took the locally stored unlocked ids,
  /// matched them against the hand-written catalogue, and stamped every one
  /// with "enrolled 5 days ago, expires in 360 days" - dates that moved every
  /// time the screen opened.
  ///
  /// TODO(backend): /payment/get-my-course returns only an id and a title
  /// today. Until it also returns the price paid and the enrolment and expiry
  /// dates, My Learnings can only show the course name.
  Future<List<EnrollmentModel>> getUserEnrollments() async {
    final studentId = _prefs.getString('rc_user_id');
    if (studentId == null || studentId.isEmpty) return const [];

    final response = await _apiClient.post(
      ApiConstants.paymentMyCourses,
      body: {'studentId': studentId},
    );

    if (response is! Map<String, dynamic> || response['courses'] is! List) {
      return const [];
    }

    return (response['courses'] as List)
        .map((e) => Map<String, dynamic>.from(e))
        .map(
          (course) => EnrollmentModel(
            id: (course['_id'] ?? course['id'] ?? '') as String,
            userId: studentId,
            itemId: (course['courseId'] ?? course['_id'] ?? course['id'] ?? '') as String,
            itemType: 'class',
            title: (course['title'] ?? '') as String,
            pricePaid: (course['pricePaid'] as num?)?.toDouble() ?? 0,
            enrolledAt: DateTime.tryParse('${course['enrolledAt'] ?? ''}'),
            expiresAt: DateTime.tryParse('${course['expiresAt'] ?? ''}'),
          ),
        )
        .toList();
  }

}
