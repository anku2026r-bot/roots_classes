import 'dart:async';

import 'package:flutter/foundation.dart';
import '../core/network/api_exceptions.dart';
import '../models/class_model.dart';
import '../models/enrollment_model.dart';
import '../services/classes_api_service.dart';

class ClassesController extends ChangeNotifier {
  final ClassesApiService _apiService;

  /// Starts empty. It used to pre-populate itself from a hand-written
  /// seven-course catalogue for a "0ms page load", which meant the student saw
  /// invented courses with invented prices before any request was made - and
  /// kept seeing them whenever the server was unreachable.
  ClassesController({required ClassesApiService apiService})
      : _apiService = apiService;

  List<ClassModel> _classes = [];
  List<EnrollmentModel> _userEnrollments = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = 'All';
  String _searchQuery = '';

  /// Debounce for the search box, so typing does not fire a request per key.
  Timer? _searchDebounce;

  /// Guards against an older, slower response overwriting a newer one.
  int _fetchSequence = 0;

  List<ClassModel> get classes => _classes;
  List<EnrollmentModel> get userEnrollments => _userEnrollments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  /// Fetches classes list dynamically in parallel with instant fallback
  Future<void> fetchClasses({bool forceShowLoading = false}) async {
    if (forceShowLoading || _classes.isEmpty) {
      _isLoading = true;
      notifyListeners();
    }
    _errorMessage = null;
    final sequence = ++_fetchSequence;

    try {
      final results = await Future.wait([
        _apiService.getClasses(
          category: _selectedCategory,
          search: _searchQuery,
        ),
        _apiService.getUserEnrollments(),
      ]);

      // A slower reply for an older query must not replace a newer one. Before
      // this, a result for "phy" could land after "physics" and the student
      // saw results for a query they had already finished typing.
      if (sequence != _fetchSequence) return;

      _classes = results[0] as List<ClassModel>;
      _userEnrollments = results[1] as List<EnrollmentModel>;
    } catch (e) {
      if (sequence != _fetchSequence) return;
      if (_classes.isEmpty) {
        final errStr = e.toString().toLowerCase();
        if (e is ApiException) {
          _errorMessage = e.message;
        } else if (errStr.contains('socketexception') ||
            errStr.contains('networkexception') ||
            errStr.contains('timeoutexception') ||
            errStr.contains('handshakeexception') ||
            errStr.contains('connection refused') ||
            errStr.contains('clientexception')) {
          _errorMessage = 'Unable to connect to server. Please check your internet connection.';
        } else if (errStr.contains('serverexception') ||
            errStr.contains('500') ||
            errStr.contains('502') ||
            errStr.contains('503')) {
          _errorMessage = 'Classes are temporarily unavailable. Please try again shortly.';
        } else {
          _errorMessage = 'Unable to load classes right now. Tap Retry to reload.';
        }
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
    fetchClasses();
  }

  /// Waits until the student stops typing before asking the server.
  ///
  /// This used to call fetchClasses() on every keystroke, and each call makes
  /// two HTTP requests - so typing "physics" fired fourteen.
  void setSearchQuery(String query) {
    _searchQuery = query;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), fetchClasses);
  }

  /// Enrolls or buys a class
  Future<bool> enrollClass(String classId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final success = await _apiService.enrollClass(classId);
      if (success) {
        // Refresh classes state
        _classes = await _apiService.getClasses(
          category: _selectedCategory,
          search: _searchQuery,
        );
        _userEnrollments = await _apiService.getUserEnrollments();
      }
      return success;
    } catch (e) {
      _errorMessage = 'Enrollment failed: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }
}
