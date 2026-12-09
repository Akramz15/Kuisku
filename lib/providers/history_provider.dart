import 'package:flutter/foundation.dart';

import '../models/quiz_history.dart';
import '../services/firebase_bootstrap.dart';
import '../services/firestore_service.dart';
import '../services/local_db_service.dart';

class HistoryProvider extends ChangeNotifier {
  HistoryProvider({
    required this._localDbService,
    required this._firestoreService,
  });

  final LocalDbService _localDbService;
  final FirestoreService _firestoreService;

  List<QuizHistory> _histories = [];
  bool _isLoading = false;
  String _selectedFilter = 'all';

  List<QuizHistory> get histories => List.unmodifiable(_histories);
  bool get isLoading => _isLoading;
  String get selectedFilter => _selectedFilter;

  List<QuizHistory> get filteredHistories {
    if (_selectedFilter == 'all') return histories;
    return _histories.where((h) => h.sourceType == _selectedFilter).toList();
  }

  int get totalSessions => _histories.length;

  int get averageScore {
    if (_histories.isEmpty) return 0;
    final sum = _histories.fold<int>(0, (acc, item) => acc + item.score);
    return (sum / _histories.length).round();
  }

  int get bestScore {
    if (_histories.isEmpty) return 0;
    return _histories.map((item) => item.score).reduce((a, b) => a > b ? a : b);
  }

  int get totalQuestionsAnswered =>
      _histories.fold<int>(0, (acc, item) => acc + item.totalQuestions);

  List<QuizHistory> get recentSevenChronological {
    final latest = _histories.take(7).toList();
    return latest.reversed.toList();
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  Future<void> loadForUser(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _histories = await _localDbService.getHistories(userId);
      _isLoading = false;
      notifyListeners();

      if (FirebaseBootstrap.isAvailable) {
        await syncWithCloud(userId);
      }
    } catch (_) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<QuizHistory> recordHistory(QuizHistory history) async {
    var item = history.copyWith(isSynced: false);
    await _localDbService.upsertHistory(item);
    _histories = [item, ..._histories];
    notifyListeners();

    if (FirebaseBootstrap.isAvailable) {
      try {
        await _firestoreService.upsertHistory(item.userId, item);
        item = item.copyWith(isSynced: true);
        await _localDbService.upsertHistory(item);
        _replaceInMemory(item);
        notifyListeners();
      } catch (_) {}
    }

    return item;
  }

  Future<void> deleteHistory(String userId, String historyId) async {
    await _localDbService.deleteHistory(historyId);
    _histories = _histories.where((h) => h.id != historyId).toList();
    notifyListeners();

    if (FirebaseBootstrap.isAvailable) {
      try {
        await _firestoreService.deleteHistory(userId, historyId);
      } catch (_) {}
    }
  }

  Future<bool> syncWithCloud(String userId) async {
    if (!FirebaseBootstrap.isAvailable) return false;
    try {
      for (final item in _histories) {
        if (!item.isSynced) {
          await _firestoreService.upsertHistory(userId, item);
          await _localDbService.upsertHistory(item.copyWith(isSynced: true));
        }
      }
      final remote = await _firestoreService.fetchHistories(userId);
      if (remote.isNotEmpty) {
        await _localDbService.upsertHistories(remote);
      }
      _histories = await _localDbService.getHistories(userId);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  void clearMemory() {
    _histories = [];
    _selectedFilter = 'all';
    notifyListeners();
  }

  void _replaceInMemory(QuizHistory updated) {
    final index = _histories.indexWhere((h) => h.id == updated.id);
    if (index == -1) return;
    final copy = List<QuizHistory>.from(_histories);
    copy[index] = updated;
    _histories = copy;
  }
}
