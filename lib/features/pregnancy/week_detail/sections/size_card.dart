import 'package:flutter/material.dart';

import '../../../../models/pregnancy_week_detail.dart';
import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';


class SizeCard extends StatelessWidget {
  final int week;
  final PregnancyWeekDetail detail;
  final Color trimesterColor;
  final Color trimesterLight;
  const SizeCard({
    Key? key,
    required this.week,
    required this.detail,
    required this.trimesterColor,
    required this.trimesterLight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasSize = detail.babyLengthCm != null || detail.babyWeightG != null;
    if (detail.fruitSizeName == null && !hasSize)
      return const SizedBox.shrink();
    final progress = (week / 40).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [trimesterColor.withValues(alpha: 0.08), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: trimesterColor.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            height: 78,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(78, 78),
                  painter: GrowthRingPainter(progress, trimesterColor),
                ),
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: trimesterLight,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.4, end: 1.0),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) =>
                          Transform.scale(scale: value, child: child),
                      child: Text(
                        detail.fruitEmoji ?? '🍑',
                        style: const TextStyle(fontSize: 32),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your baby this week',
                  style: AppTextStyles.sf(
                    fontSize: 13,
                    color: BloomColors.textMuted,
                  ),
                ),
                if (detail.fruitSizeName != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Size of a ${detail.fruitSizeName}',
                    style: AppTextStyles.sf(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: BloomColors.textDark,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                if (detail.babyLengthCm != null || detail.babyWeightG != null)
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (detail.babyLengthCm != null)
                        _buildStatChip(
                          '📏 ${detail.babyLengthCm!.toStringAsFixed(1)} cm',
                          trimesterColor,
                        ),
                      if (detail.babyWeightG != null)
                        _buildStatChip(
                          '⚖️ ${detail.babyWeightG! < 1000 ? '${detail.babyWeightG!.toStringAsFixed(0)}g' : '${(detail.babyWeightG! / 1000).toStringAsFixed(2)}kg'}',
                          trimesterColor,
                        ),
                    ],
                  ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: trimesterLight,
                    valueColor: AlwaysStoppedAnimation(trimesterColor),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Week $week of 40 · ${((1 - progress) * 40).round()} weeks to go',
                  style: AppTextStyles.sf(
                    fontSize: 11,
                    color: BloomColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: AppTextStyles.sf(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
