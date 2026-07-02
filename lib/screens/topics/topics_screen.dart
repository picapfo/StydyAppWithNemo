import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/topics_provider.dart';
import '../../router/app_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/topic_card.dart';

class TopicsScreen extends StatefulWidget {
  const TopicsScreen({super.key});

  @override
  State<TopicsScreen> createState() => _TopicsScreenState();
}

class _TopicsScreenState extends State<TopicsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _controller.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TopicsProvider>().loadTopics();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topicsProvider = context.watch<TopicsProvider>();
    final topics = topicsProvider.topics;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              // ── Header ───────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Все темы',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.purple.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${topics.length} тем',
                            style: const TextStyle(
                              color: AppColors.purple,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Search bar
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (val) {
                        context.read<TopicsProvider>().setSearch(val);
                      },
                      decoration: InputDecoration(
                        hintText: 'Поиск по темам...',
                        prefixIcon: const Icon(Icons.search_rounded,
                            color: AppColors.textMuted),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? GestureDetector(
                                onTap: () {
                                  _searchCtrl.clear();
                                  context
                                      .read<TopicsProvider>()
                                      .setSearch('');
                                },
                                child: const Icon(Icons.clear_rounded,
                                    color: AppColors.textMuted),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Topics Grid ───────────────────────────────────────
              Expanded(
                child: topicsProvider.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: AppColors.purple),
                      )
                    : topics.isEmpty
                        ? _buildEmpty()
                        : Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 24),
                            child: GridView.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 0.82,
                              ),
                              itemCount: topics.length,
                              itemBuilder: (context, index) {
                                final topic = topics[index];
                                return AnimatedBuilder(
                                  animation: _controller,
                                  builder: (context, child) {
                                    final delay = index * 0.15;
                                    final animValue = Curves.easeOut.transform(
                                      (((_controller.value - delay) /
                                                  (1 - delay))
                                              .clamp(0.0, 1.0)),
                                    );
                                    return Opacity(
                                      opacity: animValue,
                                      child: Transform.translate(
                                        offset:
                                            Offset(0, 30 * (1 - animValue)),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: _buildGridCard(context, topic),
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridCard(BuildContext context, topic) {
    final color = topic.color;
    return GestureDetector(
      onTap: () async {
        await context.read<TopicsProvider>().selectTopic(topic);
        if (mounted) _showTopicOptions(context, topic);
      },
      child: Hero(
        tag: 'topic_${topic.id}',
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.9), color.withOpacity(0.4)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(topic.icon,
                        style: const TextStyle(fontSize: 26)),
                  ),
                ),
                const Spacer(),
                Text(
                  topic.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: topic.progress,
                    backgroundColor: Colors.white.withOpacity(0.25),
                    color: Colors.white,
                    minHeight: 4,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.book_outlined,
                        color: Colors.white70, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      '${topic.lessonsCount} уроков',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 11),
                    ),
                    const Spacer(),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.online,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${topic.onlineCount}',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showTopicOptions(BuildContext context, topic) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Text(topic.icon, style: const TextStyle(fontSize: 36)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      topic.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildOptionTile(ctx, '📖', 'Читать урок', AppColors.purple, () {
                Navigator.pop(ctx);
                context.push(AppRouter.lesson);
              }),
              _buildOptionTile(ctx, '🧠', 'Пройти квиз', AppColors.green, () {
                Navigator.pop(ctx);
                context.push(AppRouter.quiz);
              }),
              _buildOptionTile(
                  ctx, '🃏', 'Флеш-карточки', AppColors.coral, () {
                Navigator.pop(ctx);
                context.push(AppRouter.flashcards);
              }),
              _buildOptionTile(
                  ctx, '💬', 'Чат темы', AppColors.amber, () {
                Navigator.pop(ctx);
                context.push(AppRouter.topicChat);
              }),
              _buildOptionTile(ctx, '👥', 'Единомышленники', AppColors.purple,
                  () {
                Navigator.pop(ctx);
                context.push(AppRouter.community);
              }),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionTile(
    BuildContext ctx,
    String emoji,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 14),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right_rounded, color: color, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔍', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 16),
          const Text(
            'Ничего не найдено',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Попробуй другой запрос',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
