import 'package:flutter/foundation.dart';
import '../models/app_notification_model.dart';
import '../models/home_banner_model.dart';
import '../models/team_member_model.dart';
import '../services/home_api_service.dart';

/// Home's banners and faculty, and the notifications. Courses and tests come
/// from their own controllers, so every screen shows the same state for them.
class HomeController extends ChangeNotifier {
  final HomeApiService _homeApiService;

  HomeController({required HomeApiService homeApiService})
      : _homeApiService = homeApiService;

  List<HomeBannerModel> _banners = const [];
  List<TeamMemberModel> _teamMembers = const [];
  List<AppNotificationModel>? _notifications;
  bool _isLoading = false;
  bool _notificationsFailed = false;

  List<HomeBannerModel> get banners => _banners;
  List<TeamMemberModel> get teamMembers => _teamMembers;
  bool get isLoading => _isLoading;

  /// Null until they have loaded.
  List<AppNotificationModel>? get notifications => _notifications;
  bool get notificationsFailed => _notificationsFailed;

  /// Loads both sections. One that fails is left as it was; Home hides an
  /// empty section rather than showing an error for a banner.
  Future<void> fetchHomeData() async {
    _isLoading = true;
    notifyListeners();
    await Future.wait([
      _quietly(() async => _banners = await _homeApiService.getBanners()),
      _quietly(
          () async => _teamMembers = await _homeApiService.getTeamMembers()),
    ]);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchNotifications() async {
    _notificationsFailed =
        !await _quietly(() async =>
            _notifications = await _homeApiService.getNotifications());
    notifyListeners();
  }

  Future<bool> _quietly(Future<void> Function() load) async {
    try {
      await load();
      return true;
    } catch (_) {
      return false;
    }
  }
}
