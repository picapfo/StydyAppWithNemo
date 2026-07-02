import 'package:flutter/material.dart';
import '../models/topic.dart';
import '../models/lesson.dart';
import '../services/supabase_service.dart';

class TopicsProvider extends ChangeNotifier {
  final SupabaseService _service = SupabaseService();

  List<Topic> _topics = [];
  List<Lesson> _currentLessons = [];
  Topic? _selectedTopic;
  Lesson? _selectedLesson;
  bool _isLoading = false;
  String _searchQuery = '';

  List<Topic> get topics => _searchQuery.isEmpty
      ? _topics
      : _topics
          .where((t) =>
              t.title.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();

  List<Lesson> get currentLessons => _currentLessons;
  Topic? get selectedTopic => _selectedTopic;
  Lesson? get selectedLesson => _selectedLesson;
  bool get isLoading => _isLoading;

  Future<void> loadTopics() async {
    _isLoading = true;
    notifyListeners();
    _topics = await _service.fetchTopics();
    // Add mock online counts
    for (int i = 0; i < _topics.length; i++) {
      _topics[i].onlineCount = [3, 7, 12][i % 3];
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> selectTopic(Topic topic) async {
    _selectedTopic = topic;
    _isLoading = true;
    notifyListeners();
    _currentLessons = await _service.fetchLessons(topic.id);
    _isLoading = false;
    notifyListeners();
  }

  void selectLesson(Lesson lesson) {
    _selectedLesson = lesson;
    notifyListeners();
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void updateTopicProgress(String topicId, double progress) {
    final idx = _topics.indexWhere((t) => t.id == topicId);
    if (idx != -1) {
      _topics[idx].progress = progress;
      notifyListeners();
    }
  }
}
