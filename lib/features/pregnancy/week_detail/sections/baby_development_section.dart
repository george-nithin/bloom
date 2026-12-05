import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../models/pregnancy_week_detail.dart';
import '../../../../theme/bloom_theme.dart';
import '../theme/week_detail_theme.dart';

class BabyDevelopmentSection extends StatelessWidget {
  final PregnancyWeekDetail detail;

  const BabyDevelopmentSection({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final bulletPrefix = RegExp(r'^[\s•◦▪▫‣⁃\-\*–—●]+');
    final text = (detail.babyDevelopment ?? '').trim();
    var chunks = text
        .split(RegExp(r'\n+'))
        .map((e) => e.replaceFirst(bulletPrefix, '').trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (chunks.length == 1) {
      chunks = chunks.first
          .split(RegExp(r'(?<=\.)\s+'))
          .map((e) => e.replaceFirst(bulletPrefix, '').trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LuminousWeekDevelopmentCard(
          detail: detail,
          milestones: chunks,
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _LuminousWeekDevelopmentCard extends StatelessWidget {
  final PregnancyWeekDetail detail;
  final List<String> milestones;

  const _LuminousWeekDevelopmentCard({
    required this.detail,
    required this.milestones,
  });

  @override
  Widget build(BuildContext context) {
    final week = detail.weekNumber.clamp(1, 40);
    final progress = (week / 40.0).clamp(0.0, 1.0);
    final percent = (progress * 100).round();
    final weeksLeft = (40 - week).clamp(0, 40);
    final trimester = TrimesterHelper.labelForWeek(week);

    // Reference start marker on the left of the curve (e.g., start of current trimester or 4 weeks ago)
    final prevWeek = week <= 4 ? 1 : (week - 6).clamp(1, week - 1);
    final prevPercent = ((prevWeek / 40.0) * 100).round();

    final len = detail.babyLengthCm != null
        ? '${detail.babyLengthCm!.toStringAsFixed(1)} cm'
        : 'Growing';
    final wt = detail.babyWeightG != null
        ? (detail.babyWeightG! >= 1000
            ? '${(detail.babyWeightG! / 1000).toStringAsFixed(2)} kg'
            : '${detail.babyWeightG!.round()} g')
        : 'Developing';

    return Container(
      key: const ValueKey('week_development_curve_card'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFD92677), // Deep Bloom rose
            BloomColors.primary, // Signature Bloom rose
            Color(0xFFF37596), // Warm coral rose
            Color(0xFFF6A89B), // Soft Bloom peach
          ],
          stops: [0.0, 0.34, 0.72, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Top Header ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Week $week Development',
                    style: GoogleFonts.roboto(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Text(
                    trimester,
                    style: GoogleFonts.roboto(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Luminous Curved Graph + Hero Percentage & Week Readout ───────
          SizedBox(
            height: 158,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _LuminousCurvePainter(
                      progress: progress,
                      prevLabel: 'Wk $prevWeek · $prevPercent%',
                    ),
                  ),
                ),
                // Hero percentage + week subtitle centered cleanly under the active curve node
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 14,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Spacer(flex: 3),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$percent',
                                style: GoogleFonts.roboto(
                                  fontSize: 44,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  height: 1.0,
                                  letterSpacing: -1.5,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '%',
                                style: GoogleFonts.roboto(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Week $week of 40',
                            style: GoogleFonts.roboto(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(flex: 2),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Frosted Glass Metric Pills Row ────────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 18),
            child: Row(
              children: [
                _FrostedMetricPill(
                  icon: Icons.straighten_rounded,
                  label: len,
                  highlighted: true,
                ),
                const SizedBox(width: 10),
                _FrostedMetricPill(
                  icon: Icons.monitor_weight_outlined,
                  label: wt,
                ),
                const SizedBox(width: 10),
                _FrostedMetricPill(
                  icon: Icons.timelapse_rounded,
                  label: weeksLeft == 0 ? 'Due week' : '$weeksLeft wks left',
                ),
              ],
            ),
          ),

          // ── Rounded White Lower Tray for Key Milestones ───────────────────
          if (milestones.isNotEmpty)
            Container(
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Key Milestones',
                        style: GoogleFonts.roboto(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: BloomColors.textDark,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEFF4),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${milestones.length}',
                          style: GoogleFonts.roboto(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: BloomColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _AnimatedMilestonesCarousel(milestones: milestones),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _FrostedMetricPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlighted;

  const _FrostedMetricPill({
    required this.icon,
    required this.label,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: highlighted ? 0.22 : 0.14),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: highlighted ? 0.55 : 0.2),
          width: highlighted ? 1.3 : 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 7),
          Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _LuminousCurvePainter extends CustomPainter {
  final double progress;
  final String prevLabel;

  const _LuminousCurvePainter({
    required this.progress,
    required this.prevLabel,
  });

  Offset _evalQuadratic(Offset p0, Offset p1, Offset p2, double t) {
    final u = 1.0 - t;
    return Offset(
      u * u * p0.dx + 2 * u * t * p1.dx + t * t * p2.dx,
      u * u * p0.dy + 2 * u * t * p1.dy + t * t * p2.dy,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final p0 = Offset(size.width * 0.08, size.height * 0.78);
    final p1 = Offset(size.width * 0.48, size.height * 0.14);
    final p2 = Offset(size.width * 0.92, size.height * 0.22);

    // Subtle vertical faint guide lines (matching the reference atmospheric grid)
    final guidePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (final frac in const [0.30, 0.62]) {
      final x = size.width * frac;
      canvas.drawLine(
        Offset(x, size.height * 0.08),
        Offset(x, size.height * 0.92),
        guidePaint,
      );
    }

    // Full translucent background arc fading cleanly at ends
    final fullPath = Path()
      ..moveTo(p0.dx, p0.dy)
      ..quadraticBezierTo(p1.dx, p1.dy, p2.dx, p2.dy);

    final baseGlow = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.35),
          Colors.white.withValues(alpha: 0.45),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.25, 0.75, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawPath(fullPath, baseGlow);

    final baseStroke = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.45),
          Colors.white.withValues(alpha: 0.45),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.22, 0.80, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(fullPath, baseStroke);

    // Compute previous node and active node along the curve
    final activeT = (0.34 + progress * 0.42).clamp(0.36, 0.76);
    final prevT = math.max(0.18, activeT - 0.32);

    final activePt = _evalQuadratic(p0, p1, p2, activeT);
    final prevPt = _evalQuadratic(p0, p1, p2, prevT);

    // Bright illuminated active segment between prevT and activeT
    final activeSeg = Path();
    const steps = 28;
    for (int i = 0; i <= steps; i++) {
      final t = prevT + (activeT - prevT) * (i / steps);
      final pt = _evalQuadratic(p0, p1, p2, t);
      if (i == 0) {
        activeSeg.moveTo(pt.dx, pt.dy);
      } else {
        activeSeg.lineTo(pt.dx, pt.dy);
      }
    }

    canvas.drawPath(
      activeSeg,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.5
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      activeSeg,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    // Previous milestone soft dot + label above it
    canvas.drawCircle(
      prevPt,
      8.5,
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );
    canvas.drawCircle(
      prevPt,
      4.5,
      Paint()..color = Colors.white.withValues(alpha: 0.65),
    );

    final prevText = TextPainter(
      text: TextSpan(
        text: prevLabel,
        style: GoogleFonts.roboto(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: Colors.white.withValues(alpha: 0.72),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    prevText.paint(
      canvas,
      Offset(
        (prevPt.dx - prevText.width / 2).clamp(12.0, size.width - prevText.width - 12.0),
        (prevPt.dy - prevText.height - 14).clamp(6.0, size.height),
      ),
    );

    // Active glowing white node
    canvas.drawCircle(
      activePt,
      14,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(activePt, 7, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _LuminousCurvePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.prevLabel != prevLabel;
}

/// Vertical depth-scaling animated milestone carousel matching the reference:
/// focused center pill card (full scale + crisp shadow), softly scaled & faded
/// neighbors above/below, glowing gradient circular number badges, and smooth
/// animated scrolling with tap/swipe support.
class _AnimatedMilestonesCarousel extends StatefulWidget {
  final List<String> milestones;

  const _AnimatedMilestonesCarousel({required this.milestones});

  @override
  State<_AnimatedMilestonesCarousel> createState() =>
      _AnimatedMilestonesCarouselState();
}

class _AnimatedMilestonesCarouselState
    extends State<_AnimatedMilestonesCarousel> {
  late PageController _pageController;
  int _activeIndex = 0;
  Timer? _autoScrollTimer;
  bool _userInteracted = false;

  static const List<List<Color>> _orbGradients = [
    [Color(0xFFFFB284), Color(0xFFF07B56)], // Warm apricot-peach
    [Color(0xFFFF7EA8), BloomColors.primary], // Bloom signature rose
    [Color(0xFF9DD5B0), Color(0xFF5EAA7B)], // Soft sage
    [Color(0xFFCBB8F8), Color(0xFF8C5CF2)], // Soft lavender
  ];

  @override
  void initState() {
    super.initState();
    _activeIndex = widget.milestones.length > 1 ? 1 : 0;
    _pageController = PageController(
      initialPage: _activeIndex,
      viewportFraction: 0.44,
    );
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    if (widget.milestones.length <= 1) return;
    _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 3200), (_) {
      if (!mounted || _userInteracted || !_pageController.hasClients) return;
      final next = (_activeIndex + 1) % widget.milestones.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void didUpdateWidget(covariant _AnimatedMilestonesCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.milestones.length != widget.milestones.length) {
      _activeIndex = widget.milestones.length > 1 ? 1 : 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(_activeIndex);
      }
      _startAutoScroll();
    }
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.milestones.length;
    if (count == 0) return const SizedBox.shrink();

    // Single milestone: render centered without scrolling
    if (count == 1) {
      return _buildPillCard(
        index: 0,
        text: widget.milestones[0],
        isFocused: true,
      );
    }

    return SizedBox(
      key: const ValueKey('animated_milestones_carousel'),
      height: 224,
      child: Stack(
        children: [
          NotificationListener<ScrollStartNotification>(
            onNotification: (n) {
              if (n.dragDetails != null) {
                _userInteracted = true;
                _autoScrollTimer?.cancel();
              }
              return false;
            },
            child: PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              physics: const BouncingScrollPhysics(),
              itemCount: count,
              onPageChanged: (idx) {
                if (mounted) setState(() => _activeIndex = idx);
              },
              itemBuilder: (context, index) {
                return AnimatedBuilder(
                  animation: _pageController,
                  builder: (context, child) {
                    double page = _activeIndex.toDouble();
                    if (_pageController.hasClients &&
                        _pageController.position.haveDimensions) {
                      page = _pageController.page ?? _activeIndex.toDouble();
                    }
                    final dist = (page - index).abs().clamp(0.0, 1.5);
                    final scale = (1.0 - dist * 0.11).clamp(0.86, 1.0);
                    final opacity = (1.0 - dist * 0.38).clamp(0.45, 1.0);
                    final isFocused = dist < 0.35;

                    return Center(
                      child: Transform.scale(
                        scale: scale,
                        child: Opacity(
                          opacity: opacity,
                          child: GestureDetector(
                            onTap: () {
                              _userInteracted = true;
                              _autoScrollTimer?.cancel();
                              _pageController.animateToPage(
                                index,
                                duration: const Duration(milliseconds: 360),
                                curve: Curves.easeOutCubic,
                              );
                            },
                            child: _buildPillCard(
                              index: index,
                              text: widget.milestones[index],
                              isFocused: isFocused,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Subtle top & bottom white fade masks matching the reference
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 28,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.94),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 28,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.0),
                      Colors.white.withValues(alpha: 0.94),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPillCard({
    required int index,
    required String text,
    required bool isFocused,
  }) {
    final grad = _orbGradients[index % _orbGradients.length];
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isFocused
              ? grad.last.withValues(alpha: 0.22)
              : const Color(0xFFF3E9ED),
        ),
        boxShadow: [
          BoxShadow(
            color: isFocused
                ? grad.last.withValues(alpha: 0.14)
                : const Color(0xFF2D1B14).withValues(alpha: 0.04),
            blurRadius: isFocused ? 18 : 10,
            offset: Offset(0, isFocused ? 7 : 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Soft glowing gradient round with number inside
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [grad.first, grad.last],
                center: const Alignment(-0.25, -0.25),
                radius: 0.95,
              ),
              boxShadow: [
                BoxShadow(
                  color: grad.last.withValues(alpha: 0.34),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              '${index + 1}',
              style: GoogleFonts.roboto(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sf(
                fontSize: 13.2,
                fontWeight: isFocused ? FontWeight.w600 : FontWeight.w500,
                height: 1.35,
                color: BloomColors.textDark,
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Minimal circular checkmark indicator (filled dark when focused, outlined when unfocused)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isFocused ? BloomColors.textDark : Colors.transparent,
              border: Border.all(
                color: isFocused
                    ? BloomColors.textDark
                    : BloomColors.textMuted.withValues(alpha: 0.5),
                width: 1.4,
              ),
            ),
            child: Icon(
              Icons.check_rounded,
              size: 13,
              color: isFocused ? Colors.white : BloomColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
