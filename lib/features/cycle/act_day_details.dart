import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../domain/reproductive/reproductive.dart';
import '../../models/daily_log.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import 'act_cycle_insights.dart';
import 'act_daily_health_log.dart';
import 'act_fertility_chances.dart';
import '../subscription/premium_gate.dart';

class DayDetailsScreen extends StatefulWidget {
  final String dateStr;

  const DayDetailsScreen({super.key, required this.dateStr});

  @override
  State<DayDetailsScreen> createState() => _DayDetailsScreenState();
}

class _DayDetailsScreenState extends State<DayDetailsScreen> {
  late CalendarDate _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = CalendarDate.tryParse(widget.dateStr) ??
        CalendarDate.fromDateTime(DateTime.now());
  }

  void _shiftDay(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      final dt = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day + delta,
      );
      _selectedDate = CalendarDate.fromDateTime(dt);
    });
  }

  void _selectCalendarDate(CalendarDate d) {
    HapticFeedback.selectionClick();
    setState(() => _selectedDate = d);
  }

  bool _hasAnyLog(DailyLog? log) {
    if (log == null) return false;
    return log.isPeriodDay ||
        (log.mood != null && log.mood!.isNotEmpty) ||
        log.symptoms.isNotEmpty ||
        log.medicines.isNotEmpty ||
        (log.waterIntake != null && log.waterIntake! > 0) ||
        (log.sleep != null && log.sleep! > 0) ||
        log.notes.any((n) => n.text.trim().isNotEmpty);
  }

  double _fertilityRangePosition(DayReproductiveState dayState) {
    final band = dayState.fertilityBand.value;
    switch (band) {
      case FertilityBand.peak:
        return 0.90;
      case FertilityBand.high:
        return 0.72;
      case FertilityBand.moderate:
        return 0.50;
      case FertilityBand.low:
        return 0.24;
      case null:
        return 0.35;
    }
  }

  int _computeDayWellnessScore(DailyLog? log, DayReproductiveState dayState) {
    int score = 55;
    if (log != null) {
      if (log.waterIntake != null && log.waterIntake! > 0) score += 12;
      if (log.sleep != null && log.sleep! >= 7) {
        score += 12;
      } else if (log.sleep != null && log.sleep! > 0) {
        score += 6;
      }
      if (log.mood != null && log.mood!.isNotEmpty) score += 8;
      if (log.activity != null && log.activity!.isNotEmpty) score += 8;
      if (log.symptoms.isEmpty) score += 5;
    }
    if (dayState.cycleDay.value != null) score = score.clamp(40, 100);
    return score.clamp(20, 100);
  }

  String _pregnancyChanceLabel(DayReproductiveState dayState) {
    final band = dayState.fertilityBand.value;
    switch (band) {
      case FertilityBand.peak:
        return 'Peak';
      case FertilityBand.high:
        return 'High';
      case FertilityBand.moderate:
        return 'Moderate';
      case FertilityBand.low:
        return 'Low';
      case null:
        return '—';
    }
  }

  ({String phase, String asset, Color accent, Color softTint}) _phaseVisual(
    DayReproductiveState dayState,
    BloomState state,
  ) {
    final phase = dayState.phase.value ?? CyclePhase.unknown;
    if (phase == CyclePhase.pregnant) {
      return (
        phase: 'Pregnancy Journey',
        asset: 'assets/images/assessments/pelvic_floor.svg',
        accent: const Color(0xFF8C5CF2),
        softTint: const Color(0xFFF3EEFF),
      );
    }
    if (phase == CyclePhase.postpartum) {
      return (
        phase: 'Postpartum Recovery',
        asset: 'assets/images/assessments/pelvic_floor.svg',
        accent: const Color(0xFF8C5CF2),
        softTint: const Color(0xFFF3EEFF),
      );
    }
    if (phase == CyclePhase.menstrual) {
      return (
        phase: state.tryingToConceive
            ? 'Low Fertility Window'
            : (dayState.isPredictedPeriodDay &&
                    !dayState.isObservedPeriodDay &&
                    !dayState.isAssumedPeriodDay
                ? 'Predicted Period'
                : 'Menstrual Phase'),
        asset: 'assets/images/assessments/endometriosis.svg',
        accent: BloomColors.primary,
        softTint: const Color(0xFFFFEEF4),
      );
    }
    if (phase == CyclePhase.latePeriod) {
      return (
        phase: 'Late Period',
        asset: 'assets/images/assessments/endometriosis.svg',
        accent: BloomColors.primary,
        softTint: const Color(0xFFFFEEF4),
      );
    }
    if (phase == CyclePhase.ovulation || phase == CyclePhase.fertileWindow) {
      return (
        phase: 'Ovulation Window',
        asset: 'assets/images/assessments/thyroid.svg',
        accent: const Color(0xFF2FA8A8),
        softTint: const Color(0xFFE8F7F6),
      );
    }
    if (phase == CyclePhase.follicular) {
      return (
        phase: state.tryingToConceive
            ? 'Pre-Ovulation Window'
            : 'Follicular Phase',
        asset: 'assets/images/assessments/pcod.svg',
        accent: const Color(0xFF4A90D9),
        softTint: const Color(0xFFEDF5FC),
      );
    }
    if (phase == CyclePhase.luteal) {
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
    final targetDate = _selectedDate;
    final date = DateTime(targetDate.year, targetDate.month, targetDate.day);
    final todayCal = state.currentReproductiveDate;
    final isToday = targetDate == todayCal;
    final log = state.getDailyLog(targetDate.toIsoDateString());
    final resolved = state.resolveCalendarDate(targetDate);
    final dayState = resolved.dayState;
    final periodPrediction = resolved.periodPrediction.value;
    final visual = _phaseVisual(dayState, state);
    final isPregOrPostpartum =
        dayState.phase.value == CyclePhase.pregnant ||
        dayState.phase.value == CyclePhase.postpartum;
    final int dayScore = _computeDayWellnessScore(log, dayState);
    final double rangePos = _fertilityRangePosition(dayState);

    // Build 7-day Monday–Sunday week strip around _selectedDate
    final int weekdayOffset = date.weekday - 1; // Mon = 0 .. Sun = 6
    final DateTime weekStart =
        DateTime(date.year, date.month, date.day - weekdayOffset);
    final List<DateTime> weekDates = List.generate(
      7,
      (i) => DateTime(weekStart.year, weekStart.month, weekStart.day + i),
    );
    const weekLabels = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FA),
      body: Column(
        children: [
          // ── Clean Top Bar with < [Today / Date] > Switcher ──────────────
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white,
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
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _shiftDay(-1),
                          icon: const Icon(
                            Icons.chevron_left_rounded,
                            color: BloomColors.textDark,
                            size: 22,
                          ),
                        ),
                        GestureDetector(
                          onTap: isToday
                              ? null
                              : () => _selectCalendarDate(todayCal),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFEBE0E4),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              isToday
                                  ? 'Today'
                                  : DateFormat('MMM d').format(date),
                              style: GoogleFonts.roboto(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: BloomColors.textDark,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _shiftDay(1),
                          icon: const Icon(
                            Icons.chevron_right_rounded,
                            color: BloomColors.textDark,
                            size: 22,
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

          // ── Main Scrollable Content ──────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. 7-Day Vertical Pill Week Strip (matches reference)
                  Row(
                    children: List.generate(7, (i) {
                      final d = weekDates[i];
                      final cal = CalendarDate.fromDateTime(d);
                      final isSel = cal == targetDate;
                      final dLog = state.getDailyLog(cal.toIsoDateString());
                      final logged = _hasAnyLog(dLog);

                      return Expanded(
                        child: GestureDetector(
                          onTap: () => _selectCalendarDate(cal),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: EdgeInsets.symmetric(horizontal: i == 0 || i == 6 ? 2 : 3),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: isSel
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.62),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isSel
                                    ? BloomColors.primary.withValues(alpha: 0.45)
                                    : const Color(0xFFF0E6EA),
                              ),
                              boxShadow: isSel
                                  ? [
                                      BoxShadow(
                                        color: BloomColors.primary
                                            .withValues(alpha: 0.14),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  weekLabels[i],
                                  style: GoogleFonts.roboto(
                                    fontSize: 11.5,
                                    fontWeight: isSel
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSel
                                        ? BloomColors.textDark
                                        : BloomColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSel
                                        ? BloomColors.primary
                                        : logged
                                            ? BloomColors.buttonDark
                                            : Colors.white,
                                    border: isSel || logged
                                        ? null
                                        : Border.all(
                                            color: const Color(0xFFE5DCE0),
                                            width: 1.4,
                                          ),
                                  ),
                                  child: Center(
                                    child: isSel
                                        ? Container(
                                            width: 9,
                                            height: 9,
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                          )
                                        : logged
                                            ? const Icon(
                                                Icons.check_rounded,
                                                size: 15,
                                                color: Colors.white,
                                              )
                                            : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 16),

                  // 2. Hero Score & Phase Banner Card (matches reference)
                  _buildScoreBannerCard(
                    context,
                    dayState,
                    periodPrediction,
                    targetDate,
                    visual,
                    dayScore,
                  ),

                  const SizedBox(height: 12),

                  // 3. Compact Range / Fertility Pill Strip (matches reference)
                  _buildRangeStatusStrip(
                    context,
                    dayState,
                    visual,
                    rangePos,
                    isPregOrPostpartum,
                  ),

                  const SizedBox(height: 12),

                  // 4. Equalizer-Tick Performance / Wellness Meter Card (matches reference)
                  _buildEqualizerMeterCard(
                    dayState: dayState,
                    dayScore: dayScore,
                    isPregOrPostpartum: isPregOrPostpartum,
                  ),

                  const SizedBox(height: 12),

                  // 5. 4 Square Metric Tiles Row (Water, Mood, Symptoms, Sleep)
                  _buildFourMetricRow(log, dayState),

                  const SizedBox(height: 16),

                  // 6. Tap for AI Insights Action Card (with multi-stage loader)
                  _buildInsightsChip(context),
                  const SizedBox(height: 18),

                  // 7. Daily Log Summary Boxes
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

  Widget _buildScoreBannerCard(
    BuildContext context,
    DayReproductiveState dayState,
    PeriodPrediction? periodPrediction,
    CalendarDate targetDate,
    ({String phase, String asset, Color accent, Color softTint}) visual,
    int dayScore,
  ) {
    final cycleDay = dayState.cycleDay.value;
    final phase = dayState.phase.value ?? CyclePhase.unknown;
    final isPregnantDay = phase == CyclePhase.pregnant;
    final isPostpartumDay = phase == CyclePhase.postpartum;

    final String subtitleLine = isPregnantDay
        ? 'Your baby is growing steadily today.'
        : isPostpartumDay
            ? 'Gentle postpartum recovery mode active.'
            : (cycleDay != null
                ? 'Cycle Day $cycleDay • Fertility: ${_pregnancyChanceLabel(dayState)}'
                : 'Fertility: ${_pregnancyChanceLabel(dayState)}');

    final String helperLine = dayState.isOvulationDay
        ? 'Estimated peak ovulation day — stay hydrated & rested.'
        : (periodPrediction != null && periodPrediction.isDueToday)
            ? 'Period expected today based on your cycle history.'
            : 'Keep logging daily to sharpen your cycle insights.';

    return GestureDetector(
      onTap: () {
        if (cycleDay != null && !isPregnantDay && !isPostpartumDay) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CycleInsightsScreen(
                dayNumber: cycleDay,
                phase: visual.phase,
              ),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFF6ECF8),
              Color(0xFFFDEEF3),
              Color(0xFFFFF4EE),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: BloomColors.primaryLight.withValues(alpha: 0.40),
          ),
          boxShadow: [
            BoxShadow(
              color: BloomColors.gradientMid.withValues(alpha: 0.10),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // Circular Score Ring (matches reference)
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: dayScore / 100.0),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, val, __) {
                return SizedBox(
                  width: 72,
                  height: 72,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 68,
                        height: 68,
                        child: CircularProgressIndicator(
                          value: val,
                          strokeWidth: 5.5,
                          strokeCap: StrokeCap.round,
                          backgroundColor: Colors.white.withValues(alpha: 0.7),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            BloomColors.primary,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(val * 100).round()}',
                            style: GoogleFonts.roboto(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: BloomColors.textDark,
                              height: 1.05,
                            ),
                          ),
                          Text(
                            'Score',
                            style: GoogleFonts.roboto(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: BloomColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    visual.phase,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitleLine,
                    style: GoogleFonts.roboto(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: BloomColors.primary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    helperLine,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 11.5,
                      color: BloomColors.textDark.withValues(alpha: 0.62),
                      height: 1.35,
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

  Widget _buildRangeStatusStrip(
    BuildContext context,
    DayReproductiveState dayState,
    ({String phase, String asset, Color accent, Color softTint}) visual,
    double rangePos,
    bool isPregOrPostpartum,
  ) {
    final String msg = isPregOrPostpartum
        ? 'Cycle hormone range is paused.'
        : 'Fertility level is ${_pregnancyChanceLabel(dayState).toLowerCase()} today.';

    return GestureDetector(
      onTap: isPregOrPostpartum
          ? null
          : () => Navigator.push(context, FertilityChancesScreen.route()),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF0E4E8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Mini gradient range capsule with frosted slider thumb
            SizedBox(
              width: 82,
              height: 26,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 18,
                    width: 82,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9),
                      gradient: const LinearGradient(
                        colors: [
                          BloomColors.gradientTop,
                          BloomColors.gradientMid,
                          BloomColors.primary,
                          BloomColors.gradientBottom,
                        ],
                      ),
                    ),
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    left: (rangePos.clamp(0.10, 0.88) * 66),
                    child: Container(
                      width: 14,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: BloomColors.primary.withValues(alpha: 0.45),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                msg,
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: BloomColors.textDark,
                ),
              ),
            ),
            if (!isPregOrPostpartum)
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: BloomColors.textMuted,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEqualizerMeterCard({
    required DayReproductiveState dayState,
    required int dayScore,
    required bool isPregOrPostpartum,
  }) {
    final double scoreTen = (dayScore / 10.0).clamp(1.0, 10.0);
    final double norm = (dayScore / 100.0).clamp(0.10, 0.96);
    final String badgeText = isPregOrPostpartum
        ? 'Active'
        : _pregnancyChanceLabel(dayState);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF0E4E8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily Wellness',
                style: GoogleFonts.roboto(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: BloomColors.textDark,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.arrow_drop_up_rounded,
                    size: 18,
                    color: BloomColors.primary,
                  ),
                  Text(
                    badgeText,
                    style: GoogleFonts.roboto(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: BloomColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: norm),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (_, animNorm, __) {
              return SizedBox(
                height: 62,
                width: double.infinity,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final activeX = constraints.maxWidth * animNorm;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 2,
                          height: 30,
                          child: CustomPaint(
                            painter: _EqualizerTicksPainter(
                              activePosition: animNorm,
                              accent: BloomColors.primary,
                            ),
                          ),
                        ),
                        // Floating dark pill callout above active tick
                        Positioned(
                          top: 0,
                          left: (activeX - 24).clamp(0.0, constraints.maxWidth - 48),
                          child: Container(
                            width: 48,
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                              color: BloomColors.buttonDark,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              scoreTen.toStringAsFixed(1),
                              style: GoogleFonts.roboto(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ['Very Low', 'Low', 'Medium', 'High']
                .map(
                  (lbl) => Text(
                    lbl,
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: BloomColors.textMuted,
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFourMetricRow(DailyLog? log, DayReproductiveState dayState) {
    final waterL = (log?.waterIntake != null && log!.waterIntake! > 0)
        ? '${(log.waterIntake! / 1000).toStringAsFixed(1)}L'
        : '0.0L';
    final moodVal =
        (log?.mood != null && log!.mood!.isNotEmpty) ? log.mood! : '—';
    final symptomVal = '${log?.symptoms.length ?? 0}';
    final sleepVal = (log?.sleep != null && log!.sleep! > 0)
        ? '${log.sleep!.toStringAsFixed(1)}h'
        : '—';

    return Row(
      children: [
        Expanded(
          child: _MetricSquareTile(
            icon: Icons.water_drop_rounded,
            iconColor: const Color(0xFF4BA3E3),
            value: waterL,
            label: 'Water',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MetricSquareTile(
            icon: Icons.local_fire_department_rounded,
            iconColor: BloomColors.primary,
            value: moodVal,
            label: 'Mood',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MetricSquareTile(
            icon: Icons.auto_awesome_rounded,
            iconColor: BloomColors.gradientMid,
            value: symptomVal,
            label: 'Symptoms',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _MetricSquareTile(
            icon: Icons.bedtime_rounded,
            iconColor: const Color(0xFF9B72CF),
            value: sleepVal,
            label: 'Sleep',
          ),
        ),
      ],
    );
  }

  // ── 1. Illustrated Hero Card ──────────────────────────────────────────────

  Widget _buildIllustratedHeroCard(
    BuildContext context,
    DayReproductiveState dayState,
    PeriodPrediction? periodPrediction,
    CalendarDate targetDate,
    ({String phase, String asset, Color accent, Color softTint}) visual,
  ) {
    final phase = dayState.phase.value ?? CyclePhase.unknown;
    final cycleDay = dayState.cycleDay.value;
    final ga = dayState.pregnancyStatus?.value?.gestationalAge;
    final ppWeeks = dayState.pregnancyStatus?.value?.postpartumWeeks;
    final isPregnantDay = phase == CyclePhase.pregnant;
    final isPostpartumDay = phase == CyclePhase.postpartum;

    final String headline = isPregnantDay
        ? (ga != null ? 'Week ${ga.displayWeek}' : 'Pregnancy Journey')
        : isPostpartumDay
            ? (ppWeeks != null && ppWeeks > 0
                ? 'Week $ppWeeks Postpartum'
                : 'Postpartum Recovery')
            : (cycleDay != null ? 'Cycle Day $cycleDay' : visual.phase);

    String subtext = 'Pregnancy chance: ${_pregnancyChanceLabel(dayState)}';
    if (isPregnantDay) {
      subtext = 'Your baby is growing steadily today.';
    } else if (isPostpartumDay) {
      subtext = 'Cycle predictions paused during postpartum recovery.';
    } else if (dayState.isOvulationDay) {
      subtext = 'Estimated peak ovulation day';
    } else if (periodPrediction != null &&
        periodPrediction.isDueToday &&
        targetDate == periodPrediction.predictedStartDate &&
        !dayState.isObservedPeriodDay &&
        !dayState.isAssumedPeriodDay) {
      subtext = 'Period expected today based on your cycle history.';
    } else if (phase == CyclePhase.latePeriod && periodPrediction != null) {
      final late = periodPrediction.lateStatus.daysLate;
      subtext = '$late ${late == 1 ? 'day' : 'days'} past expected start date';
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
                    if (cycleDay != null && !isPregnantDay && !isPostpartumDay) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CycleInsightsScreen(
                            dayNumber: cycleDay,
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
                        if (cycleDay != null &&
                            !isPregnantDay &&
                            !isPostpartumDay)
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
        if (!PremiumGate.requirePremium(
          context,
          featureName: 'AI Cycle Insights',
          description:
              'Get personalized AI-powered daily cycle, hormone, and symptom insights tailored to your logs.',
          icon: Icons.auto_awesome_rounded,
        )) {
          return;
        }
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

  Widget _buildQuickBentoGrid(
    DayReproductiveState dayState,
    PeriodPrediction? periodPrediction,
    CalendarDate targetDate,
    DailyLog log,
  ) {
    final String nextPeriodVal;
    if (periodPrediction == null) {
      nextPeriodVal = '—';
    } else {
      final delta = periodPrediction.predictedStartDate.daysSince(targetDate);
      if (delta > 0) {
        nextPeriodVal = 'In ${delta}d';
      } else if (delta == 0) {
        nextPeriodVal = 'Today';
      } else {
        nextPeriodVal = '${delta.abs()}d late';
      }
    }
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
                value: _pregnancyChanceLabel(dayState),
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

class _EqualizerTicksPainter extends CustomPainter {
  final double activePosition; // 0.0 – 1.0
  final Color accent;

  const _EqualizerTicksPainter({
    required this.activePosition,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const tickCount = 30;
    final activeIdx = (activePosition * (tickCount - 1)).round();
    final step = size.width / (tickCount - 1);

    for (var i = 0; i < tickCount; i++) {
      final x = i * step;
      final dist = (i - activeIdx).abs();
      final isActive = i == activeIdx;
      // Gentle height swell around the active tick (matches reference)
      final swell = math.exp(-math.pow(dist / 6.0, 2));
      final tickH = isActive ? size.height : (10.0 + 11.0 * swell);
      final top = size.height - tickH;

      canvas.drawLine(
        Offset(x, top),
        Offset(x, size.height),
        Paint()
          ..color = isActive
              ? accent
              : BloomColors.textDark.withValues(alpha: 0.10 + 0.08 * swell)
          ..strokeWidth = isActive ? 3.0 : 2.0
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EqualizerTicksPainter old) =>
      old.activePosition != activePosition || old.accent != accent;
}

class _MetricSquareTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _MetricSquareTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0E4E8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22, color: iconColor),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: GoogleFonts.roboto(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: BloomColors.textDark,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.roboto(
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: BloomColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
