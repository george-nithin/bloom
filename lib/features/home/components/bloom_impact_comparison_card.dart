import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/bloom_theme.dart';

/// Bottom-of-homepage 3D isometric impact comparison card showcasing Bloom's
/// value in the user's active focus mode (Cycle Awareness, Trying to Conceive,
/// or Pregnancy Care), styled in Bloom's warm rose/coral palette.
class BloomImpactComparisonCard extends StatelessWidget {
  final bool isPregnant;
  final bool tryingToConceive;

  const BloomImpactComparisonCard({
    super.key,
    required this.isPregnant,
    required this.tryingToConceive,
  });

  @override
  Widget build(BuildContext context) {
    final String headline;
    final String statBadge;
    final String footnote;
    final double bloomBarFactor;

    if (isPregnant) {
      headline = 'Feel more prepared every\nweek of pregnancy*';
      statBadge = '+42%';
      footnote =
          '*Tracking weekly symptoms, hydration & appointments supports calmer prenatal care';
      bloomBarFactor = 0.86;
    } else if (tryingToConceive) {
      headline = '31% higher chance of\nsuccessful conception*';
      statBadge = '+31%';
      footnote =
          '*Fecundability in relation to use of mobile cycle-tracking apps (2020)';
      bloomBarFactor = 0.82;
    } else {
      headline = '87% better cycle &\nsymptom awareness*';
      statBadge = '+87%';
      footnote =
          '*Consistent tracking of cycle phases, daily symptoms & self-care helps anticipate shifts earlier';
      bloomBarFactor = 0.90;
    }

    return Container(
      key: const ValueKey('bloom_impact_comparison_card'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: BloomColors.primary.withValues(alpha: 0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.08),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Headline
          Text(
            headline,
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: BloomColors.textDark,
              height: 1.25,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 22),

          // 3D Isometric Comparison Bar Chart
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.35, end: 1.0),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutCubic,
            builder: (context, animValue, _) {
              return SizedBox(
                height: 210,
                width: double.infinity,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Soft pink radial top glow behind the Bloom bar
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _IsometricComparisonPainter(
                          leftBarFraction: 0.50,
                          rightBarFraction: bloomBarFactor * animValue,
                        ),
                      ),
                    ),

                    // "Without Bloom" label above left bar
                    Positioned(
                      left: 0,
                      right: MediaQuery.of(context).size.width * 0.42,
                      top: 66,
                      child: Center(
                        child: Text(
                          'Without Bloom',
                          style: GoogleFonts.roboto(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF5D4F54),
                          ),
                        ),
                      ),
                    ),

                    // "Bloom" brand label above right bar
                    Positioned(
                      left: MediaQuery.of(context).size.width * 0.42,
                      right: 0,
                      top: 2,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => const LinearGradient(
                              colors: [
                                BloomColors.primary,
                                Color(0xFFE85D8A),
                                BloomColors.gradientBottom,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ).createShader(bounds),
                            child: Text(
                              'Bloom',
                              style: GoogleFonts.roboto(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                fontStyle: FontStyle.italic,
                                letterSpacing: -0.6,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 16,
                            color: BloomColors.primary,
                          ),
                        ],
                      ),
                    ),

                    // Bold white stat overlay on the Bloom 3D bar
                    Positioned(
                      left: MediaQuery.of(context).size.width * 0.42,
                      right: 0,
                      top: 86,
                      child: Center(
                        child: Text(
                          statBadge,
                          style: GoogleFonts.roboto(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -0.4,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.14),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 8),

          // Research / wellness footnote
          Text(
            footnote,
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 11.5,
              color: const Color(0xFF8C7B78),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _IsometricComparisonPainter extends CustomPainter {
  final double leftBarFraction;
  final double rightBarFraction;

  const _IsometricComparisonPainter({
    required this.leftBarFraction,
    required this.rightBarFraction,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double baseY = size.height - 6;
    final double chartTop = 38;
    final double usableHeight = baseY - chartTop;

    // 1. Subtle horizontal dashed guide lines
    _drawDashedLine(
      canvas,
      y: chartTop + usableHeight * (1 - rightBarFraction) - 6,
      width: size.width,
      color: BloomColors.primary.withValues(alpha: 0.42),
    );
    _drawDashedLine(
      canvas,
      y: chartTop + usableHeight * (1 - leftBarFraction) - 6,
      width: size.width,
      color: const Color(0xFFDCD3D6),
    );
    _drawDashedLine(
      canvas,
      y: baseY - 26,
      width: size.width,
      color: const Color(0xFFECE6E8),
    );

    // 2. Left 3D isometric prism ("Without Bloom")
    final double barWidth = (size.width * 0.34).clamp(84.0, 126.0);
    final double leftCenterX = size.width * 0.25;
    final double leftTopY = chartTop + usableHeight * (1 - leftBarFraction);

    _drawIsometricPrism(
      canvas,
      centerX: leftCenterX,
      topY: leftTopY,
      bottomY: baseY,
      width: barWidth,
      topFaceColor: const Color(0xFFEEE8EA),
      leftFaceColors: const [
        Color(0xFFE0D9DC),
        Color(0xFFECE7E9),
        Color(0x00FFFFFF),
      ],
      rightFaceColors: const [
        Color(0xFFCFC6CA),
        Color(0xFFE5DFE2),
        Color(0x00FFFFFF),
      ],
    );

    // 3. Right 3D isometric prism ("Bloom" — rose to coral fade)
    final double rightCenterX = size.width * 0.74;
    final double rightTopY = chartTop + usableHeight * (1 - rightBarFraction);

    _drawIsometricPrism(
      canvas,
      centerX: rightCenterX,
      topY: rightTopY,
      bottomY: baseY,
      width: barWidth,
      topFaceColor: const Color(0xFFFF78B4),
      leftFaceColors: const [
        BloomColors.primary,
        Color(0xFFF67BA8),
        Color(0x00FFF2F7),
      ],
      rightFaceColors: const [
        Color(0xFFD92677),
        Color(0xFFE86694),
        Color(0x00FFF2F7),
      ],
    );
  }

  void _drawDashedLine(
    Canvas canvas, {
    required double y,
    required double width,
    required Color color,
  }) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    const double dash = 5;
    const double gap = 5;
    double x = 0;
    while (x < width) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + dash).clamp(0.0, width), y),
        paint,
      );
      x += dash + gap;
    }
  }

  void _drawIsometricPrism(
    Canvas canvas, {
    required double centerX,
    required double topY,
    required double bottomY,
    required double width,
    required Color topFaceColor,
    required List<Color> leftFaceColors,
    required List<Color> rightFaceColors,
  }) {
    final double halfW = width / 2;
    const double depthY = 14.0;

    // Top diamond face
    final topPath = Path()
      ..moveTo(centerX, topY - depthY)
      ..lineTo(centerX + halfW, topY)
      ..lineTo(centerX, topY + depthY)
      ..lineTo(centerX - halfW, topY)
      ..close();
    canvas.drawPath(topPath, Paint()..color = topFaceColor);

    // Left vertical face
    final leftPath = Path()
      ..moveTo(centerX - halfW, topY)
      ..lineTo(centerX, topY + depthY)
      ..lineTo(centerX, bottomY)
      ..lineTo(centerX - halfW, bottomY)
      ..close();
    final leftShader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const [0.0, 0.58, 1.0],
      colors: leftFaceColors,
    ).createShader(Rect.fromLTRB(centerX - halfW, topY, centerX, bottomY));
    canvas.drawPath(leftPath, Paint()..shader = leftShader);

    // Right vertical face
    final rightPath = Path()
      ..moveTo(centerX, topY + depthY)
      ..lineTo(centerX + halfW, topY)
      ..lineTo(centerX + halfW, bottomY)
      ..lineTo(centerX, bottomY)
      ..close();
    final rightShader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: const [0.0, 0.58, 1.0],
      colors: rightFaceColors,
    ).createShader(Rect.fromLTRB(centerX, topY, centerX + halfW, bottomY));
    canvas.drawPath(rightPath, Paint()..shader = rightShader);
  }

  @override
  bool shouldRepaint(covariant _IsometricComparisonPainter oldDelegate) {
    return oldDelegate.leftBarFraction != leftBarFraction ||
        oldDelegate.rightBarFraction != rightBarFraction;
  }
}
