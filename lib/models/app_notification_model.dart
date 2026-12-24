class AppNotificationModel {
  final String id;

  /// What it is about: 'test' or 'batch'.
  final String type;

  /// The id of that test or batch.
  final String targetId;
  final String title;
  final String message;
  final DateTime createdAt;

  const AppNotificationModel({
    required this.id,
    required this.type,
    required this.targetId,
    required this.title,
    required this.message,
    required this.createdAt,
  });

  static final RegExp _realId = RegExp(r'^([a-z]+)-([0-9a-f]{24})$');

  /// Null for anything that is not about a real record.
  ///
  /// The server mixes in four fixed announcements ("RSAT 2026 is Live!") and
  /// stamps them "30 minutes ago" on every request, so they would look new
  /// each time. Real ones carry a database id.
  static AppNotificationModel? fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? '').toString();
    final match = _realId.firstMatch(id);
    final createdAt = DateTime.tryParse('${json['createdAt'] ?? ''}');
    if (match == null || createdAt == null) return null;
    return AppNotificationModel(
      id: id,
      type: match.group(1)!,
      targetId: match.group(2)!,
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      createdAt: createdAt.toLocal(),
    );
  }
}
