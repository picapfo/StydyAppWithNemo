class AppUser {
  final String id;
  final String username;
  final String? avatarUrl;
  final String role; // 'student', 'teacher', 'curious'
  final int streak;
  final DateTime createdAt;
  bool isOnline;

  AppUser({
    required this.id,
    required this.username,
    this.avatarUrl,
    required this.role,
    this.streak = 0,
    required this.createdAt,
    this.isOnline = false,
  });

  String get roleLabel {
    switch (role) {
      case 'teacher':
        return 'Учитель';
      case 'student':
        return 'Студент';
      case 'curious':
        return 'Любопытный';
      default:
        return 'Студент';
    }
  }

  String get roleEmoji {
    switch (role) {
      case 'teacher':
        return '🎓';
      case 'student':
        return '📚';
      case 'curious':
        return '🔍';
      default:
        return '📚';
    }
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String,
      username: json['username'] as String? ?? 'Пользователь',
      avatarUrl: json['avatar_url'] as String?,
      role: json['role'] as String? ?? 'student',
      streak: json['streak'] as int? ?? 0,
      createdAt: DateTime.parse(
          json['created_at'] as String? ?? DateTime.now().toIso8601String()),
      isOnline: json['is_online'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'avatar_url': avatarUrl,
      'role': role,
      'streak': streak,
      'created_at': createdAt.toIso8601String(),
    };
  }

  AppUser copyWith({
    String? id,
    String? username,
    String? avatarUrl,
    String? role,
    int? streak,
    DateTime? createdAt,
    bool? isOnline,
  }) {
    return AppUser(
      id: id ?? this.id,
      username: username ?? this.username,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      streak: streak ?? this.streak,
      createdAt: createdAt ?? this.createdAt,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  // Mock users for community screen
  static List<AppUser> mockUsers = [
    AppUser(
      id: 'mock1',
      username: 'Айгуль',
      role: 'student',
      streak: 7,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      isOnline: true,
    ),
    AppUser(
      id: 'mock2',
      username: 'Профессор Алишер',
      role: 'teacher',
      streak: 45,
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
      isOnline: true,
    ),
    AppUser(
      id: 'mock3',
      username: 'Дамир',
      role: 'curious',
      streak: 3,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
      isOnline: false,
    ),
    AppUser(
      id: 'mock4',
      username: 'Зарина',
      role: 'student',
      streak: 12,
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
      isOnline: true,
    ),
    AppUser(
      id: 'mock5',
      username: 'Арман',
      role: 'teacher',
      streak: 90,
      createdAt: DateTime.now().subtract(const Duration(days: 500)),
      isOnline: false,
    ),
  ];
}
