import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../state/bloom_state.dart';

class PregnancyHeroHeader extends StatelessWidget {
  final BloomState state;
  final VoidCallback onTap;

  const PregnancyHeroHeader({
    super.key,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final startDate = state.pregnancyStartDate ?? DateTime.now();
    final diffDays = DateTime.now().difference(startDate).inDays.clamp(0, 300);
    final week = (diffDays / 7).floor() + 1;
    final day = (diffDays % 7) + 1;
    final dueDate = startDate.add(const Duration(days: 280));
    final daysLeft = dueDate.difference(DateTime.now()).inDays.clamp(0, 280);

    String trimester;
    if (week <= 12) {
      trimester = "1st Trimester";
    } else if (week <= 27) {
      trimester = "2nd Trimester";
    } else {
      trimester = "3rd Trimester";
    }

    final weekDetail = state.weekDetailFor(week);
    final fruitSize = weekDetail?.fruitSizeName;
    final fruitEmoji = weekDetail?.fruitEmoji ?? '👶';
    final formattedDate = DateFormat('EEE, d MMMM').format(DateTime.now());
    final formattedDueDate = DateFormat('d MMM yyyy').format(dueDate);

    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 2,
        left: 4,
        right: 4,
      ),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFB392F0),
              Color(0xFF9672E4),
              Color(0xFFFF7E98),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9672E4).withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            const SizedBox(height: 16),

            /// Glassmorphic Date Badge (Matching reference image top badge)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.35),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    color: Colors.white,
                    size: 14,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    formattedDate,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            /// Arc Track + Central Semi-Circle Dome
            SizedBox(
              height: 220,
              width: double.infinity,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  /// Arc Painter for Curved Pregnancy Week Numbers
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _PregnancyArcPainter(
                        currentWeek: week,
                      ),
                    ),
                  ),

                  /// Central Semi-Circle Dome Container
                  Container(
                    width: double.infinity,
                    height: 165,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6541D8),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(150),
                        bottom: Radius.circular(24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        /// Trimester & Due Date
                        Text(
                          "$trimester • Due $formattedDueDate",
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.9),
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 4),

                        /// Main Hero Stat: "Week $week" or "$daysLeft Days Left"
                        Text(
                          "$daysLeft Days Left",
                          style: GoogleFonts.inter(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 2),

                        /// Week & Day subtitle
                        Text(
                          "Week $week, Day $day ${fruitSize != null ? "($fruitEmoji $fruitSize)" : ""}",
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 10),

                        /// Glassmorphic CTA Button to Pregnancy Hub
                        GestureDetector(
                          onTap: onTap,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.4),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.favorite_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "Go to Pregnancy Hub",
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  color: Colors.white,
                                  size: 11,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _PregnancyArcPainter extends CustomPainter {
  final int currentWeek;

  _PregnancyArcPainter({
    required this.currentWeek,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height + 25);
    final radius = size.width * 0.44;

    // Draw background white curved arc band
    final arcPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 38
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final startAngle = -math.pi * 0.78;
    final sweepAngle = math.pi * 0.56;

    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);

    // Calculate 7-week window centered on currentWeek
    final startWeek = (currentWeek - 3).clamp(1, 34);

    // Find progress angle for currentWeek
    int activeIndex = currentWeek - startWeek;
    if (activeIndex < 0) activeIndex = 0;
    if (activeIndex > 6) activeIndex = 6;
    final activeT = activeIndex / 6.0;
    final activeSweep = sweepAngle * activeT;

    // Draw active progress fill arc
    if (activeSweep > 0) {
      final activeArcPaint = Paint()
        ..color = const Color(0xFFEADBFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 38
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, startAngle, activeSweep, false, activeArcPaint);
    }

    // Draw week numbers along the arc
    for (int i = 0; i < 7; i++) {
      final t = i / 6.0;
      final angle = startAngle + (t * sweepAngle);
      final dx = center.dx + radius * math.cos(angle);
      final dy = center.dy + radius * math.sin(angle);

      final weekNum = startWeek + i;
      final isCurrent = (weekNum == currentWeek);

      if (isCurrent) {
        final activeCirclePaint = Paint()
          ..color = const Color(0xFF6541D8)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(dx, dy), 15, activeCirclePaint);
      }

      final textPainter = TextPainter(
        text: TextSpan(
          text: "$weekNum",
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isCurrent ? Colors.white : const Color(0xFF2D1B14),
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(dx - textPainter.width / 2, dy - textPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PregnancyArcPainter oldDelegate) {
    return oldDelegate.currentWeek != currentWeek;
  }
}

class PostpartumHeroHeader extends StatelessWidget {
  final BloomState state;
  final VoidCallback onTap;

  const PostpartumHeroHeader({
    super.key,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 2,
        left: 2,
        right: 2,
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF91A6FF),
                Color(0xFF788BFF),
                Color(0xFF5F6FFF),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF788BFF).withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Postpartum Care',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Postpartum Hub',
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.95),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: Colors.white,
                        size: 11,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Fourth Trimester Recovery',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Nurture your body, mind, and bond with baby 👶',
                style: GoogleFonts.inter(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
