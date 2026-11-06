import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_client.dart';
import '../core/network/api_constants.dart';
import '../models/question_model.dart';
import '../models/test_attempt_model.dart';
import '../models/test_series_model.dart';

class TestSeriesApiService {
  final ApiClient _apiClient;
  final SharedPreferences _prefs;

  static const String _keyPurchasedTestSeries = 'rc_user_purchased_test_series';
  static const String _keyStoredAttempts = 'rc_user_test_attempts_db';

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

      if (response is! Map<String, dynamic> || response['tests'] is! List) {
        return;
      }

      final ids = (response['tests'] as List)
          .map((e) => Map<String, dynamic>.from(e))
          .map((t) => (t['testSeriesId'] ?? t['_id'] ?? t['id'] ?? '') as String)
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

  /// Fetches test series from backend API (/test/get_isPublish)
  Future<List<TestSeriesModel>> getTestSeries({
    String? category,
    String? search,
  }) async {
    // Refresh what the student owns before deciding what is locked.
    await syncPurchasedFromServer();

    try {
      dynamic response;
      try {
        response = await _apiClient.post(
          ApiConstants.testsPublished,
          body: {},
        );
      } catch (_) {
        final query = <String, dynamic>{};
        if (category != null && category != 'All') query['category'] = category;
        if (search != null && search.isNotEmpty) query['search'] = search;
        response = await _apiClient.get(
          ApiConstants.testSeries,
          queryParameters: query,
        );
      }

      List<dynamic> data = [];
      if (response is Map && response['tests'] != null) {
        data = response['tests'];
      } else if (response is Map && response['data'] != null) {
        data = response['data'];
      } else if (response is List) {
        data = response;
      }

      final purchased = _getPurchasedIds();
      var list = data
          .map((e) => TestSeriesModel.fromJson(Map<String, dynamic>.from(e)))
          .map((t) => t.copyWith(isPurchased: purchased.contains(t.id)))
          .toList();

      if (category != null && category.isNotEmpty && category != 'All') {
        list = list
            .where((t) => t.category.toLowerCase().contains(category.toLowerCase()))
            .toList();
      }
      if (search != null && search.isNotEmpty) {
        final q = search.toLowerCase();
        list = list
            .where((t) => t.title.toLowerCase().contains(q) || t.description.toLowerCase().contains(q))
            .toList();
      }

      // An empty list means there are no published series for this filter.
      return list;
    } catch (_) {
      // Let the controller show a real error rather than a canned catalogue.
      rethrow;
    }
  }

  /// Fetches test series by ID
  Future<TestSeriesModel> getTestSeriesById(String id) async {
    try {
      final endpoint = ApiConstants.testSeriesDetails.replaceAll('{id}', id);
      final response = await _apiClient.get(endpoint);
      final Map<String, dynamic> data = response is Map && response['data'] != null
          ? Map<String, dynamic>.from(response['data'])
          : Map<String, dynamic>.from(response);

      final purchased = _getPurchasedIds();
      final model = TestSeriesModel.fromJson(data);
      return model.copyWith(isPurchased: purchased.contains(id));
    } catch (_) {
      rethrow;
    }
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

  /// Fetches question paper for a test
  Future<List<QuestionModel>> getTestQuestions(String testId) async {
    try {
      final endpoint = ApiConstants.testQuestions.replaceAll('{id}', testId);
      final response = await _apiClient.get(endpoint);
      final List<dynamic> data = response is Map && response['data'] != null
          ? response['data']
          : (response is List ? response : []);

      return data.map((e) => QuestionModel.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      // This used to fall back to five hardcoded JEE questions, so a NEET
      // student, a CUET student and an SSC student all sat the same two
      // Physics, two Chemistry and one Maths question - and they looked real.
      //
      // TODO(backend): /tests/{id}/questions is not part of the backend
      // contract, so this always fails today and no paper can be sat. The
      // route has to exist before the exam flow can work at all.
      rethrow;
    }
  }

  /// Submits student answers, calculates results and persists attempt
  Future<TestResultModel> submitTest({
    required String testId,
    required String testTitle,
    required Map<String, int> answers,
    required int timeTakenSeconds,
  }) async {
    try {
      dynamic response;
      try {
        response = await _apiClient.post(
          ApiConstants.testSubmitAndScore,
          body: {
            // Must match SessionService._keyUserId ('rc_user_id'). This read
            // 'rc_active_user_id', which nothing ever writes, so every result
            // was filed against the literal 'student_active'.
            'studentId': _prefs.getString('rc_user_id') ?? '',
            'testId': testId,
            'answers': answers,
          },
        );
      } catch (_) {
        final endpoint = ApiConstants.submitTest.replaceAll('{id}', testId);
        response = await _apiClient.post(
          endpoint,
          body: {
            'testId': testId,
            'answers': answers,
            'timeTakenSeconds': timeTakenSeconds,
          },
        );
      }
      if (response is Map && response['data'] != null) {
        return TestResultModel.fromJson(Map<String, dynamic>.from(response['data']));
      }
    } catch (_) {
      // In-engine scoring fallback
    }

    // On-device marking, used when the server could not mark the paper.
    //
    // This is honest arithmetic - the student's real answers against the real
    // paper - so it is right to show them their marks rather than nothing.
    // But note what it is NOT: the server never learns the paper was sat, so
    // this attempt exists only on this handset, and it carries no rank
    // (rank/percentile are 0, and the scorecard hides that section).
    //
    // TODO(backend): /result/submit_test should be the only marker, and should
    // return the rank. Until then an attempt marked here is provisional, and
    // the app has no way to show the student that it is.
    final questions = await getTestQuestions(testId);
    int correctCount = 0;
    int incorrectCount = 0;
    int unattemptedCount = 0;
    double totalScore = 0.0;
    final List<QuestionAnalysisModel> analysisList = [];

    for (final q in questions) {
      final selected = answers[q.id];
      final isAttempted = selected != null;

      // A question whose correct option the server never told us about cannot
      // be scored. QuestionModel now reports -1 for that instead of silently
      // defaulting to option A, so skip it rather than mark the student wrong.
      final isScorable = q.correctOptionIndex >= 0;
      final isCorrect = isAttempted && isScorable && selected == q.correctOptionIndex;
      double marks = 0.0;

      if (!isAttempted || !isScorable) {
        unattemptedCount++;
        marks = 0.0;
      } else if (isCorrect) {
        correctCount++;
        marks = q.marksPositive;
        totalScore += marks;
      } else {
        incorrectCount++;
        marks = -q.marksNegative;
        totalScore += marks;
      }

      analysisList.add(
        QuestionAnalysisModel(
          questionId: q.id,
          questionNumber: q.questionNumber,
          section: q.section,
          questionText: q.questionText,
          selectedOptionIndex: selected,
          correctOptionIndex: q.correctOptionIndex,
          isAttempted: isAttempted,
          isCorrect: isCorrect,
          marksAwarded: marks,
          explanation: q.explanation,
          optionTexts: q.options.map((o) => o.text).toList(),
        ),
      );
    }

    final totalQ = questions.length;
    final attemptedCount = correctCount + incorrectCount;
    // Add up the paper's own marks instead of assuming 4 per question.
    final maxMarks = questions
        .fold<double>(0, (sum, q) => sum + q.marksPositive)
        .round();
    final accuracy = attemptedCount > 0 ? (correctCount / attemptedCount) * 100 : 0.0;
    final attemptId = 'att_${DateTime.now().millisecondsSinceEpoch}';

    final result = TestResultModel(
      attemptId: attemptId,
      testId: testId,
      testTitle: testTitle,
      totalQuestions: totalQ,
      attemptedCount: attemptedCount,
      correctCount: correctCount,
      incorrectCount: incorrectCount,
      unattemptedCount: unattemptedCount,
      totalScore: totalScore < 0 ? 0 : totalScore,
      maxMarks: maxMarks,
      accuracyPercentage: double.parse(accuracy.toStringAsFixed(1)),
      timeTakenSeconds: timeTakenSeconds,
      // Not ranked. Every student who finished any test used to be told they
      // were rank 24 of 420 at the 94.2nd percentile, shown as "All India
      // Rank". A rank needs every other student's score, so only the server
      // can produce one - and it must come back from /result/submit_test.
      percentile: 0,
      rank: 0,
      totalParticipants: 0,
      submittedAt: DateTime.now(),
      questionsAnalysis: analysisList,
    );

    await _saveStoredAttempt(result);
    return result;
  }

  /// Fetches past test attempts
  Future<List<TestResultModel>> getUserTestAttempts() async {
    final map = _getStoredAttempts();
    final list = map.values.toList();
    list.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return list;
  }


}
