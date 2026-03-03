class QuestionModel {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  QuestionModel({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    // Safe options parsing
    List<String> options = [];
    final rawOptions = json['options'];
    if (rawOptions is List) {
      options = rawOptions.map((e) => e.toString()).toList();
    }
    while (options.length < 4) options.add('N/A');

    // Safe correct_index parsing
    int correctIndex = 0;
    try {
      correctIndex = int.parse(json['correct_index'].toString());
    } catch (_) {
      correctIndex = 0;
    }
    if (correctIndex < 0 || correctIndex >= options.length) {
      correctIndex = 0;
    }

    return QuestionModel(
      question: json['question']?.toString() ?? 'Question unavailable',
      options: options,
      correctIndex: correctIndex,
      explanation: json['explanation']?.toString() ?? 'No explanation provided.',
    );
  }
}