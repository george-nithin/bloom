import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PhaseCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final String dateLabel;
  final String desc;
  final List<Color> gradientColors;
  final Color accentColor;
  final bool isActive;
  final VoidCallback? onTap;

  const PhaseCard({
    required this.title,
    required this.icon,
    required this.dateLabel,
    required this.desc,
    required this.gradientColors,
    required this.accentColor,
    this.isActive = false,
    this.onTap,
  });

  @override
  State<PhaseCard> createState() => PhaseCardState();
}

class PhaseCardState extends State<PhaseCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: 158,
        height: 190,
        margin: const EdgeInsets.only(right: 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Background gradient
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: widget.gradientColors,
                    ),
                  ),
                ),
              ),

              // Decorative slowly-rotating petal flower, bleeding off the corner
              Positioned(
                right: -34,
                bottom: -34,
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, child) => Transform.rotate(
                    angle: _ctrl.value * 2 * math.pi,
                    child: child,
                  ),
                  child: PetalFlower(
                    color: Colors.white.withOpacity(0.30),
                    size: 118,
                  ),
                ),
              ),

              // Small floating sparkle dot for a subtle living feel
              Positioned(
                left: 20,
                top: 78,
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, child) {
                    final dy = math.sin(_ctrl.value * 2 * math.pi) * 4;
                    final op = 0.4 + 0.3 * math.sin(_ctrl.value * 2 * math.pi);
                    return Transform.translate(
                      offset: Offset(0, dy),
                      child: Opacity(opacity: op, child: child),
                    );
                  },
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 34,
                top: 92,
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, child) {
                    final t = (_ctrl.value + 0.4) % 1.0;
                    final dy = math.sin(t * 2 * math.pi) * 3;
                    final op = 0.3 + 0.25 * math.sin(t * 2 * math.pi);
                    return Transform.translate(
                      offset: Offset(0, dy),
                      child: Opacity(opacity: op, child: child),
                    );
                  },
                  child: Container(
                    width: 3.5,
                    height: 3.5,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.75),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            widget.icon,
                            size: 18,
                            color: widget.accentColor,
                          ),
                        ),
                        const Spacer(),
                        if (widget.isActive)
                          AnimatedBuilder(
                            animation: _ctrl,
                            builder: (context, child) {
                              final pulse =
                                  0.85 +
                                  0.15 *
                                      math.sin(_ctrl.value * 2 * math.pi * 3);
                              return Transform.scale(
                                scale: pulse,
                                child: child,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.65),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Now',
                                style: GoogleFonts.roboto(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: widget.accentColor,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Small decorative progress dot, echoing the reference design.
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      widget.title,
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: widget.accentColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.dateLabel,
                      style: GoogleFonts.roboto(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.desc,
                      style: GoogleFonts.roboto(
                        fontSize: 11,
                        color: const Color(0xFF2D1B14).withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PetalFlower extends StatelessWidget {
  final Color color;
  final double size;
  const PetalFlower({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ...List.generate(6, (i) {
            final angle = (i * 60) * math.pi / 180;
            return Transform.rotate(
              angle: angle,
              child: Align(
                alignment: Alignment.center,
                child: Transform.translate(
                  offset: Offset(0, -size * 0.28),
                  child: Container(
                    width: size * 0.32,
                    height: size * 0.5,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(size * 0.3),
                    ),
                  ),
                ),
              ),
            );
          }),
          Container(
            width: size * 0.22,
            height: size * 0.22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.65),
            ),
          ),
        ],
      ),
    );
  }
}
