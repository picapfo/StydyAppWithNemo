import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/topics_provider.dart';
import '../../theme/app_theme.dart';
import '../../services/sound_service.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _isFlipped = false;
  bool _loading = true;
  int _knownCount = 0;
  int _unknownCount = 0;

  late AnimationController _flipController;
  late Animation<double> _flipAnimation;
  final SoundService _sounds = SoundService();

  // Swipe tracking
  double _dragOffset = 0;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
    _loadFlashcards();
  }

  Future<void> _loadFlashcards() async {
    final topicsProvider = context.read<TopicsProvider>();
    final progress = context.read<ProgressProvider>();
    final topicId = topicsProvider.selectedTopic?.id ?? 'topic1';
    await progress.loadFlashcards(topicId);
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flip() {
    _sounds.playClick();
    if (_isFlipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() => _isFlipped = !_isFlipped);
  }

  void _swipe(bool isKnown, ProgressProvider progress) {
    if (_currentIndex >= progress.flashcards.length) return;
    
    if (isKnown) {
      _sounds.playSuccess();
      _knownCount++;
    } else {
      _sounds.playError();
      _unknownCount++;
    }

    final card = progress.flashcards[_currentIndex];
    progress.markFlashcard(card.id, isKnown);
    
    setState(() {
      _currentIndex++;
      _isFlipped = false;
      _dragOffset = 0;
    });
    _flipController.reset();

    if (_currentIndex >= progress.flashcards.length) {
      _sounds.playSuccess();
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final cards = progress.flashcards;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.purple))
              : Column(
                  children: [
                    _buildHeader(context, cards),
                    const SizedBox(height: 32),
                    if (_currentIndex >= cards.length)
                      _buildFinished()
                    else ...[
                      Expanded(child: _buildCardArea(progress, cards)),
                      _buildActions(progress),
                    ],
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, List cards) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        children: [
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
                  child: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Флеш-карточки',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_currentIndex + 1 <= cards.length ? _currentIndex + 1 : cards.length}/${cards.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar
          if (cards.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: cards.isNotEmpty ? _currentIndex / cards.length : 0,
                backgroundColor: AppColors.surfaceLight,
                color: AppColors.purple,
                minHeight: 6,
              ),
            ),
          const SizedBox(height: 12),
          // Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildStat('✅', _knownCount, AppColors.green),
              const SizedBox(width: 24),
              _buildStat('❌', _unknownCount, AppColors.coral),
              const SizedBox(width: 24),
              _buildStat('🃏', cards.length - _currentIndex,
                  AppColors.textSecondary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String emoji, int count, Color color) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 4),
        Text(
          '$count',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildCardArea(ProgressProvider progress, List cards) {
    final card = cards[_currentIndex];
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          _dragOffset += details.delta.dx;
          _isDragging = true;
        });
      },
      onHorizontalDragEnd: (details) {
        if (_dragOffset > 80) {
          _swipe(true, progress);
        } else if (_dragOffset < -80) {
          _swipe(false, progress);
        } else {
          setState(() {
            _dragOffset = 0;
            _isDragging = false;
          });
        }
      },
      onTap: _flip,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Transform.translate(
          offset: Offset(_dragOffset, 0),
          child: Transform.rotate(
            angle: _dragOffset * 0.002,
            child: AnimatedBuilder(
              animation: _flipAnimation,
              builder: (context, child) {
                final angle = _flipAnimation.value * 3.14159;
                final showFront = angle < 1.57;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(angle),
                  child: showFront
                      ? _buildCardFace(
                          card.front,
                          '❓',
                          AppColors.purpleGradient,
                          'Нажми чтобы перевернуть',
                        )
                      : Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()..rotateY(3.14159),
                          child: _buildCardFace(
                            card.back,
                            '💡',
                            AppColors.greenGradient,
                            'Свайп → знаю  |  ← не знаю',
                          ),
                        ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardFace(
      String text, String emoji, LinearGradient gradient, String hint) {
    // Swipe overlay color
    Color? overlayColor;
    if (_isDragging && _dragOffset > 30) {
      overlayColor = AppColors.green.withOpacity(
          ((_dragOffset - 30) / 100).clamp(0.0, 0.3));
    } else if (_isDragging && _dragOffset < -30) {
      overlayColor = AppColors.coral.withOpacity(
          ((-_dragOffset - 30) / 100).clamp(0.0, 0.3));
    }

    return Container(
      width: double.infinity,
      height: 320,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          if (overlayColor != null)
            Container(
              decoration: BoxDecoration(
                color: overlayColor,
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          // Swipe indicator
          if (_isDragging && _dragOffset > 30)
            Positioned(
              top: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('✅ Знаю!',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
              ),
            ),
          if (_isDragging && _dragOffset < -30)
            Positioned(
              top: 20,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.coral,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('❌ Не знаю',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700)),
              ),
            ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 44)),
                  const SizedBox(height: 24),
                  Text(
                    text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  Text(
                    hint,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(ProgressProvider progress) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _swipe(false, progress),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.coral.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.coral.withOpacity(0.4), width: 2),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.close_rounded,
                        color: AppColors.coral, size: 24),
                    SizedBox(width: 8),
                    Text('Не знаю',
                        style: TextStyle(
                            color: AppColors.coral,
                            fontWeight: FontWeight.w700,
                            fontSize: 15)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: _flip,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.flip_rounded,
                  color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: GestureDetector(
              onTap: () => _swipe(true, progress),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.green.withOpacity(0.4), width: 2),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_rounded,
                        color: AppColors.green, size: 24),
                    SizedBox(width: 8),
                    Text('Знаю!',
                        style: TextStyle(
                            color: AppColors.green,
                            fontWeight: FontWeight.w700,
                            fontSize: 15)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinished() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎊', style: TextStyle(fontSize: 80)),
            const SizedBox(height: 24),
            const Text(
              'Все карточки пройдены!',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildResultPill('✅ Знаю', _knownCount, AppColors.green),
                const SizedBox(width: 16),
                _buildResultPill('❌ Не знаю', _unknownCount, AppColors.coral),
              ],
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _sounds.playClick();
                  setState(() {
                    _currentIndex = 0;
                    _knownCount = 0;
                    _unknownCount = 0;
                    _isFlipped = false;
                  });
                  _flipController.reset();
                  _loadFlashcards();
                },
                child: const Text('Пройти снова'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  _sounds.playClick();
                  context.pop();
                },
                child: const Text('К уроку'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultPill(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        '$label: $count',
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
    );
  }
}
