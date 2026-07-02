import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/topic.dart';
import '../models/lesson.dart';
import '../models/question.dart';
import '../models/flashcard.dart';
import '../models/chat_message.dart';
import '../models/user_progress.dart';
import '../models/app_user.dart';

import '../config/supabase_config.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  bool get _isMock => SupabaseConfig.supabaseUrl == 'YOUR_SUPABASE_URL';
  SupabaseClient get client => Supabase.instance.client;
  User? get currentUser => _isMock ? null : client.auth.currentUser;

  // ─── AUTH ────────────────────────────────────────────────────────────────

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String username,
    required String role,
  }) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: {'username': username, 'role': role},
    );
    if (response.user != null) {
      await client.from('profiles').upsert({
        'id': response.user!.id,
        'username': username,
        'role': role,
        'streak': 0,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
    return response;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }

  Future<AppUser?> getCurrentProfile() async {
    if (_isMock) {
       return AppUser(
         id: 'mock',
         username: 'Студент',
         role: 'student',
         streak: 5,
         createdAt: DateTime.now(),
       );
    }
    final user = currentUser;
    if (user == null) return null;
    try {
      final data = await client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();
      return AppUser.fromJson(data);
    } catch (e) {
      // Return mock profile if DB not configured
      return AppUser(
        id: user.id,
        username: user.userMetadata?['username'] as String? ?? 'Пользователь',
        role: user.userMetadata?['role'] as String? ?? 'student',
        streak: 0,
        createdAt: DateTime.now(),
      );
    }
  }

  // ─── TOPICS (from local JSON) ────────────────────────────────────────────

  Future<List<Topic>> fetchTopics() async {
    try {
      final jsonStr = await rootBundle.loadString('assets/data/topics.json');
      final List<dynamic> jsonList = json.decode(jsonStr) as List<dynamic>;
      return jsonList
          .map((e) => Topic.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Lesson>> fetchLessons(String topicId) async {
    try {
      final jsonStr = await rootBundle.loadString('assets/data/lessons.json');
      final List<dynamic> jsonList = json.decode(jsonStr) as List<dynamic>;
      return jsonList
          .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
          .where((l) => l.topicId == topicId)
          .toList()
        ..sort((a, b) => a.order.compareTo(b.order));
    } catch (e) {
      return [];
    }
  }

  Future<List<Question>> fetchQuestions(String topicId) async {
    try {
      final jsonStr = await rootBundle.loadString('assets/data/questions.json');
      final List<dynamic> jsonList = json.decode(jsonStr) as List<dynamic>;
      return jsonList
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .where((q) => q.topicId == topicId)
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Flashcard>> fetchFlashcards(String topicId) async {
    try {
      final jsonStr =
          await rootBundle.loadString('assets/data/flashcards.json');
      final List<dynamic> jsonList = json.decode(jsonStr) as List<dynamic>;
      return jsonList
          .map((e) => Flashcard.fromJson(e as Map<String, dynamic>))
          .where((f) => f.topicId == topicId)
          .toList();
    } catch (e) {
      return [];
    }
  }

  // ─── PROGRESS ────────────────────────────────────────────────────────────

  Future<void> updateProgress(UserProgress progress) async {
    if (_isMock) return;
    try {
      await client.from('user_progress').upsert(progress.toJson());
    } catch (_) {}
  }

  // ─── CHAT ────────────────────────────────────────────────────────────────

  Future<List<ChatMessage>> fetchMessages(String topicId) async {
    if (_isMock) return ChatMessage.mockMessages(topicId);
    try {
      final data = await client
          .from('topic_chat')
          .select()
          .eq('topic_id', topicId)
          .order('created_at');
      return (data as List<dynamic>)
          .map((e) => ChatMessage.fromJson(
                e as Map<String, dynamic>,
                currentUserId: currentUser?.id,
              ))
          .toList();
    } catch (_) {
      return ChatMessage.mockMessages(topicId);
    }
  }

  Future<void> sendMessage({
    required String topicId,
    required String message,
    String? replyTo,
  }) async {
    if (_isMock) return;
    final user = currentUser;
    if (user == null) return;
    await client.from('topic_chat').insert({
      'topic_id': topicId,
      'user_id': user.id,
      'message': message,
      'reply_to': replyTo,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  RealtimeChannel? subscribeToChat(
    String topicId,
    void Function(ChatMessage) onMessage,
  ) {
    if (_isMock) return null;
    return client
        .channel('topic_chat_$topicId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'topic_chat',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'topic_id',
            value: topicId,
          ),
          callback: (payload) {
            final msg = ChatMessage.fromJson(
              payload.newRecord,
              currentUserId: currentUser?.id,
            );
            onMessage(msg);
          },
        )
        .subscribe();
  }

  // ─── CONNECTIONS ─────────────────────────────────────────────────────────

  Future<void> sendConnectionRequest(String friendId) async {
    if (_isMock) return;
    final user = currentUser;
    if (user == null) return;
    try {
      await client.from('connections').insert({
        'user_id': user.id,
        'friend_id': friendId,
        'status': 'pending',
      });
    } catch (_) {}
  }

  Future<List<AppUser>> fetchUsers() async {
    if (_isMock) return AppUser.mockUsers;
    try {
      final data = await client.from('profiles').select().neq('id', currentUser?.id ?? '');
      return (data as List<dynamic>)
          .map((e) => AppUser.fromJson(e as Map<String, dynamic>))
          .toList()
        ..shuffle(); // Случайный порядок для интереса
    } catch (_) {
      return AppUser.mockUsers;
    }
  }
}
