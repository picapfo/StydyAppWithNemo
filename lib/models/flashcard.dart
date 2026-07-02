class Flashcard {
  final String id;
  final String topicId;
  final String front;
  final String back;
  bool isKnown;

  Flashcard({
    required this.id,
    required this.topicId,
    required this.front,
    required this.back,
    this.isKnown = false,
  });

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      id: json['id'] as String,
      topicId: json['topic_id'] as String,
      front: json['front'] as String,
      back: json['back'] as String,
    );
  }
}
