import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/bloom_theme.dart';

/// Full-screen "Optimizing Bloom for you" transition shown after onboarding
/// or after completing Self Care questionnaires.
///
/// Features the Bloom logo (`assets/images/logo.png`) surrounded by floating
/// mini cycle/wellness preview cards, a bold split-color headline, and an
/// animated circular gradient progress ring (`0% -> 100%`).
class BloomOptimizingScreen extends StatefulWidget {
  final String titlePrefix;
  final String titleHighlight;
  final String titleSuffix;
  final String? statusOverride;
  final Duration duration;
  final VoidCallback onComplete;

  const BloomOptimizingScreen({
    super.key,
    this.titlePrefix = 'Personalizing ',
    this.titleHighlight = 'Bloom',
    this.titleSuffix = '\nfor your unique rhythm',
    this.statusOverride,
    this.duration = const Duration(milliseconds: 2200),
    required this.onComplete,
  });

  @override
  State<BloomOptimizingScreen> createState() => _BloomOptimizingScreenState();
}

class _BloomOptimizingScreenState extends State<BloomOptimizingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && !_completed && mounted) {
          _completed = true;
          widget.onComplete();
        }
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _statusText(double progress) {
    if (widget.statusOverride != null && widget.statusOverride!.isNotEmpty) {
      return widget.statusOverride!;
    }
    if (progress < 0.35) return 'Analyzing your answers...';
    if (progress < 0.72) return 'Calibrating your cycle & wellness insights...';
    if (progress < 0.98) return 'Optimizing Bloom for you...';
    return 'All set — welcome to your personalized Bloom';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('bloom_optimizing_screen'),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // ── Upper Soft Blush Illustration Panel with Bloom Logo ──────────
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFFEEF6),
                    Color(0xFFFDF2F8),
                    Color(0xFFFFF5F0),
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: SizedBox(
                    width: 320,
                    height: 250,
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        final bob = math.sin(_controller.value * math.pi * 2) * 4;
                        return Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            // Mini Calendar preview card (top-left)
                            Positioned(
                              left: 8,
                              top: 18 + bob * 0.5,
                              child: Transform.rotate(
                                angle: -0.09,
                                child: const _MiniCalendarPreview(),
                              ),
                            ),

                            // Mini Wellness icons strip (top-right)
                            Positioned(
                              right: 6,
                              top: 10 - bob * 0.5,
                              child: Transform.rotate(
                                angle: 0.06,
                                child: const _MiniWellnessIconsStrip(),
                              ),
                            ),

                            // Mini Cycle Trend curve card (bottom-left)
                            Positioned(
                              left: 14,
                              bottom: 14 - bob * 0.6,
                              child: Transform.rotate(
                                angle: 0.08,
                                child: const _MiniCycleSparklineCard(),
                              ),
                            ),

                            // Center-right Bloom Logo Medallion
                            Positioned(
                              right: 26,
                              bottom: 14 + bob * 0.4,
                              child: Container(
                                width: 124,
                                height: 124,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  border: Border.all(
                                    color: BloomColors.primary
                                        .withValues(alpha: 0.25),
                                    width: 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: BloomColors.primary
                                          .withValues(alpha: 0.20),
                                      blurRadius: 26,
                                      spreadRadius: 2,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    'assets/images/logo.png',
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.spa_rounded,
                                      size: 52,
                                      color: BloomColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Small rose badge ribbon accent on logo
                            Positioned(
                              right: 24,
                              top: 72 + bob * 0.4,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [
                                      BloomColors.primary,
                                      Color(0xFFE85D8A),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.auto_awesome_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Lower Clean White Progress Panel ─────────────────────────────
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final progress =
                          Curves.easeInOutCubic.transform(_controller.value);
                      final pct = (progress * 100).round().clamp(1, 100);

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Bold split-color headline
                          RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: GoogleFonts.roboto(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: BloomColors.textDark,
                                height: 1.28,
                                letterSpacing: -0.3,
                              ),
                              children: [
                                TextSpan(text: widget.titlePrefix),
                                TextSpan(
                                  text: widget.titleHighlight,
                                  style: const TextStyle(
                                    color: BloomColors.primary,
                                  ),
                                ),
                                TextSpan(text: widget.titleSuffix),
                              ],
                            ),
                          ),

                          const SizedBox(height: 22),

                          // Animated circular gradient progress ring
                          SizedBox(
                            width: 106,
                            height: 106,
                            child: CustomPaint(
                              painter: _GradientRingPainter(progress: progress),
                              child: Center(
                                child: Text(
                                  '$pct%',
                                  style: GoogleFonts.roboto(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: BloomColors.primary,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Dynamic analyzing status label
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: Text(
                              _statusText(progress),
                              key: ValueKey(_statusText(progress)),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.roboto(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF5D4E4A),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GradientRingPainter extends CustomPainter {
  final double progress;

  const _GradientRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 11.0;
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Subtle track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFF6E8EE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    // Gradient active sweep arc
    final sweepAngle = math.max(0.08, progress * math.pi * 2);
    final activePaint = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: math.pi * 1.5,
        colors: [
          Color(0xFFB89FD8),
          BloomColors.primary,
          Color(0xFFF0788C),
          BloomColors.gradientBottom,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _GradientRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _MiniCalendarPreview extends StatelessWidget {
  const _MiniCalendarPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(5, (i) {
              final isTeal = i >= 2;
              return Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: isTeal
                      ? const Color(0xFF4EB89B)
                      : const Color(0xFFF5EEF0),
                  shape: BoxShape.circle,
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(5, (i) {
              final isRose = i < 3;
              return Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: isRose
                      ? BloomColors.primary.withValues(alpha: 0.85)
                      : const Color(0xFFF5EEF0),
                  shape: BoxShape.circle,
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              5,
              (_) => Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  color: Color(0xFFF5EEF0),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniWellnessIconsStrip extends StatelessWidget {
  const _MiniWellnessIconsStrip();

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.favorite_rounded, BloomColors.primary, Color(0xFFFFEBF3)),
      (Icons.water_drop_rounded, Color(0xFF4A90D9), Color(0xFFEBF4FC)),
      (Icons.spa_rounded, Color(0xFF4EB89B), Color(0xFFE8F7F2)),
      (Icons.bedtime_rounded, Color(0xFFB89FD8), Color(0xFFF4EEFB)),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: items.map((e) {
          return Container(
            width: 26,
            height: 26,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: e.$3,
              shape: BoxShape.circle,
            ),
            child: Icon(e.$1, size: 14, color: e.$2),
          );
        }).toList(),
      ),
    );
  }
}

class _MiniCycleSparklineCard extends StatelessWidget {
  const _MiniCycleSparklineCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 66,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _MiniSparklinePainter(),
      ),
    );
  }
}

class _MiniSparklinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pts = [
      Offset(4, size.height * 0.45),
      Offset(size.width * 0.36, size.height * 0.65),
      Offset(size.width * 0.68, size.height * 0.72),
      Offset(size.width - 4, size.height * 0.35),
    ];

    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      final midX = (pts[i - 1].dx + pts[i].dx) / 2;
      path.cubicTo(
        midX,
        pts[i - 1].dy,
        midX,
        pts[i].dy,
        pts[i].dx,
        pts[i].dy,
      );
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = BloomColors.primary.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    final dotPaint = Paint()..color = BloomColors.primary;
    for (final p in pts) {
      canvas.drawCircle(p, 3.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
