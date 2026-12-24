import '../core/constants/app_features.dart';
import '../core/network/api_constants.dart';
class EducatorModel {
  final String id;
  final String name;
  final String subject;
  final String experience;
  final String qualification;
  final String? avatarUrl;

  const EducatorModel({
    required this.id,
    required this.name,
    required this.subject,
    required this.experience,
    required this.qualification,
    this.avatarUrl,
  });

  /// True only when the server actually named an educator.
  bool get isKnown => name.trim().isNotEmpty;

  factory EducatorModel.fromJson(Map<String, dynamic> json) {
    return EducatorModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: (json['name'] ?? json['fullName'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      experience: (json['experience'] ?? '').toString(),
      qualification: (json['qualification'] ?? '').toString(),
      avatarUrl: (json['avatarUrl'] ?? json['profilePic'] ?? json['avatar'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'subject': subject,
    'experience': experience,
    'qualification': qualification,
    'avatarUrl': avatarUrl,
  };
}

class LectureModel {
  final String id;
  final String title;
  final int durationMinutes;
  final bool isLive;
  final bool isCompleted;
  final String? videoUrl;
  final String? scheduledAt;

  const LectureModel({
    required this.id,
    required this.title,
    required this.durationMinutes,
    this.isLive = false,
    this.isCompleted = false,
    this.videoUrl,
    this.scheduledAt,
  });

  factory LectureModel.fromJson(Map<String, dynamic> json) {
    int duration = 0;
    final rawDuration = json['durationMinutes'] ?? json['duration'];
    if (rawDuration is num) {
      duration = rawDuration.toInt();
    } else if (rawDuration is String) {
      duration = int.tryParse(rawDuration) ?? 0;
    }

    return LectureModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      durationMinutes: duration,
      isLive: json['isLive'] == true,
      isCompleted: json['isCompleted'] == true,
      videoUrl: (json['videoUrl'] ?? json['youtubeUrl'])?.toString(),
      scheduledAt: json['scheduledAt']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'durationMinutes': durationMinutes,
    'isLive': isLive,
    'isCompleted': isCompleted,
    'videoUrl': videoUrl,
    'scheduledAt': scheduledAt,
  };
}

class StudyMaterialModel {
  final String id;
  final String title;
  final String fileType;
  final String fileSize;
  final String? downloadUrl;

  const StudyMaterialModel({
    required this.id,
    required this.title,
    this.fileType = 'PDF',
    this.fileSize = '',
    this.downloadUrl,
  });

  factory StudyMaterialModel.fromJson(Map<String, dynamic> json) {
    return StudyMaterialModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      title: (json['title'] ?? json['name'] ?? '').toString(),
      fileType: (json['fileType'] ?? 'PDF').toString(),
      fileSize: (json['fileSize'] ?? '').toString(),
      downloadUrl: (json['downloadUrl'] ?? json['fileUrl'] ?? json['notesUrl'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'fileType': fileType,
    'fileSize': fileSize,
    'downloadUrl': downloadUrl,
  };
}

class ClassModel {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String category;
  final EducatorModel educator;
  final String validity;
  final double price;
  final double originalPrice;
  final bool isEnrolled;
  final double rating;
  final int totalStudents;
  final String? bannerUrl;
  final int liveClassesCount;
  final int recordedLecturesCount;
  final int studyMaterialsCount;
  final int testSeriesCount;
  final List<LectureModel> lectures;
  final List<StudyMaterialModel> materials;

  const ClassModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.category,
    required this.educator,
    required this.validity,
    required this.price,
    required this.originalPrice,
    this.isEnrolled = false,
    this.rating = 0,
    this.totalStudents = 0,
    this.bannerUrl,
    this.liveClassesCount = 0,
    this.recordedLecturesCount = 0,
    this.studyMaterialsCount = 0,
    this.testSeriesCount = 0,
    this.lectures = const [],
    this.materials = const [],
  });

  bool get isFree => price <= 0;

  ClassModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? description,
    String? category,
    EducatorModel? educator,
    String? validity,
    double? price,
    double? originalPrice,
    bool? isEnrolled,
    double? rating,
    int? totalStudents,
    String? bannerUrl,
    int? liveClassesCount,
    int? recordedLecturesCount,
    int? studyMaterialsCount,
    int? testSeriesCount,
    List<LectureModel>? lectures,
    List<StudyMaterialModel>? materials,
  }) {
    return ClassModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      category: category ?? this.category,
      educator: educator ?? this.educator,
      validity: validity ?? this.validity,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      isEnrolled: isEnrolled ?? this.isEnrolled,
      rating: rating ?? this.rating,
      totalStudents: totalStudents ?? this.totalStudents,
      bannerUrl: bannerUrl ?? this.bannerUrl,
      liveClassesCount: liveClassesCount ?? this.liveClassesCount,
      recordedLecturesCount: recordedLecturesCount ?? this.recordedLecturesCount,
      studyMaterialsCount: studyMaterialsCount ?? this.studyMaterialsCount,
      testSeriesCount: testSeriesCount ?? this.testSeriesCount,
      lectures: lectures ?? this.lectures,
      materials: materials ?? this.materials,
    );
  }

  static double _asDouble(dynamic val, [double def = 0.0]) {
    if (val == null) return def;
    if (val is num) return val.toDouble();
    if (val is String) return double.tryParse(val) ?? def;
    return def;
  }

  static int _asInt(dynamic val, [int def = 0]) {
    if (val == null) return def;
    if (val is num) return val.toInt();
    if (val is String) return int.tryParse(val) ?? def;
    return def;
  }

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    // 1. Category parsing (safely handles String, Map with 'name'/'title', or null)
    String parsedCategory = 'General';
    final rawCategory = json['category'];
    if (rawCategory is String && rawCategory.trim().isNotEmpty) {
      parsedCategory = rawCategory.trim();
    } else if (rawCategory is Map) {
      final name = rawCategory['name'] ?? rawCategory['title'];
      if (name != null && name.toString().trim().isNotEmpty) {
        parsedCategory = name.toString().trim();
      }
    } else if (json['categoryName'] != null) {
      parsedCategory = json['categoryName'].toString().trim();
    }

    // The server's own category list has this typo.
    if (parsedCategory == 'Mathmatics') parsedCategory = 'Mathematics';

    // 2. Educator parsing (handles educator Map, instructor Map, instructorName String)
    EducatorModel parsedEducator = const EducatorModel(
      id: '',
      name: '',
      subject: '',
      experience: '',
      qualification: '',
    );
    if (json['educator'] is Map) {
      parsedEducator = EducatorModel.fromJson(Map<String, dynamic>.from(json['educator']));
    } else if (json['instructor'] is Map) {
      final ins = Map<String, dynamic>.from(json['instructor']);
      parsedEducator = EducatorModel(
        id: (ins['_id'] ?? ins['id'] ?? '').toString(),
        name: (ins['fullName'] ?? ins['name'] ?? '').toString(),
        subject: (ins['subject'] ?? parsedCategory).toString(),
        experience: (ins['experience'] ?? '').toString(),
        qualification: (ins['qualification'] ?? '').toString(),
        avatarUrl: (ins['avatarUrl'] ?? ins['profilePic'] ?? ins['avatar'])?.toString(),
      );
    } else if (json['instructorName'] != null && json['instructorName'].toString().trim().isNotEmpty) {
      parsedEducator = EducatorModel(
        id: '',
        name: json['instructorName'].toString().trim(),
        subject: parsedCategory,
        experience: '',
        qualification: '',
      );
    }

    // 3. Price & Discount Price parsing
    final double originalPrice = _asDouble(json['price'] ?? json['originalPrice']);
    final double discountPrice = json['discountPrice'] != null
        ? _asDouble(json['discountPrice'])
        : originalPrice;

    // 4. Banner / Thumbnail URL parsing (handles String, Map, or relative URL)
    String? banner;
    final rawThumb = json['thumbnail'] ?? json['bannerUrl'] ?? json['image'];
    if (rawThumb is String && rawThumb.trim().isNotEmpty) {
      banner = rawThumb.trim();
    } else if (rawThumb is Map) {
      final u = rawThumb['url'] ?? rawThumb['secure_url'];
      if (u != null) banner = u.toString().trim();
    }
    if (banner != null && banner.isNotEmpty && banner.startsWith('/')) {
      banner = '${ApiConstants.baseUrl}$banner';
    }

    // 5. Lectures and Materials parsing
    final List<LectureModel> lecturesList = [];
    final List<StudyMaterialModel> materialsList = [];

    if (json['lectures'] is List) {
      for (final e in (json['lectures'] as List)) {
        if (e is Map) {
          try {
            lecturesList.add(LectureModel.fromJson(Map<String, dynamic>.from(e)));
          } catch (_) {}
        }
      }
    }

    if (json['materials'] is List) {
      for (final e in (json['materials'] as List)) {
        if (e is Map) {
          try {
            materialsList.add(StudyMaterialModel.fromJson(Map<String, dynamic>.from(e)));
          } catch (_) {}
        }
      }
    }

    // The same file is often attached to several topics; list it once.
    final seenNotes = <String>{};
    void addNote({required String id, required String title, String? url}) {
      final link = (url ?? '').trim();
      // A video link is a lecture, not a PDF.
      if (link.isEmpty || link.contains('youtu')) return;
      if (AppFeatures.isNoteHidden(link) || !seenNotes.add(link)) return;
      materialsList.add(StudyMaterialModel(
        id: id,
        title: title,
        fileType: 'PDF',
        downloadUrl:
            link.startsWith('/') ? '${ApiConstants.baseUrl}$link' : link,
      ));
    }

    // If lectures or materials were not at root, but 'modules' list exists from backend
    if (json['modules'] is List) {
      for (final mod in (json['modules'] as List)) {
        if (mod is Map && mod['chapters'] is List) {
          for (final chap in (mod['chapters'] as List)) {
            if (chap is Map && chap['topics'] is List) {
              for (final top in (chap['topics'] as List)) {
                if (top is Map) {
                  final topicMap = Map<String, dynamic>.from(top);
                  final topicTitle = (topicMap['title'] ?? '').toString();
                  final vUrl = (topicMap['videoUrl'] ?? topicMap['youtubeUrl'])?.toString();
                  if (vUrl != null &&
                      vUrl.isNotEmpty &&
                      !AppFeatures.isVideoHidden(vUrl)) {
                    lecturesList.add(LectureModel(
                      id: (topicMap['_id'] ?? topicMap['id'] ?? '').toString(),
                      title: topicTitle.isNotEmpty ? topicTitle : 'Lecture',
                      durationMinutes: _asInt(topicMap['duration']),
                      isLive: false,
                      isCompleted: false,
                      videoUrl: vUrl,
                    ));
                  }

                  addNote(
                    id: (topicMap['_id'] ?? '').toString(),
                    title: '${topicTitle.isNotEmpty ? topicTitle : "Notes"} (PDF)',
                    url: topicMap['notesUrl']?.toString(),
                  );

                  if (topicMap['resources'] is List) {
                    for (final res in (topicMap['resources'] as List)) {
                      if (res is Map) {
                        final resMap = Map<String, dynamic>.from(res);
                        addNote(
                          id: (resMap['_id'] ?? '').toString(),
                          title: (resMap['title'] ?? 'Study Material').toString(),
                          url: (resMap['fileUrl'] ?? resMap['url'])?.toString(),
                        );
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }

    final int liveCount = _asInt(json['liveClassesCount']);
    final int recCount = json['recordedLecturesCount'] != null
        ? _asInt(json['recordedLecturesCount'])
        : lecturesList.length;
    final int matCount = json['studyMaterialsCount'] != null
        ? _asInt(json['studyMaterialsCount'])
        : materialsList.length;

    return ClassModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString().trim(),
      subtitle: (json['subtitle'] ?? json['description'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: parsedCategory,
      educator: parsedEducator,
      validity: (json['validity'] ?? json['duration'] ?? '').toString(),
      price: discountPrice,
      originalPrice: originalPrice,
      isEnrolled: json['isEnrolled'] == true,
      rating: _asDouble(json['rating']),
      totalStudents: _asInt(json['totalStudents']),
      bannerUrl: banner,
      liveClassesCount: liveCount,
      recordedLecturesCount: recCount,
      studyMaterialsCount: matCount,
      testSeriesCount: _asInt(json['testSeriesCount']),
      lectures: lecturesList,
      materials: materialsList,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'description': description,
    'category': category,
    'educator': educator.toJson(),
    'validity': validity,
    'price': price,
    'originalPrice': originalPrice,
    'isEnrolled': isEnrolled,
    'rating': rating,
    'totalStudents': totalStudents,
    'bannerUrl': bannerUrl,
    'liveClassesCount': liveClassesCount,
    'recordedLecturesCount': recordedLecturesCount,
    'studyMaterialsCount': studyMaterialsCount,
    'testSeriesCount': testSeriesCount,
    'lectures': lectures.map((e) => e.toJson()).toList(),
    'materials': materials.map((e) => e.toJson()).toList(),
  };
}
