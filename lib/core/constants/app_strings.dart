class AppStrings {
  AppStrings._();

  static const String appName = 'KuisKu';
  static const String appTagline = 'Kuis & Flashcard Belajar Mandiri';

  static const String logoAsset = 'assets/images/kuisku_logo.png';
  static const String emptyDecksAsset = 'assets/images/empty_decks.png';

  static const List<String> deckCategories = [
    'Umum',
    'Pemrograman',
    'Sains',
    'Bahasa',
    'Sejarah',
    'Matematika',
    'Trivia',
  ];

  static const List<String> deckLevels = ['Dasar', 'Menengah', 'Lanjutan'];

  static const List<int> quizAmountOptions = [5, 10, 15];

  static const List<String> difficultyOptions = [
    'any',
    'easy',
    'medium',
    'hard',
  ];
}
