import 'dart:math';
import 'package:flutter/material.dart';

class AnimatedLiquidHeart extends StatefulWidget {
  final double fillPercentage; // 0.0 to 1.0
  final Color baseColor;
  final Color liquidColor;

  const AnimatedLiquidHeart({
    Key? key,
    required this.fillPercentage,
    this.baseColor = const Color(0xFFF3E8FF), // Light purple
    this.liquidColor = const Color(0xFF8B5CF6), // Deep purple
  }) : super(key: key);

  @override
  State<AnimatedLiquidHeart> createState() => _AnimatedLiquidHeartState();
}

class _AnimatedLiquidHeartState extends State<AnimatedLiquidHeart> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background soft shadow
          Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.liquidColor.withValues(alpha: 0.15),
                  blurRadius: 24,
                  spreadRadius: 8,
                ),
              ],
            ),
          ),
          
          // White backplate
          Container(
            width: 140,
            height: 140,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),

          // The Liquid Heart
          ClipPath(
            clipper: _HeartClipper(),
            child: Container(
              width: 110,
              height: 110,
              color: widget.baseColor,
              child: AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _LiquidPainter(
                      fillPercentage: widget.fillPercentage,
                      animationValue: _animationController.value,
                      liquidColor: widget.liquidColor,
                    ),
                  );
                },
              ),
            ),
          ),
          
          // Percentage Text
          Text(
            "${(widget.fillPercentage * 100).toInt()}%",
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeartClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    double width = size.width;
    double height = size.height;
    Path path = Path();
    
    path.moveTo(width / 2, height / 5);
    path.cubicTo(5 * width / 14, 0,
        0, height / 15,
        width / 28, 2 * height / 5);
    path.cubicTo(width / 14, 2 * height / 3,
        3 * width / 7, 5 * height / 6,
        width / 2, height);
    path.cubicTo(4 * width / 7, 5 * height / 6,
        13 * width / 14, 2 * height / 3,
        27 * width / 28, 2 * height / 5);
    path.cubicTo(width, height / 15,
        9 * width / 14, 0,
        width / 2, height / 5);
    
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class _LiquidPainter extends CustomPainter {
  final double fillPercentage;
  final double animationValue;
  final Color liquidColor;

  _LiquidPainter({
    required this.fillPercentage,
    required this.animationValue,
    required this.liquidColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (fillPercentage == 0.0) return;

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          liquidColor.withValues(alpha: 0.7),
          liquidColor,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path = Path();
    
    // Wave parameters
    final waveHeight = 5.0; // Amplitude
    final waveLength = size.width;
    
    // Base y-level for the liquid (0.0 is top, 1.0 is bottom)
    final fillLevel = size.height - (size.height * fillPercentage);

    path.moveTo(0, size.height);
    path.lineTo(0, fillLevel);

    for (double i = 0; i <= size.width; i++) {
      // Sine wave calculation
      final waveOffset = animationValue * 2 * pi;
      final y = fillLevel + sin((i / waveLength * 2 * pi) + waveOffset) * waveHeight;
      path.lineTo(i, y);
    }

    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LiquidPainter oldDelegate) {
    return oldDelegate.fillPercentage != fillPercentage ||
           oldDelegate.animationValue != animationValue;
  }
}
