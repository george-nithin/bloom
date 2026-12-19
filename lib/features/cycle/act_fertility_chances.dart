import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../domain/reproductive/reproductive.dart';
import '../../intelligence/health_intelligence_service.dart';
import '../../intelligence/models/health_data_snapshot.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../subscription/premium_gate.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Typography & Palette (100% Roboto, Bloom warm wellness tones)
// ─────────────────────────────────────────────────────────────────────────────

TextStyle _roboto(
  double size, {
  FontWeight w = FontWeight.w500,
  Color c = BloomColors.textDark,
  double? h,
  double? ls,
}) => GoogleFonts.roboto(
  fontSize: size,
  fontWeight: w,
  color: c,
  height: h,
  letterSpacing: ls,
);

class _FertilityVisual {
  final String label;
  final String chance;
  final String summary;
  final double score; // 0.0 – 1.0
  final Color primary;
  final Color secondary;
  final Color softTint;
  final IconData icon;
  final int? cycleDay;
  final bool isHighlighted;
  final bool isOvulation;

  const _FertilityVisual({
    required this.label,
    required this.chance,
    required this.summary,
    required this.score,
    required this.primary,
    required this.secondary,
    required this.softTint,
    required this.icon,
    required this.cycleDay,
    required this.isHighlighted,
    required this.isOvulation,
  });

  factory _FertilityVisual.fromDayState(DayReproductiveState dayState) {
    final phase = dayState.phase.value ?? CyclePhase.unknown;
    final band = dayState.fertilityBand.value;
    final cycleDay = dayState.cycleDay.value;

    if (phase == CyclePhase.pregnant) {
      return _FertilityVisual(
        label: 'Pregnancy Active',
        chance: '—',
        summary:
            'Fertility and ovulation estimates are paused during active pregnancy.',
        score: 0.12,
        primary: const Color(0xFF8C5CF2),
        secondary: const Color(0xFFB394FA),
        softTint: const Color(0xFFF3EEFF),
        icon: Icons.favorite_rounded,
        cycleDay: null,
        isHighlighted: false,
        isOvulation: false,
      );
    }

    if (phase == CyclePhase.postpartum) {
      return _FertilityVisual(
        label: 'Postpartum Recovery',
        chance: '—',
        summary:
            'Fertility estimates are paused during postpartum recovery until your first postpartum period is recorded.',
        score: 0.12,
        primary: const Color(0xFF8C5CF2),
        secondary: const Color(0xFFB394FA),
        softTint: const Color(0xFFF3EEFF),
        icon: Icons.spa_rounded,
        cycleDay: null,
        isHighlighted: false,
        isOvulation: false,
      );
    }

    if (phase == CyclePhase.unknown && band == null) {
      return _FertilityVisual(
        label: 'Log a Cycle',
        chance: '—',
        summary:
            'Log your last period start date to unlock live ovulation and fertile window estimates.',
        score: 0.12,
        primary: const Color(0xFF8C7E77),
        secondary: const Color(0xFFB8ACA6),
        softTint: const Color(0xFFF4EFEA),
        icon: Icons.calendar_today_rounded,
        cycleDay: cycleDay,
        isHighlighted: false,
        isOvulation: false,
      );
    }

    if (dayState.isObservedPeriodDay ||
        dayState.isAssumedPeriodDay ||
        dayState.isPredictedPeriodDay) {
      final isObserved =
          dayState.isObservedPeriodDay || dayState.isAssumedPeriodDay;
      final overlapsFertile = dayState.isFertileWindowDay;
      return _FertilityVisual(
        label: isObserved ? 'Period Day' : 'Predicted Period',
        chance: switch (band) {
          FertilityBand.peak => 'Peak',
          FertilityBand.high => 'High',
          FertilityBand.moderate => 'Moderate',
          FertilityBand.low || null => 'Low',
        },
        summary: overlapsFertile
            ? 'Bleeding overlaps the start of your estimated 6-day fertile window — sperm can survive up to 5 days in shorter cycles.'
            : 'Menstrual phase — focus on gentle rest, hydration, and nourishment.',
        score: overlapsFertile ? 0.45 : 0.14,
        primary: const Color(0xFFD94F6D),
        secondary: const Color(0xFFF38BA0),
        softTint: const Color(0xFFFFEFF3),
        icon: Icons.water_drop_rounded,
        cycleDay: cycleDay,
        isHighlighted: true,
        isOvulation: dayState.isOvulationDay,
      );
    }

    if (dayState.isOvulationDay || band == FertilityBand.peak) {
      return _FertilityVisual(
        label: dayState.isOvulationDay
            ? 'Estimated Ovulation'
            : 'Peak Fertility',
        chance: 'Peak',
        summary:
            'Inside the peak timing of your estimated 6-day fertile window (O-5 through O). Not a confirmed ovulation date or contraception.',
        score: 0.92,
        primary: BloomColors.primary,
        secondary: BloomColors.gradientMid,
        softTint: const Color(0xFFFFEEF4),
        icon: Icons.auto_awesome_rounded,
        cycleDay: cycleDay,
        isHighlighted: true,
        isOvulation: dayState.isOvulationDay,
      );
    }

    if (band == FertilityBand.high) {
      return _FertilityVisual(
        label: 'High Fertility',
        chance: 'High',
        summary:
            'Inside your estimated 6-day fertile window as estrogen rises toward estimated ovulation.',
        score: 0.78,
        primary: BloomColors.gradientMid,
        secondary: BloomColors.primaryLight,
        softTint: const Color(0xFFFAF0F6),
        icon: Icons.favorite_rounded,
        cycleDay: cycleDay,
        isHighlighted: true,
        isOvulation: false,
      );
    }

    if (band == FertilityBand.moderate) {
      return _FertilityVisual(
        label: 'Fertile Window',
        chance: 'Moderate',
        summary:
            'Early days of your estimated 6-day fertile window (O-5 to O-4) as your body prepares for ovulation.',
        score: 0.54,
        primary: const Color(0xFFE8866B),
        secondary: BloomColors.gradientBottom,
        softTint: const Color(0xFFFDF0EC),
        icon: Icons.wb_sunny_rounded,
        cycleDay: cycleDay,
        isHighlighted: true,
        isOvulation: false,
      );
    }

    return _FertilityVisual(
      label: 'Low Fertility',
      chance: 'Low',
      summary:
          'Outside your estimated 6-day fertile window — relative fertility timing is low on this day.',
      score: 0.16,
      primary: const Color(0xFF9B72CF),
      secondary: BloomColors.gradientTop,
      softTint: const Color(0xFFF3EEFA),
      icon: Icons.spa_rounded,
      cycleDay: cycleDay,
      isHighlighted: false,
      isOvulation: false,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Main Screen
// ─────────────────────────────────────────────────────────────────────────────

class FertilityChancesScreen extends StatefulWidget {
  const FertilityChancesScreen({super.key});

  /// Smooth fade-and-rise transition matching Bloom's modern screens.
  static Route<void> route() => PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 400),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (_, __, ___) => const FertilityChancesScreen(),
    transitionsBuilder: (_, anim, __, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.05),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );

  @override
  State<FertilityChancesScreen> createState() => _FertilityChancesScreenState();
}

class _FertilityChancesScreenState extends State<FertilityChancesScreen>
    with SingleTickerProviderStateMixin {
  late DateTime _selectedDay;
  late DateTime _currentMonth;
  late List<DateTime> _weekDays;
  late AnimationController _ambientCtrl;

  int _weekDir = 1;
  int _monthDir = 1;
  int? _expandedTipIndex;

  late BloomState _bloom;
  final Map<String, _FertilityVisual> _dayCache = {};
  int _cachedDayCacheRevision = -1;
  CalendarDate? _cachedDayCacheDate;
  HealthIntelligenceService? _cachedIntelligence;
  int _cachedIntelligenceRevision = -1;
  CalendarDate? _cachedIntelligenceDate;

  @visibleForTesting
  static int debugIntelligenceBuildCount = 0;

  @visibleForTesting
  static int debugDayCacheClearCount = 0;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  DateTime get _today {
    final cal = _bloom.currentReproductiveDate;
    return DateTime(cal.year, cal.month, cal.day);
  }

  HealthIntelligenceService _getIntelligenceService() {
    final rev = _bloom.reproductiveDataRevision;
    final todayCal = _bloom.currentReproductiveDate;
    if (_cachedIntelligence == null ||
        _cachedIntelligenceRevision != rev ||
        _cachedIntelligenceDate != todayCal) {
      final snapshot = HealthDataSnapshot.fromBloomState(_bloom);
      _cachedIntelligence = HealthIntelligenceService.fromSnapshot(snapshot);
      _cachedIntelligenceRevision = rev;
      _cachedIntelligenceDate = todayCal;
      debugIntelligenceBuildCount++;
    }
    return _cachedIntelligence!;
  }

  @override
  void initState() {
    super.initState();
    final now = _dateOnly(DateTime.now());
    _selectedDay = now;
    _currentMonth = DateTime(_selectedDay.year, _selectedDay.month);
    _weekDays = _buildWeekDays(_selectedDay);
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    super.dispose();
  }

  List<DateTime> _buildWeekDays(DateTime center) => List.generate(
    7,
    (i) => DateTime(center.year, center.month, center.day - 3 + i),
  );

  String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  _FertilityVisual _visualFor(DateTime date) {
    return _dayCache.putIfAbsent(_dayKey(date), () {
      final calDate = CalendarDate.fromDateTime(date);
      final dayState = _bloom.resolveCalendarDate(calDate).dayState;
      return _FertilityVisual.fromDayState(dayState);
    });
  }

  String _phaseFor(DateTime day) {
    final calDate = CalendarDate.fromDateTime(day);
    final phase = _bloom.resolveCalendarDate(calDate).dayState.phase.value;
    return switch (phase) {
      CyclePhase.menstrual => 'menstrual',
      CyclePhase.follicular => 'follicular',
      CyclePhase.fertileWindow || CyclePhase.ovulation => 'ovulation',
      CyclePhase.luteal || CyclePhase.latePeriod => 'luteal',
      CyclePhase.pregnant ||
      CyclePhase.postpartum ||
      CyclePhase.unknown ||
      null => 'follicular',
    };
  }

  String _cleanText(String raw) {
    // Strip leading emojis / pictographs so UI stays crisp icon-only
    return raw
        .replaceAll(
          RegExp(
            r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}\u{200D}]',
            unicode: true,
          ),
          '',
        )
        .trim();
  }

  void _selectDay(DateTime date) {
    HapticFeedback.selectionClick();
    final d = _dateOnly(date);
    setState(() {
      if (!_weekDays.contains(d)) {
        _weekDir = d.isAfter(_selectedDay) ? 1 : -1;
        _weekDays = _buildWeekDays(d);
      }
      _selectedDay = d;
      if (d.month != _currentMonth.month || d.year != _currentMonth.year) {
        final target = DateTime(d.year, d.month);
        _monthDir = target.isAfter(_currentMonth) ? 1 : -1;
        _currentMonth = target;
      }
    });
  }

  void _shiftWeek(int dir) {
    HapticFeedback.selectionClick();
    setState(() {
      _weekDir = dir;
      _selectedDay = DateTime(
        _selectedDay.year,
        _selectedDay.month,
        _selectedDay.day + 7 * dir,
      );
      _weekDays = _buildWeekDays(_selectedDay);
      final target = DateTime(_selectedDay.year, _selectedDay.month);
      if (target != _currentMonth) {
        _monthDir = target.isAfter(_currentMonth) ? 1 : -1;
        _currentMonth = target;
      }
    });
  }

  void _shiftMonth(int dir) {
    HapticFeedback.selectionClick();
    setState(() {
      _monthDir = dir;
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + dir);
    });
  }

  void _goToday() {
    HapticFeedback.selectionClick();
    _selectDay(_today);
  }

  @override
  Widget build(BuildContext context) {
    _bloom = context.watch<BloomState>();
    final currentRev = _bloom.reproductiveDataRevision;
    final currentCal = _bloom.currentReproductiveDate;
    if (_cachedDayCacheRevision != currentRev ||
        _cachedDayCacheDate != currentCal) {
      _dayCache.clear();
      _cachedDayCacheRevision = currentRev;
      _cachedDayCacheDate = currentCal;
      debugDayCacheClearCount++;
    }

    final selected = _visualFor(_selectedDay);
    final selectedCal = CalendarDate.fromDateTime(_selectedDay);
    final nextOvu = _bloom.getNextOvulationDate(referenceDate: _selectedDay);
    final daysToOvu = nextOvu == null
        ? null
        : CalendarDate.fromDateTime(nextOvu).daysSince(selectedCal);
    final isToday = _selectedDay == _today;

    if (!_bloom.isPremium) {
      return const PremiumLockedScaffold(
        featureName: 'Fertility & Ovulation Insights',
        description:
            'Track your daily fertility score, 6-day fertile window, ovulation countdown, and hormone trend curves.',
        icon: Icons.auto_awesome_rounded,
        highlights: [
          'Live daily fertility score & trend ribbon',
          'Dynamic ovulation countdown & peak wave',
          'Interactive monthly fertility calendar & AI intelligence',
        ],
      );
    }

    return BloomGradientScaffold(
      soft: true,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Atmospheric Top App Bar ──────────────────────────────────────
          SliverAppBar(
            pinned: true,
            elevation: 0,
            scrolledUnderElevation: 0,
            backgroundColor: Colors.transparent,
            leadingWidth: 58,
            leading: Padding(
              padding: const EdgeInsets.only(left: 14, top: 8, bottom: 8),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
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
            ),
            centerTitle: true,
            title: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Fertility Insights',
                  style: _roboto(17.5, w: FontWeight.w800, ls: -0.3),
                ),
                Text(
                  isToday
                      ? 'Today, ${DateFormat('MMM d').format(_selectedDay)}'
                      : DateFormat('EEEE, MMM d').format(_selectedDay),
                  style: _roboto(11.5, c: BloomColors.textMuted),
                ),
              ],
            ),
            actions: [
              if (!isToday)
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Center(
                    child: GestureDetector(
                      onTap: _goToday,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEEF4),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'Today',
                          style: _roboto(
                            11.5,
                            w: FontWeight.w700,
                            c: BloomColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // ── Main Content ─────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _StaggerReveal(
                  delayMs: 0,
                  child: _buildAnimatedHeroCard(selected, daysToOvu),
                ),
                const SizedBox(height: 18),
                _StaggerReveal(delayMs: 70, child: _buildWeekStrip()),
                const SizedBox(height: 16),
                _StaggerReveal(
                  delayMs: 130,
                  child: _buildDaySummaryCard(selected),
                ),
                const SizedBox(height: 22),
                _StaggerReveal(delayMs: 190, child: _buildMonthlyCalendar()),
                const SizedBox(height: 22),
                _StaggerReveal(
                  delayMs: 240,
                  child: _buildDailyIntelligenceCard(),
                ),
                const SizedBox(height: 22),
                _StaggerReveal(delayMs: 290, child: _buildExpandableGuides()),
                const SizedBox(height: 22),
                _buildDisclaimer(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ── 1. Animated Semi-Circular Fertility Score Gauge Card ─────────────────

  Widget _buildAnimatedHeroCard(_FertilityVisual v, int? daysToOvu) {
    final String ovuLabel;
    if (daysToOvu == null) {
      ovuLabel = '—';
    } else if (daysToOvu == 0) {
      ovuLabel = _selectedDay == _today ? 'Today' : 'Peak Day';
    } else if (daysToOvu > 0) {
      ovuLabel = 'In ${daysToOvu}d';
    } else {
      ovuLabel = '${-daysToOvu}d ago';
    }

    final String gaugeSubtitle = v.chance == '—'
        ? 'Fertility Score'
        : 'Fertility Score • ${v.chance} chance today';

    final int cycleLen = _bloom.cyLen > 0 ? _bloom.cyLen : 28;
    final int? cDay = (v.cycleDay != null && v.cycleDay! > 0)
        ? v.cycleDay
        : null;
    final String cycleDayValue = cDay == null ? '—' : 'Day $cDay';
    final double cycleProgress = cDay == null
        ? 0.08
        : (cDay / cycleLen).clamp(0.06, 1.0);

    // 7-day real SSOT fertility scores ending on _selectedDay for Chance card
    final List<double> chanceSeries = List<double>.generate(7, (i) {
      final d = _selectedDay.subtract(Duration(days: 6 - i));
      return _visualFor(d).score;
    });

    // Dynamic ovulation wave position (0.5 = right at peak; <0.5 approaching; >0.5 passed)
    final double ovuWavePos;
    final String ovuTag;
    final String ovuCaption;
    if (daysToOvu == null) {
      ovuWavePos = 0.15;
      ovuTag = 'Cycle';
      ovuCaption = 'Log a period to estimate ovulation';
    } else if (daysToOvu == 0) {
      ovuWavePos = 0.50;
      ovuTag = 'Peak';
      ovuCaption = 'Estimated ovulation is today';
    } else if (daysToOvu > 0) {
      // Approaching ovulation on the left/rising side of the bell curve
      ovuWavePos = (0.50 - (daysToOvu / (cycleLen * 0.55)) * 0.40).clamp(
        0.10,
        0.48,
      );
      ovuTag = 'Upcoming';
      ovuCaption =
          'Estimated ovulation in $daysToOvu ${daysToOvu == 1 ? 'day' : 'days'}';
    } else {
      // After ovulation on the right/descending side of the bell curve
      ovuWavePos = (0.50 + ((-daysToOvu) / (cycleLen * 0.55)) * 0.40).clamp(
        0.52,
        0.90,
      );
      ovuTag = 'Passed';
      ovuCaption = 'Estimated ovulation was ${-daysToOvu}d ago';
    }

    final String chanceTag = DateFormat('MMM d').format(_selectedDay);
    final String chanceCaption = switch (v.chance) {
      'Peak' => 'Peak window — highest timing today',
      'High' => 'Estrogen rising near ovulation',
      'Moderate' => 'Early fertile window active',
      'Low' => 'Outside your 6-day fertile window',
      _ => 'Fertility tracking is paused',
    };

    final String cycleCaption = cDay == null
        ? 'Log your period to track cycle day'
        : 'Day $cDay of $cycleLen • ${(cycleProgress * 100).round()}% through';

    return Column(
      children: [
        // Top White Fertility Score Semi-Circular Gauge Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: BloomColors.primaryLight.withValues(alpha: 0.35),
            ),
            boxShadow: [
              BoxShadow(
                color: BloomColors.gradientMid.withValues(alpha: 0.14),
                blurRadius: 26,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              // Animated 180° Semi-Circular Gauge with Floating Sparkle Motion
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: v.score),
                duration: const Duration(milliseconds: 850),
                curve: Curves.easeOutCubic,
                builder: (context, animatedScore, _) {
                  return AnimatedBuilder(
                    animation: _ambientCtrl,
                    builder: (context, _) {
                      return SizedBox(
                        width: 280,
                        height: 162,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _FertilityDialPainter(
                                  progress: animatedScore,
                                  motionPhase: _ambientCtrl.value,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                '${(animatedScore * 100).round()}',
                                style: _roboto(
                                  42,
                                  w: FontWeight.w800,
                                  c: BloomColors.textDark,
                                  h: 1.0,
                                  ls: -1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 6),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: Column(
                  key: ValueKey(v.label),
                  children: [
                    Text(
                      v.label,
                      textAlign: TextAlign.center,
                      style: _roboto(
                        20,
                        w: FontWeight.w700,
                        c: BloomColors.textDark,
                        ls: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      gaugeSubtitle,
                      textAlign: TextAlign.center,
                      style: _roboto(
                        13,
                        w: FontWeight.w500,
                        c: BloomColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 3 Dynamic Editorial Metric Cards Below the Score Card
        AnimatedBuilder(
          animation: _ambientCtrl,
          builder: (context, _) {
            final phase = _ambientCtrl.value;
            return SizedBox(
              height: 222,
              child: ListView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                physics: const BouncingScrollPhysics(),
                children: [
                  _FertilityMetricCard(
                    title: 'Chance',
                    periodTag: chanceTag,
                    subLabel: 'Fertility Level',
                    value: v.chance,
                    caption: chanceCaption,
                    accent: BloomColors.primary,
                    style: _SparklineStyle.areaPlateau,
                    cardIndex: 0,
                    motionPhase: phase,
                    progressValue: v.score,
                    seriesValues: chanceSeries,
                  ),
                  const SizedBox(width: 12),
                  _FertilityMetricCard(
                    title: 'Ovulation',
                    periodTag: ovuTag,
                    subLabel: 'Estimated Peak',
                    value: ovuLabel,
                    caption: ovuCaption,
                    accent: const Color(0xFF9B72CF),
                    style: _SparklineStyle.peakWave,
                    cardIndex: 1,
                    motionPhase: phase,
                    progressValue: ovuWavePos,
                  ),
                  const SizedBox(width: 12),
                  _FertilityMetricCard(
                    title: 'Cycle Day',
                    periodTag: '${cycleLen}d cycle',
                    subLabel: 'Current Progress',
                    value: cycleDayValue,
                    caption: cycleCaption,
                    accent: const Color(0xFFE8866B),
                    style: _SparklineStyle.risingArc,
                    cardIndex: 2,
                    motionPhase: phase,
                    progressValue: cycleProgress,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // ── 2. Interactive 7-Day Week Strip ──────────────────────────────────────

  Widget _buildWeekStrip() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF0E4E8)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _MiniIconArrow(
                icon: Icons.chevron_left_rounded,
                onTap: () => _shiftWeek(-1),
              ),
              Flexible(
                child: Text(
                  DateFormat('MMMM yyyy').format(_selectedDay),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _roboto(14, w: FontWeight.w700),
                ),
              ),
              _MiniIconArrow(
                icon: Icons.chevron_right_rounded,
                onTap: () => _shiftWeek(1),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            transitionBuilder: (child, anim) => SlideTransition(
              position: Tween<Offset>(
                begin: Offset(0.12 * _weekDir, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: Row(
              key: ValueKey(_dayKey(_weekDays.first)),
              children: _weekDays.map((day) {
                final selected = day == _selectedDay;
                final isToday = day == _today;
                final v = _visualFor(day);

                return Expanded(
                  child: GestureDetector(
                    onTap: () => _selectDay(day),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: selected
                            ? v.primary
                            : (isToday
                                  ? const Color(0xFFFFF1F5)
                                  : Colors.transparent),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Text(
                            DateFormat('E').format(day).substring(0, 1),
                            style: _roboto(
                              11,
                              w: FontWeight.w600,
                              c: selected
                                  ? Colors.white.withValues(alpha: 0.85)
                                  : BloomColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${day.day}',
                            style: _roboto(
                              14,
                              w: FontWeight.w800,
                              c: selected ? Colors.white : BloomColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected ? Colors.white : v.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ── 3. Selected Day Summary Card (Ribbon Trend Card) ─────────────────────

  Widget _buildDaySummaryCard(_FertilityVisual v) {
    // Build a 10-day real SSOT score series ending on _selectedDay
    final trendScores = List<double>.generate(10, (i) {
      final d = _selectedDay.subtract(Duration(days: 9 - i));
      return _visualFor(d).score;
    });
    final scorePct = (v.score * 100).round();
    final String dateLabel = DateFormat('EEEE, MMM d').format(_selectedDay);
    final String rightNote = v.chance == '—'
        ? 'Tracking\npaused.'
        : '${v.chance} chance\non this day.';

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      child: Container(
        key: ValueKey('${_dayKey(_selectedDay)}_${v.label}'),
        padding: const EdgeInsets.fromLTRB(20, 18, 18, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: BloomColors.primaryLight.withValues(alpha: 0.30),
          ),
          boxShadow: [
            BoxShadow(
              color: BloomColors.gradientMid.withValues(alpha: 0.10),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: Date label + Big Fertility Status + Circular next chevron
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dateLabel,
                        style: _roboto(
                          13,
                          w: FontWeight.w500,
                          c: BloomColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              v.label,
                              style: _roboto(
                                24,
                                w: FontWeight.w800,
                                c: BloomColors.textDark,
                                ls: -0.5,
                              ),
                            ),
                            if (v.chance != '—') ...[
                              const SizedBox(width: 8),
                              Text(
                                '${v.chance.toLowerCase()} chance',
                                style: _roboto(
                                  14,
                                  w: FontWeight.w500,
                                  c: BloomColors.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () =>
                      _selectDay(_selectedDay.add(const Duration(days: 1))),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: BloomColors.primaryLight.withValues(alpha: 0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: BloomColors.textDark.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      size: 22,
                      color: BloomColors.textDark,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Middle: Ribbon trend chart + right callout + bottom ruler ticks
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (_, reveal, __) {
                return AnimatedBuilder(
                  animation: _ambientCtrl,
                  builder: (_, __) {
                    return SizedBox(
                      height: 96,
                      width: double.infinity,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _DayFertilityTrendPainter(
                                scores: trendScores,
                                accent: v.primary,
                                reveal: reveal,
                                motionPhase: _ambientCtrl.value,
                              ),
                            ),
                          ),
                          // Right callout aligned with endpoint
                          Positioned(
                            right: 0,
                            top: 10,
                            width: 104,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  rightNote,
                                  style: _roboto(
                                    12.5,
                                    w: FontWeight.w500,
                                    c: BloomColors.textMuted,
                                    h: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$scorePct% score',
                                  style: _roboto(
                                    14,
                                    w: FontWeight.w800,
                                    c: v.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 10),
            Text(
              v.summary,
              style: _roboto(
                12.5,
                w: FontWeight.w400,
                c: BloomColors.textDark.withValues(alpha: 0.65),
                h: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 4. Interactive Monthly Fertility Calendar ──────────────────────────────

  Widget _buildMonthlyCalendar() {
    final firstOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final daysInMonth = DateTime(
      _currentMonth.year,
      _currentMonth.month + 1,
      0,
    ).day;
    final leadingBlanks = (firstOfMonth.weekday - 1) % 7; // Mon = 0
    final totalCells = leadingBlanks + daysInMonth;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFF0E4E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  DateFormat('MMMM yyyy').format(_currentMonth),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _roboto(16.5, w: FontWeight.w800, ls: -0.2),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MiniIconArrow(
                    icon: Icons.chevron_left_rounded,
                    onTap: () => _shiftMonth(-1),
                  ),
                  const SizedBox(width: 6),
                  _MiniIconArrow(
                    icon: Icons.chevron_right_rounded,
                    onTap: () => _shiftMonth(1),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Weekday header
          Row(
            children: const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF9C8F89),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            transitionBuilder: (child, anim) => SlideTransition(
              position: Tween<Offset>(
                begin: Offset(0.08 * _monthDir, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: GridView.builder(
              key: ValueKey('${_currentMonth.year}-${_currentMonth.month}'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 4,
                childAspectRatio: 1.0,
              ),
              itemCount: totalCells,
              itemBuilder: (context, index) {
                if (index < leadingBlanks) return const SizedBox.shrink();
                final dayNum = index - leadingBlanks + 1;
                final date = DateTime(
                  _currentMonth.year,
                  _currentMonth.month,
                  dayNum,
                );
                final isSelected = date == _selectedDay;
                final isToday = date == _today;
                final v = _visualFor(date);

                final bool isHighlighted = v.isHighlighted;

                return GestureDetector(
                  onTap: () => _selectDay(date),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? v.primary
                          : (isHighlighted ? v.softTint : Colors.transparent),
                      border: isToday && !isSelected
                          ? Border.all(color: BloomColors.primary, width: 1.5)
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$dayNum',
                          style: _roboto(
                            12.5,
                            w: isSelected || isToday
                                ? FontWeight.w800
                                : FontWeight.w600,
                            c: isSelected
                                ? Colors.white
                                : (isHighlighted
                                      ? v.primary
                                      : BloomColors.textDark),
                          ),
                        ),
                        if (v.isOvulation && !isSelected)
                          Container(
                            width: 4,
                            height: 4,
                            margin: const EdgeInsets.only(top: 1),
                            decoration: const BoxDecoration(
                              color: Color(0xFF2FA8A8),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF3EAEF)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: const [
              _LegendDot(color: Color(0xFF2FA8A8), label: 'Ovulation'),
              _LegendDot(color: BloomColors.primary, label: 'High Fertile'),
              _LegendDot(color: Color(0xFFE59A28), label: 'Fertile'),
              _LegendDot(color: Color(0xFFD94F6D), label: 'Period'),
            ],
          ),
        ],
      ),
    );
  }

  // ── 5. Daily Fertility Intelligence Card ─────────────────────────────────

  Widget _buildDailyIntelligenceCard() {
    final intelligence = _getIntelligenceService();
    final phase = _phaseFor(_selectedDay);
    final insights = intelligence.insights(phase);
    final recs = intelligence.recommendations(phase);

    if (insights.isEmpty && recs.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFF0E4E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFEEF4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: BloomColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Guidance',
                      style: _roboto(16, w: FontWeight.w800),
                    ),
                    Text(
                      'Personalized for your cycle phase',
                      style: _roboto(12, c: BloomColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...insights
              .take(2)
              .map(
                (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.check_circle_outline_rounded,
                          size: 16,
                          color: Color(0xFF2FA8A8),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _cleanText(i.text),
                          style: _roboto(
                            13.5,
                            c: const Color(0xFF4B3F3B),
                            h: 1.48,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ...recs
              .take(2)
              .map(
                (r) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBF6F8),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.spa_rounded,
                        size: 15,
                        color: BloomColors.primary,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          _cleanText(r.text),
                          style: _roboto(13, w: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  // ── 6. Expandable Fertility Guides ───────────────────────────────────────

  Widget _buildExpandableGuides() {
    const guides = [
      (
        Icons.egg_alt_rounded,
        Color(0xFF2FA8A8),
        'Understanding Your Fertile Window',
        'Sperm can survive up to 5 days and an egg for about 24 hours after release, creating a 6-day fertile window peaking on ovulation day.',
      ),
      (
        Icons.thermostat_rounded,
        Color(0xFFE59A28),
        'Tracking Ovulation Signs',
        'Look for clear, stretchy cervical fluid, a positive LH test strip, and a slight rise in basal body temperature right after ovulation.',
      ),
      (
        Icons.favorite_rounded,
        BloomColors.primary,
        'Improving Prediction Accuracy',
        'Logging each period start date consistently helps Bloom refine your personal luteal phase and predict future fertile windows more accurately.',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Fertility Essentials',
            style: _roboto(17, w: FontWeight.w800, ls: -0.2),
          ),
        ),
        const SizedBox(height: 12),
        ...guides.asMap().entries.map((entry) {
          final i = entry.key;
          final g = entry.value;
          final open = _expandedTipIndex == i;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: () => setState(() => _expandedTipIndex = open ? null : i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: open
                        ? g.$2.withValues(alpha: 0.35)
                        : const Color(0xFFF0E4E8),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: g.$2.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(g.$1, size: 17, color: g.$2),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            g.$3,
                            style: _roboto(14, w: FontWeight.w700),
                          ),
                        ),
                        AnimatedRotation(
                          turns: open ? 0.5 : 0.0,
                          duration: const Duration(milliseconds: 220),
                          child: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: BloomColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: open
                          ? Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                g.$4,
                                style: _roboto(
                                  13,
                                  c: const Color(0xFF5D504B),
                                  h: 1.5,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDisclaimer() {
    return Row(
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
            'Estimates are for cycle awareness only, not contraception or medical advice.',
            textAlign: TextAlign.center,
            style: _roboto(11.5, c: BloomColors.textMuted, h: 1.4),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helper Widgets & Animated Dial Painter
// ─────────────────────────────────────────────────────────────────────────────

enum _SparklineStyle { areaPlateau, peakWave, risingArc }

class _FertilityMetricCard extends StatelessWidget {
  final String title;
  final String periodTag;
  final String subLabel;
  final String value;
  final String caption;
  final Color accent;
  final _SparklineStyle style;
  final int cardIndex;
  final double motionPhase;
  final double progressValue; // 0.0 – 1.0 dynamic data position
  final List<double> seriesValues; // Optional real multi-day series

  const _FertilityMetricCard({
    required this.title,
    required this.periodTag,
    required this.subLabel,
    required this.value,
    required this.caption,
    required this.accent,
    required this.style,
    required this.cardIndex,
    required this.motionPhase,
    required this.progressValue,
    this.seriesValues = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 214,
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: BloomColors.primaryLight.withValues(alpha: 0.28),
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Bold title + dynamic pill badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _roboto(
                    14,
                    w: FontWeight.w700,
                    c: BloomColors.textDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F2F4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  periodTag,
                  style: _roboto(
                    10.5,
                    w: FontWeight.w600,
                    c: BloomColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Muted label + Big bold value with accent ↗
          Text(
            subLabel,
            style: _roboto(11, w: FontWeight.w500, c: BloomColors.textMuted),
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Text(
                      value,
                      key: ValueKey(value),
                      maxLines: 1,
                      style: _roboto(
                        26,
                        w: FontWeight.w800,
                        c: BloomColors.textDark,
                        h: 1.05,
                        ls: -0.6,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(Icons.north_east_rounded, size: 14, color: accent),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Dynamic animated sparkline graphic driven by live SSOT values
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: progressValue),
              duration: const Duration(milliseconds: 550),
              curve: Curves.easeOutCubic,
              builder: (_, animatedProgress, __) {
                return SizedBox(
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _MetricSparklinePainter(
                      style: style,
                      accent: accent,
                      motionPhase: motionPhase,
                      progress: animatedProgress,
                      seriesValues: seriesValues,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          // Bottom row: dynamic caption + glowing circular arrow indicator
          Row(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Text(
                    caption,
                    key: ValueKey(caption),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _roboto(
                      10.5,
                      w: FontWeight.w500,
                      c: BloomColors.textMuted,
                      h: 1.3,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color.lerp(accent, Colors.white, 0.25)!, accent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Subtle 3-segment indicator matching the reference card footer
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              final active = i == cardIndex;
              return Container(
                width: active ? 14 : 8,
                height: 2.5,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: active
                      ? BloomColors.textDark
                      : BloomColors.textDark.withValues(alpha: 0.14),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _MetricSparklinePainter extends CustomPainter {
  final _SparklineStyle style;
  final Color accent;
  final double motionPhase;
  final double progress;
  final List<double> seriesValues;

  const _MetricSparklinePainter({
    required this.style,
    required this.accent,
    required this.motionPhase,
    required this.progress,
    required this.seriesValues,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final pulse = 0.5 + 0.5 * math.sin(motionPhase * math.pi);

    switch (style) {
      case _SparklineStyle.areaPlateau:
        // Dynamic 7-day SSOT fertility score area curve ending at selected day
        final values = seriesValues.length >= 2
            ? seriesValues
            : <double>[progress * 0.5, progress];
        final endX = w * 0.84;
        final pts = <Offset>[];
        for (var i = 0; i < values.length; i++) {
          final frac = i / (values.length - 1);
          final x = frac * endX;
          // Blend last point smoothly with animated progress
          final v = (i == values.length - 1 ? progress : values[i]).clamp(
            0.08,
            0.96,
          );
          final y = h * 0.88 - v * (h * 0.68);
          pts.add(Offset(x, y));
        }

        final path = Path()..moveTo(pts.first.dx, pts.first.dy);
        for (var i = 1; i < pts.length; i++) {
          final prev = pts[i - 1];
          final curr = pts[i];
          final midX = (prev.dx + curr.dx) / 2;
          path.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
        }

        final fillPath = Path.from(path)
          ..lineTo(pts.last.dx, h)
          ..lineTo(pts.first.dx, h)
          ..close();

        canvas.drawPath(
          fillPath,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                accent.withValues(alpha: 0.24),
                accent.withValues(alpha: 0.0),
              ],
            ).createShader(Rect.fromLTWH(0, 0, endX, h)),
        );

        canvas.drawPath(
          path,
          Paint()
            ..color = accent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );

        // Dotted vertical drop line at selected day's point
        final last = pts.last;
        final dotPaint = Paint()..color = accent.withValues(alpha: 0.35);
        for (double y = last.dy + 5; y < h - 2; y += 4.5) {
          canvas.drawCircle(Offset(last.dx, y), 0.9, dotPaint);
        }

        // Pulsing endpoint dot at exact dynamic score height
        canvas.drawCircle(
          last,
          6.0 + 1.8 * pulse,
          Paint()..color = accent.withValues(alpha: 0.22),
        );
        canvas.drawCircle(last, 3.0, Paint()..color = accent);
        break;

      case _SparklineStyle.peakWave:
        // Dynamic Gaussian ovulation bell curve; glowing orb moves to exact daysToOvu position
        double waveY(double u) {
          // Bell peak at u = 0.50
          final gauss = math.exp(-math.pow((u - 0.50) / 0.22, 2));
          return h * 0.84 - gauss * (h * 0.62);
        }

        final path = Path();
        const steps = 40;
        for (var i = 0; i <= steps; i++) {
          final u = i / steps;
          final x = u * w;
          final y = waveY(u);
          if (i == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }

        canvas.drawPath(
          path,
          Paint()
            ..shader = LinearGradient(
              colors: [
                accent.withValues(alpha: 0.08),
                accent.withValues(alpha: 0.88),
                accent.withValues(alpha: 0.08),
              ],
              stops: const [0.0, 0.50, 1.0],
            ).createShader(Offset.zero & size)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2
            ..strokeCap = StrokeCap.round,
        );

        // Orb positioned dynamically along the wave at `progress`
        final orbU = progress.clamp(0.08, 0.92);
        final orb = Offset(orbU * w, waveY(orbU));
        canvas.drawCircle(
          orb,
          9.0 + 2.0 * pulse,
          Paint()..color = accent.withValues(alpha: 0.24),
        );
        canvas.drawCircle(orb, 5.2, Paint()..color = Colors.white);
        canvas.drawCircle(orb, 3.8, Paint()..color = accent);
        break;

      case _SparklineStyle.risingArc:
        // Dynamic cycle progress arc from Day 1 (left) to cycleLen (right)
        final p0 = Offset(w * 0.04, h * 0.86);
        final p1 = Offset(w * 0.54, h * 0.78);
        final p2 = Offset(w * 0.90, h * 0.22);

        Offset quadPoint(double t) {
          final mt = 1 - t;
          return Offset(
            mt * mt * p0.dx + 2 * mt * t * p1.dx + t * t * p2.dx,
            mt * mt * p0.dy + 2 * mt * t * p1.dy + t * t * p2.dy,
          );
        }

        // Faint full-cycle track
        final track = Path()
          ..moveTo(p0.dx, p0.dy)
          ..quadraticBezierTo(p1.dx, p1.dy, p2.dx, p2.dy);
        canvas.drawPath(
          track,
          Paint()
            ..color = accent.withValues(alpha: 0.14)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.8
            ..strokeCap = StrokeCap.round,
        );

        // Active swept portion up to `progress`
        final clamped = progress.clamp(0.06, 1.0);
        final active = Path()..moveTo(p0.dx, p0.dy);
        const segs = 28;
        for (var i = 1; i <= segs; i++) {
          final pt = quadPoint((i / segs) * clamped);
          active.lineTo(pt.dx, pt.dy);
        }
        canvas.drawPath(
          active,
          Paint()
            ..shader = LinearGradient(
              colors: [
                accent.withValues(alpha: 0.12),
                accent.withValues(alpha: 0.65),
                accent,
              ],
            ).createShader(Offset.zero & size)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2
            ..strokeCap = StrokeCap.round,
        );

        // Glowing halo orb at the exact current cycle-day progress point
        final end = quadPoint(clamped);
        canvas.drawCircle(
          end,
          10.0 + 2.2 * pulse,
          Paint()..color = accent.withValues(alpha: 0.24),
        );
        canvas.drawCircle(end, 6.0, Paint()..color = Colors.white);
        canvas.drawCircle(end, 4.2, Paint()..color = accent);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _MetricSparklinePainter old) =>
      old.motionPhase != motionPhase ||
      old.accent != accent ||
      old.style != style ||
      old.progress != progress ||
      old.seriesValues != seriesValues;
}

class _MiniIconArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MiniIconArrow({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFFF8F3F5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: BloomColors.textDark),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: _roboto(11.5, w: FontWeight.w600, c: BloomColors.textMuted),
        ),
      ],
    );
  }
}

class _StaggerReveal extends StatefulWidget {
  final int delayMs;
  final Widget child;

  const _StaggerReveal({required this.delayMs, required this.child});

  @override
  State<_StaggerReveal> createState() => _StaggerRevealState();
}

class _StaggerRevealState extends State<_StaggerReveal>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    final curved = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(curved);

    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

class _FertilityDialPainter extends CustomPainter {
  final double progress;
  final double motionPhase; // 0.0 – 1.0 ambient animation loop

  const _FertilityDialPainter({
    required this.progress,
    required this.motionPhase,
  });

  // Deterministic sparkle seeds: (normalizedAngle 0..1, radialFrac 0..1, size, phaseOffset)
  static final List<(double, double, double, double)> _particles = () {
    final rnd = math.Random(42);
    return List.generate(28, (i) {
      // Cluster slightly more particles toward the leading edge of the arc
      final raw = rnd.nextDouble();
      final angleFrac = math.pow(raw, 0.65).toDouble();
      final radialFrac = 0.18 + rnd.nextDouble() * 0.66;
      final size = 1.1 + rnd.nextDouble() * 1.4;
      final phase = rnd.nextDouble();
      return (angleFrac, radialFrac, size, phase);
    });
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 10);
    final outerR = math.min(size.width / 2 - 8, size.height - 18);
    final bandW = outerR * 0.38;
    final midR = outerR - bandW / 2;
    final innerR = outerR - bandW;
    final arcRect = Rect.fromCircle(center: center, radius: midR);

    const startAngle = math.pi;
    final clamped = progress.clamp(0.04, 1.0);
    final sweepAngle = math.pi * clamped;
    final needleAngle = startAngle + sweepAngle;

    // 1. Soft faded semi-circular background track (180° arch)
    final trackPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.pi,
        transform: const GradientRotation(math.pi),
        colors: [
          BloomColors.gradientTop.withValues(alpha: 0.0),
          BloomColors.gradientTop.withValues(alpha: 0.14),
          BloomColors.gradientMid.withValues(alpha: 0.16),
          BloomColors.gradientBottom.withValues(alpha: 0.12),
          BloomColors.gradientBottom.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.18, 0.5, 0.82, 1.0],
      ).createShader(arcRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = bandW
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(arcRect, startAngle, math.pi, false, trackPaint);

    // 2. Active Bloom gradient arch (soft faded left tail → rich rose/lavender at needle)
    final activePaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.max(sweepAngle, 0.05),
        transform: const GradientRotation(math.pi),
        colors: [
          BloomColors.gradientTop.withValues(alpha: 0.02),
          BloomColors.gradientTop.withValues(alpha: 0.45),
          BloomColors.gradientMid.withValues(alpha: 0.78),
          BloomColors.primary.withValues(alpha: 0.88),
        ],
        stops: const [0.0, 0.30, 0.70, 1.0],
      ).createShader(arcRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = bandW
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(arcRect, startAngle, sweepAngle, false, activePaint);

    // 3. Soft luminous top-rim highlight along the active arc
    final rimRect = Rect.fromCircle(center: center, radius: outerR - 4);
    final rimAlpha = 0.28 + 0.12 * math.sin(motionPhase * math.pi);
    final rimPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: math.max(sweepAngle, 0.05),
        transform: const GradientRotation(math.pi),
        colors: [
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: rimAlpha),
          Colors.white.withValues(alpha: rimAlpha * 1.25),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(rimRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rimRect, startAngle, sweepAngle, false, rimPaint);

    // 4. Animated twinkling & gently drifting micro-sparkle particles inside active arc
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (final p in _particles) {
      final frac = p.$1;
      final angle = startAngle + sweepAngle * (0.14 + frac * 0.82);
      // Subtle living drift + twinkle driven by motionPhase
      final drift = math.sin(2 * math.pi * (motionPhase + p.$4)) * 2.2;
      final r = innerR + bandW * p.$2 + drift;
      final pos = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      final twinkle =
          0.35 +
          0.65 * (0.5 + 0.5 * math.sin(2 * math.pi * (motionPhase + p.$4)));
      final edgeFade = (frac * 1.4).clamp(0.15, 1.0);
      dotPaint.color = Colors.white.withValues(
        alpha: twinkle * edgeFade * 0.92,
      );
      canvas.drawCircle(pos, p.$3, dotPaint);
    }

    // 5. Crisp inner radial tick marks around the semi-circle
    const tickCount = 9;
    for (var i = 1; i < tickCount; i++) {
      final a = startAngle + (math.pi * i / tickCount);
      final isActiveTick = a <= needleAngle;
      final p1 = Offset(
        center.dx + (innerR + 2) * math.cos(a),
        center.dy + (innerR + 2) * math.sin(a),
      );
      final p2 = Offset(
        center.dx + (innerR + 9) * math.cos(a),
        center.dy + (innerR + 9) * math.sin(a),
      );
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = BloomColors.textDark.withValues(
            alpha: isActiveTick ? 0.28 : 0.10,
          )
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }

    // 6. Crisp needle indicator at the exact score angle
    final needleStart = Offset(
      center.dx + (innerR - 1) * math.cos(needleAngle),
      center.dy + (innerR - 1) * math.sin(needleAngle),
    );
    final needleEnd = Offset(
      center.dx + (innerR + bandW * 0.56) * math.cos(needleAngle),
      center.dy + (innerR + bandW * 0.56) * math.sin(needleAngle),
    );
    canvas.drawLine(
      needleStart,
      needleEnd,
      Paint()
        ..color = BloomColors.buttonDark.withValues(alpha: 0.20)
        ..strokeWidth = 6.0
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawLine(
      needleStart,
      needleEnd,
      Paint()
        ..color = BloomColors.buttonDark
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _FertilityDialPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.motionPhase != motionPhase;
}

class _DayFertilityTrendPainter extends CustomPainter {
  final List<double> scores;
  final Color accent;
  final double reveal;
  final double motionPhase;

  const _DayFertilityTrendPainter({
    required this.scores,
    required this.accent,
    required this.reveal,
    required this.motionPhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final chartW = w - 114; // leave clean space on right for the callout
    final tickTop = h - 9.0;
    final chartTop = 10.0;
    final chartBottom = tickTop - 16.0;
    final chartH = chartBottom - chartTop;

    // 1. Subtle bottom ruler ticks across full card width
    const tickCount = 34;
    final tickPaint = Paint()
      ..color = BloomColors.textDark.withValues(alpha: 0.14)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < tickCount; i++) {
      final x = (w - 4) * (i / (tickCount - 1)) + 2;
      canvas.drawLine(Offset(x, tickTop), Offset(x, h - 1), tickPaint);
    }

    if (scores.length < 2 || chartW <= 20) return;

    // Map scores to coordinates (higher score = higher y)
    final pts = <Offset>[];
    for (var i = 0; i < scores.length; i++) {
      final x = 2 + (chartW - 6) * (i / (scores.length - 1));
      final norm = scores[i].clamp(0.08, 0.96);
      final y = chartBottom - norm * chartH;
      pts.add(Offset(x, y));
    }

    // Animated clip for smooth left-to-right reveal
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, chartW * reveal + 14, h));

    // 2. Soft translucent ribbon band around the trend line (matches reference)
    const bandHalf = 11.0;
    final ribbon = Path()..moveTo(pts.first.dx, pts.first.dy - bandHalf);
    for (var i = 1; i < pts.length; i++) {
      ribbon.lineTo(pts[i].dx, pts[i].dy - bandHalf);
    }
    for (var i = pts.length - 1; i >= 0; i--) {
      ribbon.lineTo(pts[i].dx, pts[i].dy + bandHalf);
    }
    ribbon.close();

    canvas.drawPath(
      ribbon,
      Paint()
        ..color = accent.withValues(alpha: 0.14)
        ..style = PaintingStyle.fill,
    );

    // 3. Crisp trend polyline
    final line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      line.lineTo(pts[i].dx, pts[i].dy);
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // 4. Vertical hairline drop from endpoint to ruler ticks
    final last = pts.last;
    canvas.drawLine(
      Offset(last.dx, last.dy + 6),
      Offset(last.dx, tickTop),
      Paint()
        ..color = BloomColors.textDark.withValues(alpha: 0.12)
        ..strokeWidth = 1.0,
    );

    // 5. Pulsing solid endpoint dot
    final pulse = 0.5 + 0.5 * math.sin(motionPhase * math.pi);
    canvas.drawCircle(
      last,
      8.0 + 2.0 * pulse,
      Paint()..color = accent.withValues(alpha: 0.22),
    );
    canvas.drawCircle(last, 5.2, Paint()..color = accent);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DayFertilityTrendPainter old) =>
      old.reveal != reveal ||
      old.motionPhase != motionPhase ||
      old.accent != accent ||
      old.scores != scores;
}
