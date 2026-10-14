import 'package:flutter/material.dart';
import '../../../../theme/bloom_theme.dart';
import '../theme/week_detail_theme.dart';

class MetricCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String? topTrailingText;
  final Widget? trailingChart;

  const MetricCard({
    Key? key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    this.topTrailingText,
    this.trailingChart,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icon Container
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          // Texts
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.sf(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.sf(
                    fontSize: 13,
                    color: BloomColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // Trailing
          if (topTrailingText != null || trailingChart != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (topTrailingText != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        topTrailingText!,
                        style: AppTextStyles.sf(
                          fontSize: 12,
                          color: BloomColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 14,
                        color: BloomColors.textMuted.withOpacity(0.5),
                      ),
                    ],
                  ),
                if (topTrailingText != null && trailingChart != null)
                  const SizedBox(height: 8),
                if (trailingChart != null) trailingChart!,
              ],
            ),
        ],
      ),
    );
  }
}

class MockLineChart extends StatelessWidget {
  final Color color;
  final bool smooth;
  const MockLineChart({Key? key, required this.color, this.smooth = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 70,
      height: 20,
      child: CustomPaint(
        painter: _MockLineChartPainter(color, smooth),
      ),
    );
  }
}

class _MockLineChartPainter extends CustomPainter {
  final Color color;
  final bool smooth;
  _MockLineChartPainter(this.color, this.smooth);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    final dotBorderPaint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final path = Path();
    
    // Create a mock curve
    final points = [
      Offset(0, size.height * 0.8),
      Offset(size.width * 0.25, size.height * 0.9),
      Offset(size.width * 0.5, size.height * 0.4),
      Offset(size.width * 0.75, size.height * 0.5),
      Offset(size.width, size.height * 0.1),
    ];

    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      if (smooth) {
        // Cubic bezier for smoothness
        final prev = points[i - 1];
        final curr = points[i];
        final cp1 = Offset(prev.dx + (curr.dx - prev.dx) / 2, prev.dy);
        final cp2 = Offset(prev.dx + (curr.dx - prev.dx) / 2, curr.dy);
        path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, curr.dx, curr.dy);
      } else {
        path.lineTo(points[i].dx, points[i].dy);
      }
    }

    canvas.drawPath(path, paint);

    // Draw little circles on the points
    for (int i = 0; i < points.length; i++) {
      // Last two points faded in the design reference
      if (i >= points.length - 2) {
        dotBorderPaint.color = color.withOpacity(0.3);
        paint.color = color.withOpacity(0.3);
      }
      canvas.drawCircle(points[i], 3, dotPaint);
      canvas.drawCircle(points[i], 3, dotBorderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MockLineChartPainter oldDelegate) => oldDelegate.color != color;
}

class MockProgressTrack extends StatelessWidget {
  final Color color;
  const MockProgressTrack({Key? key, required this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 70,
      height: 14,
      child: CustomPaint(
        painter: _MockProgressTrackPainter(color),
      ),
    );
  }
}

class _MockProgressTrackPainter extends CustomPainter {
  final Color color;
  _MockProgressTrackPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final trackPaint = Paint()
      ..color = color.withOpacity(0.2)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final y = size.height / 2;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), trackPaint);
    canvas.drawLine(Offset(size.width * 0.4, y), Offset(size.width, y), fillPaint);
    
    // Draw cross hatches
    for (int i = 0; i < 4; i++) {
      final x = size.width * (0.1 + i * 0.25);
      final tickColor = x >= size.width * 0.4 ? color : color.withOpacity(0.2);
      final tickPaint = Paint()
        ..color = tickColor
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(x, y - 4), Offset(x, y + 4), tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MockProgressTrackPainter oldDelegate) => oldDelegate.color != color;
}
