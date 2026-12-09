import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/score_helper.dart';
import '../../models/quiz_history.dart';
import '../../providers/auth_provider.dart';
import '../../providers/history_provider.dart';
import '../../widgets/apple_card.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/score_ring_chart.dart';
import '../../widgets/stat_metric_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.onExploreTrivia});

  final VoidCallback onExploreTrivia;

  Future<void> _confirmDelete(BuildContext context, QuizHistory item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Riwayat?'),
        content: Text('Riwayat kuis "${item.title}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error(Theme.of(context).brightness),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return;
    await context.read<HistoryProvider>().deleteHistory(uid, item.id);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final hPadding = AppSpacing.pagePadding(screenWidth);
    final bottomClearance =
        MediaQuery.paddingOf(context).bottom + AppSpacing.xl;
    final historyProvider = context.watch<HistoryProvider>();
    final items = historyProvider.filteredHistories;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              hPadding,
              AppSpacing.lg,
              hPadding,
              AppSpacing.md,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Riwayat Belajar',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pantau skor dan perkembangan latihan kuis Anda',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (historyProvider.totalSessions > 0) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: StatMetricCard(
                            label: 'Total Sesi',
                            value: '${historyProvider.totalSessions}',
                            icon: Icons.fact_check_rounded,
                            accentColor: AppColors.primary(brightness),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: StatMetricCard(
                            label: 'Rata-rata',
                            value: '${historyProvider.averageScore}',
                            icon: Icons.insights_rounded,
                            accentColor: AppColors.secondary(brightness),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: StatMetricCard(
                            label: 'Tertinggi',
                            value: '${historyProvider.bestScore}',
                            icon: Icons.emoji_events_rounded,
                            accentColor: AppColors.success(brightness),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppleCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: MiniScoreTrendChart(
                        sessions: historyProvider.recentSevenChronological,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        ChoiceChip(
                          label: const Text('Semua'),
                          selected: historyProvider.selectedFilter == 'all',
                          showCheckmark: false,
                          onSelected: (_) => historyProvider.setFilter('all'),
                        ),
                        ChoiceChip(
                          label: const Text('Set Kartu'),
                          selected: historyProvider.selectedFilter == 'deck',
                          showCheckmark: false,
                          onSelected: (_) => historyProvider.setFilter('deck'),
                        ),
                        ChoiceChip(
                          label: const Text('Trivia'),
                          selected: historyProvider.selectedFilter == 'trivia',
                          showCheckmark: false,
                          onSelected: (_) =>
                              historyProvider.setFilter('trivia'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (historyProvider.isLoading)
            SliverFillRemaining(
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomClearance),
                child: const Center(child: CircularProgressIndicator()),
              ),
            )
          else if (items.isEmpty)
            historyProvider.totalSessions == 0
                ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: bottomClearance),
                      child: EmptyStateView(
                        fallbackIcon: CupertinoIcons.chart_bar_alt_fill,
                        title: 'Belum Ada Riwayat Kuis',
                        subtitle: 'Selesaikan kuis dari set kartu atau Bank Soal Trivia untuk melihat perkembangan skor Anda.',
                        primaryLabel: 'Coba Kuis Trivia',
                        onPrimaryTap: onExploreTrivia,
                      ),
                    ),
                  )
                : SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: bottomClearance),
                      child: EmptyStateView(
                        fallbackIcon: CupertinoIcons.tray,
                        title: 'Tidak Ada Riwayat di Filter Ini',
                        subtitle: 'Coba pilih kategori filter lain untuk melihat riwayat belajar Anda.',
                        primaryLabel: 'Tampilkan Semua',
                        onPrimaryTap: () => historyProvider.setFilter('all'),
                      ),
                    ),
                  )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                hPadding,
                0,
                hPadding,
                bottomClearance,
              ),
              sliver: SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final scoreColor = ScoreHelper.getScoreColor(
                    item.score,
                    brightness,
                  );
                  return AppleCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scoreColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            '${item.score}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: scoreColor,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: Theme.of(context).textTheme.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${item.correctAnswers}/${item.totalQuestions} benar • ${DateFormatter.formatDuration(item.durationSeconds)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          (item.isTrivia
                                                  ? AppColors.info(brightness)
                                                  : AppColors.primary(
                                                      brightness,
                                                    ))
                                              .withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusPill,
                                      ),
                                    ),
                                    child: Text(
                                      item.isTrivia
                                          ? 'Trivia API'
                                          : 'Set Kartu',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: item.isTrivia
                                            ? AppColors.info(brightness)
                                            : AppColors.primary(brightness),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      DateFormatter.formatRelative(
                                        item.completedAt,
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppColors.textTertiary(
                                              brightness,
                                            ),
                                          ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _confirmDelete(context, item),
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: AppColors.textTertiary(brightness),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
