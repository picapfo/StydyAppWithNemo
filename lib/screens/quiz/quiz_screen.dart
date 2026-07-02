import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../../providers/progress_provider.dart';
import '../../providers/topics_provider.dart';
import '../../router/app_router.dart';
import '../../theme/app_theme.dart';
import '../../services/sound_service.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with SingleTickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  final SoundService _sounds = SoundService();
  bool _answered = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.elasticOut),
    );
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    final topicsProvider = context.read<TopicsProvider>();
    final progress = context.read<ProgressProvider>();
    final topicId = topicsProvider.selectedTopic?.id ?? 'topic1';
    await progress.loadQuestions(topicId);
    setState(() => _loading = false);
    _animController.forward();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _answer(int index, ProgressProvider progress) {
    if (_answered) return;
    
    final question = progress.currentQuestion!;
    if (index == question.correctIndex) {
      _sounds.playSuccess(); // Звук правильного ответа
    } else {
      _sounds.playError(); // Звук ошибки
    }

    setState(() => _answered = true);
    progress.answerQuestion(index);
    
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() => _answered = false);
        _animController.reset();
        progress.nextQuestion();
        if (!progress.isQuizComplete) {
          _animController.forward();
        } else {
          if (progress.correctAnswers == progress.questions.length) {
            _sounds.playSuccess(); // Финальный праздничный звук
            _confettiController.play();
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
          ),
          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 40,
              colors: const [
                AppColors.purple,
                AppColors.green,
                AppColors.coral,
                AppColors.amber,
              ],
            ),
          ),
          SafeArea(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.purple))
                : progress.isQuizComplete
                    ? _buildResult(progress)
                    : _buildQuiz(progress),
          ),
        ],
      ),
    );
  }

  Widget _buildQuiz(ProgressProvider progress) {
    final question = progress.currentQuestion!;
    final totalQ = progress.questions.length;
    final currentQ = progress.currentQuestionIndex + 1;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  _sounds.playClick();
                  context.pop();
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Вопрос $currentQ из $totalQ',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: currentQ / totalQ,
                        backgroundColor: AppColors.surfaceLight,
                        color: AppColors.purple,
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '✅ ${progress.correctAnswers}',
                  style: const TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          // Question card
          ScaleTransition(
            scale: _scaleAnim,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppColors.purpleGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.purple.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text('🧠', style: TextStyle(fontSize: 40)),
                  const SizedBox(height: 16),
                  Text(
                    question.question,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          // Answer options
          Expanded(
            child: ListView.builder(
              itemCount: question.options.length,
              itemBuilder: (context, index) {
                return _buildOption(context, progress, question, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(BuildContext context, ProgressProvider progress,
      question, int index) {
    Color bgColor = AppColors.cardBg;
    Color borderColor = AppColors.surfaceLight;
    Color textColor = AppColors.textPrimary;
    IconData? icon;

    if (_answered && question.selectedIndex != null) {
      final isCorrect = index == question.correctIndex;
      final isSelected = index == question.selectedIndex;
      if (isCorrect) {
        bgColor = AppColors.green.withOpacity(0.2);
        borderColor = AppColors.green;
        textColor = AppColors.green;
        icon = Icons.check_circle_rounded;
      } else if (isSelected && !isCorrect) {
        bgColor = AppColors.error.withOpacity(0.2);
        borderColor = AppColors.error;
        textColor = AppColors.error;
        icon = Icons.cancel_rounded;
      }
    }

    return GestureDetector(
      onTap: () => _answer(index, progress),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: borderColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  ['A', 'B', 'C', 'D'][index],
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                question.options[index],
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  height: 1.3,
                ),
              ),
            ),
            if (icon != null)
              Icon(icon, color: textColor, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(ProgressProvider progress) {
    final correct = progress.correctAnswers;
    final total = progress.questions.length;
    final percent = (correct / total * 100).toInt();
    final isPerfect = correct == total;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            isPerfect ? '🎉' : (percent >= 60 ? '😊' : '😅'),
            style: const TextStyle(fontSize: 80),
          ),
          const SizedBox(height: 24),
          Text(
            isPerfect
                ? 'Идеально!'
                : percent >= 60
                    ? 'Хорошая работа!'
                    : 'Попробуй ещё раз',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ты ответил правильно на',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
          ),
          const SizedBox(height: 20),
          // Score circle
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isPerfect
                  ? AppColors.greenGradient
                  : percent >= 60
                      ? AppColors.purpleGradient
                      : AppColors.coralGradient,
              boxShadow: [
                BoxShadow(
                  color: (isPerfect ? AppColors.green : AppColors.purple)
                      .withOpacity(0.4),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$correct/$total',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '$percent%',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),
          // Action buttons
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                _sounds.playClick();
                progress.resetQuiz();
                _loadQuiz();
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Попробовать снова'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                _sounds.playClick();
                context.pop();
              },
              icon: const Icon(Icons.arrow_back_rounded,
                  color: AppColors.purple),
              label: const Text('К уроку'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () {
                _sounds.playClick();
                context.push(AppRouter.topicChat);
              },
              icon: const Icon(Icons.share_rounded,
                  color: AppColors.textSecondary),
              label: Text(
                'Поделиться результатом в чате',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
