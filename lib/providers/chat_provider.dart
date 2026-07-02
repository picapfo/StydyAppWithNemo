import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/chat_message.dart';
import '../services/supabase_service.dart';

class ChatProvider extends ChangeNotifier {
  final SupabaseService _service = SupabaseService();

  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _isSending = false;
  ChatMessage? _replyingTo;
  RealtimeChannel? _channel;
  String? _currentTopicId;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  ChatMessage? get replyingTo => _replyingTo;

  Future<void> loadMessages(String topicId) async {
    if (_currentTopicId == topicId) return;
    _currentTopicId = topicId;
    _isLoading = true;
    notifyListeners();

    _messages = await _service.fetchMessages(topicId);
    _isLoading = false;
    notifyListeners();

    // Subscribe to real-time updates
    _channel?.unsubscribe();
    _channel = _service.subscribeToChat(topicId, (msg) {
      _messages.add(msg);
      notifyListeners();
    });
  }

  void setReplyingTo(ChatMessage? message) {
    _replyingTo = message;
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty || _currentTopicId == null) return;
    _isSending = true;
    notifyListeners();

    _replyingTo = null;
    notifyListeners();

    await _service.sendMessage(
      topicId: _currentTopicId!,
      message: text,
      replyTo: _replyingTo?.id,
    );
    _isSending = false;
    notifyListeners();
  }

  Future<void> shareQuizResult(int correct, int total) async {
    final text = '🎉 Я прошёл квиз на $correct/$total! Присоединяйтесь к изучению!';
    await sendMessage(text);
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }
}
