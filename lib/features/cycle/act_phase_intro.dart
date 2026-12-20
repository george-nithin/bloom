import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PhaseIntroScreen extends StatefulWidget {
  final Widget nextScreen;
  final String phaseName;
  final String daysLeftText; // e.g. "3 Days Left"
  final String symptomsText; // e.g. "Mild Cramps"
  final String moodText; // e.g. "Calm"

  const PhaseIntroScreen({
    super.key,
    required this.nextScreen,
    required this.phaseName,
    required this.daysLeftText,
    required this.symptomsText,
    required this.moodText,
  });

  @override
  State<PhaseIntroScreen> createState() => _PhaseIntroScreenState();
}

class _PhaseIntroScreenState extends State<PhaseIntroScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim1;
  late Animation<Offset> _slideAnim2;
  late Animation<Offset> _slideAnim3;
  Timer? _autoTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _slideAnim1 =
        Tween<Offset>(begin: const Offset(-0.18, 0.0), end: Offset.zero)
            .animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.2, 0.7, curve: Curves.easeOutCubic),
      ),
    );
    _slideAnim2 =
        Tween<Offset>(begin: const Offset(0.18, 0.0), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.4, 0.9, curve: Curves.easeOutCubic),
      ),
    );
    _slideAnim3 =
        Tween<Offset>(begin: const Offset(-0.18, 0.0), end: Offset.zero)
            .animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _ctrl.forward();

    // Auto-advance after 4 seconds
    _autoTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) _proceed();
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _proceed() {
    if (_navigated) return;
    _navigated = true;
    _autoTimer?.cancel();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => widget.nextScreen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF4EE),
      body: GestureDetector(
        onTap: _proceed, // Tap anywhere to skip
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ── 1. Full-Bleed Golden-Hour Editorial Photograph ──────────────
            Image.asset(
              'assets/images/phase_intro_bg.webp',
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.1),
              errorBuilder: (_, __, ___) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFF4EE), Color(0xFFFAD3DF)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // ── 2. Top Warm Ivory Veil (crisp dark editorial headline) ──────
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 290,
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFFFFAF6).withValues(alpha: 0.90),
                        const Color(0xFFFFFAF6).withValues(alpha: 0.58),
                        const Color(0xFFFFFAF6).withValues(alpha: 0.0),
                      ],
                      stops: const [0.0, 0.52, 1.0],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
            ),

            // ── 3. Bottom Warm Dusk Vignette (for luminous glass cards) ─────
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 360,
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF231518).withValues(alpha: 0.0),
                        const Color(0xFF231518).withValues(alpha: 0.35),
                        const Color(0xFF231518).withValues(alpha: 0.65),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
            ),

            // ── 4. Foreground Content ───────────────────────────────────────
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Editorial Headline
                    FadeTransition(
                      opacity: _fadeAnim,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Listen to your body,',
                            style: GoogleFonts.roboto(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF3E2A23),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Every Phase\nMakes You\nPowerful',
                            style: GoogleFonts.roboto(
                              fontSize: 38,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF2D1B14),
                              height: 1.08,
                              letterSpacing: -0.8,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // Floating Frosted Glass Summary Cards
                    SlideTransition(
                      position: _slideAnim1,
                      child: FadeTransition(
                        opacity: _fadeAnim,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _GlassCard(
                            title: 'Next Period',
                            value: widget.daysLeftText,
                            icon: Icons.water_drop_rounded,
                            iconColor: const Color(0xFFFC5C82),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    SlideTransition(
                      position: _slideAnim2,
                      child: FadeTransition(
                        opacity: _fadeAnim,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: _GlassCard(
                            title: 'Symptoms',
                            value: widget.symptomsText,
                            icon: Icons.spa_rounded,
                            iconColor: const Color(0xFF9B6BC9),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    SlideTransition(
                      position: _slideAnim3,
                      child: FadeTransition(
                        opacity: _fadeAnim,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 24),
                            child: _GlassCard(
                              title: 'Mood',
                              value: widget.moodText,
                              icon: Icons.mood_rounded,
                              iconColor: const Color(0xFFE59A28),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    Center(
                      child: FadeTransition(
                        opacity: _fadeAnim,
                        child: Text(
                          'Tap anywhere to continue',
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _GlassCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          width: 242,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.90),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6A5F5A),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 21),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
