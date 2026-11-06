class EnrollmentModel {
  final String id;
  final String userId;
  final String itemId;
  final String itemType; // 'class' or 'test_series'
  final String title;
  final double pricePaid;
  /// Null when the server did not tell us. The UI must omit the date rather
  /// than invent one - these used to be "5 days ago" and "in 360 days",
  /// recomputed every time the screen opened.
  final DateTime? enrolledAt;
  final DateTime? expiresAt;
  final String status; // 'active', 'expired', 'pending'

  const EnrollmentModel({
    required this.id,
    required this.userId,
    required this.itemId,
    required this.itemType,
    required this.title,
    required this.pricePaid,
    this.enrolledAt,
    this.expiresAt,
    this.status = 'active',
  });

  factory EnrollmentModel.fromJson(Map<String, dynamic> json) {
    return EnrollmentModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      itemId: json['itemId'] as String? ?? '',
      itemType: json['itemType'] as String? ?? 'class',
      title: json['title'] as String? ?? '',
      pricePaid: (json['pricePaid'] as num?)?.toDouble() ?? 0.0,
      // Null, not "now" and "a year from now". toString() rather than a
      // String cast, because a Node backend may send a number here.
      enrolledAt: DateTime.tryParse('${json['enrolledAt'] ?? ''}'),
      expiresAt: DateTime.tryParse('${json['expiresAt'] ?? ''}'),
      status: json['status'] as String? ?? 'active',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'itemId': itemId,
    'itemType': itemType,
    'title': title,
    'pricePaid': pricePaid,
    'enrolledAt': enrolledAt?.toIso8601String(),
    'expiresAt': expiresAt?.toIso8601String(),
    'status': status,
  };
}
