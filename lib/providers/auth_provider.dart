import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_user.dart';
import '../services/supabase_service.dart';
import '../config/supabase_config.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final SupabaseService _service = SupabaseService();

  AuthStatus _status = AuthStatus.initial;
  AppUser? _currentUser;
  String? _errorMessage;

  AuthStatus get status => _status;
  AppUser? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  AuthProvider() {
    _init();
  }

  void _init() {
    if (SupabaseConfig.supabaseUrl == 'YOUR_SUPABASE_URL') {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      if (event == AuthChangeEvent.signedIn) {
        _loadProfile();
      } else if (event == AuthChangeEvent.signedOut) {
        _currentUser = null;
        _status = AuthStatus.unauthenticated;
        notifyListeners();
      }
    });

    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      _loadProfile();
    } else {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  Future<void> _loadProfile() async {
    _status = AuthStatus.loading;
    try {
      if (SupabaseConfig.supabaseUrl == 'YOUR_SUPABASE_URL') return;
      _currentUser = await _service.getCurrentProfile();
      _status = AuthStatus.authenticated;
    } catch (e) {
      _errorMessage = 'Ошибка загрузки профиля';
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String username,
    required String role,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      if (SupabaseConfig.supabaseUrl == 'YOUR_SUPABASE_URL') {
        await Future.delayed(const Duration(seconds: 1));
        _currentUser = AppUser(
          id: 'mock',
          username: username,
          role: role,
          streak: 0,
          createdAt: DateTime.now(),
        );
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      }

      await _service.signUp(
        email: email,
        password: password,
        username: username,
        role: role,
      );
      await _loadProfile();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      if (SupabaseConfig.supabaseUrl == 'YOUR_SUPABASE_URL') {
        await Future.delayed(const Duration(seconds: 1));
        _currentUser = AppUser(
          id: 'mock',
          username: email.split('@')[0],
          role: 'student',
          streak: 5,
          createdAt: DateTime.now(),
        );
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      }

      await _service.signIn(email: email, password: password);
      await _loadProfile();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    if (SupabaseConfig.supabaseUrl == 'YOUR_SUPABASE_URL') {
       _currentUser = null;
       _status = AuthStatus.unauthenticated;
       notifyListeners();
       return;
    }
    await _service.signOut();
    _currentUser = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  // Update local user data (e.g., after streak update)
  void updateUser(AppUser user) {
    _currentUser = user;
    notifyListeners();
  }

  String _mapError(String error) {
    if (error.contains('Invalid login')) return 'Неверный email или пароль';
    if (error.contains('Email not confirmed')) return 'Подтвердите email';
    if (error.contains('already registered')) return 'Email уже зарегистрирован';
    if (error.contains('network')) return 'Ошибка сети. Проверьте интернет';
    return 'Произошла ошибка. Попробуйте снова';
  }
}
