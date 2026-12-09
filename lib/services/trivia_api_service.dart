import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/quiz_question.dart';
import '../models/trivia_category.dart';
import 'local_db_service.dart';

class TriviaApiException implements Exception {
  const TriviaApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class TriviaApiService {
  TriviaApiService({required this._localDbService, http.Client? client})
    : _client = client ?? http.Client();

  final LocalDbService _localDbService;
  final http.Client _client;

  Future<List<TriviaCategory>> fetchCategories({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final freshCache = await _localDbService.getCachedTriviaCategories(
        maxAge: const Duration(hours: 24),
      );
      if (freshCache.isNotEmpty) {
        return freshCache;
      }
    }

    try {
      final uri = Uri.parse(ApiConfig.openTdbCategoriesEndpoint);
      final response = await _client
          .get(uri, headers: ApiConfig.buildHeaders())
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode != 200) {
        throw TriviaApiException(
          'Server trivia merespons status ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final rawList =
          (decoded['trivia_categories'] as List<dynamic>?) ?? const [];
      final categories =
          rawList
              .map(
                (item) => TriviaCategory.fromJson(item as Map<String, dynamic>),
              )
              .toList()
            ..sort((a, b) => a.shortName.compareTo(b.shortName));

      if (categories.isNotEmpty) {
        await _localDbService.saveTriviaCategories(categories);
      }
      return categories;
    } on TimeoutException {
      final fallback = await _localDbService.getCachedTriviaCategories();
      if (fallback.isNotEmpty) return fallback;
      throw const TriviaApiException(
        'Permintaan ke bank soal habis waktu (timeout). Coba lagi.',
      );
    } on SocketException {
      final fallback = await _localDbService.getCachedTriviaCategories();
      if (fallback.isNotEmpty) return fallback;
      throw const TriviaApiException(
        'Tidak ada koneksi internet untuk memuat kategori trivia.',
      );
    } on http.ClientException {
      throw const TriviaApiException(
        'Gagal terhubung ke layanan bank soal publik.',
      );
    } on FormatException {
      throw const TriviaApiException(
        'Format data kategori dari server tidak valid.',
      );
    }
  }

  Future<List<QuizQuestion>> fetchQuestions({
    required int amount,
    TriviaCategory? category,
    String difficulty = 'any',
  }) async {
    try {
      return await _fetchFromOpenTdb(
        amount: amount,
        category: category,
        difficulty: difficulty,
      );
    } on _OpenTdbFallbackTrigger {
      return _fetchFromTriviaApiV2(
        amount: amount,
        category: category,
        difficulty: difficulty,
      );
    }
  }

  Future<List<QuizQuestion>> _fetchFromOpenTdb({
    required int amount,
    TriviaCategory? category,
    required String difficulty,
  }) async {
    final queryParams = <String, String>{
      'amount': amount.toString(),
      'type': 'multiple',
      'encode': 'url3986',
    };
    if (category != null) {
      queryParams['category'] = category.id.toString();
    }
    if (difficulty != 'any') {
      queryParams['difficulty'] = difficulty;
    }

    final uri = Uri.parse(ApiConfig.openTdbQuestionsEndpoint)
        .replace(queryParameters: queryParams);

    try {
      final response = await _client
          .get(uri, headers: ApiConfig.buildHeaders())
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode == 429) {
        throw const _OpenTdbFallbackTrigger();
      }
      if (response.statusCode != 200) {
        throw const _OpenTdbFallbackTrigger();
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final code = (decoded['response_code'] as num?)?.toInt() ?? -1;

      if (code == 5 || code == 1) {
        throw const _OpenTdbFallbackTrigger();
      }
      if (code != 0) {
        throw TriviaApiException(
          'Bank soal tidak dapat memproses permintaan (kode $code).',
        );
      }

      final results = (decoded['results'] as List<dynamic>?) ?? const [];
      if (results.isEmpty) {
        throw const _OpenTdbFallbackTrigger();
      }

      return List<QuizQuestion>.generate(
        results.length,
        (index) => QuizQuestion.fromOpenTdbJson(
          results[index] as Map<String, dynamic>,
          index: index,
        ),
      );
    } on _OpenTdbFallbackTrigger {
      rethrow;
    } on TimeoutException {
      throw const TriviaApiException(
        'Koneksi ke bank soal habis waktu (timeout). Silakan coba lagi.',
      );
    } on SocketException {
      throw const TriviaApiException(
        'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
      );
    } on http.ClientException {
      throw const _OpenTdbFallbackTrigger();
    } on FormatException {
      throw const TriviaApiException(
        'Data soal dari server tidak dapat dibaca.',
      );
    }
  }

  Future<List<QuizQuestion>> _fetchFromTriviaApiV2({
    required int amount,
    TriviaCategory? category,
    required String difficulty,
  }) async {
    final queryParams = <String, String>{
      'limit': amount.toString(),
      'types': 'text_choice',
    };
    if (category != null) {
      queryParams['categories'] = category.fallbackSlug;
    }
    if (difficulty != 'any') {
      queryParams['difficulties'] = difficulty;
    }

    final uri = Uri.parse(ApiConfig.triviaApiV2QuestionsEndpoint)
        .replace(queryParameters: queryParams);

    try {
      final response = await _client
          .get(uri, headers: ApiConfig.buildHeaders(includeApiKey: true))
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode != 200) {
        throw TriviaApiException(
          'Gagal memuat soal trivia (status ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(response.body) as List<dynamic>;
      if (decoded.isEmpty) {
        throw const TriviaApiException(
          'Soal tidak tersedia untuk filter yang dipilih.',
        );
      }

      return List<QuizQuestion>.generate(
        decoded.length,
        (index) => QuizQuestion.fromTriviaApiJson(
          decoded[index] as Map<String, dynamic>,
          index: index,
        ),
      );
    } on TimeoutException {
      throw const TriviaApiException(
        'Koneksi ke bank soal habis waktu (timeout). Silakan coba lagi.',
      );
    } on SocketException {
      throw const TriviaApiException(
        'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
      );
    } on http.ClientException {
      throw const TriviaApiException(
        'Layanan bank soal sedang sibuk. Coba beberapa detik lagi.',
      );
    } on FormatException {
      throw const TriviaApiException('Format data soal trivia tidak sesuai.');
    }
  }
}

class _OpenTdbFallbackTrigger implements Exception {
  const _OpenTdbFallbackTrigger();
}
