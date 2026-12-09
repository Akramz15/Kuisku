import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/flashcard_deck.dart';
import '../../models/flashcard_item.dart';
import '../../providers/auth_provider.dart';
import '../../providers/deck_provider.dart';
import '../../widgets/apple_card.dart';
import '../../widgets/empty_state_view.dart';

class DeckDetailScreen extends StatefulWidget {
  const DeckDetailScreen({super.key, required this.deckId});

  final String deckId;

  @override
  State<DeckDetailScreen> createState() => _DeckDetailScreenState();
}

class _DeckDetailScreenState extends State<DeckDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().user?.uid;
      if (uid != null) {
        context.read<DeckProvider>().loadCards(uid, widget.deckId);
      }
    });
  }

  Future<void> _openCardForm({FlashcardItem? card}) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.cardForm,
      arguments: CardFormArgs(deckId: widget.deckId, existingCard: card),
    );
    if (!mounted) return;
    if (result is FlashcardItem) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            card == null
                ? 'Kartu baru berhasil ditambahkan.'
                : 'Kartu berhasil diperbarui.',
          ),
        ),
      );
    }
  }

  Future<void> _openEditDeck(FlashcardDeck deck) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.deckForm,
      arguments: deck,
    );
    if (!mounted) return;
    if (result is DeckFormResult) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Set kartu berhasil diperbarui.')),
      );
    }
  }

  Future<void> _confirmDeleteDeck(FlashcardDeck deck) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Set Kartu?'),
        content: Text(
          'Set "${deck.title}" beserta seluruh ${deck.cardCount} kartunya akan dihapus permanen.',
        ),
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

    if (confirmed != true || !mounted) return;
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return;
    await context.read<DeckProvider>().deleteDeck(uid, deck.id);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  Future<void> _confirmDeleteCard(FlashcardItem card) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kartu?'),
        content: const Text('Kartu yang dihapus tidak dapat dikembalikan.'),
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

    if (confirmed != true || !mounted) return;
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return;
    await context.read<DeckProvider>().deleteCard(
      userId: uid,
      deckId: card.deckId,
      cardId: card.id,
    );
  }

  Future<void> _startStudy() async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.flashcardStudy,
      arguments: StudyArgs(deckId: widget.deckId),
    );
    if (!mounted) return;
    if (result is StudySummary) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Sesi selesai: ${result.masteredInSession} dari ${result.reviewedCount} kartu dikuasai.',
          ),
        ),
      );
    }
  }

  void _startDeckQuiz(FlashcardDeck deck) {
    Navigator.pushNamed(
      context,
      AppRoutes.quizPlay,
      arguments: QuizPlayArgs.localDeck(deckId: deck.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final hPadding = AppSpacing.pagePadding(screenWidth);
    final deckProvider = context.watch<DeckProvider>();
    final deck = deckProvider.findDeckById(widget.deckId);

    if (deck == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Set')),
        body: const EmptyStateView(
          title: 'Set Tidak Ditemukan',
          subtitle: 'Set kartu ini mungkin sudah dihapus.',
        ),
      );
    }

    final cards = deckProvider.cardsForDeck(deck.id);
    final swatch = AppColors.swatchByHex(deck.colorHex);
    final iconData = AppColors.iconByName(deck.iconName);

    return Scaffold(
      appBar: AppBar(
        title: Text(deck.category),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'edit') {
                _openEditDeck(deck);
              } else if (value == 'delete') {
                _confirmDeleteDeck(deck);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 19),
                    SizedBox(width: 10),
                    Text('Ubah Set'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 19,
                      color: AppColors.error(brightness),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Hapus Set',
                      style: TextStyle(color: AppColors.error(brightness)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCardForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Kartu'),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                hPadding,
                AppSpacing.sm,
                hPadding,
                AppSpacing.lg,
              ),
              sliver: SliverToBoxAdapter(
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
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: swatch.color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  iconData,
                                  color: swatch.color,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      deck.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${cards.length} kartu • ${deck.masteredCount} dikuasai',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (deck.description.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              deck.description,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: swatch.color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusPill,
                                  ),
                                ),
                                child: Text(
                                  'Level: ${deck.level}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: swatch.color,
                                  ),
                                ),
                              ),
                              if (deck.targetDate != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondarySurface(
                                      brightness,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusPill,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.event_rounded,
                                        size: 13,
                                        color: AppColors.textSecondary(
                                          brightness,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Target ${DateFormatter.formatDate(deck.targetDate!)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: deck.masteryProgress,
                              minHeight: 7,
                              backgroundColor: AppColors.secondarySurface(
                                brightness,
                              ),
                              valueColor: AlwaysStoppedAnimation(swatch.color),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: cards.isEmpty ? null : _startStudy,
                                  icon: const Icon(
                                    Icons.flip_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Belajar'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: swatch.color,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: cards.isEmpty
                                      ? null
                                      : () => _startDeckQuiz(deck),
                                  icon: const Icon(
                                    Icons.quiz_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('Mulai Kuis'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Daftar Kartu (${cards.length})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
            if (cards.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 96),
                  child: EmptyStateView(
                    fallbackIcon: Icons.note_add_outlined,
                    title: 'Set Masih Kosong',
                    subtitle: 'Tambahkan pertanyaan dan jawaban agar Anda bisa mulai belajar flashcard maupun kuis.',
                    primaryLabel: 'Tambah Kartu Pertama',
                    onPrimaryTap: () => _openCardForm(),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(hPadding, 0, hPadding, 96),
                sliver: SliverList.separated(
                  itemCount: cards.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    return AppleCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      onTap: () => _openCardForm(card: card),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Kartu ${index + 1}',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: swatch.color,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              if (card.isMastered) ...[
                                const SizedBox(width: AppSpacing.sm),
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 15,
                                  color: AppColors.success(brightness),
                                ),
                              ],
                              const Spacer(),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () => _openCardForm(card: card),
                                icon: Icon(
                                  Icons.edit_outlined,
                                  size: 18,
                                  color: AppColors.textSecondary(brightness),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () => _confirmDeleteCard(card),
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: AppColors.error(brightness),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            card.question,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.secondarySurface(brightness),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusSm,
                              ),
                            ),
                            child: Text(
                              card.answer,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.textPrimary(brightness),
                                  ),
                            ),
                          ),
                          if (card.wrongAnswers.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              '${card.wrongAnswers.length + 1} pilihan kuis siap pakai',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.textTertiary(brightness),
                                  ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
