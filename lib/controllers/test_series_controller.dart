import 'dart:async';
import 'package:flutter/foundation.dart';
import '../core/network/api_exceptions.dart';
import '../models/question_model.dart';
import '../models/test_attempt_model.dart';
import '../models/test_series_model.dart';
import '../services/test_series_api_service.dart';

class TestSeriesController extends ChangeNotifier {
  final TestSeriesApiService _apiService;

  /// Starts empty - see the note on ClassesController. The canned catalogue
  /// this used to load is gone.
  TestSeriesController({
    required TestSeriesApiService apiService,
    this.clock = DateTime.now,
  }) : _apiService = apiService;

  /// The current time; tests pass their own.
  final DateTime Function() clock;

  static const String allCategories = 'All';

  List<TestSeriesModel> _testSeriesList = [];
  List<TestSeriesModel> _visibleTests = const [];
  List<String> _categories = const [allCategories];
  bool _hasLoaded = false;
  List<TestResultModel> _userAttempts = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = allCategories;
  String _searchQuery = '';

  // CBT Exam Execution State
  TestItemModel? _activeTest;
  List<QuestionModel> _activeQuestions = [];
  int _currentQuestionIndex = 0;
  final Map<String, int> _userAnswers = {}; // questionId -> optionIndex
  final Set<String> _markedForReview = {};
  int _totalDurationSeconds = 0;
  Timer? _examTimer;
  bool _isSubmitting = false;
  TestResultModel? _lastResult;

  /// The exam countdown, deliberately NOT part of this controller's
  /// notifyListeners cycle.
  ///
  /// It used to tick with `notifyListeners()` once a second, which rebuilt the
  /// whole exam screen - question text, all four options and the entire
  /// question-palette grid - sixty times a minute, plus three more screens
  /// still mounted behind it (the profile screen's 1186-line build, My
  /// Learnings, and the drawer). On a cheap phone that is visible jank and a
  /// hot battery through a 90-minute paper.
  ///
  /// Only the timer badge listens to this, through a ValueListenableBuilder.
  final ValueNotifier<int> remainingTime = ValueNotifier<int>(0);

  /// Guards against an older, slower response overwriting a newer one.
  int _fetchSequence = 0;

  // Getters
  /// Every test, whatever is typed in the search box.
  List<TestSeriesModel> get testSeriesList => _testSeriesList;

  /// The tests matching the search and category on the Tests tab.
  List<TestSeriesModel> get visibleTests => _visibleTests;

  /// "All" and the categories the tests really have.
  List<String> get categories => _categories;
  bool get hasLoaded => _hasLoaded;
  List<TestResultModel> get userAttempts => _userAttempts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  TestItemModel? get activeTest => _activeTest;
  List<QuestionModel> get activeQuestions => _activeQuestions;
  int get currentQuestionIndex => _currentQuestionIndex;
  Map<String, int> get userAnswers => _userAnswers;
  Set<String> get markedForReview => _markedForReview;
  bool get isTimed => _totalDurationSeconds > 0;
  int get remainingTimeSeconds => remainingTime.value;
  int get totalDurationSeconds => _totalDurationSeconds;
  bool get isSubmitting => _isSubmitting;
  TestResultModel? get lastResult => _lastResult;

  QuestionModel? get currentQuestion =>
      _activeQuestions.isNotEmpty && _currentQuestionIndex < _activeQuestions.length
          ? _activeQuestions[_currentQuestionIndex]
          : null;

  Future<void> fetchTestSeries() async {
    final sequence = ++_fetchSequence;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final (tests, attempts) = await (
        _apiService.getTestSeries(),
        _apiService.getUserTestAttempts(),
      ).wait.catchError(
        (Object e) => throw (e is ParallelWaitError ? e.errors.$1.error : e),
      );
      if (sequence != _fetchSequence) return;
      _userAttempts = attempts;
      _setTests(tests);
      _hasLoaded = true;
    } catch (e) {
      if (sequence != _fetchSequence) return;
      // Tests already on screen stay there.
      if (_testSeriesList.isEmpty) {
        _errorMessage = _reason(e, 'Tests could not be loaded. Please try again.');
      }
    } finally {
      if (sequence == _fetchSequence) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  static String _reason(Object error, String fallback) =>
      error is ApiException ? error.message : fallback;

  void _setTests(List<TestSeriesModel> tests) {
    _testSeriesList = tests;
    _categories = [allCategories, ...{for (final t in tests) t.category}];
    if (!_categories.contains(_selectedCategory)) {
      _selectedCategory = allCategories;
    }
    _applyFilter();
  }

  void _applyFilter() {
    final q = _searchQuery.trim().toLowerCase();
    _visibleTests = _testSeriesList.where((t) {
      if (_selectedCategory != allCategories &&
          t.category != _selectedCategory) {
        return false;
      }
      return q.isEmpty ||
          '${t.title} ${t.category} ${t.description}'.toLowerCase().contains(q);
    }).toList();
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    _applyFilter();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _applyFilter();
    notifyListeners();
  }

  TestResultModel? attemptFor(String testId) {
    for (final a in _userAttempts) {
      if (a.testId == testId) return a;
    }
    return null;
  }

  /// Forgets the previous student when someone signs in or out.
  void reset() {
    _fetchSequence++;
    _examTimer?.cancel();
    _activeTest = null;
    _activeQuestions = [];
    _userAttempts = [];
    _searchQuery = '';
    _selectedCategory = allCategories;
    _setTests([]);
    _isLoading = false;
    _hasLoaded = false;
    _errorMessage = null;
    notifyListeners();
  }

  /// Purchase or unlock a test series
  Future<bool> unlockTestSeries(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final success = await _apiService.purchaseTestSeries(id);
      if (success) {
        await fetchTestSeries();
      }
      return success;
    } catch (e) {
      _errorMessage = _reason(e, 'This test could not be opened. Please try again.');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Starts a live CBT exam for a given test item
  Future<bool> startExam(TestItemModel test) async {
    _isLoading = true;
    _activeTest = test;
    _currentQuestionIndex = 0;
    _userAnswers.clear();
    _markedForReview.clear();
    _lastResult = null;
    notifyListeners();

    try {
      _errorMessage = null;
      _activeQuestions = await _apiService.getTestQuestions(test.id);
      _totalDurationSeconds = test.durationMinutes * 60;
      remainingTime.value = _totalDurationSeconds;

      // Only run the clock if there is actually a paper to sit. The timer used
      // to start regardless, so an empty paper counted down in the background.
      if (_activeQuestions.isEmpty) {
        _examTimer?.cancel();
        _errorMessage = 'This paper has no questions in it yet.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      await _apiService.startTest(test.id);
      // A paper with no time limit has no clock; one was started at zero and
      // submitted the paper a second later.
      if (_totalDurationSeconds > 0) {
        _startTimer();
      } else {
        _examTimer?.cancel();
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _reason(e, 'This test could not be started. Please try again.');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void _startTimer() {
    _examTimer?.cancel();
    // Counted from a fixed end time. The phone pauses timers while the app is
    // in the background, so counting ticks gave extra time to anyone who
    // switched apps.
    final endsAt = clock().add(Duration(seconds: remainingTime.value));
    _examTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = (endsAt.difference(clock()).inMilliseconds / 1000).round();
      if (left <= 0) {
        remainingTime.value = 0;
        timer.cancel();
        // Auto-submit when time expires. submitExam notifies, which is
        // correct - the screen really does need to rebuild at that point.
        submitExam();
      } else {
        // Updates only the timer badge. No notifyListeners here, on purpose.
        remainingTime.value = left;
      }
    });
  }

  /// Leaves the paper without sending it.
  void abandonExam() {
    _examTimer?.cancel();
    _activeTest = null;
    _userAnswers.clear();
    _markedForReview.clear();
  }

  void selectAnswer(String questionId, int optionIndex) {
    _userAnswers[questionId] = optionIndex;
    notifyListeners();
  }

  void clearAnswer(String questionId) {
    _userAnswers.remove(questionId);
    notifyListeners();
  }

  void toggleMarkForReview(String questionId) {
    if (_markedForReview.contains(questionId)) {
      _markedForReview.remove(questionId);
    } else {
      _markedForReview.add(questionId);
    }
    notifyListeners();
  }

  void goToQuestion(int index) {
    if (index >= 0 && index < _activeQuestions.length) {
      _currentQuestionIndex = index;
      notifyListeners();
    }
  }

  void nextQuestion() {
    if (_currentQuestionIndex < _activeQuestions.length - 1) {
      _currentQuestionIndex++;
      notifyListeners();
    }
  }

  void previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      notifyListeners();
    }
  }

  /// Submits the CBT test
  Future<TestResultModel?> submitExam() async {
    // The clock can run out while the student is confirming, so a paper that is
    // already in, or on its way, is not sent twice.
    if (_activeTest == null || _isSubmitting || _lastResult != null) {
      return _lastResult;
    }
    _examTimer?.cancel();
    _errorMessage = null;
    _isSubmitting = true;
    notifyListeners();

    final timeTaken = _totalDurationSeconds - remainingTime.value;

    try {
      final result = await _apiService.submitTest(
        testId: _activeTest!.id,
        testTitle: _activeTest!.title,
        answers: Map.of(_userAnswers),
        totalQuestions: _activeQuestions.length,
        timeTakenSeconds: timeTaken,
        questions: _activeQuestions,
      );

      _lastResult = result;
      _userAttempts = await _apiService.getUserTestAttempts();
      return result;
    } catch (e) {
      _errorMessage = 'Your answers were not submitted. ${_reason(e, 'Please try again.')}';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _examTimer?.cancel();
    remainingTime.dispose();
    super.dispose();
  }
}
