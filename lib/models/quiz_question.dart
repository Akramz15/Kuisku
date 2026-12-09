import 'dart:math';

import '../core/utils/html_decoder.dart';
import 'flashcard_item.dart';

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.question,
    required this.correctAnswer,
    required this.options,
    required this.category,
    required this.difficulty,
    required this.sourceType,
  });

  final String id;
  final String question;
  final String correctAnswer;
  final List<String> options;
  final String category;
  final String difficulty;
  final String sourceType;

  factory QuizQuestion.fromOpenTdbJson(
    Map<String, dynamic> json, {
    required int index,
    Random? random,
  }) {
    final rng = random ?? Random();
    final question = HtmlDecoder.decodeApiText(
      (json['question'] as String?) ?? '',
    );
    final correct = HtmlDecoder.decodeApiText(
      (json['correct_answer'] as String?) ?? '',
    );
    final incorrectRaw =
        (json['incorrect_answers'] as List<dynamic>?) ?? const [];
    final options = <String>[
      correct,
      ...incorrectRaw.map((item) => HtmlDecoder.decodeApiText(item.toString())),
    ]..shuffle(rng);

    return QuizQuestion(
      id: 'opentdb_${DateTime.now().millisecondsSinceEpoch}_$index',
      question: question,
      correctAnswer: correct,
      options: options,
      category: HtmlDecoder.decodeApiText(
        (json['category'] as String?) ?? 'Trivia',
      ),
      difficulty: HtmlDecoder.decodeApiText(
        (json['difficulty'] as String?) ?? 'medium',
      ),
      sourceType: 'trivia',
    );
  }

  factory QuizQuestion.fromTriviaApiJson(
    Map<String, dynamic> json, {
    required int index,
    Random? random,
  }) {
    final rng = random ?? Random();
    final questionField = json['question'];
    final questionText = questionField is Map<String, dynamic>
        ? (questionField['text'] as String?) ?? ''
        : (questionField?.toString() ?? '');
    final correct = HtmlDecoder.decodeApiText(
      (json['correctAnswer'] as String?) ?? '',
    );
    final incorrectRaw =
        (json['incorrectAnswers'] as List<dynamic>?) ?? const [];
    final options = <String>[
      correct,
      ...incorrectRaw.map((item) => HtmlDecoder.decodeApiText(item.toString())),
    ]..shuffle(rng);

    return QuizQuestion(
      id: (json['id'] as String?) ?? 'trivia_v2_$index',
      question: HtmlDecoder.decodeApiText(questionText),
      correctAnswer: correct,
      options: options,
      category: ((json['category'] as String?) ?? 'General Knowledge')
          .replaceAll('_', ' '),
      difficulty: (json['difficulty'] as String?) ?? 'medium',
      sourceType: 'trivia',
    );
  }

  static List<QuizQuestion> generateFromFlashcards(
    List<FlashcardItem> cards, {
    required String category,
    Random? random,
  }) {
    if (cards.isEmpty) return const [];
    final rng = random ?? Random();
    final shuffledCards = List<FlashcardItem>.from(cards)..shuffle(rng);
    final distinctAnswers = cards
        .map((c) => c.answer.trim())
        .where((a) => a.isNotEmpty)
        .toSet()
        .toList();

    final questions = <QuizQuestion>[];
    for (var i = 0; i < shuffledCards.length; i++) {
      final card = shuffledCards[i];
      final correct = card.answer.trim();
      final seenLower = <String>{correct.toLowerCase()};
      final distractors = <String>[];

      for (final raw in card.wrongAnswers) {
        final cleaned = raw.trim();
        if (cleaned.isNotEmpty && seenLower.add(cleaned.toLowerCase())) {
          distractors.add(cleaned);
        }
      }

      if (distractors.length < 3) {
        final pool =
            distinctAnswers
                .where((ans) => !seenLower.contains(ans.toLowerCase()))
                .toList()
              ..shuffle(rng);
        for (final candidate in pool) {
          if (distractors.length >= 3) break;
          seenLower.add(candidate.toLowerCase());
          distractors.add(candidate);
        }
      }

      final options = <String>[correct, ...distractors.take(3)];

      if (options.length < 2) {
        final fallbackChoice = correct.toLowerCase() == 'benar'
            ? 'Salah'
            : 'Bukan jawaban yang tepat';
        options.add(fallbackChoice);
      }

      options.shuffle(rng);

      questions.add(
        QuizQuestion(
          id: 'deck_${card.id}_$i',
          question: card.question.trim(),
          correctAnswer: correct,
          options: options,
          category: category,
          difficulty: 'deck',
          sourceType: 'deck',
        ),
      );
    }

    return questions;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'correctAnswer': correctAnswer,
      'options': options,
      'category': category,
      'difficulty': difficulty,
      'sourceType': sourceType,
    };
  }
}
