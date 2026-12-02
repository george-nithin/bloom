import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PartnerInviteCard extends StatelessWidget {
  final VoidCallback onTap;

  const PartnerInviteCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFFFFEEF0), Color(0xFFFFDDE2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC75F71).withOpacity(0.15),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Beautiful graphical element (user's image)
              Positioned(
                right: -30,
                bottom: -20,
                child: Opacity(
                  opacity: 0.9,
                  child: Image.asset(
                    'assets/images/partner_invite.jpg',
                    width: 180,
                    height: 180,
                    fit: BoxFit.cover,
                    // If the user hasn't saved the image yet, don't crash
                    errorBuilder: (context, error, stackTrace) => const SizedBox(width: 180, height: 180),
                  ),
                ),
              ),
              
              // Text Content
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "BETA",
                        style: GoogleFonts.roboto(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFFC75F71),
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Invite your\npartner to Bloom",
                      style: GoogleFonts.roboto(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D1B14),
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.5,
                      child: Text(
                        "Share insights and stay connected on your journey.",
                        style: GoogleFonts.roboto(
                          fontSize: 14,
                          color: const Color(0xFF5D4037).withOpacity(0.8),
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Invite now",
                            style: GoogleFonts.roboto(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFC75F71),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: Color(0xFFC75F71),
                          ),
                        ],
                      ),
                    )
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
