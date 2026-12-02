import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// =============================================================================
/// MOOD BLOBS
/// -----------------------------------------------------------------------------
/// These are fully hand-painted with CustomPainter — no PNG/SVG assets needed,
/// so they scale crisply at any size and are cheap to theme (just pass a color).
/// Each blob is an organic, slightly-wobbly circle (built from a Catmull-Rom
/// spline) with a face drawn on top, matching the cute mascot style in your
/// reference image.
/// =============================================================================

enum BlobMood { silly, sweet, joyful, sleepy, cool }

Color colorForMood(BlobMood mood) {
  switch (mood) {
    case BlobMood.silly:
      return const Color(0xFF7EC8E3); // sky blue
    case BlobMood.sweet:
      return const Color(0xFFE882B0); // pink
    case BlobMood.joyful:
      return const Color(0xFFF3C969); // yellow
    case BlobMood.sleepy:
      return const Color(0xFFB9A6E0); // lavender
    case BlobMood.cool:
      return const Color(0xFF8FD9B6); // mint
  }
}

String labelForMood(BlobMood mood) {
  switch (mood) {
    case BlobMood.silly:
      return "silly";
    case BlobMood.sweet:
      return "sweet";
    case BlobMood.joyful:
      return "joyful";
    case BlobMood.sleepy:
      return "sleepy";
    case BlobMood.cool:
      return "cool, calm & collected";
  }
}

/// A single blob mascot — used both big (hero header) and small (list icons).
class MoodBlob extends StatelessWidget {
  final BlobMood mood;
  final Color? color;
  final double size;

  /// Picks which "wobble" pattern the blob outline uses (0, 1, or 2) so
  /// multiple blobs on screen don't look like identical stamped copies.
  final int variant;

  const MoodBlob({
    super.key,
    required this.mood,
    this.color,
    this.size = 120,
    this.variant = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BlobPainter(
          mood: mood,
          color: color ?? colorForMood(mood),
          variant: variant,
        ),
      ),
    );
  }
}

/// Small round version for inline use (list rows, cards, avatars).
/// Signature matches `MoodBlobIcon(mood: latestMood, size: 44)`.
class MoodBlobIcon extends StatelessWidget {
  final BlobMood mood;
  final double size;

  const MoodBlobIcon({super.key, required this.mood, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return MoodBlob(mood: mood, size: size, variant: mood.index % 3);
  }
}

class _BlobPainter extends CustomPainter {
  final BlobMood mood;
  final Color color;
  final int variant;

  _BlobPainter({required this.mood, required this.color, this.variant = 0});

  // Fixed radius-multiplier patterns around the circle — deterministic
  // "hand drawn" wobble instead of a perfect circle.
  static const List<List<double>> _wobblePatterns = [
    [1.0, 1.12, 0.94, 1.08, 0.96, 1.14, 0.92, 1.05],
    [1.05, 0.95, 1.15, 0.98, 1.06, 0.9, 1.1, 1.0],
    [0.95, 1.1, 1.0, 1.16, 0.93, 1.02, 1.08, 0.96],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 2 * 0.86;
    final pattern = _wobblePatterns[variant % _wobblePatterns.length];
    final path = _buildWobblyBlob(center, baseRadius, pattern);

    canvas.drawShadow(path, Colors.black.withOpacity(0.25), 6, false);

    final fillPaint = Paint()
      ..shader = RadialGradient(
        colors: [Color.lerp(color, Colors.white, 0.28)!, color],
        center: const Alignment(-0.3, -0.4),
      ).createShader(Rect.fromCircle(center: center, radius: baseRadius * 1.2));
    canvas.drawPath(path, fillPaint);

    _drawFace(canvas, center, baseRadius);
  }

  Path _buildWobblyBlob(Offset center, double radius, List<double> pattern) {
    final n = pattern.length;
    final points = <Offset>[
      for (int i = 0; i < n; i++)
        Offset(
          center.dx +
              radius *
                  pattern[i] *
                  math.cos((2 * math.pi * i / n) - math.pi / 2),
          center.dy +
              radius *
                  pattern[i] *
                  math.sin((2 * math.pi * i / n) - math.pi / 2),
        ),
    ];

    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < n; i++) {
      final p0 = points[(i - 1 + n) % n];
      final p1 = points[i];
      final p2 = points[(i + 1) % n];
      final p3 = points[(i + 2) % n];
      final cp1 = p1 + (p2 - p0) / 6;
      final cp2 = p2 - (p3 - p1) / 6;
      path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p2.dx, p2.dy);
    }
    return path..close();
  }

  void _drawFace(Canvas canvas, Offset center, double r) {
    final fill = Paint()..color = Colors.black;
    final stroke = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.07
      ..strokeCap = StrokeCap.round;

    final eyeDx = r * 0.34;
    final eyeY = center.dy - r * 0.05;
    final leftEye = Offset(center.dx - eyeDx, eyeY);
    final rightEye = Offset(center.dx + eyeDx, eyeY);

    switch (mood) {
      case BlobMood.silly:
        _x(canvas, leftEye, r * 0.14, stroke);
        _x(canvas, rightEye, r * 0.14, stroke);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(center.dx, center.dy + r * 0.34),
            width: r * 0.55,
            height: r * 0.4,
          ),
          0,
          math.pi,
          false,
          stroke,
        );
        _sparkle(
          canvas,
          Offset(center.dx - r * 0.55, center.dy - r * 0.55),
          r * 0.12,
        );
        break;

      case BlobMood.sweet:
        _archEye(canvas, leftEye, r * 0.16, stroke);
        _archEye(canvas, rightEye, r * 0.16, stroke);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(center.dx, center.dy + r * 0.28),
            width: r * 0.4,
            height: r * 0.22,
          ),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          stroke,
        );
        _blush(canvas, center, r);
        break;

      case BlobMood.joyful:
        canvas.drawCircle(leftEye, r * 0.07, fill);
        canvas.drawCircle(rightEye, r * 0.07, fill);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(center.dx, center.dy + r * 0.22),
            width: r * 0.5,
            height: r * 0.34,
          ),
          0,
          math.pi,
          false,
          stroke,
        );
        break;

      case BlobMood.sleepy:
        canvas.drawLine(
          Offset(leftEye.dx - r * 0.1, leftEye.dy),
          Offset(leftEye.dx + r * 0.1, leftEye.dy),
          stroke,
        );
        canvas.drawLine(
          Offset(rightEye.dx - r * 0.1, rightEye.dy),
          Offset(rightEye.dx + r * 0.1, rightEye.dy),
          stroke,
        );
        break;

      case BlobMood.cool:
        canvas.drawCircle(leftEye, r * 0.06, fill);
        canvas.drawCircle(rightEye, r * 0.06, fill);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(center.dx, center.dy + r * 0.26),
            width: r * 0.3,
            height: r * 0.16,
          ),
          0.2 * math.pi,
          0.6 * math.pi,
          false,
          stroke,
        );
        break;
    }
  }

  void _x(Canvas canvas, Offset c, double r, Paint p) {
    canvas.drawLine(Offset(c.dx - r, c.dy - r), Offset(c.dx + r, c.dy + r), p);
    canvas.drawLine(Offset(c.dx - r, c.dy + r), Offset(c.dx + r, c.dy - r), p);
  }

  void _archEye(Canvas canvas, Offset c, double r, Paint p) {
    canvas.drawArc(
      Rect.fromCenter(center: c, width: r * 2, height: r * 2),
      math.pi,
      math.pi,
      false,
      p,
    );
  }

  void _sparkle(Canvas canvas, Offset c, double r) {
    final paint = Paint()..color = Colors.white.withOpacity(0.9);
    _star(canvas, c, r, paint);
    _star(canvas, Offset(c.dx + r * 1.8, c.dy + r * 1.4), r * 0.6, paint);
  }

  void _star(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _blush(Canvas canvas, Offset center, double r) {
    final paint = Paint()..color = Colors.pink.withOpacity(0.25);
    canvas.drawCircle(
      Offset(center.dx - r * 0.5, center.dy + r * 0.1),
      r * 0.14,
      paint,
    );
    canvas.drawCircle(
      Offset(center.dx + r * 0.5, center.dy + r * 0.1),
      r * 0.14,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _BlobPainter oldDelegate) =>
      oldDelegate.mood != mood ||
      oldDelegate.color != color ||
      oldDelegate.variant != variant;
}

/// =============================================================================
/// MORNING CHECK-IN HERO — matches the reference screenshot
/// =============================================================================

class MorningMoodHeader extends StatelessWidget {
  final VoidCallback? onTap;

  /// "Morning" / "Afternoon" / "Evening" — swap based on time of day.
  final String greeting;
  final String? selectedMood;

  const MorningMoodHeader({
    super.key,
    this.onTap,
    this.greeting = "Morning",
    this.selectedMood,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Container(
          height: 190,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFBFE0F5), Color(0xFFFDFDFD)],
              stops: [0, 0.62],
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Greeting and question positioned cleanly at the top
              Positioned(
                top: 20,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: GoogleFonts.roboto(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF3A3A3A),
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      selectedMood != null ? "FEELING: ${selectedMood!.toUpperCase()} ✨" : "HOW ARE YOU FEELING?",
                      style: GoogleFonts.roboto(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: selectedMood != null ? const Color(0xFFF9388F) : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              // Blobs scaled down and positioned cleanly at the bottom
              Positioned(
                left: -12,
                bottom: 8,
                child: MoodBlob(mood: BlobMood.silly, size: 65, variant: 0),
              ),
              Positioned(
                right: -15,
                bottom: 25,
                child: MoodBlob(mood: BlobMood.sweet, size: 70, variant: 1),
              ),
              Positioned(
                bottom: -15,
                left: 0,
                right: 0,
                child: Center(
                  child: MoodBlob(mood: BlobMood.joyful, size: 80, variant: 2),
                ),
              ),
              Positioned(
                right: -10,
                bottom: -10,
                child: MoodBlob(
                  mood: BlobMood.cool,
                  color: const Color(0xFF6B4A63),
                  size: 60,
                  variant: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circleIconButton(IconData icon) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.5),
        border: Border.all(color: Colors.white.withOpacity(0.8)),
      ),
      child: Icon(icon, size: 20, color: Colors.black87),
    );
  }
}

/// =============================================================================
/// COMPACT "DAILY CHECK-IN" CARD — your original snippet, wired to MoodBlobIcon
/// so the two pieces share the exact same mascot art.
/// =============================================================================

class DailyCheckinCard extends StatelessWidget {
  final BlobMood? latestMood;
  final String? latestMoodLabel;

  /// Passed straight through to your existing MoodCheckinScreen.
  final dynamic state;

  const DailyCheckinCard({
    super.key,
    this.latestMood,
    this.latestMoodLabel,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GestureDetector(
        onTap: () {
          // Navigator.push(
          //   context,
          //   MaterialPageRoute(
          //     builder: (context) => MoodCheckinScreen(state: state),
          //   ),
          // );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFF0E0DA)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              MoodBlobIcon(mood: latestMood ?? BlobMood.joyful, size: 44),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Daily Check-in",
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      latestMoodLabel != null
                          ? "You're feeling $latestMoodLabel today"
                          : "How are you feeling today, bestie?",
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        color: const Color(0xFFA89B94),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFFA89B94)),
            ],
          ),
        ),
      ),
    );
  }
}
