import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_features.dart';
import '../core/network/api_client.dart';
import '../core/network/api_constants.dart';
import '../core/network/api_exceptions.dart';
import '../models/question_model.dart';
import '../models/test_attempt_model.dart';
import '../models/test_series_model.dart';

class TestSeriesApiService {
  final ApiClient _apiClient;
  final SharedPreferences _prefs;

  // Per student, so a shared phone does not mix two people's results.
  String get _keyPurchasedTestSeries =>
      'rc_user_purchased_test_series_$_studentId';
  String get _keyStoredAttempts => 'rc_user_test_attempts_db_$_studentId';

  TestSeriesApiService(this._apiClient, this._prefs);

  Set<String> _getPurchasedIds() {
    final list = _prefs.getStringList(_keyPurchasedTestSeries) ?? [];
    return list.toSet();
  }

  /// Replaces the on-device list of unlocked series with the server's.
  ///
  /// The server is the authority on what a student has paid for. Keeping the
  /// list only on the handset meant a student lost everything they had bought
  /// when they reinstalled or changed phone, and that a tampered device kept
  /// access it had never paid for.
  ///
  /// Quiet on failure: we keep the cached list and carry on, because losing
  /// the network should not lock a student out of a paper they own.
  Future<void> syncPurchasedFromServer() async {
    final studentId = _prefs.getString('rc_user_id');
    if (studentId == null || studentId.isEmpty) return;

    try {
      final response = await _apiClient.post(
        ApiConstants.paymentPurchasedTests,
        body: {'studentId': studentId},
      );

      if (response is! Map<String, dynamic> || response['testIds'] is! List) {
        return;
      }

      final ids = (response['testIds'] as List)
          .map((id) => id.toString())
          .where((id) => id.isNotEmpty)
          .toList();

      await _prefs.setStringList(_keyPurchasedTestSeries, ids);
    } catch (_) {
      // Keep whatever is cached.
    }
  }

  Map<String, TestResultModel> _getStoredAttempts() {
    final raw = _prefs.getString(_keyStoredAttempts);
    if (raw == null || raw.isEmpty) return {};
    try {
      final Map<String, dynamic> decoded = jsonDecode(raw);
      return decoded.map(
        (key, value) => MapEntry(key, TestResultModel.fromJson(Map<String, dynamic>.from(value))),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveStoredAttempt(TestResultModel attempt) async {
    final attempts = _getStoredAttempts();
    attempts[attempt.attemptId] = attempt;
    final map = attempts.map((k, v) => MapEntry(k, v.toJson()));
    await _prefs.setString(_keyStoredAttempts, jsonEncode(map));
  }

  /// Every test this release shows. Searching and filtering happen on the
  /// phone.
  Future<List<TestSeriesModel>> getTestSeries() async {
    // What the student owns decides what is locked.
    final (response, _) = await (
      _apiClient.post(ApiConstants.testsPublished, body: {}),
      syncPurchasedFromServer(),
    ).wait.catchError(
      (Object e) => throw (e is ParallelWaitError ? e.errors.$1.error : e),
    );

    final data = response is Map
        ? (response['tests'] ?? response['data'])
        : response;
    if (data is! List) {
      throw ApiException('Tests could not be loaded. Please try again.');
    }

    final purchased = _getPurchasedIds();
    final tests = <TestSeriesModel>[];
    for (final e in data) {
      if (e is! Map) continue;
      try {
        final test = TestSeriesModel.fromJson(Map<String, dynamic>.from(e));
        tests.add(test.copyWith(isPurchased: purchased.contains(test.id)));
      } catch (_) {
        // One malformed test must not hide the rest.
      }
    }
    return AppFeatures.paidContentEnabled
        ? tests
        : tests.where((t) => t.isFree || t.isPurchased).toList();
  }

  /// Records locally that this test series is unlocked.
  ///
  /// IMPORTANT: a cache only, for an instant UI update. Call it only AFTER the
  /// server has verified the payment.
  ///
  /// TODO(backend): the real source of truth is /payment/get-purchased-tests.
  Future<bool> purchaseTestSeries(String testSeriesId) async {
    final purchased = _getPurchasedIds();
    purchased.add(testSeriesId);
    await _prefs.setStringList(_keyPurchasedTestSeries, purchased.toList());
    return true;
  }

  String get _studentId => _prefs.getString('rc_user_id') ?? '';

  /// Tells the server this student is starting the paper. It decides whether
  /// they may, so its refusal (e.g. already taken) is passed on.
  Future<void> startTest(String testId) async {
    final response = await _apiClient.post(
      ApiConstants.testStartSession,
      body: {'studentId': _studentId, 'testId': testId},
    );
    if (response is! Map || response['success'] != true) {
      throw ApiException(_messageOf(response, 'This test could not be started.'));
    }
  }

  /// Fetches the question paper. The server leaves the answers out of it.
  Future<List<QuestionModel>> getTestQuestions(String testId) async {
    final response = await _apiClient.post(
      ApiConstants.testQuestionsByTest,
      body: {'testId': testId},
    );
    final data = response is Map ? response['data'] : null;
    final raw = data is Map ? data['questions'] : data;
    if (raw is! List) {
      throw ApiException(_messageOf(response, 'This test could not be loaded.'));
    }
    return [
      for (final (i, e) in raw.indexed)
        QuestionModel.fromJson({
          'testId': testId,
          'questionNumber': i + 1,
          ...Map<String, dynamic>.from(e as Map),
        }),
    ];
  }

  /// Sends the answers to be marked. Only the server can mark a paper, so a
  /// failure is reported and never turned into a score.
  Future<TestResultModel> submitTest({
    required String testId,
    required String testTitle,
    required Map<String, int> answers,
    required int totalQuestions,
    required int timeTakenSeconds,
    List<QuestionModel> questions = const [],
  }) async {
    final response = await _apiClient.post(
      ApiConstants.testSubmitAndScore,
      body: {'studentId': _studentId, 'testId': testId, 'answers': answers},
    );
    final data = response is Map ? response['data'] : null;
    if (data is! Map || data['obtainedMarks'] is! num) {
      throw ApiException(_messageOf(response, 'The test could not be marked.'));
    }

    final review = _review(response['breakdown'], questions);
    final marked = review.where((q) => q.correctOptionIndex >= 0);
    final result = TestResultModel(
      attemptId: (data['_id'] ?? 'att_${DateTime.now().millisecondsSinceEpoch}').toString(),
      testId: testId,
      testTitle: testTitle,
      totalQuestions: totalQuestions,
      attemptedCount: answers.length,
      correctCount: marked.where((q) => q.isCorrect).length,
      incorrectCount: marked.where((q) => q.isAttempted && !q.isCorrect).length,
      unattemptedCount: totalQuestions - answers.length,
      totalScore: (data['obtainedMarks'] as num).toDouble(),
      maxMarks: (data['totalMarks'] as num?)?.round() ?? 0,
      accuracyPercentage: double.parse(
        ((data['percentage'] as num?)?.toDouble() ?? 0).toStringAsFixed(1),
      ),
      timeTakenSeconds: timeTakenSeconds,
      submittedAt: DateTime.now(),
      questionsAnalysis: review,
    );
    await _saveStoredAttempt(result);
    return result;
  }

  /// The right answers come back only once the paper is in. Each is put
  /// together with the question the student saw.
  static List<QuestionAnalysisModel> _review(
    dynamic breakdown,
    List<QuestionModel> questions,
  ) {
    if (breakdown is! List) return const [];
    final marks = {
      for (final row in breakdown)
        if (row is Map) '${row['questionId']}': row,
    };
    return [
      for (final q in questions)
        if (marks[q.id] case final Map row)
          QuestionAnalysisModel(
            questionId: q.id,
            questionNumber: q.questionNumber,
            section: q.section,
            questionText: q.questionText,
            selectedOptionIndex: (row['selectedAnswer'] as num?)?.toInt(),
            correctOptionIndex: (row['correctAnswer'] as num?)?.toInt() ?? -1,
            isAttempted: row['selectedAnswer'] != null,
            isCorrect: row['isCorrect'] == true,
            marksAwarded: (row['marksAwarded'] as num?)?.toDouble() ?? 0,
            explanation: q.explanation,
            optionTexts: [for (final o in q.options) o.text],
          ),
    ];
  }

  static String _messageOf(dynamic response, String fallback) {
    final message = response is Map ? response['message'] : null;
    return message is String && message.trim().isNotEmpty ? message : fallback;
  }

  /// Past results, newest first: the server's, so a new phone has them too,
  /// with the details only this phone knows where it was taken here.
  Future<List<TestResultModel>> getUserTestAttempts() async {
    final byTest = <String, TestResultModel>{
      for (final a in await _serverAttempts()) a.testId: a,
      for (final a in _getStoredAttempts().values) a.testId: a,
    };
    return byTest.values.toList()
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
  }

  Future<List<TestResultModel>> _serverAttempts() async {
    if (_studentId.isEmpty) return const [];
    try {
      final response = await _apiClient.post(
        ApiConstants.studentResults,
        body: {'studentId': _studentId},
      );
      final rows = response is Map ? response['data'] : null;
      if (rows is! List) return const [];
      return [
        for (final row in rows)
          if (row is Map &&
              row['testId'] is Map &&
              row['isCompleted'] != false)
            _attemptFromServer(row, row['testId'] as Map),
      ];
    } catch (_) {
      return const [];
    }
  }

  static TestResultModel _attemptFromServer(Map row, Map test) {
    final total = (test['totalQuestions'] as num?)?.toInt() ??
        (test['questions'] is List ? (test['questions'] as List).length : 0);
    final answers = row['answers'];
    final given = [
      if (answers is List)
        for (final a in answers)
          if (a is Map && a['selectedAnswer'] != null) a,
    ];
    final attempted = given.length;
    final correct = given.where((a) => a['isCorrect'] == true).length;
    return TestResultModel(
      attemptId: '${row['_id']}',
      testId: '${test['_id']}',
      testTitle: (test['title'] ?? 'Test').toString(),
      totalQuestions: total,
      attemptedCount: attempted,
      correctCount: correct,
      incorrectCount: attempted - correct,
      unattemptedCount: total > attempted ? total - attempted : 0,
      totalScore: (row['obtainedMarks'] as num?)?.toDouble() ?? 0,
      maxMarks: (row['totalMarks'] as num?)?.round() ?? 0,
      accuracyPercentage: double.parse(
        ((row['percentage'] as num?)?.toDouble() ?? 0).toStringAsFixed(1),
      ),
      timeTakenSeconds: 0,
      submittedAt: DateTime.tryParse(
                  '${row['attemptDate'] ?? row['createdAt'] ?? ''}')
              ?.toLocal() ??
          DateTime.now(),
    );
  }

}
