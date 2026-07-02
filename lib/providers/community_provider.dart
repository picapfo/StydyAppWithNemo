import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/supabase_service.dart';

class CommunityProvider extends ChangeNotifier {
  final SupabaseService _service = SupabaseService();

  List<AppUser> _onlineUsers = [];
  final Set<String> _pendingConnections = {};
  final Set<String> _connectedUsers = {};
  bool _isLoading = false;

  List<AppUser> get onlineUsers => _onlineUsers;
  bool get isLoading => _isLoading;

  bool isPending(String userId) => _pendingConnections.contains(userId);
  bool isConnected(String userId) => _connectedUsers.contains(userId);

  Future<void> loadOnlineUsers(String topicId) async {
    _isLoading = true;
    notifyListeners();
    
    _onlineUsers = await _service.fetchUsers();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> sendConnectionRequest(String friendId) async {
    if (_pendingConnections.contains(friendId)) return;
    _pendingConnections.add(friendId);
    notifyListeners();
    await _service.sendConnectionRequest(friendId);
  }

  // Returns the first online user (for home screen notification)
  AppUser? get firstOnlineUser =>
      _onlineUsers.where((u) => u.isOnline).firstOrNull;
}
