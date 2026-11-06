import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/question_model.dart';
import '../models/test_attempt_model.dart';
import '../models/test_series_model.dart';
import '../services/test_series_api_service.dart';

class TestSeriesController extends ChangeNotifier {
  final TestSeriesApiService _apiService;

  /// Starts empty - see the note on ClassesController. The canned catalogue
  /// this used to load is gone.
  TestSeriesController({required TestSeriesApiService apiService})
      : _apiService = apiService;

  List<TestSeriesModel> _testSeriesList = [];
  List<TestResultModel> _userAttempts = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = 'All';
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

  /// Debounce for the search box, so typing does not fire a request per key.
  Timer? _searchDebounce;

  /// Guards against an older, slower response overwriting a newer one.
  int _fetchSequence = 0;

  // Getters
  List<TestSeriesModel> get testSeriesList => _testSeriesList;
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
  int get remainingTimeSeconds => remainingTime.value;
  int get totalDurationSeconds => _totalDurationSeconds;
  bool get isSubmitting => _isSubmitting;
  TestResultModel? get lastResult => _lastResult;

  QuestionModel? get currentQuestion =>
      _activeQuestions.isNotEmpty && _currentQuestionIndex < _activeQuestions.length
          ? _activeQuestions[_currentQuestionIndex]
          : null;

  /// Fetches test series list in parallel with instant fallback
  Future<void> fetchTestSeries({bool forceShowLoading = false}) async {
    if (forceShowLoading || _testSeriesList.isEmpty) {
      _isLoading = true;
      notifyListeners();
    }
    _errorMessage = null;
    final sequence = ++_fetchSequence;

    try {
      final results = await Future.wait([
        _apiService.getTestSeries(
          category: _selectedCategory,
          search: _searchQuery,
        ),
        _apiService.getUserTestAttempts(),
      ]);

      // A slower reply for an older query must not replace a newer one.
      if (sequence != _fetchSequence) return;

      _testSeriesList = results[0] as List<TestSeriesModel>;
      _userAttempts = results[1] as List<TestResultModel>;
    } catch (e) {
      if (sequence != _fetchSequence) return;
      if (_testSeriesList.isEmpty) {
        _errorMessage = 'Failed to load test series: $e';
      }
    } finally {
      if (sequence == _fetchSequence) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    fetchTestSeries();
  }

  /// Waits until the student stops typing before asking the server.
  ///
  /// This used to call fetchTestSeries() on every keystroke - typing
  /// "physics" sent fourteen requests, and the list flickered through its
  /// loading state on each letter.
  void setSearchQuery(String query) {
    _searchQuery = query;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), fetchTestSeries);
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
      _errorMessage = 'Unlock failed: $e';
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

      _startTimer();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to load questions: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void _startTimer() {
    _examTimer?.cancel();
    _examTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingTime.value <= 1) {
        remainingTime.value = 0;
        timer.cancel();
        // Auto-submit when time expires. submitExam notifies, which is
        // correct - the screen really does need to rebuild at that point.
        submitExam();
      } else {
        // Updates only the timer badge. No notifyListeners here, on purpose.
        remainingTime.value = remainingTime.value - 1;
      }
    });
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
    if (_activeTest == null) return null;
    _examTimer?.cancel();
    _isSubmitting = true;
    notifyListeners();

    final timeTaken = _totalDurationSeconds - remainingTime.value;

    try {
      final result = await _apiService.submitTest(
        testId: _activeTest!.id,
        testTitle: _activeTest!.title,
        answers: _userAnswers,
        timeTakenSeconds: timeTaken,
      );

      _lastResult = result;
      _userAttempts = await _apiService.getUserTestAttempts();
      return result;
    } catch (e) {
      _errorMessage = 'Submission failed: $e';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _examTimer?.cancel();
    _searchDebounce?.cancel();
    remainingTime.dispose();
    super.dispose();
  }
}
