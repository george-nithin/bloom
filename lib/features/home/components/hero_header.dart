import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HeroHeader extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final bool inPeriod = phaseLabel.toUpperCase().contains("MENSTRUAL");
    final String mainTitle = tryingToConceive
        ? "Pregnancy Chance:"
        : (inPeriod ? "Period:" : "Phase:");
    final String mainValue = tryingToConceive
        ? pregnancyChanceLabel.replaceAll(" chance of pregnancy", "")
        : (inPeriod ? "day $cycleDayNumber" : phaseLabel.toLowerCase());

    String nextEventTitle = "Next ovulation:";
    String nextEventValue = inPeriod || daysUntilOvulation > 0
        ? "in $daysUntilOvulation days"
        : "Passed";

    if (tryingToConceive) {
      nextEventTitle = "Cycle Day:";
      nextEventValue = "$cycleDayNumber";
    } else if (phaseLabel.toUpperCase().contains("LUTEAL") ||
        phaseLabel.toUpperCase().contains("OVULATION") &&
            daysUntilOvulation <= 0) {
      nextEventTitle = "Next period:";
      nextEventValue = "in $daysUntilPeriod days";
    }

    return Padding(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 2,
        left: 2,
        right: 2,
        //rbottom: 2,
      ),
      child: GestureDetector(
        onTap: onPhaseTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.fromARGB(255, 250, 78, 156),
                Color(0xFFFCAE68),
                Color.fromARGB(255, 205, 3, 155),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF9388F).withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mainTitle,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    mainValue,
                    style: GoogleFonts.inter(
                      fontSize: 48,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                      height: 1.1,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    phaseDescription,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  //const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        nextEventTitle,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        nextEventValue,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),

                  if (!tryingToConceive) ...[
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        pregnancyChanceLabel,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Positioned(
                top: 0,
                right: -20,
                child: Row(
                  children: [
                    // Container(
                    //   width: 48,
                    //   height: 48,
                    //   decoration: const BoxDecoration(
                    //     color: Colors.white,
                    //     shape: BoxShape.circle,
                    //   ),
                    //   child: const Center(
                    //     child: Icon(
                    //       Icons.water_drop_outlined,
                    //       color: Color(0xFFFC5C82),
                    //       size: 24,
                    //     ),
                    //   ),
                    // ),
                    Transform.translate(
                      offset: const Offset(-16, 0),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.eco_outlined,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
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
