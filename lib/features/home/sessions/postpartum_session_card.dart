import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PostpartumSessionCard extends StatelessWidget {
  final VoidCallback onTap;

  const PostpartumSessionCard({Key? key, required this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFE4E1), // Light pinkish background
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.child_care, size: 16, color: Colors.grey),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Postpartum Care",
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              "Your postpartum recovery insights",
              style: GoogleFonts.roboto(
                fontSize: 12,
                color: const Color(0xFF2D1B14).withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "Go to Hub",
                style: GoogleFonts.roboto(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D1B14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
