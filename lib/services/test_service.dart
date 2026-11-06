import '../core/network/api_client.dart';
import '../core/network/api_constants.dart';
import '../models/published_test_model.dart';
import '../models/test_session_model.dart';

class TestService {
  final ApiClient _apiClient;

  TestService(this._apiClient);

  /// Fetches published tests for students (POST /test/get_isPublish)
  Future<List<PublishedTestModel>> getPublishedTests() async {
    try {
      final response = await _apiClient.post(
        ApiConstants.testsPublished,
        body: {},
      );

      if (response is Map<String, dynamic> && response['tests'] != null) {
        final List<dynamic> tests = response['tests'];
        return tests
            .map((e) => PublishedTestModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {
      rethrow;
    }

    return const [];
  }

  /// Creates a test attempt session (POST /result/start-test)
  Future<TestSessionModel?> startTestSession({
    required String studentId,
    required String testId,
    bool isRetake = false,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.testStartSession,
        body: {
          'studentId': studentId,
          'testId': testId,
          'isRetake': isRetake,
        },
      );

      if (response is Map<String, dynamic> && response['data'] != null) {
        return TestSessionModel.fromJson(
          Map<String, dynamic>.from(response['data']),
        );
      }
    } catch (_) {
      // Offline fallback session
    }

    return TestSessionModel(
      attemptId: 'local_attempt_${DateTime.now().millisecondsSinceEpoch}',
      studentId: studentId,
      testId: testId,
      testStartTime: DateTime.now(),
      isCompleted: false,
    );
  }

  /// Submits test answers and calculates score (POST /result/submit_test)
  Future<TestSubmissionResultModel?> submitTest({
    required String studentId,
    required String testId,
    required Map<String, int> answers,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.testSubmitAndScore,
        body: {
          'studentId': studentId,
          'testId': testId,
          'answers': answers,
        },
      );

      if (response is Map<String, dynamic> && response['data'] != null) {
        return TestSubmissionResultModel.fromJson(
          Map<String, dynamic>.from(response['data']),
        );
      }
    } catch (_) {
      rethrow;
    }

    // Only the server can score a paper. This used to hand back a flat
    // 85/100 with isEligible: true whenever the submit failed, so a student
    // whose answers never left the phone was told they had passed.
    throw StateError('The test could not be submitted for marking.');
  }

}
