import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/deck_provider.dart';
import '../../providers/history_provider.dart';
import '../../widgets/apple_card.dart';
import '../../widgets/deck_card.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stat_metric_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSwitchTab});

  final ValueChanged<int> onSwitchTab;

  Future<void> _openCreateDeck(BuildContext context) async {
    final result = await Navigator.pushNamed(context, AppRoutes.deckForm);
    if (!context.mounted) return;
    if (result is DeckFormResult) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Set "${result.deck.title}" berhasil dibuat.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final hPadding = AppSpacing.pagePadding(screenWidth);
    final bottomClearance =
        MediaQuery.paddingOf(context).bottom + AppSpacing.xl;
    final auth = context.watch<AuthProvider>();
    final deckProvider = context.watch<DeckProvider>();
    final historyProvider = context.watch<HistoryProvider>();
    final user = auth.user;
    final recentDecks = deckProvider.decks.take(4).toList();

    final primary = AppColors.primary(brightness);
    final secondary = AppColors.secondary(brightness);
    final firstName = (user?.displayName.trim().split(' ').first) ?? 'Pelajar';

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () async {
          final uid = user?.uid;
          if (uid == null) return;
          await Future.wait([
            deckProvider.loadForUser(uid),
            historyProvider.loadForUser(uid),
          ]);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                hPadding,
                AppSpacing.lg,
                hPadding,
                bottomClearance,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, $firstName',
                              style: Theme.of(context).textTheme.headlineMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Siap melatih ingatan hari ini?',
                              style: Theme.of(context).textTheme.bodyMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      InkWell(
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.settings),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 42,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [primary, secondary],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            user?.initials ?? 'K',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _HeroProgressCard(
                    totalDecks: deckProvider.decks.length,
                    totalMastered: deckProvider.totalMastered,
                    totalCards: deckProvider.totalCards,
                    onCreateDeck: () => _openCreateDeck(context),
                    onExploreTrivia: () => onSwitchTab(2),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: StatMetricCard(
                          label: 'Set Kartu',
                          value: '${deckProvider.decks.length}',
                          icon: Icons.style_rounded,
                          accentColor: primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: StatMetricCard(
                          label: 'Dikuasai',
                          value:
                              '${deckProvider.totalMastered}/${deckProvider.totalCards}',
                          icon: Icons.check_circle_rounded,
                          accentColor: AppColors.success(brightness),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: StatMetricCard(
                          label: 'Rata-rata',
                          value: historyProvider.totalSessions == 0
                              ? '—'
                              : '${historyProvider.averageScore}',
                          icon: Icons.bolt_rounded,
                          accentColor: AppColors.warning(brightness),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  SectionHeader(
                    title: 'Set Kartu Terbaru',
                    actionLabel: 'Lihat Semua',
                    onActionTap: () => onSwitchTab(1),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (recentDecks.isEmpty)
                    AppleCard(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Belum ada set flashcard',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Buat set kartu buatan sendiri atau coba set contoh Dasar Flutter.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton(
                                  onPressed: () => _openCreateDeck(context),
                                  child: const Text('Buat Set'),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () async {
                                    final uid = user?.uid;
                                    if (uid == null) return;
                                    await deckProvider.createStarterDeck(uid);
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Set contoh Dasar Flutter berhasil ditambahkan.',
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text('Set Contoh'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  else
                    SizedBox(
                      height: 186,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: recentDecks.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final deck = recentDecks[index];
                          return SizedBox(
                            width: 196,
                            child: DeckCard(
                              deck: deck,
                              isGrid: true,
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.deckDetail,
                                  arguments: DeckDetailArgs(deckId: deck.id),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xxl),
                  SectionHeader(
                    title: 'Latihan Cepat',
                    actionLabel: 'Bank Soal',
                    onActionTap: () => onSwitchTab(2),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppleCard(
                    onTap: () => onSwitchTab(2),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.info(brightness)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.public_rounded,
                            color: AppColors.info(brightness),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tantangan Trivia Publik',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Uji wawasan dengan ribuan soal dari REST API publik dan impor ke kartu belajar.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textTertiary(brightness),
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroProgressCard extends StatelessWidget {
  const _HeroProgressCard({
    required this.totalDecks,
    required this.totalMastered,
    required this.totalCards,
    required this.onCreateDeck,
    required this.onExploreTrivia,
  });

  final int totalDecks;
  final int totalMastered;
  final int totalCards;
  final VoidCallback onCreateDeck;
  final VoidCallback onExploreTrivia;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final progress = totalCards == 0 ? 0.0 : (totalMastered / totalCards);
    final percent = (progress * 100).round();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary(brightness),
            AppColors.secondary(brightness),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary(brightness).withValues(alpha: 0.22),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: const Text(
                  'PROGRES BELAJAR',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '$percent%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            totalDecks == 0
                ? 'Mulai bangun bank kartu belajar Anda'
                : '$totalMastered dari $totalCards kartu telah dikuasai',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.24),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onCreateDeck,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Set Baru'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryLight,
                    minimumSize: const Size(0, 44),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onExploreTrivia,
                  icon: const Icon(Icons.quiz_rounded, size: 18),
                  label: const Text('Kuis Trivia'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 44),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
