import 'package:flutter/foundation.dart';
import '../core/network/api_exceptions.dart';
import '../models/class_model.dart';
import '../services/classes_api_service.dart';

/// The course list, shared by Home, Classes, My Learning and course details.
class ClassesController extends ChangeNotifier {
  final ClassesApiService _apiService;

  ClassesController({required ClassesApiService apiService})
      : _apiService = apiService;

  static const String allCategories = 'All';

  List<ClassModel> _classes = const [];
  List<ClassModel> _visible = const [];
  List<ClassModel> _enrolled = const [];
  List<String> _categories = const [allCategories];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;
  String _selectedCategory = allCategories;
  String _searchQuery = '';

  /// Guards against an older, slower response overwriting a newer one.
  int _fetchSequence = 0;

  /// Every course, whatever is typed in the search box. Filtering used to
  /// shrink this list itself, so picking a category on the Classes tab emptied
  /// My Learning and broke course pages opened from Home.
  List<ClassModel> get classes => _classes;

  /// The courses matching the search and category on the Classes tab.
  List<ClassModel> get visibleClasses => _visible;
  List<ClassModel> get enrolledClasses => _enrolled;

  /// "All" and the categories the courses really have. The old fixed list
  /// ("Medical (NEET)", ...) matched none of them, so every chip came up empty.
  List<String> get categories => _categories;

  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  ClassModel? byId(String id) {
    for (final c in _classes) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> fetchClasses() async {
    final sequence = ++_fetchSequence;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final classes = await _apiService.getClasses();
      if (sequence != _fetchSequence) return;
      _setClasses(classes);
      _hasLoaded = true;
    } catch (e) {
      if (sequence != _fetchSequence) return;
      // Courses already on screen stay there.
      if (_classes.isEmpty) {
        _errorMessage = e is ApiException
            ? e.message
            : 'Courses could not be loaded. Please try again.';
      }
    } finally {
      if (sequence == _fetchSequence) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void _setClasses(List<ClassModel> classes) {
    _classes = classes;
    _enrolled = classes.where((c) => c.isEnrolled).toList();
    _categories = [allCategories, ...{for (final c in classes) c.category}];
    if (!_categories.contains(_selectedCategory)) {
      _selectedCategory = allCategories;
    }
    _applyFilter();
  }

  void _applyFilter() {
    final q = _searchQuery.trim().toLowerCase();
    _visible = _classes.where((c) {
      if (_selectedCategory != allCategories &&
          c.category != _selectedCategory) {
        return false;
      }
      return q.isEmpty ||
          '${c.title} ${c.category} ${c.educator.name} ${c.description}'
              .toLowerCase()
              .contains(q);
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

  /// Enrols in a free course. Returns null, or why it did not work.
  Future<String?> enrollFree(String classId) async {
    final course = byId(classId);
    if (course != null && !course.isFree) {
      return 'This course is not available in the app.';
    }
    try {
      await _apiService.enrollFree(classId);
    } catch (e) {
      return e is ApiException
          ? e.message
          : 'Could not enroll you right now. Please try again.';
    }
    _markEnrolled(classId);
    return null;
  }

  /// Opens a course whose payment the server has just verified.
  Future<void> unlockPaid(String classId) async {
    await _apiService.markEnrolled(classId);
    _markEnrolled(classId);
  }

  void _markEnrolled(String classId) {
    _setClasses([
      for (final c in _classes)
        c.id == classId ? c.copyWith(isEnrolled: true) : c,
    ]);
    notifyListeners();
  }

  /// Forgets the previous student when someone signs in or out.
  void reset() {
    _fetchSequence++;
    _searchQuery = '';
    _selectedCategory = allCategories;
    _setClasses(const []);
    _isLoading = false;
    _hasLoaded = false;
    _errorMessage = null;
    notifyListeners();
  }
}
