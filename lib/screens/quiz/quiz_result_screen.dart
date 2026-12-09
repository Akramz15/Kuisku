import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/auth_provider.dart';
import '../../providers/deck_provider.dart';
import '../../widgets/apple_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/score_ring_chart.dart';
import '../../widgets/stat_metric_card.dart';

class QuizResultScreen extends StatefulWidget {
  const QuizResultScreen({super.key, required this.args});

  final QuizResultArgs args;

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  bool _isImporting = false;
  bool _hasImported = false;

  Future<void> _importTriviaToDeck() async {
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null || _hasImported || _isImporting) return;

    setState(() => _isImporting = true);
    try {
      final deck = await context.read<DeckProvider>().importTriviaAsDeck(
        userId: uid,
        title: widget.args.history.title,
        questions: widget.args.questions,
      );
      if (!mounted) return;
      setState(() => _hasImported = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Berhasil disimpan ke set kartu "${deck.title}".'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final hPadding = AppSpacing.pagePadding(screenWidth);
    final history = widget.args.history;
    final questions = widget.args.questions;
    final answers = widget.args.selectedAnswers;
    final wrongCount = history.totalQuestions - history.correctAnswers;

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Kuis')),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.all(hPadding),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  AppleCard(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Column(
                      children: [
                        ScoreRingChart(score: history.score),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          history.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${history.correctAnswers} dari ${history.totalQuestions} jawaban benar',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: StatMetricCard(
                          label: 'Benar',
                          value: '${history.correctAnswers}',
                          icon: Icons.check_circle_rounded,
                          accentColor: AppColors.success(brightness),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: StatMetricCard(
                          label: 'Salah',
                          value: '$wrongCount',
                          icon: Icons.cancel_rounded,
                          accentColor: AppColors.error(brightness),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: StatMetricCard(
                          label: 'Durasi',
                          value: DateFormatter.formatDuration(
                            history.durationSeconds,
                          ),
                          icon: Icons.timer_rounded,
                          accentColor: AppColors.primary(brightness),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (history.isTrivia && questions.isNotEmpty) ...[
                    PrimaryButton(
                      label: _hasImported
                          ? 'Tersimpan di Set Kartu'
                          : 'Simpan Soal ke Set Kartu',
                      icon: _hasImported
                          ? Icons.check_rounded
                          : Icons.bookmark_add_outlined,
                      isTonal: true,
                      isLoading: _isImporting,
                      onPressed: _hasImported ? null : _importTriviaToDeck,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pushReplacementNamed(
                              context,
                              AppRoutes.quizPlay,
                              arguments: widget.args.replayArgs,
                            );
                          },
                          icon: const Icon(Icons.replay_rounded, size: 18),
                          label: const Text('Ulangi'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: PrimaryButton(
                          label: 'Selesai',
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    'Ulasan Jawaban',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...List.generate(questions.length, (index) {
                    final question = questions[index];
                    final chosen = answers[index] ?? '-';
                    final isCorrect = chosen == question.correctAnswer;
                    final badgeColor = isCorrect
                        ? AppColors.success(brightness)
                        : AppColors.error(brightness);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: AppleCard(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: badgeColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusPill,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isCorrect
                                            ? Icons.check_rounded
                                            : Icons.close_rounded,
                                        size: 13,
                                        color: badgeColor,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Soal ${index + 1}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: badgeColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              question.question,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'Jawaban Anda: $chosen',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: badgeColor),
                            ),
                            if (!isCorrect) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Jawaban Benar: ${question.correctAnswer}',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppColors.success(brightness),
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
