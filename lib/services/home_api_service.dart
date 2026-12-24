import '../core/network/api_client.dart';
import '../core/network/api_constants.dart';
import '../models/app_notification_model.dart';
import '../models/home_banner_model.dart';
import '../models/team_member_model.dart';

/// Banners, faculty and notifications, exactly as the server has them.
class HomeApiService {
  final ApiClient _apiClient;

  HomeApiService(this._apiClient);

  static Iterable<Map<String, dynamic>> _rows(dynamic response, String key) {
    final data = response is Map ? response[key] : null;
    return data is List
        ? data.whereType<Map>().map((e) => Map<String, dynamic>.from(e))
        : const [];
  }

  Future<List<HomeBannerModel>> getBanners() async {
    final response = await _apiClient.post(ApiConstants.homeBanners, body: {});
    return [
      for (final row in _rows(response, 'data'))
        if (row['isActive'] != false)
          if (HomeBannerModel.fromJson(row) case final b when b.imageUrl != null)
            b,
    ];
  }

  Future<List<TeamMemberModel>> getTeamMembers() async {
    final response = await _apiClient.get(ApiConstants.teamMembers);
    return _rows(response, 'data').map(TeamMemberModel.fromJson).toList();
  }

  Future<List<AppNotificationModel>> getNotifications() async {
    final response = await _apiClient.get(ApiConstants.studentNotifications);
    return _rows(response, 'notifications')
        .map(AppNotificationModel.fromJson)
        .nonNulls
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}
