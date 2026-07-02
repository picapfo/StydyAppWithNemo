class UserProgress {
  final String userId;
  final String topicId;
  final String? lessonId;
  final bool completed;
  final DateTime lastSeen;

  UserProgress({
    required this.userId,
    required this.topicId,
    this.lessonId,
    this.completed = false,
    required this.lastSeen,
  });

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    return UserProgress(
      userId: json['user_id'] as String,
      topicId: json['topic_id'] as String,
      lessonId: json['lesson_id'] as String?,
      completed: json['completed'] as bool? ?? false,
      lastSeen: DateTime.parse(
          json['last_seen'] as String? ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'topic_id': topicId,
      'lesson_id': lessonId,
      'completed': completed,
      'last_seen': lastSeen.toIso8601String(),
    };
  }
}
