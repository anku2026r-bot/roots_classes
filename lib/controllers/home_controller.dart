import 'package:flutter/foundation.dart';
import '../models/class_model.dart';
import '../models/educational_video_model.dart';
import '../models/home_banner_model.dart';
import '../models/team_member_model.dart';
import '../services/classes_api_service.dart';
import '../services/home_api_service.dart';

class HomeController extends ChangeNotifier {
  final HomeApiService _homeApiService;
  final ClassesApiService _classesApiService;

  HomeController({
    required HomeApiService homeApiService,
    required ClassesApiService classesApiService,
  /// Starts empty. This used to inject a hand-written catalogue - banners
  /// claiming "98% Selection Rate", named faculty with named qualifications,
  /// and eight videos with view counts - so that invented content was the
  /// first thing shown on every launch, before any request was made.
  })  : _homeApiService = homeApiService,
        _classesApiService = classesApiService;

  List<HomeBannerModel> _banners = [];
  List<TeamMemberModel> _teamMembers = [];
  List<EducationalVideoModel> _videos = [];
  List<ClassModel> _programs = [];

  bool _isLoading = false;
  String? _errorMessage;
  String _selectedProgramCategory = 'All';
  String _selectedVideoCategory = 'All';
  int _activeBannerIndex = 0;

  List<HomeBannerModel> get banners => _banners;
  List<TeamMemberModel> get teamMembers => _teamMembers;
  List<EducationalVideoModel> get videos => _videos;
  List<ClassModel> get programs => _programs;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedProgramCategory => _selectedProgramCategory;
  String get selectedVideoCategory => _selectedVideoCategory;
  int get activeBannerIndex => _activeBannerIndex;

  List<ClassModel> get filteredPrograms {
    if (_selectedProgramCategory == 'All') {
      return _programs;
    }
    return _programs.where((p) => p.category == _selectedProgramCategory).toList();
  }

  List<EducationalVideoModel> get filteredVideos {
    if (_selectedVideoCategory == 'All') {
      return _videos;
    }
    return _videos
        .where((v) =>
            v.category == _selectedVideoCategory ||
            v.subject.toLowerCase() == _selectedVideoCategory.toLowerCase())
        .toList();
  }

  /// Initial fetch or refresh of all home sections (non-blocking when data is cached)
  Future<void> fetchHomeData({bool forceShowLoading = false}) async {
    if (forceShowLoading || (_banners.isEmpty && _programs.isEmpty)) {
      _isLoading = true;
      notifyListeners();
    }
    _errorMessage = null;

    var results = await _fetchAllSections();

    // If every section failed (e.g. Render free-tier cold start), auto-retry
    // once before surfacing an error to the user.
    if (results.every((ok) => !ok)) {
      await Future.delayed(const Duration(seconds: 2));
      results = await _fetchAllSections();
    }

    // Only call it a failure if nothing at all came back.
    if (results.every((ok) => !ok)) {
      _errorMessage = 'Could not load the home page. Please check your connection.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<List<bool>> _fetchAllSections() {
    return Future.wait([
      _guard(() async => _banners = await _homeApiService.getBanners()),
      _guard(() async => _teamMembers = await _homeApiService.getTeamMembers()),
      _guard(() async => _videos = await _homeApiService
          .getEducationalVideos(category: _selectedVideoCategory)),
      _guard(() async => _programs = await _classesApiService.getClasses()),
    ]);
  }

  /// Runs one section's fetch and reports whether it worked.
  Future<bool> _guard(Future<void> Function() fetch) async {
    try {
      await fetch();
      return true;
    } catch (_) {
      return false;
    }
  }

  void setActiveBannerIndex(int index) {
    if (_activeBannerIndex != index) {
      _activeBannerIndex = index;
      notifyListeners();
    }
  }

  void setProgramCategory(String category) {
    if (_selectedProgramCategory == category) return;
    _selectedProgramCategory = category;
    notifyListeners();
  }

  void setVideoCategory(String category) {
    if (_selectedVideoCategory == category) return;
    _selectedVideoCategory = category;
    notifyListeners();
  }

  Future<void> refreshHomeData() async {
    await fetchHomeData();
  }
}
