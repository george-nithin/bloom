import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/daily_log.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../utils/fertility_utils.dart';
import 'act_cycle_insights.dart';
import 'act_daily_health_log.dart';
import 'act_fertility_chances.dart';

class DayDetailsScreen extends StatelessWidget {
  final String dateStr;

  const DayDetailsScreen({super.key, required this.dateStr});

  ({String phase, String asset, Color accent, Color softTint}) _phaseVisual(
    FertilityPrediction prediction,
    BloomState state,
  ) {
    if (state.isPregnant) {
      return (
        phase: 'Pregnancy Journey',
        asset: 'assets/images/assessments/pelvic_floor.svg',
        accent: const Color(0xFF8C5CF2),
        softTint: const Color(0xFFF3EEFF),
      );
    }
    if (prediction.status == FertilityStatus.loggedPeriod ||
        prediction.status == FertilityStatus.predictedPeriod ||
        prediction.status == FertilityStatus.irregularPeriod) {
      return (
        phase: state.tryingToConceive
            ? 'Low Fertility Window'
            : 'Menstrual Phase',
        asset: 'assets/images/assessments/endometriosis.svg',
        accent: BloomColors.primary,
        softTint: const Color(0xFFFFEEF4),
      );
    }
    if (prediction.status == FertilityStatus.ovulation ||
        prediction.status == FertilityStatus.high) {
      return (
        phase: 'Ovulation Window',
        asset: 'assets/images/assessments/thyroid.svg',
        accent: const Color(0xFF2FA8A8),
        softTint: const Color(0xFFE8F7F6),
      );
    }
    if (prediction.cycleDay != null && prediction.cycleDay! < 14) {
      return (
        phase: state.tryingToConceive
            ? 'Pre-Ovulation Window'
            : 'Follicular Phase',
        asset: 'assets/images/assessments/pcod.svg',
        accent: const Color(0xFF4A90D9),
        softTint: const Color(0xFFEDF5FC),
      );
    }
    if (prediction.cycleDay != null && prediction.cycleDay! > 14) {
      return (
        phase: state.tryingToConceive
            ? 'Post-Ovulation Window'
            : 'Luteal Phase',
        asset: 'assets/images/assessments/pmdd.svg',
        accent: const Color(0xFFE58A48),
        softTint: const Color(0xFFFFF3E8),
      );
    }
    return (
      phase: 'Cycle Overview',
      asset: 'assets/images/assessments/pcos.svg',
      accent: BloomColors.primary,
      softTint: const Color(0xFFFFEEF4),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final date = DateTime.tryParse(dateStr) ?? DateTime.now();
    final log = state.getDailyLog(dateStr);
    final prediction = FertilityUtils.predictForDate(date: date, state: state);
    final visual = _phaseVisual(prediction, state);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FA),
      body: Column(
        children: [
          // ── Atmospheric Bloom Rose-to-Ivory Top Header ────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFCE2EC),
                  Color(0xFFFFF4EE),
                  Color(0xFFFDF8FA),
                ],
                stops: [0.0, 0.62, 1.0],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.90),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFF0E4E8)),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 16,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            DateFormat('EEEE, MMM d').format(date),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.roboto(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: BloomColors.textDark,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            prediction.cycleDay != null
                                ? 'Cycle Day ${prediction.cycleDay}'
                                : DateFormat('yyyy').format(date),
                            style: GoogleFonts.roboto(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: BloomColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                DailyHealthLogScreen(initialDate: date),
                          ),
                        );
                      },
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          color: BloomColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          size: 17,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Main Scrollable Bento Content ─────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Illustrated Phase & Day Hero Card
                  _buildIllustratedHeroCard(context, prediction, state, visual),
                  const SizedBox(height: 16),

                  // 2. Tap for AI Insights Action Card (with multi-stage loader)
                  _buildInsightsChip(context),
                  const SizedBox(height: 18),

                  // 3. 2×2 Quick Snapshot Bento Boxes
                  if (!state.isPregnant) ...[
                    _buildQuickBentoGrid(prediction, log),
                    const SizedBox(height: 20),
                  ],

                  // 4. Illustrated Daily Log Boxes
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      'Daily Log Summary',
                      style: GoogleFonts.roboto(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildBodyAndSymptomsBox(log, state),
                  const SizedBox(height: 12),
                  _buildWellnessAndActivityBox(log, state),
                  const SizedBox(height: 12),
                  _buildRestAndNotesBox(log, state),
                  const SizedBox(height: 18),

                  // Calm prediction disclaimer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 14,
                        color: BloomColors.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Predictions are based on logged history — not medical advice or contraception.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.roboto(
                            fontSize: 11.2,
                            color: BloomColors.textMuted,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _buildEditLogButton(context, date),
    );
  }

  // ── 1. Illustrated Hero Card ──────────────────────────────────────────────

  Widget _buildIllustratedHeroCard(
    BuildContext context,
    FertilityPrediction prediction,
    BloomState state,
    ({String phase, String asset, Color accent, Color softTint}) visual,
  ) {
    final String headline = state.isPregnant
        ? (prediction.pregnancyWeek != null
            ? 'Week ${prediction.pregnancyWeek}'
            : 'Pregnancy Journey')
        : (prediction.cycleDay != null
            ? 'Cycle Day ${prediction.cycleDay}'
            : visual.phase);

    String subtext = 'Pregnancy chance: ${prediction.pregnancyChance}';
    if (state.isPregnant) {
      subtext = 'Your baby is growing steadily today.';
    } else if (prediction.expectedOvulation != null &&
        prediction.status != FertilityStatus.loggedPeriod &&
        prediction.status != FertilityStatus.predictedPeriod) {
      final d = prediction.expectedOvulation!
          .difference(DateTime.tryParse(dateStr) ?? DateTime.now())
          .inDays;
      if (d > 0) {
        subtext = 'Estimated ovulation in $d ${d == 1 ? 'day' : 'days'}';
      } else if (d == 0) {
        subtext = 'Estimated peak ovulation day';
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: visual.accent.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(
            color: visual.accent.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () {
                    if (prediction.cycleDay != null && !state.isPregnant) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CycleInsightsScreen(
                            dayNumber: prediction.cycleDay!,
                            phase: visual.phase,
                          ),
                        ),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: visual.softTint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            visual.phase,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.roboto(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: visual.accent,
                            ),
                          ),
                        ),
                        if (prediction.cycleDay != null && !state.isPregnant)
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 15,
                            color: visual.accent,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  headline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtext,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 12.8,
                    color: BloomColors.textMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Crisp bespoke botanical SVG illustration
          SizedBox(
            width: 104,
            height: 92,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SvgPicture.asset(
                visual.asset,
                fit: BoxFit.cover,
                placeholderBuilder: (_) => Container(
                  color: visual.softTint,
                  child: Icon(
                    Icons.spa_rounded,
                    color: visual.accent,
                    size: 34,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 2. Tap for AI Insights Action Bar ─────────────────────────────────────

  Widget _buildInsightsChip(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('tap_for_ai_insights_btn'),
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.mediumImpact();
        Navigator.push(
          context,
          PageRouteBuilder<void>(
            transitionDuration: const Duration(milliseconds: 280),
            pageBuilder: (_, __, ___) => const _AiInsightsLoadingScreen(),
            transitionsBuilder: (_, anim, __, child) =>
                FadeTransition(opacity: anim, child: child),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFEEF4), Color(0xFFFFF5EE)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: BloomColors.primary.withValues(alpha: 0.22),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: BloomColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 17,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tap for AI Insights',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                    ),
                  ),
                  Text(
                    'Deep fertility & phase analysis for this day',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 11.5,
                      color: BloomColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: BloomColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  // ── 3. 2×2 Modern Bento Boxes ─────────────────────────────────────────────

  Widget _buildQuickBentoGrid(FertilityPrediction prediction, DailyLog log) {
    final nextPeriodVal = prediction.daysUntilNextPeriod > 0
        ? 'In ${prediction.daysUntilNextPeriod}d'
        : '—';
    final waterVal =
        (log.waterIntake != null && log.waterIntake! > 0)
            ? '${log.waterIntake} ml'
            : '0 ml';
    final moodVal = (log.mood != null && log.mood!.isNotEmpty)
        ? log.mood!
        : 'Not logged';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _DayBentoBox(
                icon: Icons.favorite_rounded,
                accent: BloomColors.primary,
                softTint: const Color(0xFFFFEEF4),
                label: 'Pregnancy Chance',
                value: prediction.pregnancyChance,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _DayBentoBox(
                icon: Icons.calendar_today_rounded,
                accent: const Color(0xFFE58A48),
                softTint: const Color(0xFFFFF3E8),
                label: 'Next Period',
                value: nextPeriodVal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _DayBentoBox(
                icon: Icons.water_drop_rounded,
                accent: const Color(0xFF2FA8A8),
                softTint: const Color(0xFFE8F7F6),
                label: 'Hydration',
                value: waterVal,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _DayBentoBox(
                icon: Icons.mood_rounded,
                accent: const Color(0xFF8C5CF2),
                softTint: const Color(0xFFF3EEFF),
                label: 'Mood',
                value: moodVal,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── 4. Illustrated Daily Log Bento Boxes ──────────────────────────────────

  Widget _buildBodyAndSymptomsBox(DailyLog log, BloomState state) {
    final flowText = (log.flow != null && log.flow!.isNotEmpty)
        ? log.flow!
        : 'No flow logged';
    final painText = (log.painLevel != null && log.painLevel! > 0)
        ? 'Pain ${log.painLevel}/10'
        : 'No pain';

    return _IllustratedLogBox(
      title: state.isPregnant ? 'Morning & Symptoms' : 'Body & Cycle',
      subtitle: '$flowText · $painText',
      illustrationAsset: 'assets/images/self_care/assessments.svg',
      accent: BloomColors.primary,
      chips: log.symptoms.isNotEmpty
          ? log.symptoms
          : const ['No symptoms logged'],
    );
  }

  Widget _buildWellnessAndActivityBox(DailyLog log, BloomState state) {
    final actText = (log.activity != null && log.activity!.isNotEmpty)
        ? log.activity!
        : 'No workout logged';
    final meds = log.medicines;

    return _IllustratedLogBox(
      title: 'Wellness & Activity',
      subtitle: actText,
      illustrationAsset: 'assets/images/self_care/yoga.svg',
      accent: const Color(0xFF4D8B68),
      chips: [
        if (log.waterIntake != null && log.waterIntake! > 0)
          'Water ${log.waterIntake}ml',
        if (meds.isNotEmpty) ...meds else 'No medication logged',
      ],
    );
  }

  Widget _buildRestAndNotesBox(DailyLog log, BloomState state) {
    final sleepText = (log.sleep != null && log.sleep! > 0)
        ? 'Sleep: ${log.sleep!.toStringAsFixed(1)}h'
        : 'Sleep not logged';
    final notesText = log.notes.isNotEmpty
        ? log.notes.map((n) => n.text).join(' · ')
        : 'No notes added for this day';

    return _IllustratedLogBox(
      title: 'Rest & Reflections',
      subtitle: sleepText,
      illustrationAsset: 'assets/images/self_care/diary.svg',
      accent: const Color(0xFF8C5CF2),
      chips: [notesText],
    );
  }

  // ── 5. Edit Log Floating Pill Button ──────────────────────────────────────

  Widget _buildEditLogButton(BuildContext context, DateTime date) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [BloomColors.primary, Color(0xFFFF6E9C)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.32),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DailyHealthLogScreen(initialDate: date),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Edit Log',
                  style: GoogleFonts.roboto(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Reusable Bento Components ───────────────────────────────────────────────

class _DayBentoBox extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final Color softTint;
  final String label;
  final String value;

  const _DayBentoBox({
    required this.icon,
    required this.accent,
    required this.softTint,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF0E4E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: softTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 15, color: accent),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: BloomColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.roboto(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: BloomColors.textDark,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _IllustratedLogBox extends StatelessWidget {
  final String title;
  final String subtitle;
  final String illustrationAsset;
  final Color accent;
  final List<String> chips;

  const _IllustratedLogBox({
    required this.title,
    required this.subtitle,
    required this.illustrationAsset,
    required this.accent,
    required this.chips,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF0E4E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: SvgPicture.asset(
                  illustrationAsset,
                  fit: BoxFit.contain,
                  placeholderBuilder: (_) => Container(
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.spa_rounded, color: accent, size: 22),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        color: BloomColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: chips
                .map(
                  (c) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9F3F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      c,
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF4A3D38),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Multi-Stage Animated AI Insights Loading Screen
// ─────────────────────────────────────────────────────────────────────────────

class _AiInsightsLoadingScreen extends StatefulWidget {
  const _AiInsightsLoadingScreen();

  @override
  State<_AiInsightsLoadingScreen> createState() =>
      _AiInsightsLoadingScreenState();
}

class _AiInsightsLoadingScreenState extends State<_AiInsightsLoadingScreen>
    with TickerProviderStateMixin {
  static const List<String> _stages = [
    'Analyzing your cycle rhythm & phase',
    'Correlating symptoms, mood & fertility signals',
    'Preparing personalized Bloom insights',
  ];

  late AnimationController _spinCtrl;
  late AnimationController _pulseCtrl;
  final List<Timer> _timers = [];
  int _activeStage = 0;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _timers.add(
      Timer(const Duration(milliseconds: 620), () {
        if (mounted) setState(() => _activeStage = 1);
      }),
    );
    _timers.add(
      Timer(const Duration(milliseconds: 1260), () {
        if (mounted) setState(() => _activeStage = 2);
      }),
    );
    _timers.add(
      Timer(const Duration(milliseconds: 1920), () {
        if (!mounted) return;
        HapticFeedback.lightImpact();
        Navigator.pushReplacement(context, FertilityChancesScreen.route());
      }),
    );
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _spinCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_activeStage + 1) / _stages.length;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFEEF4),
              Color(0xFFFFF7F2),
              Color(0xFFFFFFFF),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                AnimatedBuilder(
                  animation: Listenable.merge([_spinCtrl, _pulseCtrl]),
                  builder: (_, __) {
                    final scale = 1.0 + (_pulseCtrl.value * 0.08);
                    return SizedBox(
                      width: 156,
                      height: 156,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Transform.scale(
                            scale: scale,
                            child: Container(
                              width: 146,
                              height: 146,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    BloomColors.primary.withValues(alpha: 0.22),
                                    const Color(0xFFFFB28A)
                                        .withValues(alpha: 0.10),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Transform.rotate(
                            angle: _spinCtrl.value * 2 * math.pi,
                            child: CustomPaint(
                              size: const Size(124, 124),
                              painter: const _OrbitalHaloPainter(),
                            ),
                          ),
                          Container(
                            width: 82,
                            height: 82,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: BloomColors.primary
                                      .withValues(alpha: 0.16),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/images/logo.png',
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.auto_awesome_rounded,
                                color: BloomColors.primary,
                                size: 32,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 28),
                Text(
                  'Bloom Intelligence',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  child: Text(
                    _stages[_activeStage],
                    key: ValueKey<int>(_activeStage),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.roboto(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: BloomColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 220,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.1, end: progress),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    builder: (_, val, __) => ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: val,
                        minHeight: 6,
                        backgroundColor: const Color(0xFFF3E5EA),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          BloomColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFF2E6EA)),
                  ),
                  child: Column(
                    children: List.generate(_stages.length, (i) {
                      final done = i < _activeStage;
                      final current = i == _activeStage;
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i == _stages.length - 1 ? 0 : 12,
                        ),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: 22,
                              height: 22,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: done
                                    ? const Color(0xFF429659)
                                    : (current
                                        ? BloomColors.primary
                                            .withValues(alpha: 0.15)
                                        : const Color(0xFFF4EFF1)),
                              ),
                              child: done
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 13,
                                      color: Colors.white,
                                    )
                                  : current
                                      ? const SizedBox(
                                          width: 11,
                                          height: 11,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: BloomColors.primary,
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _stages[i],
                                style: GoogleFonts.roboto(
                                  fontSize: 12.8,
                                  fontWeight: done || current
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: done || current
                                      ? BloomColors.textDark
                                      : BloomColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbitalHaloPainter extends CustomPainter {
  const _OrbitalHaloPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = BloomColors.primary.withValues(alpha: 0.10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );

    final sweepPaint = Paint()
      ..shader = const SweepGradient(
        colors: [
          Color(0x00FC5C82),
          Color(0xFFFC5C82),
          Color(0xFFFF9B71),
          Color(0xFF3DA6A6),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, math.pi * 1.45, false, sweepPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
