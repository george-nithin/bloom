import 'dart:math';
import 'package:flutter/material.dart';

class WellnessGauge extends StatefulWidget {
  final int score; // 0 to 100
  final double size;

  const WellnessGauge({
    Key? key,
    required this.score,
    this.size = 200,
  }) : super(key: key);

  @override
  State<WellnessGauge> createState() => _WellnessGaugeState();
}

class _WellnessGaugeState extends State<WellnessGauge> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _animation = Tween<double>(begin: 0, end: widget.score.toDouble()).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant WellnessGauge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.score != widget.score) {
      _animation = Tween<double>(begin: _animation.value, end: widget.score.toDouble()).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _getLevelText(int s) {
    if (s <= 20) return "Excellent";
    if (s <= 40) return "Good";
    if (s <= 60) return "Moderate";
    if (s <= 80) return "Elevated";
    return "High Priority";
  }

  Color _getLevelColor(int s) {
    if (s <= 20) return const Color(0xFF4CAF50); // Green
    if (s <= 40) return const Color(0xFF8BC34A); // Light Green
    if (s <= 60) return const Color(0xFFFFEB3B); // Yellow
    if (s <= 80) return const Color(0xFFFF9800); // Orange
    return const Color(0xFFE57373); // Soft Red
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final currentVal = _animation.value;
        return SizedBox(
          width: widget.size,
          height: widget.size / 2 + 30, // semi-circle + space for text
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              CustomPaint(
                size: Size(widget.size, widget.size / 2),
                painter: _GaugePainter(value: currentVal),
              ),
              Positioned(
                bottom: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "${currentVal.toInt()}%",
                      style: TextStyle(
                        fontSize: widget.size * 0.2,
                        fontWeight: FontWeight.bold,
                        color: _getLevelColor(currentVal.toInt()),
                      ),
                    ),
                    Text(
                      _getLevelText(currentVal.toInt()),
                      style: TextStyle(
                        fontSize: widget.size * 0.08,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value; // 0 to 100

  _GaugePainter({required this.value});

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromLTWH(0, 0, size.width, size.height * 2);
    final double startAngle = pi;
    final double sweepAngle = pi;

    // Background Arc
    final bgPaint = Paint()
      ..color = Colors.grey.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle, false, bgPaint);

    // Foreground Arc (Gradient)
    final sweepGradient = SweepGradient(
      startAngle: pi,
      endAngle: 2 * pi,
      colors: const [
        Color(0xFF4CAF50), // Green
        Color(0xFF8BC34A), // Light Green
        Color(0xFFFFEB3B), // Yellow
        Color(0xFFFF9800), // Orange
        Color(0xFFE57373), // Soft Red
      ],
      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
    );

    final fgPaint = Paint()
      ..shader = sweepGradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;

    final double currentSweepAngle = (value / 100) * pi;
    if (currentSweepAngle > 0) {
      canvas.drawArc(rect, startAngle, currentSweepAngle, false, fgPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.value != value;
  }
}
