import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/auth/auth_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/topics/topics_screen.dart';
import '../screens/lesson/lesson_screen.dart';
import '../screens/quiz/quiz_screen.dart';
import '../screens/flashcards/flashcards_screen.dart';
import '../screens/community/community_screen.dart';
import '../screens/topic_chat/topic_chat_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../services/sound_service.dart';

class AppRouter {
  static const String splash = '/';
  static const String auth = '/auth';
  static const String home = '/home';
  static const String topics = '/topics';
  static const String lesson = '/lesson';
  static const String quiz = '/quiz';
  static const String flashcards = '/flashcards';
  static const String community = '/community';
  static const String topicChat = '/topic-chat';
  static const String profile = '/profile';

  static GoRouter createRouter(BuildContext context) {
    return GoRouter(
      initialLocation: splash,
      redirect: (context, state) {
        final auth = context.read<AuthProvider>();
        final isOnSplash = state.matchedLocation == AppRouter.splash ||
            state.matchedLocation == AppRouter.auth;

        if (auth.status == AuthStatus.loading ||
            auth.status == AuthStatus.initial) {
          return null;
        }

        if (!auth.isAuthenticated && !isOnSplash) {
          return AppRouter.splash;
        }

        return null;
      },
      refreshListenable: context.read<AuthProvider>(),
      routes: [
        GoRoute(
          path: splash,
          name: 'splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: auth,
          name: 'auth',
          builder: (context, state) {
            final isLogin = state.uri.queryParameters['mode'] != 'register';
            return AuthScreen(isLoginMode: isLogin);
          },
        ),
        ShellRoute(
          builder: (context, state, child) => MainShell(child: child),
          routes: [
            GoRoute(
              path: home,
              name: 'home',
              builder: (context, state) => const HomeScreen(),
            ),
            GoRoute(
              path: topics,
              name: 'topics',
              builder: (context, state) => const TopicsScreen(),
            ),
            GoRoute(
              path: profile,
              name: 'profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
        GoRoute(
          path: lesson,
          name: 'lesson',
          builder: (context, state) => const LessonScreen(),
        ),
        GoRoute(
          path: quiz,
          name: 'quiz',
          builder: (context, state) => const QuizScreen(),
        ),
        GoRoute(
          path: flashcards,
          name: 'flashcards',
          builder: (context, state) => const FlashcardsScreen(),
        ),
        GoRoute(
          path: community,
          name: 'community',
          builder: (context, state) => const CommunityScreen(),
        ),
        GoRoute(
          path: topicChat,
          name: 'topicChat',
          builder: (context, state) => const TopicChatScreen(),
        ),
      ],
    );
  }
}

class MainShell extends StatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  final SoundService _sounds = SoundService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Главная',
                  isSelected: _selectedIndex == 0,
                  onTap: () {
                    _sounds.playClick();
                    setState(() => _selectedIndex = 0);
                    context.go(AppRouter.home);
                  },
                ),
                _NavItem(
                  icon: Icons.menu_book_rounded,
                  label: 'Темы',
                  isSelected: _selectedIndex == 1,
                  onTap: () {
                    _sounds.playClick();
                    setState(() => _selectedIndex = 1);
                    context.go(AppRouter.topics);
                  },
                ),
                _NavItem(
                  icon: Icons.person_rounded,
                  label: 'Профиль',
                  isSelected: _selectedIndex == 2,
                  onTap: () {
                    _sounds.playClick();
                    setState(() => _selectedIndex = 2);
                    context.go(AppRouter.profile);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF7F77DD).withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? const Color(0xFF7F77DD)
                  : const Color(0xFF6B6A8A),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? const Color(0xFF7F77DD)
                    : const Color(0xFF6B6A8A),
                fontSize: 11,
                fontWeight:
                    isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
