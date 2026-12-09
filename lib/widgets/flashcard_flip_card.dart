import 'dart:math';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_spacing.dart';
import '../models/flashcard_item.dart';

class FlashcardFlipCard extends StatefulWidget {
  const FlashcardFlipCard({
    super.key,
    required this.card,
    required this.accentColor,
    required this.isFlipped,
    required this.showHint,
    required this.onFlip,
    required this.onToggleHint,
  });

  final FlashcardItem card;
  final Color accentColor;
  final bool isFlipped;
  final bool showHint;
  final VoidCallback onFlip;
  final VoidCallback onToggleHint;

  @override
  State<FlashcardFlipCard> createState() => _FlashcardFlipCardState();
}

class _FlashcardFlipCardState extends State<FlashcardFlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: widget.isFlipped ? 1.0 : 0.0,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant FlashcardFlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.card.id != widget.card.id) {
      _controller.value = widget.isFlipped ? 1.0 : 0.0;
    } else if (oldWidget.isFlipped != widget.isFlipped) {
      if (widget.isFlipped) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onFlip,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, _) {
          final angle = _animation.value * pi;
          final showingBack = angle > pi / 2;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: showingBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(pi),
                    child: _CardFace(
                      label: 'JAWABAN',
                      content: widget.card.answer,
                      accentColor: widget.accentColor,
                      isBack: true,
                      isMastered: widget.card.isMastered,
                      hint: null,
                      showHint: false,
                      onToggleHint: null,
                    ),
                  )
                : _CardFace(
                    label: 'PERTANYAAN',
                    content: widget.card.question,
                    accentColor: widget.accentColor,
                    isBack: false,
                    isMastered: widget.card.isMastered,
                    hint: widget.card.hint,
                    showHint: widget.showHint,
                    onToggleHint: widget.onToggleHint,
                  ),
          );
        },
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({
    required this.label,
    required this.content,
    required this.accentColor,
    required this.isBack,
    required this.isMastered,
    required this.hint,
    required this.showHint,
    required this.onToggleHint,
  });

  final String label;
  final String content;
  final Color accentColor;
  final bool isBack;
  final bool isMastered;
  final String? hint;
  final bool showHint;
  final VoidCallback? onToggleHint;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final surface = AppColors.surface(brightness);
    final successColor = AppColors.success(brightness);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: isBack
            ? Color.alphaBlend(accentColor.withValues(alpha: 0.06), surface)
            : surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(
          color: isBack
              ? accentColor.withValues(alpha: 0.35)
              : AppColors.divider(brightness),
          width: isBack ? 1.4 : 1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.055),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: accentColor,
                  ),
                ),
              ),
              const Spacer(),
              if (isMastered)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: successColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 14,
                        color: successColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Paham',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: successColor,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Text(
                  content,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: isBack ? 20 : 23,
                    fontWeight: isBack ? FontWeight.w500 : FontWeight.w700,
                    height: 1.38,
                  ),
                ),
              ),
            ),
          ),
          if (!isBack && hint != null && hint!.isNotEmpty) ...[
            if (showHint)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.secondarySurface(brightness),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 16,
                      color: AppColors.warning(brightness),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        hint!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              )
            else
              TextButton.icon(
                onPressed: onToggleHint,
                icon: const Icon(Icons.lightbulb_outline_rounded, size: 17),
                label: const Text('Lihat Petunjuk'),
              ),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.touch_app_rounded,
                size: 15,
                color: AppColors.textTertiary(brightness),
              ),
              const SizedBox(width: 6),
              Text(
                isBack
                    ? 'Ketuk untuk kembali ke pertanyaan'
                    : 'Ketuk kartu untuk melihat jawaban',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.textTertiary(brightness)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
