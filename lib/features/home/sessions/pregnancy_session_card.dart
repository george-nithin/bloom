import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../domain/reproductive/reproductive.dart';
import '../../../state/bloom_state.dart';

class PregnancySessionCard extends StatelessWidget {
  final bool isPregnant;
  final DateTime? startDate;
  final VoidCallback onTap;

  const PregnancySessionCard({
    required this.isPregnant,
    this.startDate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (!isPregnant) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFE2F4C5), Color(0xFFBBE5F1)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Pregnancy\nTracker",
                style: GoogleFonts.roboto(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  height: 1.15,
                  color: const Color(0xFF2D1B14),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "If you are pregnant click here",
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  color: const Color(0xFF2D1B14).withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "Learn More",
                  style: GoogleFonts.roboto(
                    fontSize: 12,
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

    // Pregnant state: consume central SSOT gestational age (honors confirmed EDD)
    BloomState? bloom;
    try {
      bloom = context.watch<BloomState>();
    } catch (_) {}
    final int weeks = bloom?.currentGestationalAge?.displayWeek ??
        (startDate != null
            ? (const GestationalAgeCalculator()
                    .resolve(
                      PregnancyInput(
                        isPregnant: true,
                        lmpDate: CalendarDate.fromDateTime(startDate!),
                      ),
                    )
                    .value
                    ?.gestationalAge
                    ?.displayWeek ??
                1)
            : 1);

    // Calculate progress (0.0 to 1.0) assuming ~40 weeks
    final progress = (weeks / 40.0).clamp(0.0, 1.0);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF1E9FA), // light purple background
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          children: [
            // Pregnant woman placeholder
            Positioned(
              right: -10,
              top: 0,
              bottom: 40,
              child: Icon(
                Icons.pregnant_woman,
                size: 110,
                color: const Color(0xFFB07FD4).withOpacity(0.15),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite_border, size: 16, color: Colors.grey),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Pregnancy\nTimeline",
                        style: GoogleFonts.roboto(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D1B14),
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _weekLabel("12W"),
                    _weekLabel("16W"),
                    _weekLabel("20W"),
                    _weekLabel("24W"),
                    _weekLabel("28W"),
                  ],
                ),
                const SizedBox(height: 8),
                // Custom progress bar
                Container(
                  height: 24,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width * 0.4 * progress, // approximate width filler
                        decoration: BoxDecoration(
                          color: const Color(0xFFB07FD4),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      Positioned(
                        left: (MediaQuery.of(context).size.width * 0.4 * progress - 12).clamp(0.0, 1000.0),
                        top: 0,
                        bottom: 0,
                        child: Container(
                          width: 24,
                          decoration: BoxDecoration(
                            color: const Color(0xFFB07FD4),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Center(
                            child: Text(
                              "$weeks",
                              style: GoogleFonts.roboto(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _weekLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.roboto(
        fontSize: 10,
        color: const Color(0xFF2D1B14).withOpacity(0.6),
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
