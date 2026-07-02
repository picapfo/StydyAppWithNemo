class ChatMessage {
  final String id;
  final String topicId;
  final String userId;
  final String username;
  final String? avatarUrl;
  final String userRole;
  final String message;
  final String? replyTo;
  final String? replyToMessage;
  final String? replyToUsername;
  final DateTime createdAt;
  bool isMe;

  ChatMessage({
    required this.id,
    required this.topicId,
    required this.userId,
    required this.username,
    this.avatarUrl,
    required this.userRole,
    required this.message,
    this.replyTo,
    this.replyToMessage,
    this.replyToUsername,
    required this.createdAt,
    this.isMe = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, {String? currentUserId}) {
    return ChatMessage(
      id: json['id'] as String,
      topicId: json['topic_id'] as String,
      userId: json['user_id'] as String,
      username: json['username'] as String? ?? 'Пользователь',
      avatarUrl: json['avatar_url'] as String?,
      userRole: json['user_role'] as String? ?? 'student',
      message: json['message'] as String,
      replyTo: json['reply_to'] as String?,
      replyToMessage: json['reply_to_message'] as String?,
      replyToUsername: json['reply_to_username'] as String?,
      createdAt: DateTime.parse(
          json['created_at'] as String? ?? DateTime.now().toIso8601String()),
      isMe: currentUserId != null && json['user_id'] == currentUserId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'topic_id': topicId,
      'user_id': userId,
      'message': message,
      'reply_to': replyTo,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Mock messages
  static List<ChatMessage> mockMessages(String topicId) {
    return [
      ChatMessage(
        id: '1',
        topicId: topicId,
        userId: 'mock2',
        username: 'Профессор Алишер',
        userRole: 'teacher',
        message: 'Добрый день всем! Кто-нибудь уже прошёл второй урок? Есть вопросы?',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      ChatMessage(
        id: '2',
        topicId: topicId,
        userId: 'mock1',
        username: 'Айгуль',
        userRole: 'student',
        message: 'Да! У меня есть вопрос по первой теме. Не совсем понятно про принцип работы.',
        replyTo: '1',
        replyToMessage: 'Кто-нибудь уже прошёл второй урок?',
        replyToUsername: 'Профессор Алишер',
        createdAt: DateTime.now().subtract(const Duration(hours: 1, minutes: 45)),
      ),
      ChatMessage(
        id: '3',
        topicId: topicId,
        userId: 'mock4',
        username: 'Зарина',
        userRole: 'student',
        message: '🎉 Я прошла квиз на 5/5! Очень интересно!',
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      ),
      ChatMessage(
        id: '4',
        topicId: topicId,
        userId: 'mock2',
        username: 'Профессор Алишер',
        userRole: 'teacher',
        message: 'Отлично, Зарина! Айгуль, давайте я объясню подробнее в личном сообщении 👍',
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      ),
    ];
  }
}
