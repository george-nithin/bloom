import 'package:flutter/material.dart';

class DottedActionButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final double height;
  final double width;

  const DottedActionButton({
    Key? key,
    required this.text,
    required this.onPressed,
    this.height = 56,
    this.width = double.infinity,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height / 2),
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFF5EA3), // Bright pink
              Color(0xFFFF4081), // Slightly deeper pink
              Color(0xFFFF5EA3), 
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF5EA3).withOpacity(0.4),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: Stack(
            children: [
              // Halftone dots pattern
              Positioned.fill(
                child: CustomPaint(
                  painter: _HalftonePainter(),
                ),
              ),
              // Inner glowing overlay to blend text and dots
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        Colors.white.withOpacity(0.2),
                        Colors.transparent,
                      ],
                      radius: 0.8,
                    ),
                  ),
                ),
              ),
              // Text
              Center(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HalftonePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.15);
    const double spacing = 12.0;
    const double maxRadius = 4.0;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        // Calculate distance from center to fade out dots towards the edges
        double dx = x - size.width / 2;
        double dy = y - size.height / 2;
        double dist = (dx * dx + dy * dy);
        double maxDist = (size.width / 2) * (size.width / 2) + (size.height / 2) * (size.height / 2);
        
        // Dots are slightly smaller/more transparent towards the center based on the image
        double normalizedDist = dist / maxDist;
        double radius = maxRadius * (0.4 + 0.6 * normalizedDist);
        
        if (radius > maxRadius) radius = maxRadius;

        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
