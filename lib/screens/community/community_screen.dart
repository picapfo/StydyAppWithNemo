import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/community_provider.dart';
import '../../providers/topics_provider.dart';
import '../../router/app_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/online_indicator.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animController.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final topicId =
          context.read<TopicsProvider>().selectedTopic?.id ?? 'all';
      context.read<CommunityProvider>().loadOnlineUsers(topicId);
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final community = context.watch<CommunityProvider>();
    final topic = context.read<TopicsProvider>().selectedTopic;
    final users = community.onlineUsers;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              // ── Header ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.arrow_back_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Единомышленники',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if (topic != null)
                            Text(
                              topic.title,
                              style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13),
                            ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push(AppRouter.topicChat),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: AppColors.purpleGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.chat_bubble_rounded,
                                color: Colors.white, size: 16),
                            SizedBox(width: 4),
                            Text('Чат',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Online count banner
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: AppColors.green.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      const OnlineIndicator(isOnline: true, size: 10),
                      const SizedBox(width: 10),
                      Text(
                        '${users.where((u) => u.isOnline).length} человек онлайн сейчас',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Users list ─────────────────────────────────────
              Expanded(
                child: community.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: AppColors.purple))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: users.length,
                        itemBuilder: (context, index) {
                          final user = users[index];
                          return AnimatedBuilder(
                            animation: _animController,
                            builder: (ctx, child) {
                              final delay = index * 0.12;
                              final v = Curves.easeOut.transform(
                                ((_animController.value - delay) /
                                        (1 - delay))
                                    .clamp(0.0, 1.0),
                              );
                              return Opacity(
                                opacity: v,
                                child: Transform.translate(
                                  offset: Offset(0, 20 * (1 - v)),
                                  child: child,
                                ),
                              );
                            },
                            child: _buildUserCard(context, community, user),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, community, user) {
    final isPending = community.isPending(user.id);
    final isConnected = community.isConnected(user.id);
    final isTeacher = user.role == 'teacher';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isTeacher
            ? AppColors.amber.withOpacity(0.08)
            : AppColors.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isTeacher
              ? AppColors.amber.withOpacity(0.25)
              : AppColors.surfaceLight,
        ),
      ),
      child: Row(
        children: [
          UserAvatar(
            user: user,
            size: 52,
            showOnline: true,
            showRole: true,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      user.username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isTeacher
                            ? AppColors.amber.withOpacity(0.2)
                            : AppColors.purple.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${user.roleEmoji} ${user.roleLabel}',
                        style: TextStyle(
                          color: isTeacher ? AppColors.amber : AppColors.purple,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Text('🔥',
                        style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 3),
                    Text(
                      '${user.streak} дней подряд',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 10),
                    OnlineIndicator(isOnline: user.isOnline, size: 8),
                    const SizedBox(width: 4),
                    Text(
                      user.isOnline ? 'онлайн' : 'оффлайн',
                      style: TextStyle(
                        color: user.isOnline
                            ? AppColors.online
                            : AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Action buttons
          Column(
            children: [
              if (isTeacher)
                GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text('Запрос отправлен ${user.username}! 📚'),
                        backgroundColor: AppColors.amber,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.amber.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: AppColors.amber.withOpacity(0.4)),
                    ),
                    child: const Text(
                      '❓ Спросить',
                      style: TextStyle(
                        color: AppColors.amber,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              if (isTeacher) const SizedBox(height: 6),
              GestureDetector(
                onTap: isConnected || isPending
                    ? null
                    : () {
                        community.sendConnectionRequest(user.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Запрос отправлен ${user.username}! 🤝'),
                            backgroundColor: AppColors.green,
                          ),
                        );
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: isConnected
                        ? AppColors.green.withOpacity(0.2)
                        : isPending
                            ? AppColors.surfaceLight
                            : AppColors.purple.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isConnected
                          ? AppColors.green.withOpacity(0.4)
                          : isPending
                              ? AppColors.textMuted.withOpacity(0.3)
                              : AppColors.purple.withOpacity(0.4),
                    ),
                  ),
                  child: Text(
                    isConnected
                        ? '✅ Друг'
                        : isPending
                            ? '⏳ Ждём'
                            : '+ Добавить',
                    style: TextStyle(
                      color: isConnected
                          ? AppColors.green
                          : isPending
                              ? AppColors.textMuted
                              : AppColors.purple,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
