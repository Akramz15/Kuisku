import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/deck_provider.dart';
import '../../widgets/deck_card.dart';
import '../../widgets/empty_state_view.dart';

class DeckListScreen extends StatefulWidget {
  const DeckListScreen({super.key});

  @override
  State<DeckListScreen> createState() => _DeckListScreenState();
}

class _DeckListScreenState extends State<DeckListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateDeck() async {
    final result = await Navigator.pushNamed(context, AppRoutes.deckForm);
    if (!mounted) return;
    if (result is DeckFormResult) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Set "${result.deck.title}" berhasil disimpan.'),
        ),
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
    final gridColumns = screenWidth >= 640 ? 3 : 2;
    final deckProvider = context.watch<DeckProvider>();
    final auth = context.watch<AuthProvider>();
    final decks = deckProvider.filteredDecks;
    final categories = ['Semua', ...AppStrings.deckCategories];

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              hPadding,
              AppSpacing.lg,
              hPadding,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Set Kartu',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                    ),
                    IconButton(
                      tooltip: deckProvider.isGridView
                          ? 'Tampilan Daftar'
                          : 'Tampilan Grid',
                      onPressed: deckProvider.toggleViewMode,
                      icon: Icon(
                        deckProvider.isGridView
                            ? Icons.view_agenda_outlined
                            : Icons.grid_view_rounded,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.surface(brightness),
                        side: BorderSide(color: AppColors.divider(brightness)),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton.icon(
                      onPressed: _openCreateDeck,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Baru'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _searchController,
                  onChanged: deckProvider.setSearchQuery,
                  decoration: InputDecoration(
                    hintText: 'Cari set kartu atau kategori...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: deckProvider.searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              deckProvider.setSearchQuery('');
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: hPadding),
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = deckProvider.selectedCategory == category;
                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  showCheckmark: false,
                  onSelected: (_) => deckProvider.setSelectedCategory(category),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: deckProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : decks.isEmpty
                ? SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: bottomClearance),
                    child: EmptyStateView(
                      imageAsset: deckProvider.decks.isEmpty
                          ? AppStrings.emptyDecksAsset
                          : null,
                      fallbackIcon: CupertinoIcons.search,
                      title: deckProvider.decks.isEmpty
                          ? 'Belum Ada Set Kartu'
                          : 'Set Tidak Ditemukan',
                      subtitle: deckProvider.decks.isEmpty
                          ? 'Mulai buat set flashcard pertama Anda untuk berlatih dan mengikuti kuis.'
                          : 'Coba ubah kata kunci pencarian atau pilih kategori lain.',
                      primaryLabel: deckProvider.decks.isEmpty
                          ? 'Buat Set Pertama'
                          : 'Reset Filter',
                      onPrimaryTap: deckProvider.decks.isEmpty
                          ? _openCreateDeck
                          : () {
                              _searchController.clear();
                              deckProvider.setSearchQuery('');
                              deckProvider.setSelectedCategory('Semua');
                            },
                      secondaryLabel: deckProvider.decks.isEmpty
                          ? 'Tambahkan Set Contoh Flutter'
                          : null,
                      onSecondaryTap: deckProvider.decks.isEmpty
                          ? () async {
                              final uid = auth.user?.uid;
                              if (uid == null) return;
                              await deckProvider.createStarterDeck(uid);
                            }
                          : null,
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () async {
                      final uid = auth.user?.uid;
                      if (uid != null) {
                        await deckProvider.loadForUser(uid);
                      }
                    },
                    child: deckProvider.isGridView
                        ? GridView.builder(
                            padding: EdgeInsets.fromLTRB(
                              hPadding,
                              AppSpacing.xs,
                              hPadding,
                              bottomClearance,
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: gridColumns,
                                  crossAxisSpacing: AppSpacing.md,
                                  mainAxisSpacing: AppSpacing.md,
                                  childAspectRatio: screenWidth < 360
                                      ? 0.84
                                      : 0.92,
                                ),
                            itemCount: decks.length,
                            itemBuilder: (context, index) {
                              final deck = decks[index];
                              return DeckCard(
                                deck: deck,
                                isGrid: true,
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.deckDetail,
                                    arguments: DeckDetailArgs(deckId: deck.id),
                                  );
                                },
                              );
                            },
                          )
                        : ListView.separated(
                            padding: EdgeInsets.fromLTRB(
                              hPadding,
                              AppSpacing.xs,
                              hPadding,
                              bottomClearance,
                            ),
                            itemCount: decks.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.md),
                            itemBuilder: (context, index) {
                              final deck = decks[index];
                              return DeckCard(
                                deck: deck,
                                isGrid: false,
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.deckDetail,
                                    arguments: DeckDetailArgs(deckId: deck.id),
                                  );
                                },
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}
