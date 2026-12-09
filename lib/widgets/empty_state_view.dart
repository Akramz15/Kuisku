import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_spacing.dart';
import 'primary_button.dart';

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.title,
    required this.subtitle,
    this.imageAsset,
    this.fallbackIcon = Icons.inbox_rounded,
    this.primaryLabel,
    this.onPrimaryTap,
    this.secondaryLabel,
    this.onSecondaryTap,
  });

  final String title;
  final String subtitle;
  final String? imageAsset;
  final IconData fallbackIcon;
  final String? primaryLabel;
  final VoidCallback? onPrimaryTap;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xxl,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (imageAsset != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                  child: Image.asset(
                    imageAsset!,
                    width: 148,
                    height: 148,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _AppleIconEmblem(
                      icon: fallbackIcon,
                      brightness: brightness,
                    ),
                  ),
                )
              else
                _AppleIconEmblem(icon: fallbackIcon, brightness: brightness),
              const SizedBox(height: AppSpacing.xl),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.textSecondary(brightness)),
              ),
              if (primaryLabel != null && onPrimaryTap != null) ...[
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(
                  label: primaryLabel!,
                  onPressed: onPrimaryTap,
                  expanded: false,
                ),
              ],
              if (secondaryLabel != null && onSecondaryTap != null) ...[
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: onSecondaryTap,
                  child: Text(secondaryLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AppleIconEmblem extends StatelessWidget {
  const _AppleIconEmblem({required this.icon, required this.brightness});

  final IconData icon;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final isDark = brightness == Brightness.dark;
    final primary = AppColors.primary(brightness);
    final secondary = AppColors.secondary(brightness);

    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  AppColors.surface(brightness),
                  AppColors.secondarySurface(brightness),
                ]
              : [Colors.white, primary.withValues(alpha: 0.08)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : primary.withValues(alpha: 0.14),
          width: 1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: primary.withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Center(
        child: ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [primary, secondary],
          ).createShader(bounds),
          child: Icon(icon, size: 36, color: Colors.white),
        ),
      ),
    );
  }
}
