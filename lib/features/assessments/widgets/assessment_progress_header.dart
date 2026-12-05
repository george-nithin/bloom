// lib/features/assessments/widgets/assessment_progress_header.dart

import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';

class AssessmentProgressHeader extends StatelessWidget {
  final double progress;
  final int current;
  final int total;
  final VoidCallback? onBack;

  const AssessmentProgressHeader({
    Key? key,
    required this.progress,
    required this.current,
    required this.total,
    this.onBack,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : BloomColors.textDark;
    final bgColor = isDark ? const Color(0xFF1A1A2E) : Colors.white;
    final barBg = isDark ? const Color(0xFF2D2D44) : const Color(0xFFEDE8F5);

    return Container(
      color: bgColor,
      padding: const EdgeInsets.fromLTRB(8, 0, 20, 0),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (onBack != null)
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios_new_rounded,
                        size: 18, color: textColor),
                    onPressed: onBack,
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'PCOS Assessment',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: BloomColors.primary,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Question $current of $total',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white60 : BloomColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Stack(
                          children: [
                            Container(height: 5, color: barBg),
                            AnimatedFractionallySizedBox(
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOutCubic,
                              widthFactor: progress.clamp(0.0, 1.0),
                              child: Container(
                                height: 5,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      BloomColors.primary,
                                      BloomColors.secondary,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
