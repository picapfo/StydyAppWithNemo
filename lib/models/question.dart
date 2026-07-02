class Question {
  final String id;
  final String topicId;
  final String question;
  final List<String> options;
  final int correctIndex;
  int? selectedIndex;

  Question({
    required this.id,
    required this.topicId,
    required this.question,
    required this.options,
    required this.correctIndex,
    this.selectedIndex,
  });

  bool get isAnswered => selectedIndex != null;
  bool get isCorrect => selectedIndex == correctIndex;

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      topicId: json['topic_id'] as String,
      question: json['question'] as String,
      options: List<String>.from(json['options'] as List),
      correctIndex: json['correct_index'] as int,
    );
  }
}
