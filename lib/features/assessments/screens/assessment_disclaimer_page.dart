import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/bloom_theme.dart';
import '../models/assessment_config.dart';
import 'assessment_chat_page.dart';

class AssessmentDisclaimerPage extends StatefulWidget {
  final AssessmentConfig config;

  const AssessmentDisclaimerPage({super.key, required this.config});

  @override
  State<AssessmentDisclaimerPage> createState() =>
      _AssessmentDisclaimerPageState();
}

class _AssessmentDisclaimerPageState extends State<AssessmentDisclaimerPage> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    final clinicalNote = widget.config.disclaimerText?.trim().isNotEmpty == true
        ? widget.config.disclaimerText!
        : 'Only a qualified healthcare professional can diagnose conditions through clinical evaluation.';

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF0E4E8)),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: BloomColors.textDark,
                size: 16,
              ),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [BloomColors.primary, Color(0xFFFF7A90)],
          ).createShader(bounds),
          child: Text(
            'Before We Begin',
            style: GoogleFonts.roboto(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Editorial Header Banner ────────────────────────────
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFEEF4), Color(0xFFFFF6F0)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: BloomColors.primary.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: BloomColors.primary.withValues(
                                    alpha: 0.16,
                                  ),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.health_and_safety_rounded,
                                color: BloomColors.primary,
                                size: 28,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Medical Disclaimer',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.roboto(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: BloomColors.textDark,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'A quick note so you get the most out of ${widget.config.title}.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.roboto(
                              fontSize: 13.5,
                              color: BloomColors.textMuted,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ── 4 Crisp Individual Disclaimer Point Cards ──────────
                    const _DisclaimerItemCard(
                      icon: Icons.menu_book_rounded,
                      accent: Color(0xFF8C5CF2),
                      title: 'Educational Awareness',
                      body:
                          'This assessment is designed for personal awareness and education only.',
                    ),
                    const _DisclaimerItemCard(
                      icon: Icons.verified_user_rounded,
                      accent: BloomColors.primary,
                      title: 'Not a Medical Diagnosis',
                      body:
                          'Your result is a helpful starting point, not a clinical diagnosis.',
                    ),
                    _DisclaimerItemCard(
                      icon: Icons.medical_services_rounded,
                      accent: const Color(0xFF3DA6A6),
                      title: 'Consult a Doctor',
                      body: clinicalNote,
                    ),
                    const _DisclaimerItemCard(
                      icon: Icons.emergency_rounded,
                      accent: Color(0xFFD94F4F),
                      title: 'Urgent Symptoms',
                      body:
                          'If you experience severe pain, heavy bleeding, or dizziness, seek immediate medical care.',
                      tintedAlert: true,
                    ),
                  ],
                ),
              ),
            ),

            // ── Bottom Consent + Continue Bar ──────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(
                  top: BorderSide(color: Color(0xFFF2E6EA)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2D1B14).withValues(alpha: 0.04),
                    blurRadius: 14,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _agreed = !_agreed),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: _agreed
                            ? const Color(0xFFFFF1F6)
                            : const Color(0xFFF9F5F7),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _agreed
                              ? BloomColors.primary.withValues(alpha: 0.45)
                              : const Color(0xFFEDE2E6),
                        ),
                      ),
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color:
                                  _agreed ? BloomColors.primary : Colors.white,
                              border: Border.all(
                                color: _agreed
                                    ? BloomColors.primary
                                    : const Color(0xFFCBBBC1),
                                width: 1.8,
                              ),
                            ),
                            child: _agreed
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 15,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'I understand this is not a medical diagnosis.',
                              style: GoogleFonts.roboto(
                                fontSize: 13.8,
                                fontWeight: FontWeight.w600,
                                color: BloomColors.textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: _agreed
                            ? const LinearGradient(
                                colors: [
                                  BloomColors.primary,
                                  Color(0xFFFF6E9C),
                                ],
                              )
                            : null,
                        color: _agreed ? null : const Color(0xFFE7DCE0),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ElevatedButton(
                        onPressed: _agreed
                            ? () {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AssessmentChatPage(config: widget.config),
                                  ),
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          disabledBackgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(
                          'Continue to Assessment',
                          style: GoogleFonts.roboto(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: _agreed
                                ? Colors.white
                                : BloomColors.textMuted,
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

class _DisclaimerItemCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String body;
  final bool tintedAlert;

  const _DisclaimerItemCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.body,
    this.tintedAlert = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: tintedAlert ? const Color(0xFFFFF5F5) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: tintedAlert
              ? accent.withValues(alpha: 0.24)
              : const Color(0xFFF0E6EA),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.roboto(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: tintedAlert ? accent : BloomColors.textDark,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    height: 1.45,
                    color: BloomColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
