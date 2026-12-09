import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../models/flashcard_deck.dart';
import '../../models/flashcard_item.dart';
import '../../models/quiz_history.dart';
import '../../models/quiz_question.dart';
import '../../models/trivia_category.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/decks/card_form_screen.dart';
import '../../screens/decks/deck_detail_screen.dart';
import '../../screens/decks/deck_form_screen.dart';
import '../../screens/main/main_shell_screen.dart';
import '../../screens/quiz/quiz_play_screen.dart';
import '../../screens/quiz/quiz_result_screen.dart';
import '../../screens/settings/profile_settings_screen.dart';
import '../../screens/splash/auth_gate_screen.dart';
import '../../screens/study/flashcard_study_screen.dart';

class DeckDetailArgs {
  const DeckDetailArgs({required this.deckId});

  final String deckId;
}

class CardFormArgs {
  const CardFormArgs({required this.deckId, this.existingCard});

  final String deckId;
  final FlashcardItem? existingCard;
}

class StudyArgs {
  const StudyArgs({required this.deckId});

  final String deckId;
}

class DeckFormResult {
  const DeckFormResult({required this.deck, required this.isNew});

  final FlashcardDeck deck;
  final bool isNew;
}

class StudySummary {
  const StudySummary({
    required this.reviewedCount,
    required this.masteredInSession,
  });

  final int reviewedCount;
  final int masteredInSession;
}

class QuizPlayArgs {
  const QuizPlayArgs._({
    required this.isTrivia,
    this.deckId,
    this.amount = 10,
    this.difficulty = 'any',
    this.category,
    this.translateToIndonesian = true,
  });

  const QuizPlayArgs.localDeck({required String deckId})
    : this._(isTrivia: false, deckId: deckId);

  const QuizPlayArgs.trivia({
    required int amount,
    required String difficulty,
    TriviaCategory? category,
    bool translateToIndonesian = true,
  }) : this._(
         isTrivia: true,
         amount: amount,
         difficulty: difficulty,
         category: category,
         translateToIndonesian: translateToIndonesian,
       );

  final bool isTrivia;
  final String? deckId;
  final int amount;
  final String difficulty;
  final TriviaCategory? category;
  final bool translateToIndonesian;
}

class QuizResultArgs {
  const QuizResultArgs({
    required this.history,
    required this.questions,
    required this.selectedAnswers,
    required this.replayArgs,
  });

  final QuizHistory history;
  final List<QuizQuestion> questions;
  final Map<int, String> selectedAnswers;
  final QuizPlayArgs replayArgs;
}

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/main';
  static const String deckDetail = '/deck-detail';
  static const String deckForm = '/deck-form';
  static const String cardForm = '/card-form';
  static const String flashcardStudy = '/flashcard-study';
  static const String quizPlay = '/quiz-play';
  static const String quizResult = '/quiz-result';
  static const String settings = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return MaterialPageRoute(
          settings: routeSettings,
          builder: (_) => const AuthGateScreen(),
        );
      case login:
        return MaterialPageRoute(
          settings: routeSettings,
          builder: (_) => const LoginScreen(),
        );
      case register:
        return CupertinoPageRoute(
          settings: routeSettings,
          builder: (_) => const RegisterScreen(),
        );
      case main:
        final initialTab = routeSettings.arguments is int
            ? routeSettings.arguments as int
            : 0;
        return MaterialPageRoute(
          settings: routeSettings,
          builder: (_) => MainShellScreen(initialTabIndex: initialTab),
        );
      case deckDetail:
        final args = routeSettings.arguments as DeckDetailArgs;
        return CupertinoPageRoute(
          settings: routeSettings,
          builder: (_) => DeckDetailScreen(deckId: args.deckId),
        );
      case deckForm:
        final existing = routeSettings.arguments as FlashcardDeck?;
        return CupertinoPageRoute(
          settings: routeSettings,
          builder: (_) => DeckFormScreen(existingDeck: existing),
        );
      case cardForm:
        final args = routeSettings.arguments as CardFormArgs;
        return CupertinoPageRoute(
          settings: routeSettings,
          builder: (_) => CardFormScreen(
            deckId: args.deckId,
            existingCard: args.existingCard,
          ),
        );
      case flashcardStudy:
        final args = routeSettings.arguments as StudyArgs;
        return CupertinoPageRoute(
          settings: routeSettings,
          builder: (_) => FlashcardStudyScreen(deckId: args.deckId),
        );
      case quizPlay:
        final args = routeSettings.arguments as QuizPlayArgs;
        return CupertinoPageRoute(
          settings: routeSettings,
          builder: (_) => QuizPlayScreen(args: args),
        );
      case quizResult:
        final args = routeSettings.arguments as QuizResultArgs;
        return CupertinoPageRoute(
          settings: routeSettings,
          builder: (_) => QuizResultScreen(args: args),
        );
      case settings:
        return CupertinoPageRoute(
          settings: routeSettings,
          builder: (_) => const ProfileSettingsScreen(),
        );
      default:
        return MaterialPageRoute(
          settings: routeSettings,
          builder: (_) => const AuthGateScreen(),
        );
    }
  }
}
