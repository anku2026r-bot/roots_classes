class QuestionOptionModel {
  final String id;
  final String text;
  final String label; // A, B, C, D

  const QuestionOptionModel({
    required this.id,
    required this.text,
    required this.label,
  });

  factory QuestionOptionModel.fromJson(Map<String, dynamic> json) {
    return QuestionOptionModel(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      label: json['label'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'label': label,
  };
}

class QuestionModel {
  final String id;
  final String testId;
  final int questionNumber;
  final String section; // Physics, Chemistry, Mathematics, Biology, etc.
  final String questionText;
  final List<QuestionOptionModel> options;
  final int correctOptionIndex;
  final double marksPositive;
  final double marksNegative;
  final String explanation;
  final String? imageUrl;

  const QuestionModel({
    required this.id,
    required this.testId,
    required this.questionNumber,
    required this.section,
    required this.questionText,
    required this.options,
    required this.correctOptionIndex,
    this.marksPositive = 4.0,
    this.marksNegative = 0,
    required this.explanation,
    this.imageUrl,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    // The backend sends options as plain strings; saved papers hold objects.
    final options = <QuestionOptionModel>[];
    for (final (i, e) in ((json['options'] as List?) ?? const []).indexed) {
      options.add(
        e is Map
            ? QuestionOptionModel.fromJson(Map<String, dynamic>.from(e))
            : QuestionOptionModel(
                id: '$i',
                text: e.toString(),
                label: String.fromCharCode(65 + i),
              ),
      );
    }

    return QuestionModel(
      // Try _id first, as every other model does. Reading only 'id' gave
      // Mongo documents an empty id, which broke the answer map that is keyed
      // by question id.
      id: (json['_id'] ?? json['id'] ?? '') as String,
      testId: (json['testId'] ?? json['test'] ?? '') as String,
      questionNumber: (json['questionNumber'] as num?)?.toInt() ?? 1,
      section: (json['section'] ?? json['subject'] ?? 'General').toString(),
      questionText: (json['questionText'] ?? json['question'] ?? '').toString(),
      options: options,
      // -1 means "we were not told which option is correct". Defaulting to 0
      // silently marked option A right, so a student could be shown wrong
      // marks and a wrong solution with complete confidence.
      correctOptionIndex: (json['correctOptionIndex'] as num?)?.toInt() ?? -1,
      marksPositive: ((json['marksPositive'] ?? json['marks']) as num?)?.toDouble() ?? 4.0,
      marksNegative: (json['marksNegative'] as num?)?.toDouble() ?? 0,
      explanation: json['explanation'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'testId': testId,
    'questionNumber': questionNumber,
    'section': section,
    'questionText': questionText,
    'options': options.map((e) => e.toJson()).toList(),
    'correctOptionIndex': correctOptionIndex,
    'marksPositive': marksPositive,
    'marksNegative': marksNegative,
    'explanation': explanation,
    'imageUrl': imageUrl,
  };
}
