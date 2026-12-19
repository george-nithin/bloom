import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/reproductive/reproductive.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';

enum BloomWelcomePhase {
  menstrual,
  follicular,
  ovulation,
  luteal,
  pregnancy,
}

class PhaseWelcomeContent {
  final BloomWelcomePhase phase;
  final String phaseKey;
  final String headline;
  final String symptomsText;
  final String activityText;
  final double markerProgress; // 0.0..1.0 along the phase bar
  final IconData orbIcon;
  final IconData symptomsIcon;
  final IconData activityIcon;
  final Color symptomsIconColor;
  final Color activityIconColor;

  const PhaseWelcomeContent({
    required this.phase,
    required this.phaseKey,
    required this.headline,
    required this.symptomsText,
    required this.activityText,
    required this.markerProgress,
    required this.orbIcon,
    required this.symptomsIcon,
    required this.activityIcon,
    required this.symptomsIconColor,
    required this.activityIconColor,
  });

  static PhaseWelcomeContent fromState(BloomState state) {
    if (state.isPregnant) {
      final ga = state.currentGestationalAge;
      final week = (ga?.displayWeek ?? 1).clamp(1, 40);
      final trimester = switch (ga?.trimester) {
        Trimester.first => 1,
        Trimester.second => 2,
        Trimester.third => 3,
        null => 1,
      };
      return PhaseWelcomeContent(
        phase: BloomWelcomePhase.pregnancy,
        phaseKey: 'pregnancy_t$trimester',
        headline: "You're in Week $week\nof pregnancy",
        symptomsText: trimester == 1
            ? 'You could experience fatigue, nausea, or tender breasts.'
            : (trimester == 2
                ? 'Energy often steadies; you may notice mild stretching or cravings.'
                : 'Back tension, fuller movement, and extra rest needs are common.'),
        activityText:
            'Enjoy gentle walks or prenatal stretches, and stay well hydrated.',
        markerProgress: (week / 40.0).clamp(0.06, 0.94),
        orbIcon: Icons.child_friendly_rounded,
        symptomsIcon: Icons.favorite_rounded,
        activityIcon: Icons.self_improvement_rounded,
        symptomsIconColor: BloomColors.primary,
        activityIconColor: const Color(0xFF4EB89B),
      );
    }

    final ci = state.cycInfo();
    final cycleLen = state.cyLen > 0 ? state.cyLen : 28;
    final day = ci.day.clamp(1, cycleLen);
    final rawPhase = ci.phase.toLowerCase();
    final progress = ((day - 0.5) / cycleLen).clamp(0.06, 0.94);

    if (rawPhase.contains('period') || rawPhase.contains('menstru')) {
      return PhaseWelcomeContent(
        phase: BloomWelcomePhase.menstrual,
        phaseKey: 'menstrual',
        headline: "You're currently on\nyour period",
        symptomsText: 'You could experience cramps, bloating, and fatigue.',
        activityText:
            'Take a break or exercise moderately, and stay hydrated.',
        markerProgress: progress.clamp(0.06, 0.22),
        orbIcon: Icons.water_drop_rounded,
        symptomsIcon: Icons.sentiment_dissatisfied_rounded,
        activityIcon: Icons.fitness_center_rounded,
        symptomsIconColor: const Color(0xFFE68A2E),
        activityIconColor: const Color(0xFF4EB89B),
      );
    }

    if (rawPhase.contains('ovulation')) {
      return PhaseWelcomeContent(
        phase: BloomWelcomePhase.ovulation,
        phaseKey: 'ovulation',
        headline: "You're in your\novulation window",
        symptomsText:
            'You may notice brighter energy, clearer skin, or mild pelvic twinges.',
        activityText:
            'Peak stamina — great time for upbeat workouts or social movement.',
        markerProgress: progress.clamp(0.42, 0.56),
        orbIcon: Icons.wb_sunny_rounded,
        symptomsIcon: Icons.auto_awesome_rounded,
        activityIcon: Icons.directions_run_rounded,
        symptomsIconColor: BloomColors.primary,
        activityIconColor: const Color(0xFF4EB89B),
      );
    }

    if (rawPhase.contains('luteal')) {
      return PhaseWelcomeContent(
        phase: BloomWelcomePhase.luteal,
        phaseKey: 'luteal',
        headline: "You're in your\nluteal phase",
        symptomsText:
            'You might feel more tender, bloated, or notice stronger cravings.',
        activityText:
            'Shift toward gentle yoga, light walks, and earlier evening rest.',
        markerProgress: progress.clamp(0.62, 0.92),
        orbIcon: Icons.nights_stay_rounded,
        symptomsIcon: Icons.bedtime_rounded,
        activityIcon: Icons.self_improvement_rounded,
        symptomsIconColor: const Color(0xFFD96B8A),
        activityIconColor: const Color(0xFF4EB89B),
      );
    }

    // Default: Follicular phase
    return PhaseWelcomeContent(
      phase: BloomWelcomePhase.follicular,
      phaseKey: 'follicular',
      headline: "You're in your\nfollicular phase",
      symptomsText:
          'Energy and focus typically rise as your body prepares for ovulation.',
      activityText:
          'A great window for strength training, brisk walks, or trying something new.',
      markerProgress: progress.clamp(0.24, 0.40),
      orbIcon: Icons.spa_rounded,
      symptomsIcon: Icons.mood_rounded,
      activityIcon: Icons.fitness_center_rounded,
      symptomsIconColor: const Color(0xFFE85D8A),
      activityIconColor: const Color(0xFF4EB89B),
    );
  }
}

/// Flo-inspired phase welcome screen shown on first app entry (and whenever
/// the user transitions into a new cycle phase or pregnancy trimester).
class PhaseWelcomeScreen extends StatefulWidget {
  final PhaseWelcomeContent? overrideContent;

  const PhaseWelcomeScreen({
    super.key,
    this.overrideContent,
  });

  static const String prefKeyLastPhase = 'last_phase_welcome_key';

  /// Shows once when an onboarded individual user with cycle/pregnancy data
  /// opens the app for the first time in their current phase.
  static Future<bool> shouldShow(BloomState state) async {
    if (!state.hasCompletedOnboarding || state.isPartnerUser) return false;
    if (state.cycles.isEmpty && !state.isPregnant) return false;
    final content = PhaseWelcomeContent.fromState(state);
    final prefs = await SharedPreferences.getInstance();
    final lastKey = prefs.getString(prefKeyLastPhase);
    return lastKey != content.phaseKey;
  }

  static Future<void> markShown(String phaseKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefKeyLastPhase, phaseKey);
  }

  @override
  State<PhaseWelcomeScreen> createState() => _PhaseWelcomeScreenState();
}

class _PhaseWelcomeScreenState extends State<PhaseWelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbController;

  @override
  void initState() {
    super.initState();
    _orbController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _orbController.dispose();
    super.dispose();
  }

  Future<void> _dismiss(String phaseKey) async {
    HapticFeedback.lightImpact();
    await PhaseWelcomeScreen.markShown(phaseKey);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final content =
        widget.overrideContent ?? PhaseWelcomeContent.fromState(state);

    return Scaffold(
      body: Container(
        key: const ValueKey('phase_welcome_screen'),
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFE5F0),
              Color(0xFFFFF8FA),
              Color(0xFFEAF5FD),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              children: [
                // Subtle top-right close
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFF7B6B68),
                    ),
                    onPressed: () => _dismiss(content.phaseKey),
                  ),
                ),

                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 1. Glowing Bloom floating orb emblem
                          AnimatedBuilder(
                            animation: _orbController,
                            builder: (context, child) {
                              final dy = -4.0 + (_orbController.value * 8.0);
                              return Transform.translate(
                                offset: Offset(0, dy),
                                child: child,
                              );
                            },
                            child: Container(
                              width: 104,
                              height: 104,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const RadialGradient(
                                  center: Alignment(-0.2, 0.35),
                                  radius: 0.9,
                                  colors: [
                                    BloomColors.primary,
                                    Color(0xFFD97FB0),
                                    Color(0xFF8AB8F0),
                                  ],
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: BloomColors.primary.withValues(alpha: 0.28),
                                    blurRadius: 28,
                                    spreadRadius: 2,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Icon(
                                    content.orbIcon,
                                    size: 42,
                                    color: Colors.white,
                                  ),
                                  const Positioned(
                                    top: 20,
                                    left: 22,
                                    child: Icon(
                                      Icons.auto_awesome_rounded,
                                      size: 17,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 28),

                          // 2. Main Phase Timeline Card with gradient border
                          FadeInUp(
                            duration: const Duration(milliseconds: 380),
                            from: 14,
                            child: _GradientBorderCard(
                              child: Column(
                                children: [
                                  Text(
                                    content.headline,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.roboto(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: BloomColors.textDark,
                                      height: 1.25,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  _PhaseTimelineBar(
                                    progress: content.markerProgress,
                                    isPregnancy:
                                        content.phase == BloomWelcomePhase.pregnancy,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // 3. Two side-by-side cards: Symptoms & Activity
                          FadeInUp(
                            duration: const Duration(milliseconds: 460),
                            delay: const Duration(milliseconds: 90),
                            from: 14,
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: _GradientBorderCard(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                width: 34,
                                                height: 34,
                                                decoration: BoxDecoration(
                                                  color: content.symptomsIconColor
                                                      .withValues(alpha: 0.16),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  content.symptomsIcon,
                                                  color: content.symptomsIconColor,
                                                  size: 19,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  'Symptoms',
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: GoogleFonts.roboto(
                                                    fontSize: 15.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: BloomColors.textDark,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            content.symptomsText,
                                            style: GoogleFonts.roboto(
                                              fontSize: 13.5,
                                              color: const Color(0xFF4A3D39),
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _GradientBorderCard(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                width: 34,
                                                height: 34,
                                                decoration: BoxDecoration(
                                                  color: content.activityIconColor
                                                      .withValues(alpha: 0.16),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  content.activityIcon,
                                                  color: content.activityIconColor,
                                                  size: 19,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  'Activity',
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: GoogleFonts.roboto(
                                                    fontSize: 15.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: BloomColors.textDark,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            content.activityText,
                                            style: GoogleFonts.roboto(
                                              fontSize: 13.5,
                                              color: const Color(0xFF4A3D39),
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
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
                  ),
                ),

                const SizedBox(height: 12),

                // Bottom Continue CTA
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    key: const ValueKey('phase_welcome_continue_btn'),
                    onPressed: () => _dismiss(content.phaseKey),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BloomColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: Text(
                      'Continue',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GradientBorderCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _GradientBorderCard({
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 22, 20, 20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            BloomColors.primary,
            Color(0xFFC880D6),
            Color(0xFF4FA8E8),
          ],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(2.0),
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: child,
      ),
    );
  }
}

class _PhaseTimelineBar extends StatelessWidget {
  final double progress;
  final bool isPregnancy;

  const _PhaseTimelineBar({
    required this.progress,
    required this.isPregnancy,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final arrowX = (w * progress - 14).clamp(0.0, w - 28);

        return SizedBox(
          height: 68,
          width: w,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Downward indicator arrow positioned at user's phase
              Positioned(
                left: arrowX,
                top: 0,
                child: const Icon(
                  Icons.arrow_downward_rounded,
                  size: 26,
                  color: BloomColors.primary,
                ),
              ),

              // Neutral track bar
              Positioned(
                left: 0,
                right: 0,
                top: 32,
                child: Container(
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0ECEE),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),

              if (isPregnancy) ...[
                // Active pregnancy progress segment
                Positioned(
                  left: 0,
                  width: (w * progress).clamp(24.0, w),
                  top: 32,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [BloomColors.primary, BloomColors.gradientBottom],
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 48,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Tri 1',
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF8C7B78),
                        ),
                      ),
                      Text(
                        'Tri 2',
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF8C7B78),
                        ),
                      ),
                      Text(
                        'Tri 3',
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF8C7B78),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Period rose segment (0%..20%)
                Positioned(
                  left: 0,
                  width: w * 0.20,
                  top: 32,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: BloomColors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                // Fertile / Ovulation teal segment (34%..58%)
                Positioned(
                  left: w * 0.34,
                  width: w * 0.24,
                  top: 32,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: const Color(0xFF72C9C2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                // Period droplet marker below period segment
                Positioned(
                  left: (w * 0.10) - 12,
                  top: 44,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFD8E6),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      size: 14,
                      color: BloomColors.primary,
                    ),
                  ),
                ),
                // Ovulation marker below fertile segment
                Positioned(
                  left: (w * 0.49) - 12,
                  top: 44,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Color(0xFFD6F2F0),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.wb_sunny_rounded,
                      size: 14,
                      color: Color(0xFF3DA8A0),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
