import 'package:flutter/material.dart';
import '../models/user_progress.dart';
import '../models/question.dart';
import '../models/flashcard.dart';
import '../services/supabase_service.dart';

class ProgressProvider extends ChangeNotifier {
  final SupabaseService _service = SupabaseService();

  final Map<String, double> _topicProgress = {};
  int _totalLessonsCompleted = 0;
  int _totalQuizzesPassed = 0;
  int _streak = 0;

  Map<String, double> get topicProgress => _topicProgress;
  int get totalLessonsCompleted => _totalLessonsCompleted;
  int get totalQuizzesPassed => _totalQuizzesPassed;
  int get streak => _streak;

  // Quiz state
  List<Question> _questions = [];
  int _currentQuestionIndex = 0;
  int _correctAnswers = 0;

  List<Question> get questions => _questions;
  int get currentQuestionIndex => _currentQuestionIndex;
  int get correctAnswers => _correctAnswers;
  bool get isQuizComplete => _currentQuestionIndex >= _questions.length;
  Question? get currentQuestion =>
      _currentQuestionIndex < _questions.length
          ? _questions[_currentQuestionIndex]
          : null;

  // Flashcard state
  List<Flashcard> _flashcards = [];
  int _knownCount = 0;

  List<Flashcard> get flashcards => _flashcards;
  int get knownCount => _knownCount;

  void setStreak(int streak) {
    _streak = streak;
    notifyListeners();
  }

  Future<void> loadQuestions(String topicId) async {
    _questions = await _service.fetchQuestions(topicId);
    _currentQuestionIndex = 0;
    _correctAnswers = 0;
    for (final q in _questions) {
      q.selectedIndex = null;
    }
    notifyListeners();
  }

  void answerQuestion(int selectedIndex) {
    if (_currentQuestionIndex >= _questions.length) return;
    _questions[_currentQuestionIndex].selectedIndex = selectedIndex;
    if (_questions[_currentQuestionIndex].isCorrect) {
      _correctAnswers++;
    }
    notifyListeners();
  }

  void nextQuestion() {
    if (_currentQuestionIndex < _questions.length) {
      _currentQuestionIndex++;
      notifyListeners();
    }
    if (isQuizComplete) {
      _totalQuizzesPassed++;
      notifyListeners();
    }
  }

  void resetQuiz() {
    _currentQuestionIndex = 0;
    _correctAnswers = 0;
    for (final q in _questions) {
      q.selectedIndex = null;
    }
    notifyListeners();
  }

  Future<void> loadFlashcards(String topicId) async {
    _flashcards = await _service.fetchFlashcards(topicId);
    _knownCount = 0;
    notifyListeners();
  }

  void markFlashcard(String flashcardId, bool isKnown) {
    final idx = _flashcards.indexWhere((f) => f.id == flashcardId);
    if (idx != -1) {
      _flashcards[idx].isKnown = isKnown;
      if (isKnown) _knownCount++;
      notifyListeners();
    }
  }

  Future<void> completeLesson(String userId, String topicId, String lessonId) async {
    final progress = UserProgress(
      userId: userId,
      topicId: topicId,
      lessonId: lessonId,
      completed: true,
      lastSeen: DateTime.now(),
    );
    await _service.updateProgress(progress);
    _totalLessonsCompleted++;
    final current = _topicProgress[topicId] ?? 0.0;
    _topicProgress[topicId] = (current + 0.5).clamp(0.0, 1.0);
    notifyListeners();
  }
}
