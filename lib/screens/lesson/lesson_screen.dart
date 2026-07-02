import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/topics_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/auth_provider.dart';
import '../../router/app_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/nemo_fab.dart';
import '../nemo_chat/nemo_chat_screen.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final ScrollController _scrollController = ScrollController();
  double _readProgress = 0.0;
  int _selectedLessonIndex = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateProgress);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateProgress);
    _scrollController.dispose();
    super.dispose();
  }

  void _updateProgress() {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    if (max <= 0) return;
    final progress = _scrollController.offset / max;
    setState(() => _readProgress = progress.clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final topicsProvider = context.watch<TopicsProvider>();
    final topic = topicsProvider.selectedTopic;
    final lessons = topicsProvider.currentLessons;

    if (topic == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Тема не выбрана', style: TextStyle(color: Colors.white)),
              ElevatedButton(
                onPressed: () => context.go(AppRouter.topics),
                child: const Text('К темам'),
              ),
            ],
          ),
        ),
      );
    }

    final lesson = lessons.isNotEmpty ? lessons[_selectedLessonIndex] : null;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: Column(
          children: [
            // ── Reading Progress Bar ─────────────────────────────
            LinearProgressIndicator(
              value: _readProgress,
              backgroundColor: AppColors.surfaceLight,
              color: topic.color,
              minHeight: 4,
            ),
            // ── Hero Header ──────────────────────────────────────
            SafeArea(
              bottom: false,
              child: _buildHeader(context, topic, lessons),
            ),
            // ── Content ──────────────────────────────────────────
            Expanded(
              child: lesson == null
                  ? _buildNoLesson()
                  : SingleChildScrollView(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
                      child: _buildLessonContent(context, lesson, topic),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: NemoFab(
        onPressed: () => _openNemoChat(context, lesson?.content ?? ''),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, topic, List lessons) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        children: [
          // Back button + actions row
          Row(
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
              const Spacer(),
              // Quiz button
              GestureDetector(
                onTap: () => context.push(AppRouter.quiz),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: AppColors.green.withOpacity(0.3)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.quiz_rounded,
                          color: AppColors.green, size: 16),
                      SizedBox(width: 4),
                      Text('Квиз',
                          style: TextStyle(
                              color: AppColors.green,
                              fontWeight: FontWeight.w700,
                              fontSize: 13)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Flashcards button
              GestureDetector(
                onTap: () => context.push(AppRouter.flashcards),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: AppColors.coral.withOpacity(0.3)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.style_rounded,
                          color: AppColors.coral, size: 16),
                      SizedBox(width: 4),
                      Text('Карточки',
                          style: TextStyle(
                              color: AppColors.coral,
                              fontWeight: FontWeight.w700,
                              fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Hero topic icon
          Hero(
            tag: 'topic_${topic.id}',
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        topic.color.withOpacity(0.9),
                        topic.color.withOpacity(0.5),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(topic.icon,
                        style: const TextStyle(fontSize: 28)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        '${lessons.length} уроков',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Lesson tabs
          if (lessons.isNotEmpty)
            SizedBox(
              height: 36,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: lessons.length,
                itemBuilder: (context, i) {
                  final isSelected = i == _selectedLessonIndex;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedLessonIndex = i;
                        _readProgress = 0;
                      });
                      _scrollController.animateTo(
                        0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? topic.color
                            : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Урок ${i + 1}',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildLessonContent(BuildContext context, lesson, topic) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          lesson.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 20),
        // Content paragraphs
        ..._parseLessonContent(lesson.content),
        const SizedBox(height: 32),
        // Complete lesson button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () async {
              final auth = context.read<AuthProvider>();
              final progress = context.read<ProgressProvider>();
              await progress.completeLesson(
                auth.currentUser?.id ?? 'guest',
                topic.id,
                lesson.id,
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Text('✅ Урок завершён! Так держать!'),
                      ],
                    ),
                    backgroundColor: AppColors.green,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: const Text('Урок прочитан!'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.green,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => context.push(AppRouter.quiz),
            icon: const Icon(Icons.quiz_rounded, color: AppColors.purple),
            label: const Text('Проверить знания →'),
          ),
        ),
      ],
    );
  }

  List<Widget> _parseLessonContent(String content) {
    final paragraphs = content.split('\n\n');
    return paragraphs.map((p) {
      if (p.startsWith('## ')) {
        return Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 8),
          child: Text(
            p.substring(3),
            style: const TextStyle(
              color: AppColors.purple,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      }
      if (p.startsWith('• ')) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: CircleAvatar(
                    radius: 3, backgroundColor: AppColors.purple),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  p.substring(2),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        );
      }
      if (p.startsWith('> ')) {
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.amber.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border(
                left: BorderSide(color: AppColors.amber, width: 3)),
          ),
          child: Text(
            p.substring(2),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              height: 1.6,
              fontStyle: FontStyle.italic,
            ),
          ),
        );
      }
      if (p.startsWith('```')) {
        final code = p.replaceAll('```', '').trim();
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF0D0D1A),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.surfaceLight),
          ),
          child: Text(
            code,
            style: const TextStyle(
              color: AppColors.green,
              fontFamily: 'monospace',
              fontSize: 13,
              height: 1.6,
            ),
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          p,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            height: 1.7,
          ),
        ),
      );
    }).toList();
  }

  Widget _buildNoLesson() {
    return const Center(
      child: Text(
        'Уроки загружаются...',
        style: TextStyle(color: AppColors.textSecondary),
      ),
    );
  }

  void _openNemoChat(BuildContext context, String pageContent) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => NemoChatScreen(pageContent: pageContent),
    );
  }
}
