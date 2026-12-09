import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/quiz_question.dart';
import '../models/trivia_category.dart';

class TranslationService {
  TranslationService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  final Map<String, String> _cache = {};

  Future<List<QuizQuestion>> translateQuestionsToIndonesian(
    List<QuizQuestion> questions,
  ) async {
    if (questions.isEmpty) return questions;

    final result = List<QuizQuestion>.from(questions);
    const batchSize = 5;

    for (var start = 0; start < questions.length; start += batchSize) {
      final end = (start + batchSize).clamp(0, questions.length);
      final slice = questions.sublist(start, end);
      final translatedSlice = await Future.wait(
        slice.map(_translateSingleQuestion),
      );
      for (var i = 0; i < translatedSlice.length; i++) {
        result[start + i] = translatedSlice[i];
      }
    }

    return result;
  }

  Future<QuizQuestion> _translateSingleQuestion(QuizQuestion original) async {
    final translatedQuestion = (await translateText(original.question)).trim();

    return QuizQuestion(
      id: original.id,
      question: translatedQuestion.isEmpty
          ? original.question
          : translatedQuestion,
      correctAnswer: original.correctAnswer,
      options: original.options,
      category: TriviaCategory.localizeRawCategory(original.category),
      difficulty: original.difficulty,
      sourceType: original.sourceType,
    );
  }

  Future<String> translateText(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return text;
    final cached = _cache[trimmed];
    if (cached != null) return cached;

    final primary = await _translateViaPrimary(trimmed);
    if (primary != null && primary.trim().isNotEmpty) {
      final cleaned = primary.trim();
      _cache[trimmed] = cleaned;
      return cleaned;
    }

    final fallback = await _translateViaFallback(trimmed);
    if (fallback != null && fallback.trim().isNotEmpty) {
      final cleaned = fallback.trim();
      _cache[trimmed] = cleaned;
      return cleaned;
    }

    return text;
  }

  Future<String?> _translateViaPrimary(String text) async {
    try {
      final uri = Uri.parse(ApiConfig.translatePrimaryEndpoint).replace(
        queryParameters: {
          'client': 'gtx',
          'sl': 'en',
          'tl': 'id',
          'dt': 't',
          'q': text,
        },
      );
      final response = await _client
          .get(uri, headers: ApiConfig.buildHeaders())
          .timeout(ApiConfig.translationTimeout);
      if (response.statusCode != 200) return null;
      return parsePrimaryResponse(response.body);
    } catch (_) {
      return null;
    }
  }

  Future<String?> _translateViaFallback(String text) async {
    try {
      final uri = Uri.parse(ApiConfig.translateFallbackEndpoint)
          .replace(queryParameters: {'q': text, 'langpair': 'en|id'});
      final response = await _client
          .get(uri, headers: ApiConfig.buildHeaders())
          .timeout(ApiConfig.translationTimeout);
      if (response.statusCode != 200) return null;
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final status = (decoded['responseStatus'] as num?)?.toInt();
      if (status != 200) return null;
      final responseData = decoded['responseData'] as Map<String, dynamic>?;
      return responseData?['translatedText'] as String?;
    } catch (_) {
      return null;
    }
  }

  static String? parsePrimaryResponse(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! List || decoded.isEmpty) return null;
      final segments = decoded.first;
      if (segments is! List) return null;
      final buffer = StringBuffer();
      for (final segment in segments) {
        if (segment is List && segment.isNotEmpty && segment.first is String) {
          buffer.write(segment.first as String);
        }
      }
      final text = buffer.toString();
      return text.isEmpty ? null : text;
    } catch (_) {
      return null;
    }
  }
}
