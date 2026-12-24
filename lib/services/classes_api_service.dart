import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_features.dart';
import '../core/network/api_client.dart';
import '../core/network/api_constants.dart';
import '../core/network/api_exceptions.dart';
import '../models/class_model.dart';

class ClassesApiService {
  final ApiClient _apiClient;
  final SharedPreferences _prefs;

  /// Older versions kept one list for the whole phone, so the next student to
  /// sign in on it saw the previous one's courses.
  static const String _legacyKey = 'rc_user_enrolled_classes';

  ClassesApiService(this._apiClient, this._prefs);

  String get _studentId => _prefs.getString('rc_user_id') ?? '';
  String get _enrolledKey => '${_legacyKey}_$_studentId';

  /// The signed-in student's enrolments as last seen, for when the server
  /// cannot be asked.
  Set<String> get _cachedEnrolledIds => {
        ...?_prefs.getStringList(_enrolledKey),
        ...?_prefs.getStringList(_legacyKey),
      };

  Future<void> _cacheEnrolledIds(Set<String> ids) async {
    if (_studentId.isEmpty) return;
    await _prefs.setStringList(_enrolledKey, ids.toList());
    await _prefs.remove(_legacyKey);
  }

  /// Every course this release shows, each marked with whether the student is
  /// enrolled. Searching and filtering happen on the phone.
  Future<List<ClassModel>> getClasses() async {
    final (response, enrolledIds) = await (
      _apiClient.get(ApiConstants.coursesApproved),
      _enrolledIds(),
    ).wait.catchError(
      // `.wait` wraps failures.
      (Object e) => throw (e is ParallelWaitError
          ? (e.errors.$1 ?? e.errors.$2)?.error ?? e
          : e),
    );

    final raw = response is Map
        ? (response['data'] ?? response['courses'])
        : response;
    if (raw is! List) {
      throw ApiException('Courses could not be loaded. Please try again.');
    }

    // Read again: the student may have enrolled while this was loading, and an
    // answer from before that must not take the course away.
    enrolledIds.addAll(_cachedEnrolledIds);

    final courses = <ClassModel>[];
    for (final e in raw) {
      if (e is! Map) continue;
      try {
        final course = ClassModel.fromJson(Map<String, dynamic>.from(e));
        courses.add(course.copyWith(isEnrolled: enrolledIds.contains(course.id)));
      } catch (_) {
        // One malformed course must not hide the rest.
      }
    }

    return AppFeatures.paidContentEnabled
        ? courses
        : courses.where((c) => c.isFree || c.isEnrolled).toList();
  }

  /// The ids the server has the student enrolled in, plus any still only on
  /// this phone.
  ///
  /// When the server cannot be asked, the last known list is used. With no
  /// known list either, this fails: showing "Enroll" on a course the student
  /// has already joined is worse than asking them to try again.
  Future<Set<String>> _enrolledIds() async {
    if (_studentId.isEmpty) return _cachedEnrolledIds;

    Object? problem;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final response = await _apiClient.post(
          ApiConstants.paymentMyCourses,
          body: {'studentId': _studentId},
        );
        final rows = response is Map ? response['data'] : null;
        if (rows is! List) {
          throw ApiException('Your courses could not be loaded. Please try again.');
        }
        final ids = {
          // Read after the wait, for the same reason as above.
          ..._cachedEnrolledIds,
          for (final row in rows)
            if (row is Map)
              (row['course'] is Map ? row['course']['_id'] : row['course'])
                  .toString(),
        }..remove('null');
        await _cacheEnrolledIds(ids);
        return ids;
      } catch (e) {
        problem = e;
      }
    }
    if (_prefs.containsKey(_enrolledKey) || _prefs.containsKey(_legacyKey)) {
      return _cachedEnrolledIds;
    }
    throw problem!;
  }

  /// Enrols the student in a free course, on the server.
  ///
  /// This used to be saved on the phone alone, so a reinstall or a second
  /// phone lost every course.
  Future<void> enrollFree(String classId) async {
    if (_studentId.isEmpty) {
      throw UnauthorizedException('Please sign in to enroll.');
    }
    final response = await _apiClient.post(
      ApiConstants.studentEnrollCourse,
      body: {'studentId': _studentId, 'courseId': classId, 'status': 'success'},
    );
    if (response is! Map || response['success'] != true) {
      throw ApiException('Could not enroll you right now. Please try again.');
    }
    await markEnrolled(classId);
  }

  /// Remembers an enrolment the server has already recorded: a free one, or a
  /// payment it has verified.
  Future<void> markEnrolled(String classId) =>
      _cacheEnrolledIds({..._cachedEnrolledIds, classId});
}
