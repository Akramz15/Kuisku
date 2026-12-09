import 'package:flutter/foundation.dart';

import '../core/utils/id_generator.dart';
import '../core/utils/score_helper.dart';
import '../models/flashcard_deck.dart';
import '../models/flashcard_item.dart';
import '../models/quiz_history.dart';
import '../models/quiz_question.dart';
import '../models/trivia_category.dart';
import '../services/translation_service.dart';
import '../services/trivia_api_service.dart';

class QuizProvider extends ChangeNotifier {
  QuizProvider({
    required this._triviaApiService,
    required this._translationService,
  });

  final TriviaApiService _triviaApiService;
  final TranslationService _translationService;

  List<QuizQuestion> _questions = [];
  final Map<int, String> _selectedAnswers = {};
  int _currentIndex = 0;
  int _elapsedSeconds = 0;
  bool _isLoading = false;
  String? _errorMessage;

  String _quizTitle = '';
  String _sourceType = 'deck';
  String? _sourceId;
  String _category = 'Umum';
  String? _difficulty;

  List<QuizQuestion> get questions => List.unmodifiable(_questions);
  Map<int, String> get selectedAnswers => Map.unmodifiable(_selectedAnswers);
  int get currentIndex => _currentIndex;
  int get elapsedSeconds => _elapsedSeconds;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get quizTitle => _quizTitle;
  String get sourceType => _sourceType;
  String? get sourceId => _sourceId;
  String get category => _category;
  String? get difficulty => _difficulty;

  QuizQuestion? get currentQuestion =>
      _currentIndex < _questions.length ? _questions[_currentIndex] : null;

  bool get hasAnsweredCurrent => _selectedAnswers.containsKey(_currentIndex);
  String? get currentSelectedOption => _selectedAnswers[_currentIndex];
  bool get isLastQuestion =>
      _questions.isNotEmpty && _currentIndex == _questions.length - 1;

  int get correctCount {
    var count = 0;
    for (var i = 0; i < _questions.length; i++) {
      if (_selectedAnswers[i] == _questions[i].correctAnswer) {
        count++;
      }
    }
    return count;
  }

  int get currentScore =>
      ScoreHelper.calculateScore(correctCount, _questions.length);

  void startDeckQuiz({
    required FlashcardDeck deck,
    required List<FlashcardItem> cards,
  }) {
    _resetSession();
    _quizTitle = deck.title;
    _sourceType = 'deck';
    _sourceId = deck.id;
    _category = deck.category;
    _difficulty = null;

    if (cards.isEmpty) {
      _errorMessage = 'Tambahkan minimal 1 kartu untuk memulai kuis.';
    } else {
      _questions = QuizQuestion.generateFromFlashcards(
        cards,
        category: deck.category,
      );
    }
    notifyListeners();
  }

  Future<bool> startTriviaQuiz({
    required int amount,
    TriviaCategory? category,
    String difficulty = 'any',
    bool translateToIndonesian = true,
  }) async {
    _resetSession();
    _isLoading = true;
    final categoryLabel = category?.displayName(
      indonesian: translateToIndonesian,
    );
    _quizTitle = categoryLabel == null
        ? 'Trivia Campuran'
        : 'Trivia $categoryLabel';
    _sourceType = 'trivia';
    _sourceId = category?.id.toString();
    _category = categoryLabel ?? 'Umum';
    _difficulty = difficulty == 'any' ? null : difficulty;
    notifyListeners();

    try {
      final fetched = await _triviaApiService.fetchQuestions(
        amount: amount,
        category: category,
        difficulty: difficulty,
      );
      _questions = translateToIndonesian
          ? await _translationService.translateQuestionsToIndonesian(fetched)
          : fetched;
      _isLoading = false;
      notifyListeners();
      return true;
    } on TriviaApiException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan saat memuat soal trivia.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void selectOption(String option) {
    if (hasAnsweredCurrent) return;
    _selectedAnswers[_currentIndex] = option;
    notifyListeners();
  }

  bool advanceQuestion() {
    if (_currentIndex + 1 < _questions.length) {
      _currentIndex++;
      notifyListeners();
      return true;
    }
    return false;
  }

  void incrementElapsedSeconds() {
    _elapsedSeconds++;
    notifyListeners();
  }

  QuizHistory buildHistory(String userId) {
    return QuizHistory(
      id: IdGenerator.next('hist'),
      userId: userId,
      title: _quizTitle,
      sourceType: _sourceType,
      sourceId: _sourceId,
      category: _category,
      difficulty: _difficulty,
      totalQuestions: _questions.length,
      correctAnswers: correctCount,
      score: currentScore,
      durationSeconds: _elapsedSeconds,
      completedAt: DateTime.now(),
    );
  }

  void _resetSession() {
    _questions = [];
    _selectedAnswers.clear();
    _currentIndex = 0;
    _elapsedSeconds = 0;
    _isLoading = false;
    _errorMessage = null;
  }

  void reset() {
    _resetSession();
    notifyListeners();
  }
}
