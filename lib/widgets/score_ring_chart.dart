import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_spacing.dart';
import '../core/utils/score_helper.dart';
import '../models/quiz_history.dart';

class ScoreRingChart extends StatelessWidget {
  const ScoreRingChart({
    super.key,
    required this.score,
    this.size = 152,
    this.strokeWidth = 14,
  });

  final int score;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final activeColor = ScoreHelper.getScoreColor(score, brightness);
    final trackColor = AppColors.secondarySurface(brightness);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: score / 100),
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeOutCubic,
      builder: (context, progress, _) {
        final displayScore = (progress * 100).round();
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(size),
                painter: _RingPainter(
                  progress: progress,
                  activeColor: activeColor,
                  trackColor: trackColor,
                  strokeWidth: strokeWidth,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$displayScore',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      color: activeColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    ScoreHelper.getGradeLabel(score),
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress.clamp(0.0, 1.0),
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

class MiniScoreTrendChart extends StatefulWidget {
  const MiniScoreTrendChart({super.key, required this.sessions});

  final List<QuizHistory> sessions;

  @override
  State<MiniScoreTrendChart> createState() => _MiniScoreTrendChartState();
}

class _MiniScoreTrendChartState extends State<MiniScoreTrendChart> {
  static const int _slotCount = 7;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.sessions.isEmpty ? 0 : widget.sessions.length - 1;
  }

  @override
  void didUpdateWidget(covariant MiniScoreTrendChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sessions.length != oldWidget.sessions.length ||
        _selectedIndex >= widget.sessions.length) {
      _selectedIndex = widget.sessions.isEmpty ? 0 : widget.sessions.length - 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    if (widget.sessions.isEmpty) {
      return const SizedBox.shrink();
    }

    final selectedSession = widget.sessions[_selectedIndex];
    final selectedColor = ScoreHelper.getScoreColor(
      selectedSession.score,
      brightness,
    );
    final dividerColor = AppColors.divider(brightness);
    final ghostTrackColor = isDark
        ? AppColors.secondarySurface(brightness).withValues(alpha: 0.55)
        : AppColors.secondarySurface(brightness).withValues(alpha: 0.85);
    final axisStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontSize: 10,
      color: AppColors.textTertiary(brightness),
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tren 7 Sesi Terakhir',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${selectedSession.title} • ${selectedSession.correctAnswers}/${selectedSession.totalQuestions} benar',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.textSecondary(brightness)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: selectedColor.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              ),
              child: Text(
                'S${_selectedIndex + 1} · ${selectedSession.score}/100',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selectedColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          height: 148,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 26,
                child: Padding(
                  padding: const EdgeInsets.only(top: 18, bottom: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('100', style: axisStyle),
                      Text('50', style: axisStyle),
                      Text('0', style: axisStyle),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      top: 22,
                      bottom: 28,
                      child: CustomPaint(
                        painter: _DashedGridPainter(color: dividerColor),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(_slotCount, (index) {
                        final hasData = index < widget.sessions.length;
                        final session = hasData ? widget.sessions[index] : null;
                        final isSelected = hasData && index == _selectedIndex;
                        final barColor = session != null
                            ? ScoreHelper.getScoreColor(
                                session.score,
                                brightness,
                              )
                            : Colors.transparent;
                        final targetFactor = session != null
                            ? (session.score / 100).clamp(0.08, 1.0)
                            : 0.0;

                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: hasData
                                ? () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _selectedIndex = index);
                                  }
                                : null,
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 18,
                                  child: Center(
                                    child: hasData
                                        ? Text(
                                            '${session!.score}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: isSelected
                                                  ? barColor
                                                  : AppColors.textSecondary(
                                                      brightness,
                                                    ),
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Expanded(
                                  child: Center(
                                    child: Container(
                                      width: 22,
                                      decoration: BoxDecoration(
                                        color: ghostTrackColor,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      alignment: Alignment.bottomCenter,
                                      child: hasData
                                          ? TweenAnimationBuilder<double>(
                                              tween: Tween(
                                                begin: 0,
                                                end: targetFactor,
                                              ),
                                              duration: const Duration(
                                                milliseconds: 520,
                                              ),
                                              curve: Curves.easeOutCubic,
                                              builder: (context, value, _) {
                                                return FractionallySizedBox(
                                                  heightFactor: value,
                                                  widthFactor: 1,
                                                  child: AnimatedContainer(
                                                    duration: const Duration(
                                                      milliseconds: 200,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      gradient: LinearGradient(
                                                        begin:
                                                            Alignment.topCenter,
                                                        end: Alignment
                                                            .bottomCenter,
                                                        colors: [
                                                          isSelected
                                                              ? barColor
                                                              : barColor
                                                                    .withValues(
                                                                      alpha:
                                                                          0.78,
                                                                    ),
                                                          barColor.withValues(
                                                            alpha: isSelected
                                                                ? 0.84
                                                                : 0.62,
                                                          ),
                                                        ],
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                      boxShadow:
                                                          isSelected && !isDark
                                                          ? [
                                                              BoxShadow(
                                                                color: barColor
                                                                    .withValues(
                                                                      alpha:
                                                                          0.28,
                                                                    ),
                                                                blurRadius: 10,
                                                                offset:
                                                                    const Offset(
                                                                      0,
                                                                      4,
                                                                    ),
                                                              ),
                                                            ]
                                                          : null,
                                                    ),
                                                  ),
                                                );
                                              },
                                            )
                                          : null,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? barColor.withValues(alpha: 0.14)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'S${index + 1}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? barColor
                                          : hasData
                                          ? AppColors.textSecondary(brightness)
                                          : AppColors.textTertiary(brightness)
                                                .withValues(alpha: 0.55),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashedGridPainter extends CustomPainter {
  const _DashedGridPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..strokeWidth = 0.8;

    for (final y in [0.0, size.height / 2, size.height]) {
      var x = 0.0;
      const dashWidth = 4.0;
      const dashGap = 4.0;
      while (x < size.width) {
        final end = (x + dashWidth).clamp(0.0, size.width);
        canvas.drawLine(Offset(x, y), Offset(end, y), paint);
        x += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedGridPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
