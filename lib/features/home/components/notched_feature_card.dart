import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NotchedCardClipper extends CustomClipper<Path> {
  final double cornerRadius;
  final double notchRadius;
  final double notchCenterY;

  NotchedCardClipper({
    this.cornerRadius = 24.0,
    this.notchRadius = 20.0,
    this.notchCenterY = 90.0,
  });

  @override
  Path getClip(Size size) {
    final path = Path();
    final w = size.width;
    final h = size.height;

    // Start top-left corner
    path.moveTo(cornerRadius, 0);
    path.lineTo(w - cornerRadius, 0);
    path.quadraticBezierTo(w, 0, w, cornerRadius);

    // Down right side to top of notch
    final notchTop = notchCenterY - notchRadius;
    final notchBottom = notchCenterY + notchRadius;

    path.lineTo(w, notchTop);

    // Smooth circular notch arc curving left into the card body
    path.arcToPoint(
      Offset(w, notchBottom),
      radius: Radius.circular(notchRadius),
      clockwise: false,
    );

    // Down right side to bottom-right corner
    path.lineTo(w, h - cornerRadius);
    path.quadraticBezierTo(w, h, w - cornerRadius, h);

    // Bottom edge
    path.lineTo(cornerRadius, h);
    path.quadraticBezierTo(0, h, 0, h - cornerRadius);

    // Left edge
    path.lineTo(0, cornerRadius);
    path.quadraticBezierTo(0, 0, cornerRadius, 0);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class NotchedFeatureCard extends StatelessWidget {
  final String title;
  final String badgeText;
  final IconData topLeftIcon;
  final Color cardColor;
  final Color arrowColor;
  final VoidCallback onTap;
  final double width;
  final double height;

  const NotchedFeatureCard({
    super.key,
    required this.title,
    required this.badgeText,
    required this.topLeftIcon,
    required this.cardColor,
    required this.arrowColor,
    required this.onTap,
    this.width = 165,
    this.height = 215,
  });

  @override
  Widget build(BuildContext context) {
    const double notchCenterY = 90.0;
    const double notchRadius = 20.0;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Clipped Card Body
            ClipPath(
              clipper: NotchedCardClipper(
                cornerRadius: 24.0,
                notchRadius: notchRadius,
                notchCenterY: notchCenterY,
              ),
              child: Container(
                width: width,
                height: height,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  boxShadow: [
                    BoxShadow(
                      color: cardColor.withOpacity(0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Row: Badge Icon + Status Pill
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Top Left Badge Icon
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            topLeftIcon,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        // Top Right Energy/Badge Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                color: Colors.white,
                                size: 14,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                badgeText,
                                style: GoogleFonts.roboto(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Bottom Left Title
                    Padding(
                      padding: const EdgeInsets.only(right: 18.0, bottom: 4.0),
                      child: Text(
                        title,
                        style: GoogleFonts.roboto(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Floating White Circle Button with Arrow inside Notch
            Positioned(
              right: 2,
              top: notchCenterY - 17,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.north_east_rounded,
                    size: 18,
                    color: arrowColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
