import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/score_helper.dart';
import '../../providers/auth_provider.dart';
import '../../providers/deck_provider.dart';
import '../../providers/history_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/apple_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/quiz_option_tile.dart';

class QuizPlayScreen extends StatefulWidget {
  const QuizPlayScreen({super.key, required this.args});

  final QuizPlayArgs args;

  @override
  State<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends State<QuizPlayScreen> {
  static const List<String> _optionPrefixes = ['A', 'B', 'C', 'D'];
  Timer? _timer;
  bool _isFinishing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initQuiz());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _initQuiz() async {
    final quiz = context.read<QuizProvider>();
    final args = widget.args;

    if (args.isTrivia) {
      final loaded = await quiz.startTriviaQuiz(
        amount: args.amount,
        category: args.category,
        difficulty: args.difficulty,
        translateToIndonesian: args.translateToIndonesian,
      );
      if (loaded && mounted) {
        _startTimer();
      }
    } else {
      final deckProvider = context.read<DeckProvider>();
      final deck = deckProvider.findDeckById(args.deckId!);
      final cards = deckProvider.cardsForDeck(args.deckId!);
      if (deck != null) {
        quiz.startDeckQuiz(deck: deck, cards: cards);
        if (cards.isNotEmpty) {
          _startTimer();
        }
      }
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      context.read<QuizProvider>().incrementElapsedSeconds();
    });
  }

  void _onSelectOption(String option) {
    final quiz = context.read<QuizProvider>();
    if (quiz.hasAnsweredCurrent) return;
    if (context.read<SettingsProvider>().enableHaptics) {
      HapticFeedback.selectionClick();
    }
    quiz.selectOption(option);
  }

  Future<void> _onNextOrFinish() async {
    final quiz = context.read<QuizProvider>();
    if (!quiz.isLastQuestion) {
      quiz.advanceQuestion();
      return;
    }
    if (_isFinishing) return;

    _timer?.cancel();
    setState(() => _isFinishing = true);

    final uid = context.read<AuthProvider>().user?.uid ?? 'guest';
    final history = quiz.buildHistory(uid);
    final savedHistory = await context.read<HistoryProvider>().recordHistory(
      history,
    );

    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.quizResult,
      arguments: QuizResultArgs(
        history: savedHistory,
        questions: quiz.questions,
        selectedAnswers: quiz.selectedAnswers,
        replayArgs: widget.args,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final hPadding = AppSpacing.pagePadding(screenWidth);
    final quiz = context.watch<QuizProvider>();
    final settings = context.watch<SettingsProvider>();
    final primary = AppColors.primary(brightness);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          quiz.quizTitle.isEmpty ? 'Kuis' : quiz.quizTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (settings.enableQuizTimer &&
              !quiz.isLoading &&
              quiz.questions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.lg),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface(brightness),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 15,
                        color: AppColors.textSecondary(brightness),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormatter.formatTimerClock(quiz.elapsedSeconds),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary(brightness),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: quiz.isLoading
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: primary),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      widget.args.isTrivia && widget.args.translateToIndonesian
                          ? 'Menyiapkan & menerjemahkan soal...'
                          : 'Menyiapkan soal kuis...',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              )
            : quiz.errorMessage != null
            ? Center(
                child: Padding(
                  padding: EdgeInsets.all(hPadding),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: AppleCard(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.wifi_off_rounded,
                            size: 42,
                            color: AppColors.error(brightness),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Soal Tidak Dapat Dimuat',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            quiz.errorMessage!,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          PrimaryButton(
                            label: 'Coba Lagi',
                            icon: Icons.refresh_rounded,
                            onPressed: _initQuiz,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Kembali'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            : quiz.currentQuestion == null
            ? const Center(child: Text('Soal tidak ditemukan.'))
            : Padding(
                padding: EdgeInsets.fromLTRB(
                  hPadding,
                  AppSpacing.sm,
                  hPadding,
                  AppSpacing.xl,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value:
                                  (quiz.currentIndex + 1) /
                                  quiz.questions.length,
                              minHeight: 7,
                              backgroundColor: AppColors.secondarySurface(
                                brightness,
                              ),
                              valueColor: AlwaysStoppedAnimation(primary),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Text(
                          '${quiz.currentIndex + 1}/${quiz.questions.length}',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        child: SingleChildScrollView(
                          key: ValueKey(quiz.currentQuestion!.id),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppleCard(
                                padding: const EdgeInsets.all(AppSpacing.xl),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: primary.withValues(
                                                alpha: 0.12,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppSpacing.radiusPill,
                                                  ),
                                            ),
                                            child: Text(
                                              quiz.currentQuestion!.category,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: primary,
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (quiz.sourceType == 'trivia') ...[
                                          const SizedBox(width: AppSpacing.sm),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  ScoreHelper.difficultyColor(
                                                    quiz
                                                        .currentQuestion!
                                                        .difficulty,
                                                    brightness,
                                                  ).withValues(alpha: 0.12),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppSpacing.radiusPill,
                                                  ),
                                            ),
                                            child: Text(
                                              ScoreHelper.difficultyLabel(
                                                quiz
                                                    .currentQuestion!
                                                    .difficulty,
                                              ),
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color:
                                                    ScoreHelper.difficultyColor(
                                                      quiz
                                                          .currentQuestion!
                                                          .difficulty,
                                                      brightness,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                    Text(
                                      quiz.currentQuestion!.question,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(height: 1.38),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              ...List.generate(
                                quiz.currentQuestion!.options.length,
                                (index) {
                                  final option =
                                      quiz.currentQuestion!.options[index];
                                  final state = _optionState(
                                    option: option,
                                    correctAnswer:
                                        quiz.currentQuestion!.correctAnswer,
                                    selectedOption: quiz.currentSelectedOption,
                                  );

                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.md,
                                    ),
                                    child: QuizOptionTile(
                                      prefix: index < _optionPrefixes.length
                                          ? _optionPrefixes[index]
                                          : '${index + 1}',
                                      text: option,
                                      state: state,
                                      onTap: quiz.hasAnsweredCurrent
                                          ? null
                                          : () => _onSelectOption(option),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PrimaryButton(
                      label: quiz.isLastQuestion
                          ? 'Lihat Hasil Kuis'
                          : 'Pertanyaan Berikutnya',
                      isLoading: _isFinishing,
                      onPressed: quiz.hasAnsweredCurrent
                          ? _onNextOrFinish
                          : null,
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  QuizOptionState _optionState({
    required String option,
    required String correctAnswer,
    required String? selectedOption,
  }) {
    if (selectedOption == null) return QuizOptionState.idle;
    if (option == correctAnswer) return QuizOptionState.correct;
    if (option == selectedOption) return QuizOptionState.wrong;
    return QuizOptionState.dimmed;
  }
}
