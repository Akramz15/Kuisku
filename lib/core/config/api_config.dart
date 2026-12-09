class ApiConfig {
  ApiConfig._();

  static const String openTdbBaseUrl = 'https://opentdb.com';
  static const String openTdbCategoriesEndpoint =
      '$openTdbBaseUrl/api_category.php';
  static const String openTdbQuestionsEndpoint = '$openTdbBaseUrl/api.php';
  static const String openTdbTokenEndpoint = '$openTdbBaseUrl/api_token.php';

  static const String triviaApiV2BaseUrl = 'https://the-trivia-api.com/v2';
  static const String triviaApiV2QuestionsEndpoint =
      '$triviaApiV2BaseUrl/questions';

  static const String translatePrimaryEndpoint =
      'https://translate.googleapis.com/translate_a/single';
  static const String translateFallbackEndpoint =
      'https://api.mymemory.translated.net/get';

  static const Duration requestTimeout = Duration(seconds: 12);
  static const Duration translationTimeout = Duration(seconds: 8);

  static const String triviaApiKey = String.fromEnvironment(
    'TRIVIA_API_KEY',
    defaultValue: '',
  );

  static Map<String, String> buildHeaders({bool includeApiKey = false}) {
    final headers = <String, String>{'Accept': 'application/json'};
    if (includeApiKey && triviaApiKey.isNotEmpty) {
      headers['X-API-Key'] = triviaApiKey;
    }
    return headers;
  }
}
