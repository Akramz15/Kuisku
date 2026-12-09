import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/score_helper.dart';
import '../../models/trivia_category.dart';
import '../../providers/settings_provider.dart';
import '../../services/trivia_api_service.dart';
import '../../widgets/apple_card.dart';
import '../../widgets/primary_button.dart';

class TriviaExploreScreen extends StatefulWidget {
  const TriviaExploreScreen({super.key});

  @override
  State<TriviaExploreScreen> createState() => _TriviaExploreScreenState();
}

class _TriviaExploreScreenState extends State<TriviaExploreScreen> {
  late Future<List<TriviaCategory>> _categoriesFuture;
  late int _selectedAmount;
  late String _selectedDifficulty;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>();
    _selectedAmount = settings.defaultQuizAmount;
    _selectedDifficulty = settings.defaultDifficulty;
    _categoriesFuture = context.read<TriviaApiService>().fetchCategories();
  }

  void _reloadCategories({bool forceRefresh = true}) {
    setState(() {
      _categoriesFuture = context.read<TriviaApiService>().fetchCategories(
        forceRefresh: forceRefresh,
      );
    });
  }

  void _startTrivia({TriviaCategory? category}) {
    final translateId = context
        .read<SettingsProvider>()
        .translateTriviaToIndonesian;
    Navigator.pushNamed(
      context,
      AppRoutes.quizPlay,
      arguments: QuizPlayArgs.trivia(
        amount: _selectedAmount,
        difficulty: _selectedDifficulty,
        category: category,
        translateToIndonesian: translateId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final hPadding = AppSpacing.pagePadding(screenWidth);
    final bottomClearance =
        MediaQuery.paddingOf(context).bottom + AppSpacing.xl;
    final gridColumns = screenWidth >= 640 ? 3 : 2;
    final primary = AppColors.primary(brightness);
    final settings = context.watch<SettingsProvider>();
    final isIndonesian = settings.translateTriviaToIndonesian;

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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Bank Soal Trivia',
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Muat Ulang Kategori',
                        onPressed: () => _reloadCategories(forceRefresh: true),
                        icon: const Icon(Icons.refresh_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surface(brightness),
                          side: BorderSide(
                            color: AppColors.divider(brightness),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppleCard(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pengaturan Kuis',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.sm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Jumlah Soal',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Wrap(
                              spacing: AppSpacing.xs,
                              children: AppStrings.quizAmountOptions.map((
                                amount,
                              ) {
                                final selected = _selectedAmount == amount;
                                return ChoiceChip(
                                  label: Text('$amount'),
                                  selected: selected,
                                  showCheckmark: false,
                                  onSelected: (_) {
                                    setState(() => _selectedAmount = amount);
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Tingkat Kesulitan',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: AppStrings.difficultyOptions.map((diff) {
                            final selected = _selectedDifficulty == diff;
                            return ChoiceChip(
                              label: Text(ScoreHelper.difficultyLabel(diff)),
                              selected: selected,
                              showCheckmark: false,
                              onSelected: (_) {
                                setState(() => _selectedDifficulty = diff);
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.sm,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Bahasa Soal',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            Wrap(
                              spacing: AppSpacing.xs,
                              children: [
                                ChoiceChip(
                                  label: const Text('Indonesia'),
                                  selected: isIndonesian,
                                  showCheckmark: false,
                                  onSelected: (_) {
                                    settings.setTranslateTriviaToIndonesian(
                                      true,
                                    );
                                  },
                                ),
                                ChoiceChip(
                                  label: const Text('English'),
                                  selected: !isIndonesian,
                                  showCheckmark: false,
                                  onSelected: (_) {
                                    settings.setTranslateTriviaToIndonesian(
                                      false,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        PrimaryButton(
                          label: 'Mulai Kuis Acak ($_selectedAmount Soal)',
                          icon: Icons.play_arrow_rounded,
                          onPressed: () => _startTrivia(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Pilih Kategori',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ),
          FutureBuilder<List<TriviaCategory>>(
            future: _categoriesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    hPadding,
                    0,
                    hPadding,
                    bottomClearance,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: gridColumns,
                      crossAxisSpacing: AppSpacing.md,
                      mainAxisSpacing: AppSpacing.md,
                      childAspectRatio: 1.35,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (_, _) => AppleCard(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.secondarySurface(brightness),
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              height: 14,
                              width: 96,
                              decoration: BoxDecoration(
                                color: AppColors.secondarySurface(brightness),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      childCount: 6,
                    ),
                  ),
                );
              }

              if (snapshot.hasError) {
                return SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    hPadding,
                    AppSpacing.md,
                    hPadding,
                    bottomClearance,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: AppleCard(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        children: [
                          Icon(
                            Icons.cloud_off_rounded,
                            size: 40,
                            color: AppColors.error(brightness),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Gagal Memuat Kategori',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          PrimaryButton(
                            label: 'Coba Lagi',
                            icon: Icons.refresh_rounded,
                            expanded: false,
                            onPressed: () =>
                                _reloadCategories(forceRefresh: true),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final categories = snapshot.data ?? const [];
              if (categories.isEmpty) {
                return SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    hPadding,
                    AppSpacing.md,
                    hPadding,
                    bottomClearance,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: AppleCard(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        children: [
                          const Text('Kategori trivia belum tersedia.'),
                          const SizedBox(height: AppSpacing.md),
                          PrimaryButton(
                            label: 'Muat Ulang',
                            expanded: false,
                            onPressed: () =>
                                _reloadCategories(forceRefresh: true),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  hPadding,
                  0,
                  hPadding,
                  bottomClearance,
                ),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: gridColumns,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                    childAspectRatio: screenWidth < 360 ? 1.15 : 1.28,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final category = categories[index];
                    final swatch = AppColors
                        .deckSwatches[index % AppColors.deckSwatches.length];
                    final icon = AppColors.iconByName(category.iconName);

                    return AppleCard(
                      onTap: () => _startTrivia(category: category),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: swatch.color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  icon,
                                  color: swatch.color,
                                  size: 20,
                                ),
                              ),
                              const Spacer(),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 13,
                                color: primary.withValues(alpha: 0.6),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            category.displayName(indonesian: isIndonesian),
                            style: Theme.of(context).textTheme.titleSmall,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  }, childCount: categories.length),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
