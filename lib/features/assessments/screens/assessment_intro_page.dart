import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../state/bloom_state.dart';
import '../../../theme/bloom_theme.dart';
import '../../subscription/premium_gate.dart';
import '../models/assessment_config.dart';
import 'act_assessment_history.dart';
import 'assessment_disclaimer_page.dart';

class AssessmentIntroPage extends StatelessWidget {
  final AssessmentConfig config;

  const AssessmentIntroPage({super.key, required this.config});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    if (!state.isPremium) {
      return PremiumLockedScaffold(
        featureName: config.title,
        description:
            'Unlock guided clinical symptom assessments for PCOS, PMDD, Endometriosis, Thyroid & Pelvic Floor health.',
        icon: Icons.health_and_safety_rounded,
        highlights: const [
          'Structured clinical screening questionnaires',
          'Personalized risk & symptom breakdowns',
          'Saved assessment history over time',
        ],
      );
    }
    final history = state.assessmentHistory[config.id] ?? [];
    final hasHistory = history.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF1F161A),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── 1. Full-Bleed Real Woman Background Photograph ────────────────
          Image.asset(
            'assets/images/assessment_intro_woman.webp',
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.15),
            errorBuilder: (_, __, ___) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFFF4EE),
                    Color(0xFFE8A4B4),
                    Color(0xFF3A1E2B),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // ── 2. Top Warm Ivory Fade (for crisp dark header legibility) ─────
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
                      const Color(0xFFFFFAF7).withValues(alpha: 0.94),
                      const Color(0xFFFFFAF7).withValues(alpha: 0.78),
                      const Color(0xFFFFFAF7).withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.52, 1.0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),

          // ── 3. Bottom Warm Dark Vignette (for crisp white copy & CTA) ─────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 410,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF1D1217).withValues(alpha: 0.0),
                      const Color(0xFF1D1217).withValues(alpha: 0.62),
                      const Color(0xFF1D1217).withValues(alpha: 0.90),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),

          // ── 4. Foreground Content ─────────────────────────────────────────
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                  // Top Bar: Close button + optional Past Results pill
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.86),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: BloomColors.textDark,
                            size: 20,
                          ),
                        ),
                      ),
                      if (hasHistory)
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AssessmentHistoryPage(config: config),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.88),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: BloomColors.primary.withValues(
                                  alpha: 0.2,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.history_rounded,
                                  size: 15,
                                  color: BloomColors.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Last: ${DateFormat('MMM d').format(history.first.completedAt)}',
                                  style: GoogleFonts.roboto(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: BloomColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Bloom Wordmark (echoing reference top brand mark)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        width: 24,
                        height: 24,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.spa_rounded,
                          color: BloomColors.primary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Bloom',
                        style: GoogleFonts.roboto(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: BloomColors.primary,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Bold Editorial Assessment Title
                  Text(
                    config.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.roboto(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                      height: 1.18,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'Bloom helps you understand your symptoms with a gentle self-assessment.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.roboto(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: BloomColors.textDark.withValues(alpha: 0.72),
                        height: 1.4,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Spacer(),

                  // ── Lower Editorial Trust Callout & Key Points ────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 16,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'GUIDED SELF-ASSESSMENT',
                            maxLines: 1,
                            style: GoogleFonts.roboto(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 16,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Text(
                    'Take charge of your health journey with Bloom',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.roboto(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.3,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 3 Clean Frosted Highlight Pills
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _FrostedPointPill(
                        icon: Icons.schedule_rounded,
                        label: config.estimatedTime,
                      ),
                      const _FrostedPointPill(
                        icon: Icons.verified_outlined,
                        label: 'Clinical guidelines',
                      ),
                      const _FrostedPointPill(
                        icon: Icons.lock_outline_rounded,
                        label: 'Private & secure',
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Honest Medical Self-Assessment Disclaimer
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      'This is a self-assessment for awareness only, not a medical diagnosis. Always consult a doctor for medical advice.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.roboto(
                        fontSize: 11.5,
                        height: 1.4,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Crisp Full-Width White CTA Button (matching reference)
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      key: const ValueKey('assessment_start_btn'),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                AssessmentDisclaimerPage(config: config),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: BloomColors.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(
                        hasHistory ? 'Retake Assessment' : 'Start Assessment',
                        style: GoogleFonts.roboto(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  ),
],
      ),
    );
  }
}

class _FrostedPointPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FrostedPointPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.24),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
