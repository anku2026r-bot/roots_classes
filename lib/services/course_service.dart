import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_client.dart';
import '../core/network/api_constants.dart';
import '../models/backend_course_model.dart';

class CourseService {
  final ApiClient _apiClient;
  final SharedPreferences _prefs;

  static const String _keyCachedCourses = 'rc_cached_approved_courses';

  CourseService(this._apiClient, this._prefs);

  /// Fetches approved public courses (GET /course/get-approved-course)
  Future<List<BackendCourseModel>> getApprovedCourses({String? category}) async {
    try {
      final response = await _apiClient.get(ApiConstants.coursesApproved);

      if (response is Map<String, dynamic> && response['courses'] != null) {
        final List<dynamic> list = response['courses'];
        var courses = list
            .map((e) => BackendCourseModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();

        await _prefs.setString(_keyCachedCourses, jsonEncode(list));

        if (category != null && category.isNotEmpty && category != 'All') {
          courses = courses
              .where((c) => c.category?.toLowerCase() == category.toLowerCase())
              .toList();
        }
        return courses;
      }
    } catch (_) {
      final cachedRaw = _prefs.getString(_keyCachedCourses);
      if (cachedRaw != null && cachedRaw.isNotEmpty) {
        try {
          final List<dynamic> list = jsonDecode(cachedRaw);
          var courses = list
              .map((e) => BackendCourseModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          if (category != null && category.isNotEmpty && category != 'All') {
            courses = courses
                .where((c) => c.category?.toLowerCase() == category.toLowerCase())
                .toList();
          }
          return courses;
        } catch (_) {}
      }
    }

    // The on-device cache above is a legitimate fallback - it is data the
    // server really sent. Beyond that there is nothing honest to show, so the
    // caller gets an empty list. This used to return three invented courses
    // with Unsplash stock photos and example.com video links.
    return const [];
  }

  /// Fetches course details by ID (POST /course/get-course-by-id)
  Future<BackendCourseModel?> getCourseById(String courseId) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.courseDetailsById,
        body: {'courseId': courseId},
      );

      if (response is Map<String, dynamic> && response['course'] != null) {
        return BackendCourseModel.fromJson(
          Map<String, dynamic>.from(response['course']),
        );
      }
    } catch (_) {
      rethrow;
    }

    // A course we could not load is not "whichever invented course came
    // first". Let the caller show an error.
    throw StateError('Course $courseId could not be loaded.');
  }

}
