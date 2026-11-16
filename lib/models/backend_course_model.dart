class BackendCourseModel {
  final String id;
  final String title;
  final String? description;
  final double price;
  final double discountPrice;
  final String? thumbnail;
  final String? category;
  final bool isApproved;
  final List<CourseModuleModel> modules;

  const BackendCourseModel({
    required this.id,
    required this.title,
    this.description,
    this.price = 0,
    this.discountPrice = 0,
    this.thumbnail,
    this.category,
    this.isApproved = true,
    this.modules = const [],
  });

  static double _asDouble(dynamic val, [double def = 0.0]) {
    if (val == null) return def;
    if (val is num) return val.toDouble();
    if (val is String) return double.tryParse(val) ?? def;
    return def;
  }

  factory BackendCourseModel.fromJson(Map<String, dynamic> json) {
    var rawModules = json['modules'];
    List<CourseModuleModel> parsedModules = [];
    if (rawModules is List) {
      for (final m in rawModules) {
        if (m is Map) {
          try {
            parsedModules.add(CourseModuleModel.fromJson(Map<String, dynamic>.from(m)));
          } catch (_) {}
        }
      }
    }

    String? categoryStr;
    final rawCat = json['category'];
    if (rawCat is String) {
      categoryStr = rawCat;
    } else if (rawCat is Map) {
      final name = rawCat['name'] ?? rawCat['title'];
      if (name != null) categoryStr = name.toString();
    }

    String? thumbStr;
    final rawThumb = json['thumbnail'] ?? json['image'];
    if (rawThumb is String) {
      thumbStr = rawThumb;
    } else if (rawThumb is Map) {
      thumbStr = (rawThumb['url'] ?? rawThumb['secure_url'])?.toString();
    }

    final double priceVal = _asDouble(json['price']);
    final double discountVal = json['discountPrice'] != null ? _asDouble(json['discountPrice']) : priceVal;

    return BackendCourseModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: json['description']?.toString(),
      price: priceVal,
      discountPrice: discountVal,
      thumbnail: thumbStr,
      category: categoryStr,
      isApproved: json['isApproved'] as bool? ?? true,
      modules: parsedModules,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
      'price': price,
      'discountPrice': discountPrice,
      'thumbnail': thumbnail,
      'category': category,
      'isApproved': isApproved,
      'modules': modules.map((m) => m.toJson()).toList(),
    };
  }
}

class CourseModuleModel {
  final String title;
  final List<CourseChapterModel> chapters;

  const CourseModuleModel({
    required this.title,
    this.chapters = const [],
  });

  factory CourseModuleModel.fromJson(Map<String, dynamic> json) {
    var rawChapters = json['chapters'];
    List<CourseChapterModel> parsedChapters = [];
    if (rawChapters is List) {
      parsedChapters = rawChapters
          .map((c) => CourseChapterModel.fromJson(Map<String, dynamic>.from(c)))
          .toList();
    }

    return CourseModuleModel(
      title: (json['title'] ?? '') as String,
      chapters: parsedChapters,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'chapters': chapters.map((c) => c.toJson()).toList(),
    };
  }
}

class CourseChapterModel {
  final String title;
  final List<CourseTopicModel> topics;

  const CourseChapterModel({
    required this.title,
    this.topics = const [],
  });

  factory CourseChapterModel.fromJson(Map<String, dynamic> json) {
    var rawTopics = json['topics'];
    List<CourseTopicModel> parsedTopics = [];
    if (rawTopics is List) {
      parsedTopics = rawTopics
          .map((t) => CourseTopicModel.fromJson(Map<String, dynamic>.from(t)))
          .toList();
    }

    return CourseChapterModel(
      title: (json['title'] ?? '') as String,
      topics: parsedTopics,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'topics': topics.map((t) => t.toJson()).toList(),
    };
  }
}

class CourseTopicModel {
  final String title;
  final String? videoUrl;
  final String? notesUrl;

  const CourseTopicModel({
    required this.title,
    this.videoUrl,
    this.notesUrl,
  });

  factory CourseTopicModel.fromJson(Map<String, dynamic> json) {
    return CourseTopicModel(
      title: (json['title'] ?? '') as String,
      videoUrl: json['videoUrl'] as String?,
      notesUrl: json['notesUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'videoUrl': videoUrl,
      'notesUrl': notesUrl,
    };
  }
}
