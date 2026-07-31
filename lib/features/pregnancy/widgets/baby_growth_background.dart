import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Animated floating & breathing baby growth image with soft ambient background blending
class AnimatedBabyGrowthImage extends StatefulWidget {
  final String assetPath;
  final double size;

  const AnimatedBabyGrowthImage({
    Key? key,
    required this.assetPath,
    this.size = 180,
  }) : super(key: key);

  @override
  State<AnimatedBabyGrowthImage> createState() =>
      _AnimatedBabyGrowthImageState();
}

class _AnimatedBabyGrowthImageState extends State<AnimatedBabyGrowthImage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -10.0, end: 10.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final floatY = _floatAnimation.value;
        final scale = _scaleAnimation.value;
        final glowOpacity = _glowAnimation.value;

        return SizedBox(
          width: widget.size * 1.5,
          height: widget.size * 1.5,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Soft ambient gradient aura behind image that smoothly blends into background
              Container(
                width: widget.size * 1.4,
                height: widget.size * 1.4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFFB3C6).withValues(alpha: 0.45 * glowOpacity),
                      const Color(0xFFFFD1DC).withValues(alpha: 0.25 * glowOpacity),
                      const Color(0xFFFFF5F8).withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),
              // Floating and breathing animated PNG image
              Transform.translate(
                offset: Offset(0, floatY),
                child: Transform.scale(
                  scale: scale,
                  child: SizedBox(
                    width: widget.size,
                    height: widget.size,
                    child: Image.asset(
                      widget.assetPath,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Legacy container kept for backwards compatibility
class BabyGrowthBackground extends StatelessWidget {
  const BabyGrowthBackground({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

/// Animated motion background container for the Pregnancy Hub top section
class PregnancyTopMotionBackground extends StatefulWidget {
  final Widget child;

  const PregnancyTopMotionBackground({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  State<PregnancyTopMotionBackground> createState() =>
      _PregnancyTopMotionBackgroundState();
}

class _PregnancyTopMotionBackgroundState
    extends State<PregnancyTopMotionBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: _TopWavePainter(progress: _controller.value),
                );
              },
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _TopWavePainter extends CustomPainter {
  final double progress;

  _TopWavePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final angle = progress * 2 * math.pi;

    // Soft Blush Pink Ambient Wave - smoothly blending into background
    final wavePaint1 = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFFFD6E0).withValues(alpha: 0.35),
          const Color(0xFFFFE3EC).withValues(alpha: 0.18),
          const Color(0xFFFFF5F8).withValues(alpha: 0.0),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final path1 = Path();
    path1.moveTo(0, 0);
    path1.lineTo(0, h * 0.72);

    final dy1 = math.sin(angle) * 16;
    path1.cubicTo(
      w * 0.30,
      h * 0.85 + dy1,
      w * 0.70,
      h * 0.55 - dy1,
      w,
      h * 0.78,
    );
    path1.lineTo(w, 0);
    path1.close();
    canvas.drawPath(path1, wavePaint1);

    // Soft Rose Lavender Ambient Wave - smoothly blending
    final wavePaint2 = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFFFCCE1).withValues(alpha: 0.25),
          const Color(0xFFE8D3F5).withValues(alpha: 0.12),
          const Color(0xFFFFF5F8).withValues(alpha: 0.0),
        ],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final path2 = Path();
    path2.moveTo(0, 0);
    path2.lineTo(0, h * 0.65);

    final dy2 = math.cos(angle) * 18;
    path2.cubicTo(
      w * 0.40,
      h * 0.50 - dy2,
      w * 0.65,
      h * 0.90 + dy2,
      w,
      h * 0.70,
    );
    path2.lineTo(w, 0);
    path2.close();
    canvas.drawPath(path2, wavePaint2);
  }

  @override
  bool shouldRepaint(covariant _TopWavePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
