import 'package:shared_preferences/shared_preferences.dart';
import '../core/network/api_client.dart';
import '../core/network/api_constants.dart';
import '../models/educational_video_model.dart';
import '../models/home_banner_model.dart';
import '../models/team_member_model.dart';

/// Home-page content, from the server only.
///
/// This file used to carry a 250-line hand-written catalogue: three banners
/// claiming "98% Selection Rate" and "DISCOUNT UP TO 40% OFF", named faculty
/// with named qualifications ("Prof. Alok Aggarwal, B.Tech IIT Kanpur, 18,000
/// students mentored"), and eight videos with view counts in the tens of
/// thousands. Every method fell back to it whenever the API call failed - and
/// the routes it calls (/banners, /team, /videos) are not part of the backend
/// contract, so the fallback always won. That catalogue was what students
/// actually saw.
///
/// Now these methods return what the server returns, and an empty list when it
/// has nothing. A failure throws, so the controller can show a real error
/// instead of quietly presenting invented content as fact.
///
/// TODO(backend): /banners, /team and /videos still need to exist. Until they
/// do, these sections are correctly empty.
class HomeApiService {
  final ApiClient _apiClient;
  final SharedPreferences _prefs;

  static const String _keyLastVideoCategory = 'rc_last_video_category';

  HomeApiService(this._apiClient, this._prefs);

  /// Saves the last selected video category preference
  Future<void> savePreferredVideoCategory(String category) async {
    await _prefs.setString(_keyLastVideoCategory, category);
  }

  /// Gets the last selected video category preference
  String? getPreferredVideoCategory() {
    return _prefs.getString(_keyLastVideoCategory);
  }

  /// Pulls a list payload out of the various shapes the backend uses.
  List<dynamic> _listFrom(dynamic response) {
    if (response is Map && response['data'] != null) {
      final data = response['data'];
      return data is List ? data : const [];
    }
    if (response is List) return response;
    return const [];
  }

  /// Fetches the home hero banners.
  Future<List<HomeBannerModel>> getBanners() async {
    final response = await _apiClient.get(ApiConstants.homeBanners);
    return _listFrom(response)
        .map((e) => HomeBannerModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Fetches the faculty and leadership team.
  Future<List<TeamMemberModel>> getTeamMembers() async {
    final response = await _apiClient.get(ApiConstants.teamMembers);
    return _listFrom(response)
        .map((e) => TeamMemberModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Fetches the free watch-to-learn lectures.
  Future<List<EducationalVideoModel>> getEducationalVideos({String? category}) async {
    final query = <String, dynamic>{};
    if (category != null && category != 'All') query['category'] = category;

    final response = await _apiClient.get(
      ApiConstants.educationalVideos,
      queryParameters: query,
    );
    return _listFrom(response)
        .map((e) => EducationalVideoModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
