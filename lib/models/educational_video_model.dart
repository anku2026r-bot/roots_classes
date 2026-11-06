class EducationalVideoModel {
  final String id;
  final String title;
  final String subject;
  final String instructorName;
  final String duration;
  final int durationSeconds;
  final String? thumbnailUrl;
  final String? videoUrl;
  final int views;
  final String category;
  final String description;
  final List<String> topicsCovered;

  const EducationalVideoModel({
    required this.id,
    required this.title,
    required this.subject,
    required this.instructorName,
    required this.duration,
    required this.durationSeconds,
    this.thumbnailUrl,
    this.videoUrl,
    this.views = 0,
    required this.category,
    required this.description,
    this.topicsCovered = const [],
  });

  factory EducationalVideoModel.fromJson(Map<String, dynamic> json) {
    return EducationalVideoModel(
      id: json['id'] as String? ?? '',
      // Empty / zero means "not provided". These used to invent a title, a
      // subject, a faculty name, a 15-minute duration and 1,200 views.
      title: json['title'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      instructorName: json['instructorName'] as String? ?? '',
      duration: json['duration'] as String? ?? '',
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      videoUrl: json['videoUrl'] as String?,
      views: (json['views'] as num?)?.toInt() ?? 0,
      category: json['category'] as String? ?? 'General',
      description: json['description'] as String? ?? '',
      topicsCovered: (json['topicsCovered'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subject': subject,
    'instructorName': instructorName,
    'duration': duration,
    'durationSeconds': durationSeconds,
    'thumbnailUrl': thumbnailUrl,
    'videoUrl': videoUrl,
    'views': views,
    'category': category,
    'description': description,
    'topicsCovered': topicsCovered,
  };
}
