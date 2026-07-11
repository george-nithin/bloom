import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PhaseHeroHeader extends StatelessWidget {
  final int dayNumber;
  final String phaseLabel;
  final String dateRange;
  final String pregnancyChanceLabel;
  final VoidCallback onLogPeriod;

  const PhaseHeroHeader({
    Key? key,
    required this.dayNumber,
    required this.phaseLabel,
    required this.dateRange,
    required this.pregnancyChanceLabel,
    required this.onLogPeriod,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final phaseLower = phaseLabel.toLowerCase();
    
    // Determine colors based on phase
    Color blobColor = const Color(0xFFF3FAD2); // Default Follicular (light greenish yellow)
    Color textColor = const Color(0xFFFF50E6); // Pinkish purple as seen in the reference
    
    if (phaseLower.contains('menstrual') || phaseLower.contains('period')) {
      blobColor = const Color(0xFFFFE0E5); // Lighter pink
    } else if (phaseLower.contains('ovulation')) {
      blobColor = const Color(0xFFE2F4C5); // Light green like in the image
    } else if (phaseLower.contains('luteal')) {
      blobColor = const Color(0xFFE2F4C5); // Light green like in the image
    }

    String chanceLevel = "LOW";
    if (pregnancyChanceLabel.toLowerCase().contains("high")) chanceLevel = "HIGH";
    if (pregnancyChanceLabel.toLowerCase().contains("moderate")) chanceLevel = "MODERATE";

    return Container(
      color: const Color(0xFFFAFAEE), // Slight off-white background matching the image
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 24),
          Text(
            _formatPhaseName(phaseLabel),
            style: GoogleFonts.inter(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            dateRange,
            style: GoogleFonts.inter(
              fontSize: 24,
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          
          // Large Custom Painted Blob Emoji
          SizedBox(
            width: 280,
            height: 200,
            child: CustomPaint(
              painter: _PhaseBlobPainter(phase: phaseLower, blobColor: blobColor),
            ),
          ),
          const SizedBox(height: 24),
          
          Container(
            color: Colors.white,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Chances of getting pregnant is ",
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  chanceLevel,
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatPhaseName(String label) {
    if (label.isEmpty) return "";
    final parts = label.split(' ');
    return parts.map((e) => e[0].toUpperCase() + e.substring(1).toLowerCase()).join(' ');
  }
}

class _PhaseBlobPainter extends CustomPainter {
  final String phase;
  final Color blobColor;

  _PhaseBlobPainter({required this.phase, required this.blobColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = blobColor
      ..style = PaintingStyle.fill;
    
    // Draw a large rounded blob centered in the canvas
    final path = Path();
    path.moveTo(size.width * 0.1, size.height * 0.8);
    
    if (phase.contains('menstrual') || phase.contains('period')) {
      // Period blob (flatter, wide)
      path.quadraticBezierTo(size.width * 0.05, size.height * 0.3, size.width * 0.5, size.height * 0.2);
      path.quadraticBezierTo(size.width * 0.95, size.height * 0.3, size.width * 0.9, size.height * 0.8);
      path.quadraticBezierTo(size.width * 0.5, size.height * 1.0, size.width * 0.1, size.height * 0.8);
    } else if (phase.contains('ovulation')) {
      // Ovulation blob (taller, rounder)
      path.quadraticBezierTo(size.width * 0.1, size.height * 0.1, size.width * 0.5, size.height * 0.05);
      path.quadraticBezierTo(size.width * 0.9, size.height * 0.1, size.width * 0.85, size.height * 0.8);
      path.quadraticBezierTo(size.width * 0.5, size.height * 1.0, size.width * 0.1, size.height * 0.8);
    } else if (phase.contains('luteal')) {
      // Luteal blob (medium, slightly lopsided)
      path.quadraticBezierTo(size.width * 0.1, size.height * 0.2, size.width * 0.4, size.height * 0.1);
      path.quadraticBezierTo(size.width * 0.9, size.height * 0.3, size.width * 0.85, size.height * 0.8);
      path.quadraticBezierTo(size.width * 0.5, size.height * 0.95, size.width * 0.1, size.height * 0.8);
    } else {
      // Follicular blob (bouncy)
      path.quadraticBezierTo(size.width * 0.05, size.height * 0.2, size.width * 0.5, size.height * 0.1);
      path.quadraticBezierTo(size.width * 0.95, size.height * 0.2, size.width * 0.9, size.height * 0.8);
      path.quadraticBezierTo(size.width * 0.5, size.height * 0.9, size.width * 0.1, size.height * 0.8);
    }
    
    path.close();
    canvas.drawPath(path, paint);

    // Draw the face based on phase
    final facePaint = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    if (phase.contains('menstrual') || phase.contains('period')) {
      // Sad face > < and frown
      canvas.drawLine(Offset(size.width * 0.4, size.height * 0.6), Offset(size.width * 0.45, size.height * 0.65), facePaint);
      canvas.drawLine(Offset(size.width * 0.45, size.height * 0.65), Offset(size.width * 0.4, size.height * 0.7), facePaint);
      
      canvas.drawLine(Offset(size.width * 0.6, size.height * 0.6), Offset(size.width * 0.55, size.height * 0.65), facePaint);
      canvas.drawLine(Offset(size.width * 0.55, size.height * 0.65), Offset(size.width * 0.6, size.height * 0.7), facePaint);
      
      canvas.drawArc(
        Rect.fromCenter(center: Offset(size.width * 0.5, size.height * 0.8), width: 16, height: 16),
        math.pi,
        math.pi,
        false,
        facePaint,
      );
    } else if (phase.contains('ovulation')) {
      // Heart eyes and smile
      _drawHeart(canvas, Offset(size.width * 0.4, size.height * 0.5), facePaint);
      _drawHeart(canvas, Offset(size.width * 0.6, size.height * 0.5), facePaint);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(size.width * 0.5, size.height * 0.7), width: 24, height: 20),
        0,
        math.pi,
        false,
        facePaint,
      );
    } else if (phase.contains('luteal')) {
      // Annoyed face - - and subtle flat frown
      canvas.drawLine(Offset(size.width * 0.35, size.height * 0.55), Offset(size.width * 0.45, size.height * 0.52), facePaint);
      canvas.drawLine(Offset(size.width * 0.55, size.height * 0.52), Offset(size.width * 0.65, size.height * 0.55), facePaint);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(size.width * 0.5, size.height * 0.7), width: 20, height: 12),
        math.pi,
        math.pi,
        false,
        facePaint,
      );
    } else {
      // Follicular happy face ^ ^ and smile
      canvas.drawLine(Offset(size.width * 0.42, size.height * 0.6), Offset(size.width * 0.38, size.height * 0.55), facePaint);
      canvas.drawLine(Offset(size.width * 0.38, size.height * 0.55), Offset(size.width * 0.34, size.height * 0.6), facePaint);
      
      canvas.drawLine(Offset(size.width * 0.66, size.height * 0.6), Offset(size.width * 0.62, size.height * 0.55), facePaint);
      canvas.drawLine(Offset(size.width * 0.62, size.height * 0.55), Offset(size.width * 0.58, size.height * 0.6), facePaint);

      canvas.drawArc(
        Rect.fromCenter(center: Offset(size.width * 0.5, size.height * 0.7), width: 24, height: 20),
        0,
        math.pi,
        false,
        facePaint,
      );
    }
  }
  
  void _drawHeart(Canvas canvas, Offset center, Paint paint) {
    final path = Path();
    path.moveTo(center.dx, center.dy + 8);
    path.cubicTo(center.dx - 12, center.dy - 6, center.dx - 6, center.dy - 16, center.dx, center.dy - 8);
    path.cubicTo(center.dx + 6, center.dy - 16, center.dx + 12, center.dy - 6, center.dx, center.dy + 8);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PhaseBlobPainter oldDelegate) => 
      oldDelegate.phase != phase || oldDelegate.blobColor != blobColor;
}
