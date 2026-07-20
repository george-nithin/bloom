import 'dart:math';
import 'package:flutter/material.dart';



enum PatternType { dots, rings, wave, molecule, burst, zigzag }

abstract class PatternPainter extends CustomPainter {
  final Color color;
  PatternPainter(this.color);
}

class DotsPainter extends PatternPainter {
  DotsPainter(super.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final points = [
      Offset(size.width * 0.2, size.height * 0.25),
      Offset(size.width * 0.7, size.height * 0.2),
      Offset(size.width * 0.5, size.height * 0.5),
      Offset(size.width * 0.25, size.height * 0.75),
      Offset(size.width * 0.8, size.height * 0.7),
    ];
    const radii = [2.5, 1.8, 3.0, 2.0, 1.5];
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], radii[i], paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RingsPainter extends PatternPainter {
  RingsPainter(super.color);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(center, size.width * 0.22, paint);
    paint.color = color.withValues(alpha: 0.6);
    canvas.drawCircle(center, size.width * 0.36, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class WavePainter extends PatternPainter {
  WavePainter(super.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final path = Path()..moveTo(0, size.height * 0.65);
    for (double x = 0; x <= size.width; x += 2) {
      final y =
          size.height * 0.65 +
          sin(x / size.width * 2 * pi * 1.5) * size.height * 0.12;
      path.lineTo(x, y);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MoleculePainter extends PatternPainter {
  MoleculePainter(super.color);
  @override
  void paint(Canvas canvas, Size size) {
    final nodes = [
      Offset(size.width * 0.3, size.height * 0.3),
      Offset(size.width * 0.7, size.height * 0.25),
      Offset(size.width * 0.5, size.height * 0.6),
      Offset(size.width * 0.75, size.height * 0.75),
    ];
    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 1.2;
    canvas.drawLine(nodes[0], nodes[1], linePaint);
    canvas.drawLine(nodes[1], nodes[2], linePaint);
    canvas.drawLine(nodes[2], nodes[3], linePaint);
    final dotPaint = Paint()..color = color;
    for (final n in nodes) {
      canvas.drawCircle(n, 2.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BurstPainter extends PatternPainter {
  BurstPainter(super.color);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    const rays = 8;
    for (int i = 0; i < rays; i++) {
      final angle = (2 * pi / rays) * i;
      final inner = Offset(
        center.dx + cos(angle) * size.width * 0.28,
        center.dy + sin(angle) * size.height * 0.28,
      );
      final outer = Offset(
        center.dx + cos(angle) * size.width * 0.44,
        center.dy + sin(angle) * size.height * 0.44,
      );
      canvas.drawLine(inner, outer, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ZigzagPainter extends PatternPainter {
  ZigzagPainter(super.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(0, h * 0.6)
      ..lineTo(w * 0.25, h * 0.6)
      ..lineTo(w * 0.35, h * 0.15)
      ..lineTo(w * 0.45, h * 0.85)
      ..lineTo(w * 0.55, h * 0.6)
      ..lineTo(w, h * 0.6);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

CustomPainter patternPainter(PatternType type, Color color) {
  switch (type) {
    case PatternType.dots:
      return DotsPainter(color);
    case PatternType.rings:
      return RingsPainter(color);
    case PatternType.wave:
      return WavePainter(color);
    case PatternType.molecule:
      return MoleculePainter(color);
    case PatternType.burst:
      return BurstPainter(color);
    case PatternType.zigzag:
      return ZigzagPainter(color);
  }
}

class GrowthRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  GrowthRingPainter(this.progress, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;
    final bgPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, bgPaint);
    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant GrowthRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class BabyCharacterPainter extends CustomPainter {
  final double progress;
  final Color color;
  BabyCharacterPainter(this.progress, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final scale = 0.4 + progress * 0.6;
    final center = Offset(size.width / 2, size.height / 2 + 6);
    final guidePaint = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 2 - 4,
      guidePaint,
    );
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.translate(-center.dx, -center.dy);
    final bodyPaint = Paint()..color = color.withValues(alpha: 0.9);
    final path = Path();
    path.moveTo(center.dx - 32, center.dy + 6);
    path.cubicTo(
      center.dx - 46,
      center.dy + 34,
      center.dx - 24,
      center.dy + 56,
      center.dx,
      center.dy + 52,
    );
    path.cubicTo(
      center.dx + 28,
      center.dy + 48,
      center.dx + 40,
      center.dy + 20,
      center.dx + 26,
      center.dy - 4,
    );
    path.cubicTo(
      center.dx + 20,
      center.dy - 20,
      center.dx - 20,
      center.dy - 18,
      center.dx - 32,
      center.dy + 6,
    );
    path.close();
    canvas.drawPath(path, bodyPaint);
    canvas.drawCircle(Offset(center.dx - 4, center.dy - 28), 22, bodyPaint);
    final facePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(center.dx - 12, center.dy - 28),
        radius: 4,
      ),
      0.2,
      2.7,
      false,
      facePaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(center.dx + 4, center.dy - 28), radius: 4),
      0.2,
      2.7,
      false,
      facePaint,
    );
    final smilePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(center.dx - 4, center.dy - 20), radius: 6),
      0.3,
      2.5,
      false,
      smilePaint,
    );
    final cheekPaint = Paint()..color = Colors.white.withValues(alpha: 0.35);
    canvas.drawCircle(Offset(center.dx - 20, center.dy - 22), 3.2, cheekPaint);
    canvas.drawCircle(Offset(center.dx + 12, center.dy - 22), 3.2, cheekPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BabyCharacterPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class MoonPainter extends CustomPainter {
  final Color color;
  MoonPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.18);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    canvas.drawCircle(center, radius, paint);
    final cutPaint = Paint()..color = const Color(0xFFF8F6FC); // scaffoldBg
    canvas.drawCircle(
      Offset(center.dx + radius * 0.45, center.dy - radius * 0.15),
      radius * 0.85,
      cutPaint,
    );
    final starPaint = Paint()..color = color.withValues(alpha: 0.4);
    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 0.75),
      2,
      starPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.9),
      1.4,
      starPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MoodWavePainter extends CustomPainter {
  final Color color;
  MoodWavePainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final path = Path()..moveTo(0, size.height * 0.5);
    final points = [0.5, 0.2, 0.7, 0.35, 0.6, 0.15, 0.5];
    for (var i = 0; i < points.length; i++) {
      final x = size.width * (i / (points.length - 1));
      final y = size.height * points[i];
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
    final dotPaint = Paint()..color = color;
    for (var i = 0; i < points.length; i++) {
      final x = size.width * (i / (points.length - 1));
      final y = size.height * points[i];
      canvas.drawCircle(Offset(x, y), 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SoftBlobsPainter extends CustomPainter {
  final Color color;
  SoftBlobsPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()..color = color.withValues(alpha: 0.10);
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.15),
      size.width * 0.28,
      p1,
    );
    final p2 = Paint()..color = const Color(0xFF6BCB9B).withValues(alpha: 0.10);
    canvas.drawCircle(
      Offset(size.width * 0.1, size.height * 0.9),
      size.width * 0.24,
      p2,
    );
    final p3 = Paint()..color = const Color(0xFFB07FD4).withValues(alpha: 0.08);
    canvas.drawCircle(
      Offset(size.width * 0.75, size.height * 0.85),
      size.width * 0.18,
      p3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BlobBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()..color = Colors.white.withValues(alpha: 0.08);
    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 0.2),
      size.width * 0.22,
      p1,
    );
    final p2 = Paint()..color = Colors.white.withValues(alpha: 0.06);
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.75),
      size.width * 0.3,
      p2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
