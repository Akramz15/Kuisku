import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/routes/app_routes.dart';
import '../../models/flashcard_item.dart';
import '../../providers/auth_provider.dart';
import '../../providers/deck_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/apple_card.dart';
import '../../widgets/flashcard_flip_card.dart';
import '../../widgets/primary_button.dart';

class FlashcardStudyScreen extends StatefulWidget {
  const FlashcardStudyScreen({super.key, required this.deckId});

  final String deckId;

  @override
  State<FlashcardStudyScreen> createState() => _FlashcardStudyScreenState();
}

class _FlashcardStudyScreenState extends State<FlashcardStudyScreen> {
  late List<FlashcardItem> _sessionCards;
  int _currentIndex = 0;
  bool _isFlipped = false;
  bool _showHint = false;
  bool _isFinished = false;
  int _masteredInSession = 0;

  @override
  void initState() {
    super.initState();
    final deckProvider = context.read<DeckProvider>();
    final settings = context.read<SettingsProvider>();
    _sessionCards = List<FlashcardItem>.from(
      deckProvider.cardsForDeck(widget.deckId),
    );
    if (settings.autoShuffleCards) {
      _sessionCards.shuffle();
    }
  }

  void _triggerHaptic() {
    if (context.read<SettingsProvider>().enableHaptics) {
      HapticFeedback.lightImpact();
    }
  }

  void _shuffleRemaining() {
    if (_sessionCards.length <= 1) return;
    _triggerHaptic();
    setState(() {
      _sessionCards.shuffle();
      _currentIndex = 0;
      _isFlipped = false;
      _showHint = false;
      _isFinished = false;
      _masteredInSession = 0;
    });
  }

  Future<void> _evaluateCurrent(bool mastered) async {
    _triggerHaptic();
    final uid = context.read<AuthProvider>().user?.uid;
    final currentCard = _sessionCards[_currentIndex];

    if (uid != null) {
      await context.read<DeckProvider>().setCardMastered(
        userId: uid,
        card: currentCard,
        isMastered: mastered,
      );
    }

    _sessionCards[_currentIndex] = currentCard.copyWith(isMastered: mastered);
    if (mastered) {
      _masteredInSession++;
    }

    if (!mounted) return;
    if (_currentIndex + 1 < _sessionCards.length) {
      setState(() {
        _currentIndex++;
        _isFlipped = false;
        _showHint = false;
      });
    } else {
      setState(() => _isFinished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final hPadding = AppSpacing.pagePadding(screenWidth);
    final deck = context.watch<DeckProvider>().findDeckById(widget.deckId);
    final accentColor = deck != null
        ? AppColors.swatchByHex(deck.colorHex).color
        : AppColors.primary(brightness);

    return Scaffold(
      appBar: AppBar(
        title: Text(deck?.title ?? 'Belajar Flashcard'),
        actions: [
          if (!_isFinished && _sessionCards.length > 1)
            IconButton(
              tooltip: 'Acak Kartu',
              onPressed: _shuffleRemaining,
              icon: const Icon(Icons.shuffle_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: _sessionCards.isEmpty
            ? const Center(child: Text('Tidak ada kartu untuk dipelajari.'))
            : _isFinished
            ? Padding(
                padding: EdgeInsets.all(hPadding),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: AppleCard(
                      padding: const EdgeInsets.all(AppSpacing.xxl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: AppColors.success(brightness)
                                  .withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_rounded,
                              size: 36,
                              color: AppColors.success(brightness),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Sesi Belajar Selesai',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Anda menandai $_masteredInSession dari ${_sessionCards.length} kartu sebagai sudah dipahami.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          PrimaryButton(
                            label: 'Selesai',
                            onPressed: () {
                              Navigator.pop(
                                context,
                                StudySummary(
                                  reviewedCount: _sessionCards.length,
                                  masteredInSession: _masteredInSession,
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextButton(
                            onPressed: _shuffleRemaining,
                            child: const Text('Ulangi dari Awal'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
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
                              value: (_currentIndex + 1) / _sessionCards.length,
                              minHeight: 7,
                              backgroundColor: AppColors.secondarySurface(
                                brightness,
                              ),
                              valueColor: AlwaysStoppedAnimation(accentColor),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Text(
                          '${_currentIndex + 1}/${_sessionCards.length}',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Expanded(
                      child: FlashcardFlipCard(
                        card: _sessionCards[_currentIndex],
                        accentColor: accentColor,
                        isFlipped: _isFlipped,
                        showHint: _showHint,
                        onFlip: () {
                          _triggerHaptic();
                          setState(() => _isFlipped = !_isFlipped);
                        },
                        onToggleHint: () {
                          _triggerHaptic();
                          setState(() => _showHint = true);
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _evaluateCurrent(false),
                            icon: const Icon(Icons.refresh_rounded, size: 19),
                            label: const Text('Perlu Diulang'),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.warning(brightness)
                                  .withValues(alpha: 0.14),
                              foregroundColor: AppColors.warning(brightness),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => _evaluateCurrent(true),
                            icon: const Icon(Icons.check_rounded, size: 19),
                            label: const Text('Sudah Paham'),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.success(brightness),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
