import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum WhoopCardTheme {
  cyanSleep,
  pinkCycle,
  amberEnergy,
  purpleMood,
}

class WhoopWaveCard extends StatelessWidget {
  final String title;
  final String score;
  final String startTime;
  final String startLabel;
  final String endTime;
  final String endLabel;
  final String peakLabel;
  final String peakValue;
  final String buttonText;
  final VoidCallback? onButtonPressed;
  final WhoopCardTheme theme;
  final bool showStackedHeaders;
  final String? stackedHeader1Score;
  final String? stackedHeader2Score;

  const WhoopWaveCard({
    Key? key,
    required this.title,
    required this.score,
    required this.startTime,
    required this.startLabel,
    required this.endTime,
    required this.endLabel,
    required this.peakLabel,
    required this.peakValue,
    required this.buttonText,
    this.onButtonPressed,
    this.theme = WhoopCardTheme.cyanSleep,
    this.showStackedHeaders = true,
    this.stackedHeader1Score = "58",
    this.stackedHeader2Score = "92",
  }) : super(key: key);

  List<Color> get _gradientColors {
    switch (theme) {
      case WhoopCardTheme.cyanSleep:
        return const [Color(0xFFE3F7FA), Color(0xFFD3EFFF), Color(0xFFEDF8FC)];
      case WhoopCardTheme.pinkCycle:
        return const [Color(0xFFFFEEF3), Color(0xFFFFD8E4), Color(0xFFFFF4F7)];
      case WhoopCardTheme.amberEnergy:
        return const [Color(0xFFFFF5E6), Color(0xFFFFE0B2), Color(0xFFFFF9F0)];
      case WhoopCardTheme.purpleMood:
        return const [Color(0xFFF3E5F5), Color(0xFFE1BEE7), Color(0xFFFAF5FB)];
    }
  }

  Color get _accentColor {
    switch (theme) {
      case WhoopCardTheme.cyanSleep:
        return const [Color(0xFF007799), Color(0xFF0088AA)][0];
      case WhoopCardTheme.pinkCycle:
        return const Color(0xFFD81B60);
      case WhoopCardTheme.amberEnergy:
        return const Color(0xFFE65100);
      case WhoopCardTheme.purpleMood:
        return const Color(0xFF6A1B9A);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            // Peek Stacked Card 2 (Furthest Back)
            if (showStackedHeaders && stackedHeader2Score != null)
              Positioned(
                top: -24,
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.72,
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFCE4EC), Color(0xFFF8BBD0)],
                    ),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Text(
                      stackedHeader2Score!,
                      style: GoogleFonts.spaceMono(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                  ),
                ),
              ),

            // Peek Stacked Card 1 (Middle)
            if (showStackedHeaders && stackedHeader1Score != null)
              Positioned(
                top: -12,
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.80,
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFEBEE), Color(0xFFFFCDD2)],
                    ),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Text(
                      stackedHeader1Score!,
                      style: GoogleFonts.spaceMono(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                  ),
                ),
              ),

            // Main Foreground WHOOP Glassmorphic Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _gradientColors,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.07),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.8),
                    blurRadius: 10,
                    offset: const Offset(-2, -2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Big Score Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.spaceMono(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1F1D1C),
                        ),
                      ),
                      Text(
                        score,
                        style: GoogleFonts.spaceMono(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1F1D1C),
                          height: 0.9,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Time Range / Icon Bar Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Start Time Node
                      Row(
                        children: [
                          Icon(Icons.bedtime_outlined, size: 16, color: _accentColor),
                          const SizedBox(width: 6),
                          Text(
                            startTime,
                            style: GoogleFonts.spaceMono(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2D2C2B),
                            ),
                          ),
                        ],
                      ),
                      // Arrow Connector
                      Row(
                        children: [
                          Text(
                            "---",
                            style: GoogleFonts.spaceMono(
                              fontSize: 14,
                              color: const Color(0xFF9E9A96),
                              letterSpacing: 2,
                            ),
                          ),
                          Icon(Icons.arrow_forward, size: 14, color: const Color(0xFF9E9A96)),
                          Text(
                            "-->",
                            style: GoogleFonts.spaceMono(
                              fontSize: 14,
                              color: const Color(0xFF9E9A96),
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                      // End Time Node
                      Row(
                        children: [
                          Icon(Icons.wb_sunny_outlined, size: 16, color: _accentColor),
                          const SizedBox(width: 6),
                          Text(
                            endTime,
                            style: GoogleFonts.spaceMono(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2D2C2B),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Subtitles Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        startLabel,
                        style: GoogleFonts.spaceMono(
                          fontSize: 11,
                          color: const Color(0xFF8A8480),
                        ),
                      ),
                      Text(
                        endLabel,
                        style: GoogleFonts.spaceMono(
                          fontSize: 11,
                          color: const Color(0xFF8A8480),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Sinusoidal Bell Curve Wave Graph
                  SizedBox(
                    height: 110,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: SinusoidalWavePainter(
                        peakLabel: peakLabel,
                        peakValue: peakValue,
                        accentColor: const Color(0xFF1F1D1C),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Dark Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: onButtonPressed ?? () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F0E0D),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      child: Text(
                        buttonText,
                        style: GoogleFonts.spaceMono(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class SinusoidalWavePainter extends CustomPainter {
  final String peakLabel;
  final String peakValue;
  final Color accentColor;

  SinusoidalWavePainter({
    required this.peakLabel,
    required this.peakValue,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    // Peak center is at (width * 0.5, height * 0.35)
    final peakX = width * 0.5;
    final peakY = height * 0.35;
    final baselineY = height * 0.85;

    // Build smooth Bezier Bell Curve Path
    final path = Path();
    path.moveTo(0, baselineY);

    // Left curve up to peak
    path.cubicTo(
      width * 0.25, baselineY,
      width * 0.32, peakY,
      peakX, peakY,
    );

    // Right curve down from peak
    path.cubicTo(
      width * 0.68, peakY,
      width * 0.75, baselineY,
      width, baselineY,
    );

    // 1. Draw dashed curve line
    final dashPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      double distance = 0.0;
      const double dashWidth = 7.0;
      const double dashSpace = 5.0;
      bool draw = true;

      while (distance < metric.length) {
        final double len = math.min(dashWidth, metric.length - distance);
        if (draw) {
          final extractPath = metric.extractPath(distance, distance + len);
          canvas.drawPath(extractPath, dashPaint);
        }
        distance += len + (draw ? dashSpace : 0);
        draw = !draw;
      }
    }

    // 2. Draw Start and End Dot Nodes
    final dotPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(0, baselineY), 3.5, dotPaint);
    canvas.drawCircle(Offset(width, baselineY), 3.5, dotPaint);

    // 3. Draw Peak Labels Text Above Curve Peak
    final TextPainter tpLabel = TextPainter(
      text: TextSpan(
        text: peakLabel,
        style: GoogleFonts.spaceMono(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF2D2C2B),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tpLabel.layout();
    tpLabel.paint(canvas, Offset(peakX - (tpLabel.width / 2), peakY - 32));

    final TextPainter tpValue = TextPainter(
      text: TextSpan(
        text: peakValue,
        style: GoogleFonts.spaceMono(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF1F1D1C),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tpValue.layout();
    tpValue.paint(canvas, Offset(peakX - (tpValue.width / 2), peakY - 18));
  }

  @override
  bool shouldRepaint(covariant SinusoidalWavePainter oldDelegate) {
    return oldDelegate.peakLabel != peakLabel ||
        oldDelegate.peakValue != peakValue ||
        oldDelegate.accentColor != accentColor;
  }
}
