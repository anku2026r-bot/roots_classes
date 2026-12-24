class TestItemModel {
  final String id;
  final String testSeriesId;
  final String title;
  final int durationMinutes;
  final int totalQuestions;
  final int totalMarks;
  final double negativeMarking;
  final int passingMarks;
  final bool isFree;
  final bool isAttempted;
  final double? previousScore;
  final String? previousAttemptId;
  final String instructions;

  const TestItemModel({
    required this.id,
    required this.testSeriesId,
    required this.title,
    required this.durationMinutes,
    required this.totalQuestions,
    required this.totalMarks,
    // 0 means the paper did not state any negative marking.
    this.negativeMarking = 0,
    // 0 means "the paper did not state a passing mark". It used to claim 72.
    this.passingMarks = 0,
    this.isFree = false,
    this.isAttempted = false,
    this.previousScore,
    this.previousAttemptId,
    this.instructions =
        '1. Total duration is specified in minutes.\n2. Do not refresh or exit the app during the test.',
  });

  factory TestItemModel.fromJson(Map<String, dynamic> json) {
    return TestItemModel(
      id: json['id'] as String? ?? '',
      testSeriesId: json['testSeriesId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      totalMarks: (json['totalMarks'] as num?)?.toInt() ?? 0,
      negativeMarking: (json['negativeMarking'] as num?)?.toDouble() ?? 0,
      passingMarks: (json['passingMarks'] as num?)?.toInt() ?? 0,
      isFree: json['isFree'] as bool? ?? false,
      isAttempted: json['isAttempted'] as bool? ?? false,
      previousScore: (json['previousScore'] as num?)?.toDouble(),
      previousAttemptId: json['previousAttemptId'] as String?,
      instructions: json['instructions'] as String? ??
          '1. Total duration is specified in minutes.\n2. Do not refresh or exit the app during the test.',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'testSeriesId': testSeriesId,
    'title': title,
    'durationMinutes': durationMinutes,
    'totalQuestions': totalQuestions,
    'totalMarks': totalMarks,
    'negativeMarking': negativeMarking,
    'passingMarks': passingMarks,
    'isFree': isFree,
    'isAttempted': isAttempted,
    'previousScore': previousScore,
    'previousAttemptId': previousAttemptId,
    'instructions': instructions,
  };
}

class TestSeriesModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final int numberOfTests;
  final int totalQuestions;
  final int totalMarks;
  final int durationMinutes;
  final double price;
  final double originalPrice;
  final bool isFree;
  final bool isPurchased;
  final bool isLocked;
  final double negativeMarking;
  final int attemptsCount;
  final List<TestItemModel> tests;

  const TestSeriesModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.numberOfTests,
    required this.totalQuestions,
    required this.totalMarks,
    required this.durationMinutes,
    required this.price,
    required this.originalPrice,
    this.isFree = false,
    this.isPurchased = false,
    this.isLocked = false,
    this.negativeMarking = 0,
    this.attemptsCount = 0,
    this.tests = const [],
  });

  bool get canAccess => isFree || isPurchased || !isLocked;

  /// The backend publishes single papers, not bundles, so a paper with
  /// questions and no list of tests is its own one test.
  static List<TestItemModel> _singlePaper(
    Map<String, dynamic> json,
    String id,
    String title,
    int duration,
    bool isFree,
  ) {
    final questions = (json['totalQuestions'] as num?)?.toInt() ?? 0;
    if (id.isEmpty || questions == 0) return const [];
    return [
      TestItemModel(
        id: id,
        testSeriesId: id,
        title: title,
        durationMinutes: duration,
        totalQuestions: questions,
        totalMarks: (json['totalMarks'] as num?)?.toInt() ?? 0,
        negativeMarking: (json['negativeMarking'] as num?)?.toDouble() ?? 0,
        isFree: isFree,
      ),
    ];
  }

  TestSeriesModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    int? numberOfTests,
    int? totalQuestions,
    int? totalMarks,
    int? durationMinutes,
    double? price,
    double? originalPrice,
    bool? isFree,
    bool? isPurchased,
    bool? isLocked,
    double? negativeMarking,
    int? attemptsCount,
    List<TestItemModel>? tests,
  }) {
    return TestSeriesModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      numberOfTests: numberOfTests ?? this.numberOfTests,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      totalMarks: totalMarks ?? this.totalMarks,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      isFree: isFree ?? this.isFree,
      isPurchased: isPurchased ?? this.isPurchased,
      isLocked: isLocked ?? this.isLocked,
      negativeMarking: negativeMarking ?? this.negativeMarking,
      attemptsCount: attemptsCount ?? this.attemptsCount,
      tests: tests ?? this.tests,
    );
  }

  factory TestSeriesModel.fromJson(Map<String, dynamic> json) {
    final String parsedId = (json['_id'] ?? json['id'] ?? '').toString();
    final String parsedTitle = (json['title'] ?? '').toString();
    final int parsedDuration = json['duration'] != null
        ? (json['duration'] as num).toInt()
        : ((json['durationMinutes'] as num?)?.toInt() ?? 0);
    final double parsedPrice = (json['price'] as num?)?.toDouble() ?? 0.0;
    final bool parsedIsPaid = json['isPaid'] as bool? ?? (parsedPrice > 0);

    String parsedCat = 'General';
    final rawCat = json['category'] ?? json['className'];
    if (rawCat is String && rawCat.trim().isNotEmpty) {
      parsedCat = rawCat.trim();
    } else if (rawCat is Map) {
      final name = rawCat['name'] ?? rawCat['title'];
      if (name != null && name.toString().trim().isNotEmpty) {
        parsedCat = name.toString().trim();
      }
    }

    return TestSeriesModel(
      id: parsedId,
      title: parsedTitle,
      // Some descriptions open with "Official NTA...", but these papers are Roots
      // Classes' own. TODO(backend): correct the text on the server.
      description: (json['description'] ?? '')
          .toString()
          .replaceFirst(RegExp(r'^\s*Official\s+', caseSensitive: false), ''),
      category: parsedCat,
      // 0 means "not provided" - these used to claim 10 tests, 75 questions
      // and 300 marks for any series the server described loosely.
      numberOfTests: (json['numberOfTests'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      totalMarks: (json['totalMarks'] as num?)?.toInt() ?? 0,
      durationMinutes: parsedDuration,
      price: parsedPrice,
      originalPrice: (json['originalPrice'] as num?)?.toDouble() ?? parsedPrice,
      isFree: !parsedIsPaid,
      isPurchased: json['isPurchased'] as bool? ?? false,
      isLocked: json['isLocked'] as bool? ?? parsedIsPaid,
      negativeMarking: (json['negativeMarking'] as num?)?.toDouble() ?? 0,
      attemptsCount: (json['attemptsCount'] as num?)?.toInt() ?? 0,
      // A series the server sends with no tests has no tests. This used to
      // fabricate one whole test item, complete with 75 questions and 300
      // marks, so an empty series looked ready to sit.
      tests: (json['tests'] as List<dynamic>?)
              ?.map((e) => TestItemModel.fromJson(Map<String, dynamic>.from(e)))
              .toList() ??
          _singlePaper(json, parsedId, parsedTitle, parsedDuration, !parsedIsPaid),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'numberOfTests': numberOfTests,
    'totalQuestions': totalQuestions,
    'totalMarks': totalMarks,
    'durationMinutes': durationMinutes,
    'price': price,
    'originalPrice': originalPrice,
    'isFree': isFree,
    'isPurchased': isPurchased,
    'isLocked': isLocked,
    'negativeMarking': negativeMarking,
    'attemptsCount': attemptsCount,
    'tests': tests.map((e) => e.toJson()).toList(),
  };
}
