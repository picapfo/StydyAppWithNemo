class Lesson {
  final String id;
  final String topicId;
  final String title;
  final String content;
  final int order;
  bool isCompleted;

  Lesson({
    required this.id,
    required this.topicId,
    required this.title,
    required this.content,
    required this.order,
    this.isCompleted = false,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] as String,
      topicId: json['topic_id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      order: json['order'] as int? ?? 0,
      isCompleted: json['is_completed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'topic_id': topicId,
      'title': title,
      'content': content,
      'order': order,
    };
  }
}
