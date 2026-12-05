import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../theme/bloom_theme.dart';
import '../theme/week_detail_theme.dart';

class NutritionSection extends StatelessWidget {
  final String text;
  final int week;

  const NutritionSection({
    super.key,
    required this.text,
    this.week = 16,
  });

  List<String> _splitTips(String raw) {
    final bulletPrefix = RegExp(r'^[\s•◦▪▫‣⁃\-\*–—●]+');
    return raw
        .split(RegExp(r'\n+|(?<=[.!?])\s+'))
        .map((s) => s.replaceFirst(bulletPrefix, '').trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  // Trimester-appropriate daily nutrition targets (reference guidance, not calorie counting).
  _DailyNutritionTargets _targetsForWeek(int w) {
    if (w <= 13) {
      return const _DailyNutritionTargets(
        dailyKcal: '2,000',
        extraKcal: '+0',
        extraLabel: '1st Tri Base',
        waterGoal: '2.3L',
        proteinG: 71,
        carbsG: 175,
        fatG: 60,
        arcFill: 0.72,
      );
    }
    if (w <= 27) {
      return const _DailyNutritionTargets(
        dailyKcal: '2,340',
        extraKcal: '+340',
        extraLabel: 'Extra kcal',
        waterGoal: '2.5L',
        proteinG: 75,
        carbsG: 185,
        fatG: 65,
        arcFill: 0.82,
      );
    }
    return const _DailyNutritionTargets(
      dailyKcal: '2,450',
      extraKcal: '+450',
      extraLabel: 'Extra kcal',
      waterGoal: '2.7L',
      proteinG: 85,
      carbsG: 195,
      fatG: 70,
      arcFill: 0.90,
    );
  }

  List<_NutrientBadge> _badgesForTip(String tip) {
    final lower = tip.toLowerCase();
    final List<_NutrientBadge> badges = [];
    if (lower.contains('protein') ||
        lower.contains('egg') ||
        lower.contains('bean') ||
        lower.contains('lean')) {
      badges.add(const _NutrientBadge('Protein', Color(0xFFE8A449)));
    }
    if (lower.contains('iron') ||
        lower.contains('spinach') ||
        lower.contains('leafy')) {
      badges.add(const _NutrientBadge('Iron', Color(0xFFE86A5D)));
    }
    if (lower.contains('folate') || lower.contains('folic')) {
      badges.add(const _NutrientBadge('Folate', Color(0xFF9B6BC9)));
    }
    if (lower.contains('calcium') || lower.contains('dairy')) {
      badges.add(const _NutrientBadge('Calcium', Color(0xFF4CA89E)));
    }
    if (lower.contains('water') ||
        lower.contains('hydrat') ||
        lower.contains('fluid')) {
      badges.add(const _NutrientBadge('Hydration', Color(0xFF5BA4CF)));
    }
    if (lower.contains('fiber') ||
        lower.contains('fibre') ||
        lower.contains('whole grain')) {
      badges.add(const _NutrientBadge('Fiber', Color(0xFF56A86B)));
    }
    if (lower.contains('omega') || lower.contains('dha') || lower.contains('fish')) {
      badges.add(const _NutrientBadge('Omega-3', Color(0xFF9B6BC9)));
    }
    if (badges.isEmpty) {
      badges.add(const _NutrientBadge('Daily Tip', BloomColors.primary));
    }
    return badges.take(2).toList();
  }

  @override
  Widget build(BuildContext context) {
    final points = _splitTips(text);
    final targets = _targetsForWeek(week);

    return Column(
      key: const ValueKey('nutrition_daily_goals_section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── 1. Warm Editorial Daily Nutrition Guide Card ────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF8),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFF2E4E9)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2D1B14).withValues(alpha: 0.04),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              // Top Corner Targets + Sweeping Gradient Arc
              SizedBox(
                height: 162,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Top-left: Extra kcal target for this trimester
                    Positioned(
                      top: 0,
                      left: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            targets.extraKcal,
                            style: GoogleFonts.roboto(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: BloomColors.textDark,
                            ),
                          ),
                          Text(
                            targets.extraLabel,
                            style: GoogleFonts.roboto(
                              fontSize: 11.5,
                              color: BloomColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Top-right: Daily hydration goal
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            targets.waterGoal,
                            style: GoogleFonts.roboto(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: BloomColors.textDark,
                            ),
                          ),
                          Text(
                            'Water Goal',
                            style: GoogleFonts.roboto(
                              fontSize: 11.5,
                              color: BloomColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Center semi-circular gradient arc
                    Positioned(
                      top: 16,
                      child: SizedBox(
                        width: 214,
                        height: 140,
                        child: CustomPaint(
                          painter: _SemiArcPainter(progress: targets.arcFill),
                        ),
                      ),
                    ),
                    // Center Hero Target Readout
                    Positioned(
                      bottom: 20,
                      child: Column(
                        children: [
                          Text(
                            targets.dailyKcal,
                            style: GoogleFonts.roboto(
                              fontSize: 40,
                              fontWeight: FontWeight.w700,
                              color: BloomColors.textDark,
                              letterSpacing: -1.4,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Daily Target kcal',
                            style: GoogleFonts.roboto(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: BloomColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // ── 3 Circular Macro Target Rings (Amber · Coral · Plum) ──────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: _MacroTargetRing(
                      label: 'Protein',
                      value: '${targets.proteinG}g',
                      color: const Color(0xFFE8A449),
                      fill: 0.78,
                    ),
                  ),
                  Expanded(
                    child: _MacroTargetRing(
                      label: 'Carbs',
                      value: '${targets.carbsG}g',
                      color: const Color(0xFFEA6E5C),
                      fill: 0.68,
                    ),
                  ),
                  Expanded(
                    child: _MacroTargetRing(
                      label: 'Healthy Fat',
                      value: '${targets.fatG}g',
                      color: const Color(0xFF9B6BC9),
                      fill: 0.74,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // ── 2. "Today" Two-Card Focus Row (matching reference) ──────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Today',
            style: GoogleFonts.roboto(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: const [
            Expanded(
              child: _TodayFocusTile(
                title: 'Prenatal essentials',
                subtitle: 'Folate · Iron · Calcium',
                icon: Icons.track_changes_rounded,
                accent: BloomColors.primary,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _TodayFocusTile(
                title: 'Stay hydrated',
                subtitle: '8–10 glasses daily',
                icon: Icons.water_drop_outlined,
                accent: Color(0xFF4CA89E),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // ── 3. Editorial Nutrition Tips List (matching reference bottom list) ─
        if (points.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Nutrition Tips',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: BloomColors.textDark,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Week $week',
                  style: GoogleFonts.roboto(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: BloomColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFF2E4E9)),
            ),
            child: Column(
              children: List.generate(points.length, (i) {
                final tip = points[i];
                final badges = _badgesForTip(tip);
                final isLast = i == points.length - 1;
                return Container(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  decoration: BoxDecoration(
                    border: isLast
                        ? null
                        : const Border(
                            bottom: BorderSide(color: Color(0xFFF4E9ED)),
                          ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tip,
                        style: AppTextStyles.sf(
                          fontSize: 14,
                          height: 1.5,
                          color: BloomColors.textDark,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: badges
                            .map(
                              (b) => Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: b.color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  b.label,
                                  style: GoogleFonts.roboto(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: b.color,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _DailyNutritionTargets {
  final String dailyKcal;
  final String extraKcal;
  final String extraLabel;
  final String waterGoal;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final double arcFill;

  const _DailyNutritionTargets({
    required this.dailyKcal,
    required this.extraKcal,
    required this.extraLabel,
    required this.waterGoal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.arcFill,
  });
}

class _NutrientBadge {
  final String label;
  final Color color;
  const _NutrientBadge(this.label, this.color);
}

class _TodayFocusTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;

  const _TodayFocusTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF2E4E9)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.roboto(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.textDark,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.roboto(
                    fontSize: 11.5,
                    color: BloomColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(icon, size: 18, color: accent),
        ],
      ),
    );
  }
}

class _MacroTargetRing extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final double fill;

  const _MacroTargetRing({
    required this.label,
    required this.value,
    required this.color,
    required this.fill,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 68,
          height: 68,
          child: CustomPaint(
            painter: _SmallRingPainter(color: color, progress: fill),
            child: Center(
              child: Text(
                value,
                style: GoogleFonts.roboto(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: BloomColors.textDark,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text(
          label,
          style: GoogleFonts.roboto(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: BloomColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _SemiArcPainter extends CustomPainter {
  final double progress;
  const _SemiArcPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.86);
    final radius = size.width * 0.44;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const startAngle = math.pi * 0.92;
    const totalSweep = math.pi * 1.16;

    final trackPaint = Paint()
      ..color = const Color(0xFFEDE4E7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, totalSweep, false, trackPaint);

    final activePaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFE8A449),
          Color(0xFFEA6E5C),
          BloomColors.primary,
          Color(0xFF9B6BC9),
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      startAngle,
      totalSweep * progress.clamp(0.05, 1.0),
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SemiArcPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _SmallRingPainter extends CustomPainter {
  final Color color;
  final double progress;
  const _SmallRingPainter({required this.color, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - 7) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFEDE4E7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.05, 1.0),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SmallRingPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.progress != progress;
}
