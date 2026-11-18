import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../reminders/act_reminders.dart';

/// Harmonious color palettes corresponding to Bloom's menstrual cycle phases.
class PhasePalette {
  final List<Color> gradientColors;
  final Color shadowColor;

  const PhasePalette({
    required this.gradientColors,
    required this.shadowColor,
  });

  static PhasePalette forPhase(String phaseLabel) {
    final upper = phaseLabel.toUpperCase();
    if (upper.contains('MENSTRUAL')) {
      return PhasePalette(
        gradientColors: const [
          Color(0xFFFF4D6D),
          Color(0xFFFF6E8A),
          Color(0xFFFFA2B2),
        ],
        shadowColor: const Color(0xFFFF4D6D).withValues(alpha: 0.35),
      );
    } else if (upper.contains('FOLLICULAR')) {
      return PhasePalette(
        gradientColors: const [
          Color(0xFFFF6F61),
          Color(0xFFFF8E78),
          Color(0xFFFFBEAA),
        ],
        shadowColor: const Color(0xFFFF6F61).withValues(alpha: 0.32),
      );
    } else if (upper.contains('OVULATION')) {
      return PhasePalette(
        gradientColors: const [
          Color(0xFF6552E6),
          Color(0xFF8372F5),
          Color(0xFFB5A7FF),
        ],
        shadowColor: const Color(0xFF6552E6).withValues(alpha: 0.38),
      );
    } else if (upper.contains('LUTEAL')) {
      // Serene Sky / Cyan Dusk (matching Bloom's Luteal tone and reference design)
      return PhasePalette(
        gradientColors: const [
          Color(0xFF0288D1),
          Color(0xFF29B6F6),
          Color(0xFF81D4FA),
        ],
        shadowColor: const Color(0xFF0288D1).withValues(alpha: 0.35),
      );
    } else {
      // Default Serene Cyan/Blue
      return PhasePalette(
        gradientColors: const [
          Color(0xFF1EA7E1),
          Color(0xFF4AC4F3),
          Color(0xFF86D9F9),
        ],
        shadowColor: const Color(0xFF1EA7E1).withValues(alpha: 0.35),
      );
    }
  }
}

class HeroHeader extends StatelessWidget {
  final String userInitials;
  final String? userName;
  final String phaseLabel;
  final int daysUntilPeriod;
  final int cycleDayNumber;
  final String pregnancyChanceLabel;
  final int daysUntilOvulation;
  final String phaseDescription;
  final VoidCallback onPhaseTap;
  final VoidCallback? onNotificationTap;
  final bool tryingToConceive;

  const HeroHeader({
    super.key,
    required this.userInitials,
    this.userName,
    required this.phaseLabel,
    required this.daysUntilPeriod,
    required this.cycleDayNumber,
    required this.pregnancyChanceLabel,
    required this.daysUntilOvulation,
    required this.phaseDescription,
    required this.onPhaseTap,
    this.onNotificationTap,
    this.tryingToConceive = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = PhasePalette.forPhase(phaseLabel);
    final inPeriod = phaseLabel.toUpperCase().contains('MENSTRUAL');

    final now = DateTime.now();
    final formattedDate = DateFormat('EEE d MMM').format(now);

    String greeting;
    final hour = now.hour;
    if (hour < 12) {
      greeting = 'Morning';
    } else if (hour < 17) {
      greeting = 'Afternoon';
    } else {
      greeting = 'Evening';
    }

    final displayName = (userName != null && userName!.trim().isNotEmpty)
        ? userName!.trim().split(' ').first
        : 'You';

    // Format Bloom's pregnancy chance label concisely
    String pregnancyValue = pregnancyChanceLabel.replaceAll(' of pregnancy', '').trim();
    if (pregnancyValue.isEmpty) {
      pregnancyValue = 'Low chance';
    }

    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 6,
        left: 12,
        right: 12,
      ),
      child: GestureDetector(
        onTap: onPhaseTap,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: palette.gradientColors,
            ),
            boxShadow: [
              BoxShadow(
                color: palette.shadowColor,
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── 1. Top Bar: Avatar + Greeting & Date + Bell Icon ──
              Row(
                children: [
                  // User Avatar
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.25),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      userInitials.isNotEmpty ? userInitials : 'B',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Greeting & Date
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$greeting, $displayName',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formattedDate,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Frosted Notification Bell Pill Button with Unread Dot
                  GestureDetector(
                    onTap: () {
                      if (onNotificationTap != null) {
                        onNotificationTap!();
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const RemindersScreen()),
                        );
                      }
                    },
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                      ),
                      alignment: Alignment.center,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(
                            Icons.notifications_none_rounded,
                            color: Colors.white,
                            size: 21,
                          ),
                          Positioned(
                            top: -1,
                            right: -1,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF3B30),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 1.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // ── 2. Hero Center Typography Using Bloom's Content ──
              // Overline: Phase Label & Cycle Day
              Text(
                '${phaseLabel.toUpperCase()} • DAY $cycleDayNumber',
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: 0.9),
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 6),

              // Headline: Bloom's Phase Description in Editorial Serif
              Text(
                phaseDescription,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: -0.5,
                  height: 1.15,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              // ── 3. Curved Week Arc with Active Bead & Day Labels ──
              _WeekArcSection(todayWeekday: now.weekday),

              const SizedBox(height: 18),

              // ── 4. Bottom 3 Rounded Metric Cards ──
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      label: inPeriod ? 'Period' : 'Next period',
                      value: inPeriod
                          ? 'In your period'
                          : (daysUntilPeriod == 0 ? 'Today' : 'in $daysUntilPeriod days'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard(
                      label: tryingToConceive ? 'Fertility' : 'Pregnancy',
                      value: pregnancyValue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildMetricCard(
                      label: 'Ovulation',
                      value: daysUntilOvulation > 0
                          ? 'in $daysUntilOvulation days'
                          : (daysUntilOvulation == 0 ? 'Today' : 'Passed'),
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

  Widget _buildMetricCard({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF8E8E93),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1C1C1E),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Curved Week Rhythm Section
class _WeekArcSection extends StatelessWidget {
  final int todayWeekday; // 1 = Mon, ..., 7 = Sun

  const _WeekArcSection({required this.todayWeekday});

  @override
  Widget build(BuildContext context) {
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    final todayIndex = (todayWeekday - 1).clamp(0, 6);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double w = constraints.maxWidth;
        const double pad = 24.0;
        final double usableW = w - (pad * 2);
        const double arcHeight = 32.0;
        const double baseY = 38.0;

        Offset getPoint(double t) {
          final x = pad + (t * usableW);
          final y = baseY - (math.sin(t * math.pi) * arcHeight);
          return Offset(x, y);
        }

        return SizedBox(
          width: w,
          height: 78,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 1. Curved arc path and glowing bead
              Positioned.fill(
                child: CustomPaint(
                  painter: _WeekArcPainter(
                    todayIndex: todayIndex,
                    activeColor: Colors.white,
                    inactiveColor: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
              ),

              // 2. Day labels following the contour curve
              ...List.generate(7, (i) {
                final t = i / 6.0;
                final pt = getPoint(t);
                final isToday = i == todayIndex;

                return Positioned(
                  left: pt.dx - 18,
                  top: pt.dy + 12,
                  width: 36,
                  child: Text(
                    days[i],
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: isToday ? 12 : 10,
                      fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                      color: isToday
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.65),
                      letterSpacing: 0.4,
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

/// CustomPainter rendering the curved week arc, day ticks, and illuminated bead.
class _WeekArcPainter extends CustomPainter {
  final int todayIndex;
  final Color activeColor;
  final Color inactiveColor;

  _WeekArcPainter({
    required this.todayIndex,
    required this.activeColor,
    required this.inactiveColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    const double pad = 24.0;
    final double usableW = w - (pad * 2);
    const double arcHeight = 32.0;
    const double baseY = 38.0;

    Offset getPoint(double t) {
      final x = pad + (t * usableW);
      final y = baseY - (math.sin(t * math.pi) * arcHeight);
      return Offset(x, y);
    }

    final double tToday = (todayIndex / 6.0).clamp(0.0, 1.0);

    // 1. Inactive future arc
    final inactivePath = Path();
    final startFuture = getPoint(tToday);
    inactivePath.moveTo(startFuture.dx, startFuture.dy);
    for (double t = tToday; t <= 1.005; t += 0.015) {
      final pt = getPoint(math.min(t, 1.0));
      inactivePath.lineTo(pt.dx, pt.dy);
    }
    final inactivePaint = Paint()
      ..color = inactiveColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(inactivePath, inactivePaint);

    // 2. Active past + today arc
    if (tToday > 0) {
      final activePath = Path();
      final startPt = getPoint(0.0);
      activePath.moveTo(startPt.dx, startPt.dy);
      for (double t = 0.0; t <= tToday; t += 0.015) {
        final pt = getPoint(math.min(t, tToday));
        activePath.lineTo(pt.dx, pt.dy);
      }
      activePath.lineTo(getPoint(tToday).dx, getPoint(tToday).dy);

      final activePaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(activePath, activePaint);
    }

    // 3. Subtle tick marks under the arc for each day
    final tickPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (int i = 0; i < 7; i++) {
      final t = i / 6.0;
      final pt = getPoint(t);
      final isPastOrToday = i <= todayIndex;
      tickPaint.color = isPastOrToday
          ? Colors.white.withValues(alpha: 0.6)
          : Colors.white.withValues(alpha: 0.25);

      canvas.drawLine(
        Offset(pt.dx, pt.dy + 3),
        Offset(pt.dx, pt.dy + 8),
        tickPaint,
      );
    }

    // 4. Glowing illuminated bead on today's node
    final todayPt = getPoint(tToday);

    // Outer glow
    final glowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawCircle(todayPt, 9, glowPaint);

    // Solid white bead
    final beadPaint = Paint()..color = Colors.white;
    canvas.drawCircle(todayPt, 6.0, beadPaint);
  }

  @override
  bool shouldRepaint(covariant _WeekArcPainter oldDelegate) {
    return oldDelegate.todayIndex != todayIndex ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor;
  }
}
