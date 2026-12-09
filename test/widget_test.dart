import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuisku/core/theme/app_theme.dart';
import 'package:kuisku/core/utils/html_decoder.dart';
import 'package:kuisku/core/utils/score_helper.dart';
import 'package:kuisku/core/utils/validators.dart';
import 'package:kuisku/models/flashcard_deck.dart';
import 'package:kuisku/models/flashcard_item.dart';
import 'package:kuisku/models/quiz_history.dart';
import 'package:kuisku/models/quiz_question.dart';
import 'package:kuisku/models/trivia_category.dart';
import 'package:kuisku/providers/auth_provider.dart';
import 'package:kuisku/providers/history_provider.dart';
import 'package:kuisku/screens/auth/login_screen.dart';
import 'package:kuisku/screens/auth/register_screen.dart';
import 'package:kuisku/screens/decks/deck_form_screen.dart';
import 'package:kuisku/screens/history/history_screen.dart';
import 'package:kuisku/services/auth_service.dart';
import 'package:kuisku/services/firestore_service.dart';
import 'package:kuisku/services/local_db_service.dart';
import 'package:kuisku/services/preferences_service.dart';
import 'package:kuisku/services/translation_service.dart';
import 'package:provider/provider.dart';

void main() {
  group('Core Utilities', () {
    test('Validators memeriksa nama, email, dan kata sandi dengan tepat', () {
      expect(Validators.validateName(''), isNotNull);
      expect(Validators.validateName('Akram'), isNull);
      expect(Validators.validateEmail('bukan-email'), isNotNull);
      expect(Validators.validateEmail('akram@uny.ac.id'), isNull);
      expect(Validators.validatePassword('12345'), isNotNull);
      expect(Validators.validatePassword('123456'), isNull);
      expect(Validators.validateConfirmPassword('123456', '654321'), isNotNull);
      expect(Validators.validateConfirmPassword('123456', '123456'), isNull);
    });

    test('ScoreHelper menghitung skor dan predikat dengan akurat', () {
      expect(ScoreHelper.calculateScore(8, 10), 80);
      expect(ScoreHelper.calculateScore(0, 0), 0);
      expect(ScoreHelper.getGradeLabel(95), 'Sempurna');
      expect(ScoreHelper.getGradeLabel(80), 'Sangat Baik');
      expect(ScoreHelper.getGradeLabel(65), 'Baik');
      expect(ScoreHelper.getGradeLabel(45), 'Cukup');
      expect(ScoreHelper.getGradeLabel(20), 'Perlu Latihan');
      expect(ScoreHelper.difficultyLabel('medium'), 'Sedang');
    });

    test('HtmlDecoder mendekode url3986 dan HTML entities', () {
      expect(
        HtmlDecoder.decodeApiText('What%20is%20Flutter%3F'),
        'What is Flutter?',
      );
      expect(
        HtmlDecoder.decodeApiText('Tom &amp; Jerry&#039;s &quot;Show&quot;'),
        'Tom & Jerry\'s "Show"',
      );
    });
  });

  group('Data Models', () {
    test('QuizQuestion.fromOpenTdbJson memparsing soal dan opsi jawaban', () {
      final question = QuizQuestion.fromOpenTdbJson({
        'category': 'Science%3A%20Computers',
        'difficulty': 'easy',
        'question': 'What%20does%20CPU%20stand%20for%3F',
        'correct_answer': 'Central%20Processing%20Unit',
        'incorrect_answers': [
          'Central%20Process%20Unit',
          'Computer%20Personal%20Unit',
          'Central%20Processor%20Unit',
        ],
      }, index: 0);

      expect(question.category, 'Science: Computers');
      expect(question.question, 'What does CPU stand for?');
      expect(question.correctAnswer, 'Central Processing Unit');
      expect(question.options.length, 4);
      expect(question.options, contains('Central Processing Unit'));
    });

    test('QuizQuestion.generateFromFlashcards membentuk soal dari kartu', () {
      final now = DateTime(2026, 12, 8);
      final cards = List.generate(
        4,
        (i) => FlashcardItem(
          id: 'c$i',
          deckId: 'd1',
          question: 'Pertanyaan $i',
          answer: 'Jawaban $i',
          createdAt: now,
          updatedAt: now,
        ),
      );

      final questions = QuizQuestion.generateFromFlashcards(
        cards,
        category: 'Pemrograman',
      );

      expect(questions.length, 4);
      for (final q in questions) {
        expect(q.options.length, 4);
        expect(q.options, contains(q.correctAnswer));
      }
    });

    test('QuizQuestion memakai wrongAnswers kustom hingga 4 opsi A-D', () {
      final now = DateTime(2026, 12, 8);
      final card = FlashcardItem(
        id: 'c_single',
        deckId: 'd1',
        question: 'Apa bahasa pemrograman utama Flutter?',
        answer: 'Dart',
        wrongAnswers: const ['Kotlin', 'Swift', 'Java'],
        createdAt: now,
        updatedAt: now,
      );

      final restored = FlashcardItem.fromSqlite(card.toSqlite());
      expect(restored.wrongAnswers, ['Kotlin', 'Swift', 'Java']);

      final questions = QuizQuestion.generateFromFlashcards([
        restored,
      ], category: 'Pemrograman');
      expect(questions.single.options.length, 4);
      expect(
        questions.single.options,
        containsAll(['Dart', 'Kotlin', 'Swift', 'Java']),
      );
    });

    test('FlashcardDeck dan QuizHistory mendukung round-trip SQLite', () {
      final now = DateTime(2026, 12, 8, 12, 30);
      final targetDate = DateTime(2026, 12, 20);
      final deck = FlashcardDeck(
        id: 'deck_1',
        userId: 'user_1',
        title: 'Dasar Dart',
        description: 'Ringkasan null safety',
        category: 'Pemrograman',
        level: 'Menengah',
        targetDate: targetDate,
        colorHex: '#007AFF',
        iconName: 'code',
        cardCount: 10,
        masteredCount: 6,
        createdAt: now,
        updatedAt: now,
      );

      final restoredDeck = FlashcardDeck.fromSqlite(deck.toSqlite());
      expect(restoredDeck.title, deck.title);
      expect(restoredDeck.level, 'Menengah');
      expect(restoredDeck.targetDate, targetDate);
      expect(restoredDeck.masteryProgress, closeTo(0.6, 0.001));

      final history = QuizHistory(
        id: 'hist_1',
        userId: 'user_1',
        title: 'Trivia Science',
        sourceType: 'trivia',
        category: 'Science',
        difficulty: 'medium',
        totalQuestions: 10,
        correctAnswers: 8,
        score: 80,
        durationSeconds: 95,
        completedAt: now,
      );

      final restoredHistory = QuizHistory.fromSqlite(history.toSqlite());
      expect(restoredHistory.score, 80);
      expect(restoredHistory.isTrivia, isTrue);
    });

    test(
      'TriviaCategory dan TranslationService mendukung Bahasa Indonesia',
      () {
        final cat = TriviaCategory.fromJson({
          'id': 18,
          'name': 'Science: Computers',
        });
        expect(cat.displayName(indonesian: true), 'Komputer');
        expect(cat.displayName(indonesian: false), 'Computers');

        final parsed = TranslationService.parsePrimaryResponse(
          '[[["Apa itu CPU?","What is CPU?",null,null,10]]]',
        );
        expect(parsed, 'Apa itu CPU?');
      },
    );
  });

  group('UI Widget Smoke Tests', () {
    testWidgets('LoginScreen merender form dan memvalidasi input kosong', (
      tester,
    ) async {
      final authProvider = AuthProvider(
        authService: AuthService(
          firestoreService: FirestoreService(),
          preferencesService: PreferencesService(),
        ),
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<AuthProvider>.value(
          value: authProvider,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const LoginScreen(),
          ),
        ),
      );

      expect(find.text('Selamat Datang'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);

      await tester.tap(find.text('Masuk'));
      await tester.pump();

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
    });

    testWidgets(
      'DeckFormScreen dan RegisterScreen merender komponen Job 7 tanpa overflow',
      (tester) async {
        final authProvider = AuthProvider(
          authService: AuthService(
            firestoreService: FirestoreService(),
            preferencesService: PreferencesService(),
          ),
        );

        await tester.pumpWidget(
          ChangeNotifierProvider<AuthProvider>.value(
            value: authProvider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const DeckFormScreen(),
            ),
          ),
        );

        expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
        expect(find.byType(RadioGroup<String>), findsOneWidget);
        expect(find.text('Target Tanggal Belajar (Opsional)'), findsOneWidget);

        await tester.pumpWidget(
          ChangeNotifierProvider<AuthProvider>.value(
            value: authProvider,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const RegisterScreen(),
            ),
          ),
        );

        expect(find.byType(CheckboxListTile), findsOneWidget);
      },
    );

    testWidgets(
      'HistoryScreen empty filter dapat di-scroll penuh melewati NavigationBar',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final fakeHistory = _FakeHistoryProvider([
          QuizHistory(
            id: 'h1',
            userId: 'u1',
            title: 'Trivia Science',
            sourceType: 'trivia',
            category: 'Science',
            totalQuestions: 5,
            correctAnswers: 1,
            score: 20,
            durationSeconds: 30,
            completedAt: DateTime(2026, 12, 8),
          ),
        ]);
        fakeHistory.setFilter('deck');

        await tester.pumpWidget(
          ChangeNotifierProvider<HistoryProvider>.value(
            value: fakeHistory,
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: Scaffold(
                extendBody: true,
                body: HistoryScreen(onExploreTrivia: () {}),
                bottomNavigationBar: NavigationBar(
                  height: 68,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home),
                      label: 'Beranda',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.bar_chart),
                      label: 'Riwayat',
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
        await tester.pumpAndSettle();

        final buttonRect = tester.getRect(find.text('Tampilkan Semua'));
        final navRect = tester.getRect(find.byType(NavigationBar));
        expect(buttonRect.bottom, lessThan(navRect.top));
      },
    );
  });
}

class _FakeHistoryProvider extends HistoryProvider {
  _FakeHistoryProvider(this._seed)
    : super(
        localDbService: LocalDbService(),
        firestoreService: FirestoreService(),
      );

  final List<QuizHistory> _seed;

  @override
  List<QuizHistory> get histories => _seed;

  @override
  List<QuizHistory> get filteredHistories => selectedFilter == 'all'
      ? _seed
      : _seed.where((h) => h.sourceType == selectedFilter).toList();

  @override
  int get totalSessions => _seed.length;

  @override
  int get averageScore => _seed.isEmpty ? 0 : 20;

  @override
  int get bestScore => _seed.isEmpty ? 0 : 20;

  @override
  List<QuizHistory> get recentSevenChronological => _seed;
}
