import 'package:flutter/material.dart';
import 'dart:math' as math;

class BabyGrowthBackground extends StatefulWidget {
  const BabyGrowthBackground({Key? key}) : super(key: key);

  @override
  State<BabyGrowthBackground> createState() => _BabyGrowthBackgroundState();
}

class _BabyGrowthBackgroundState extends State<BabyGrowthBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _CurlyLinesPainter(progress: _controller.value),
          );
        },
      ),
    );
  }
}

class _CurlyLinesPainter extends CustomPainter {
  final double progress;

  _CurlyLinesPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.45;

    // Create a softly moving organic background blob
    final paint1 = Paint()
      ..color = const Color(0xFFFFB1CD).withOpacity(0.15)
      ..style = PaintingStyle.fill;
      
    final paint2 = Paint()
      ..color = const Color(0xFFFC5C82).withOpacity(0.1)
      ..style = PaintingStyle.fill;

    // Moving curly dashed lines
    final linePaint = Paint()
      ..color = const Color(0xFFFC5C82).withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    
    // Rotate the entire canvas slowly
    canvas.rotate(progress * 2 * math.pi);

    // Draw background soft blobs with slight offset
    canvas.drawCircle(Offset(radius * 0.1, 0), radius * 0.9, paint1);
    canvas.drawCircle(Offset(-radius * 0.1, radius * 0.1), radius * 0.85, paint2);

    // Draw concentric curly/wavy lines
    for (int i = 0; i < 3; i++) {
      final r = radius * (0.6 + (i * 0.2));
      final path = Path();
      
      const numPoints = 40;
      for (int j = 0; j <= numPoints; j++) {
        final angle = (j / numPoints) * 2 * math.pi;
        // Add sine wave displacement that moves over time
        final waveOffset = 8.0 * (i + 1);
        final currentRadius = r + math.sin(angle * (4 + i) + (progress * 2 * math.pi)) * waveOffset;
        
        final x = math.cos(angle) * currentRadius;
        final y = math.sin(angle) * currentRadius;
        
        if (j == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      
      canvas.drawPath(path, linePaint);
    }
    
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CurlyLinesPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
