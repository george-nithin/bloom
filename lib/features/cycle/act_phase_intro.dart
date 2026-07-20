import 'dart:async';
import 'package:flutter/material.dart';

class PhaseIntroScreen extends StatefulWidget {
  final Widget nextScreen;
  final String phaseName;
  final String daysLeftText; // e.g. "3 Days Left"
  final String symptomsText; // e.g. "Mild Cramps"
  final String moodText; // e.g. "Calm"

  const PhaseIntroScreen({
    Key? key,
    required this.nextScreen,
    required this.phaseName,
    required this.daysLeftText,
    required this.symptomsText,
    required this.moodText,
  }) : super(key: key);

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
        Tween<Offset>(begin: const Offset(-0.2, 0.0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _ctrl,
            curve: const Interval(0.2, 0.7, curve: Curves.easeOutCubic),
          ),
        );
    _slideAnim2 = Tween<Offset>(begin: const Offset(0.2, 0.0), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _ctrl,
            curve: const Interval(0.4, 0.9, curve: Curves.easeOutCubic),
          ),
        );
    _slideAnim3 =
        Tween<Offset>(begin: const Offset(-0.2, 0.0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _ctrl,
            curve: const Interval(0.6, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    _ctrl.forward();

    // Auto-advance after 4 seconds
    Timer(const Duration(seconds: 4), () {
      if (mounted) {
        _proceed();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _proceed() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => widget.nextScreen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _proceed, // Tap anywhere to skip
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image/Gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFEE6E9), Color(0xFFFFC0CB)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Image.asset(
                'assets/images/placeholder_intro_bg.png', // Fallback to gradient if missing
                fit: BoxFit.cover,
                color: Colors.white.withValues(alpha: 0.2), // Blend it
                colorBlendMode: BlendMode.screen,
                errorBuilder: (_, __, ___) => const SizedBox(), // Safe fallback
              ),
            ),

            // Text Header
            Positioned(
              top: 80,
              left: 30,
              right: 30,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Listen to your body,",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF2D1B14),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Every Phase\nMakes You\nPowerful",
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D1B14),
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Floating Cards
            Positioned(
              bottom: 140,
              left: 20,
              right: 20,
              child: Column(
                children: [
                  // Card 1
                  SlideTransition(
                    position: _slideAnim1,
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _GlassCard(
                          title: "Next Period",
                          value: widget.daysLeftText,
                          icon: "💧",
                          iconColor: const Color(0xFFF3758D),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Card 2
                  SlideTransition(
                    position: _slideAnim2,
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: _GlassCard(
                          title: "Symptoms",
                          value: widget.symptomsText,
                          icon: "🌸",
                          iconColor: const Color(0xFFD4759B),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Card 3
                  SlideTransition(
                    position: _slideAnim3,
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 40),
                          child: _GlassCard(
                            title: "Mood",
                            value: widget.moodText,
                            icon: "😊",
                            iconColor: const Color(0xFFEAA25B),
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
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final String title;
  final String value;
  final String icon;
  final Color iconColor;

  const _GlassCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.8),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6A5F5A),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D1B14),
                ),
              ),
            ],
          ),
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 24)),
            ),
          ),
        ],
      ),
    );
  }
}
