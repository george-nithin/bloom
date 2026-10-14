import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HeroHeader extends StatefulWidget {
  final String userInitials;
  final String phaseLabel;
  final int daysUntilPeriod;
  final int cycleDayNumber;
  final String pregnancyChanceLabel;
  final int daysUntilOvulation;
  final String phaseDescription;
  final VoidCallback onPhaseTap;
  final bool tryingToConceive;

  const HeroHeader({
    super.key,
    required this.userInitials,
    required this.phaseLabel,
    required this.daysUntilPeriod,
    required this.cycleDayNumber,
    required this.pregnancyChanceLabel,
    required this.daysUntilOvulation,
    required this.phaseDescription,
    required this.onPhaseTap,
    this.tryingToConceive = false,
  });

  @override
  State<HeroHeader> createState() => _HeroHeaderState();
}

class _HeroHeaderState extends State<HeroHeader> with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool inPeriod = widget.phaseLabel.toUpperCase().contains("MENSTRUAL");
    final String mainValue = "Day ${widget.cycleDayNumber}";
    
    String periodStatusTitle = inPeriod ? "Status:" : "Next period:";
    String periodStatusValue = inPeriod ? "You are in your period" : "in ${widget.daysUntilPeriod} days";
    String ovulationStatus = widget.daysUntilOvulation > 0 ? "in ${widget.daysUntilOvulation} days" : "Passed";

    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 2,
        left: 2,
        right: 2,
      ),
      child: GestureDetector(
        onTap: widget.onPhaseTap,
        child: AnimatedBuilder(
          animation: _animController,
          builder: (context, child) {
            return Container(
              width: double.infinity,
              height: 340,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD2B4FE).withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  // Structured animated background
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _StructuredOrganicPainter(
                        animationValue: _animController.value,
                        isPeriod: inPeriod,
                      ),
                    ),
                  ),

                  // Overlay Content
                  Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Phase Name & Cycle Day
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.5)),
                              ),
                              child: Text(
                                widget.phaseLabel.toUpperCase(),
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              mainValue,
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        
                        const Spacer(),

                        // Phase description
                        Text(
                          widget.phaseDescription,
                          style: GoogleFonts.inter(
                            fontSize: 32,
                            fontWeight: FontWeight.w400,
                            color: Colors.white,
                            height: 1.1,
                            letterSpacing: -0.5,
                          ),
                        ),
                        
                        const SizedBox(height: 24),

                        // Stats Cards
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                icon: inPeriod ? Icons.water_drop : Icons.calendar_month,
                                title: periodStatusTitle,
                                value: periodStatusValue,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                icon: Icons.favorite,
                                title: "Ovulation:",
                                value: ovulationStatus,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard({required IconData icon, required String title, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _StructuredOrganicPainter extends CustomPainter {
  final double animationValue;
  final bool isPeriod;

  _StructuredOrganicPainter({
    required this.animationValue,
    required this.isPeriod,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Background gradient
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isPeriod
            ? [const Color(0xFFFF8FA3), const Color(0xFFFF4D6D)]
            : [const Color(0xFFE2C2FF), const Color(0xFFFFC2D1)], // Soft purple/pink
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    final t = animationValue * 2 * math.pi;

    // Draw structured intersecting waves (like flower petals)
    _drawPetalLayer(
      canvas, size,
      color: Colors.white.withValues(alpha: 0.15),
      offset: math.sin(t) * 20,
      phaseShift: 0,
      amplitude: 60,
    );
    
    _drawPetalLayer(
      canvas, size,
      color: Colors.white.withValues(alpha: 0.1),
      offset: math.cos(t) * 30,
      phaseShift: math.pi / 3,
      amplitude: 80,
    );
    
    _drawPetalLayer(
      canvas, size,
      color: (isPeriod ? const Color(0xFFFFB3C6) : const Color(0xFFC8B6FF)).withValues(alpha: 0.3),
      offset: math.sin(t + math.pi / 2) * 25,
      phaseShift: math.pi / 1.5,
      amplitude: 70,
    );
  }

  void _drawPetalLayer(Canvas canvas, Size size, {
    required Color color,
    required double offset,
    required double phaseShift,
    required double amplitude,
  }) {
    final path = Path();
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    path.moveTo(0, size.height * 0.4 + offset);
    
    for (double i = 0; i <= size.width; i += 10) {
      final y = size.height * 0.4 + offset + math.sin((i / size.width) * math.pi * 2 + phaseShift) * amplitude;
      path.lineTo(i, y);
    }
    
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StructuredOrganicPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue || oldDelegate.isPeriod != isPeriod;
  }
}
