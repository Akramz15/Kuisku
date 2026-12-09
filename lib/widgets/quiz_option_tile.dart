import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_spacing.dart';

enum QuizOptionState { idle, correct, wrong, dimmed }

class QuizOptionTile extends StatelessWidget {
  const QuizOptionTile({
    super.key,
    required this.prefix,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String prefix;
  final String text;
  final QuizOptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final surface = AppColors.surface(brightness);
    final success = AppColors.success(brightness);
    final error = AppColors.error(brightness);

    Color backgroundColor = surface;
    Color borderColor = AppColors.divider(brightness);
    Color badgeBg = AppColors.secondarySurface(brightness);
    Color badgeFg = AppColors.textPrimary(brightness);
    IconData? trailingIcon;
    Color? trailingColor;

    switch (state) {
      case QuizOptionState.idle:
        break;
      case QuizOptionState.correct:
        backgroundColor = Color.alphaBlend(
          success.withValues(alpha: 0.12),
          surface,
        );
        borderColor = success;
        badgeBg = success;
        badgeFg = Colors.white;
        trailingIcon = Icons.check_circle_rounded;
        trailingColor = success;
      case QuizOptionState.wrong:
        backgroundColor = Color.alphaBlend(
          error.withValues(alpha: 0.12),
          surface,
        );
        borderColor = error;
        badgeBg = error;
        badgeFg = Colors.white;
        trailingIcon = Icons.cancel_rounded;
        trailingColor = error;
      case QuizOptionState.dimmed:
        backgroundColor = surface.withValues(alpha: 0.65);
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: borderColor,
          width:
              state == QuizOptionState.correct || state == QuizOptionState.wrong
              ? 1.6
              : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: 14,
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    prefix,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: badgeFg,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: state == QuizOptionState.dimmed
                          ? AppColors.textSecondary(brightness)
                          : AppColors.textPrimary(brightness),
                      fontWeight: state == QuizOptionState.correct
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Icon(trailingIcon, color: trailingColor, size: 22),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
