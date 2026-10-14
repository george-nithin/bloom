import 'package:flutter/material.dart';
import 'dart:math';

import '../../../../theme/bloom_theme.dart';
import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';

class NutritionSection extends StatelessWidget {
  final String text;
  const NutritionSection({Key? key, required this.text}) : super(key: key);

  List<String> _splitSentences(String text) {
    return text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final points = _splitSentences(text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. MACRO TRACKER MOCKUP
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Goal',
                        style: AppTextStyles.sf(
                          fontSize: 14,
                          color: const Color(0xFF6B7280),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '2537 cal',
                        style: AppTextStyles.sf(
                          fontSize: 14,
                          color: const Color(0xFFFF5252),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Edit',
                          style: AppTextStyles.sf(
                            fontSize: 13,
                            color: const Color(0xFF111827),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.edit, size: 14, color: Color(0xFF111827)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              
              // Calorie Ring
              SizedBox(
                height: 160,
                width: 160,
                child: CustomPaint(
                  painter: _RingPainter(
                    progress: (2537 - 1857) / 2537,
                    ringColor: const Color(0xFFFF5252),
                    backgroundColor: const Color(0xFFF3F4F6),
                    strokeWidth: 12,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '1857',
                          style: AppTextStyles.sf(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF111827),
                            letterSpacing: -1,
                          ),
                        ),
                        Text(
                          'calories left',
                          style: AppTextStyles.sf(
                            fontSize: 14,
                            color: const Color(0xFF6B7280),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Macro Cards
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _MacroCard(
                    title: 'Carbs',
                    titleColor: const Color(0xFFF59E0B),
                    consumed: 97,
                    total: 237,
                    unit: 'g',
                  ),
                  _MacroCard(
                    title: 'Protein',
                    titleColor: const Color(0xFFFF5252),
                    consumed: 40,
                    total: 93,
                    unit: 'g',
                  ),
                  _MacroCard(
                    title: 'Fat',
                    titleColor: const Color(0xFF3B82F6),
                    consumed: 43,
                    total: 63,
                    unit: 'g',
                  ),
                  _MacroCard(
                    title: 'Fibre',
                    titleColor: const Color(0xFF10B981),
                    consumed: 43,
                    total: 63,
                    unit: 'g',
                  ),
                ],
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),

        // 2. ACTUAL NUTRITION DATA (from database)
        SectionCard(
          title: 'Nutrition Tips',
          color: const Color(0xFF6BCB9B),
          emoji: '🥗',
          pattern: PatternType.dots,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: points.map((point) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF6BCB9B).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF6BCB9B).withOpacity(0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.eco_rounded, color: Color(0xFF6BCB9B), size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        point,
                        style: AppTextStyles.sf(
                          fontSize: 14.5,
                          height: 1.5,
                          color: const Color(0xFF2D1B14),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _MacroCard extends StatelessWidget {
  final String title;
  final Color titleColor;
  final double consumed;
  final double total;
  final String unit;

  const _MacroCard({
    required this.title,
    required this.titleColor,
    required this.consumed,
    required this.total,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    double progress = total > 0 ? consumed / total : 0;
    double left = total - consumed;

    return Container(
      width: (MediaQuery.of(context).size.width - 48 - 30) / 4, // 4 items, padding 24*2, gap 10*3
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: AppTextStyles.sf(
              fontSize: 12,
              color: titleColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 50,
            width: 50,
            child: CustomPaint(
              painter: _RingPainter(
                progress: progress,
                ringColor: titleColor,
                backgroundColor: const Color(0xFFF3F4F6),
                strokeWidth: 5,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${consumed.toInt()}',
                      style: AppTextStyles.sf(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF111827),
                        height: 1.0,
                      ),
                    ),
                    Text(
                      '/${total.toInt()}$unit',
                      style: AppTextStyles.sf(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6B7280),
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${left.toInt()}$unit left',
            style: AppTextStyles.sf(
              fontSize: 11,
              color: const Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color ringColor;
  final Color backgroundColor;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.ringColor,
    required this.backgroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final bgPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fgPaint = Paint()
      ..color = ringColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    final sweepAngle = 2 * pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2, // Start at top
      sweepAngle,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
           oldDelegate.ringColor != ringColor ||
           oldDelegate.backgroundColor != backgroundColor ||
           oldDelegate.strokeWidth != strokeWidth;
  }
}
