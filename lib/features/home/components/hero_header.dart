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

class _HeroHeaderState extends State<HeroHeader>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<Alignment> _beginAnim;
  late Animation<Alignment> _endAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    _beginAnim = Tween<Alignment>(
      begin: const Alignment(-1.0, -1.0),
      end: const Alignment(-0.6, -1.2),
    ).animate(CurvedAnimation(
        parent: _animController, curve: Curves.easeInOutSine));

    _endAnim = Tween<Alignment>(
      begin: const Alignment(1.0, 1.0),
      end: const Alignment(0.6, 1.2),
    ).animate(CurvedAnimation(
        parent: _animController, curve: Curves.easeInOutSine));
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool inPeriod =
        widget.phaseLabel.toUpperCase().contains("MENSTRUAL");

    // Dynamic strings as requested by the user
    final String mainValue = "Day ${widget.cycleDayNumber}";
    
    String periodStatusTitle = "";
    String periodStatusValue = "";
    
    if (inPeriod) {
      periodStatusTitle = "Status:";
      periodStatusValue = "You are in your period";
    } else {
      periodStatusTitle = "Next period:";
      periodStatusValue = "in ${widget.daysUntilPeriod} days";
    }

    String ovulationStatus = widget.daysUntilOvulation > 0
        ? "in ${widget.daysUntilOvulation} days"
        : "Passed";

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
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: _beginAnim.value,
                  end: _endAnim.value,
                  colors: const [
                    Color.fromARGB(255, 250, 78, 156),
                    Color(0xFFFCAE68),
                    Color.fromARGB(255, 205, 3, 155),
                  ],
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
                      // Phase Name & Cycle Day
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              widget.phaseLabel.toUpperCase(),
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.5,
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
                      const SizedBox(height: 16),

                      // Phase description
                      Text(
                        widget.phaseDescription,
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Period Status
                      Row(
                        children: [
                          Icon(
                            inPeriod ? Icons.water_drop : Icons.calendar_month,
                            color: Colors.white.withOpacity(0.9),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            periodStatusTitle,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            periodStatusValue,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Ovulation Status
                      Row(
                        children: [
                          Icon(
                            Icons.egg_outlined,
                            color: Colors.white.withOpacity(0.9),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Next ovulation:",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            ovulationStatus,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),

                      // Pregnancy Chance Label
                      if (!widget.tryingToConceive) ...[
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            widget.pregnancyChanceLabel,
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
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
