import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../intelligence/health_intelligence_service.dart';
import '../../intelligence/models/health_data_snapshot.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../utils/fertility_utils.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Typography & Palette (100% Roboto, Bloom warm wellness tones)
// ─────────────────────────────────────────────────────────────────────────────

TextStyle _roboto(
  double size, {
  FontWeight w = FontWeight.w500,
  Color c = BloomColors.textDark,
  double? h,
  double? ls,
}) =>
    GoogleFonts.roboto(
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
  final FertilityStatus status;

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
    required this.status,
  });

  factory _FertilityVisual.fromPrediction(FertilityPrediction? pred) {
    final status = pred?.status ?? FertilityStatus.unknown;
    final rawScore = ((pred?.aiScore ?? 10) / 100.0).clamp(0.05, 1.0);
    final cycleDay = pred?.cycleDay;

    return switch (status) {
      FertilityStatus.ovulation => _FertilityVisual(
          label: 'Peak Ovulation',
          chance: 'Peak',
          summary:
              'LH surge and egg release peak today — this is the highest conception probability day of your cycle.',
          score: math.max(rawScore, 0.92),
          primary: const Color(0xFF2FA8A8),
          secondary: const Color(0xFF6FD3C4),
          softTint: const Color(0xFFE8F7F6),
          icon: Icons.auto_awesome_rounded,
          cycleDay: cycleDay,
          status: status,
        ),
      FertilityStatus.high => _FertilityVisual(
          label: 'High Fertility',
          chance: 'High',
          summary:
              'You are inside your prime fertile window as estrogen rises toward ovulation.',
          score: math.max(rawScore, 0.78),
          primary: BloomColors.primary,
          secondary: const Color(0xFFFF8CA8),
          softTint: const Color(0xFFFFEEF4),
          icon: Icons.favorite_rounded,
          cycleDay: cycleDay,
          status: status,
        ),
      FertilityStatus.medium => _FertilityVisual(
          label: 'Fertile Window',
          chance: 'Moderate',
          summary:
              'Fertility is gradually rising as your body prepares for ovulation.',
          score: rawScore.clamp(0.42, 0.68),
          primary: const Color(0xFFE59A28),
          secondary: const Color(0xFFFFC56E),
          softTint: const Color(0xFFFFF5E6),
          icon: Icons.wb_sunny_rounded,
          cycleDay: cycleDay,
          status: status,
        ),
      FertilityStatus.loggedPeriod ||
      FertilityStatus.predictedPeriod ||
      FertilityStatus.irregularPeriod =>
        _FertilityVisual(
          label: status == FertilityStatus.loggedPeriod
              ? 'Period Day'
              : 'Predicted Period',
          chance: 'Low',
          summary:
              'Menstrual phase — focus on gentle rest, hydration, and nourishment.',
          score: math.min(rawScore, 0.14),
          primary: const Color(0xFFD94F6D),
          secondary: const Color(0xFFF38BA0),
          softTint: const Color(0xFFFFEFF3),
          icon: Icons.water_drop_rounded,
          cycleDay: cycleDay,
          status: status,
        ),
      FertilityStatus.low => _FertilityVisual(
          label: 'Low Fertility',
          chance: 'Low',
          summary:
              'Outside your fertile window — conception probability is low on this day.',
          score: rawScore.clamp(0.08, 0.24),
          primary: const Color(0xFF5D8A82),
          secondary: const Color(0xFF8FB8B0),
          softTint: const Color(0xFFEEF5F3),
          icon: Icons.spa_rounded,
          cycleDay: cycleDay,
          status: status,
        ),
      FertilityStatus.unknown => _FertilityVisual(
          label: 'Log a Cycle',
          chance: '—',
          summary:
              'Log your last period start date to unlock live ovulation and fertile window predictions.',
          score: 0.12,
          primary: const Color(0xFF8C7E77),
          secondary: const Color(0xFFB8ACA6),
          softTint: const Color(0xFFF4EFEA),
          icon: Icons.calendar_today_rounded,
          cycleDay: cycleDay,
          status: status,
        ),
    };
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
          final curved =
              CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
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

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  DateTime get _today => _dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    _selectedDay = _today;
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
      FertilityPrediction? pred;
      try {
        pred = FertilityUtils.predictForDate(date: date, state: _bloom);
      } catch (_) {}
      return _FertilityVisual.fromPrediction(pred);
    });
  }

  String _phaseFor(DateTime day) {
    final logged = _bloom.cycles.where(
      (c) => DateTime.tryParse(c.startDate) != null,
    );
    if (logged.isEmpty) return 'follicular';

    final cyLen = _bloom.cyLen > 0 ? _bloom.cyLen : 28;
    final pLen = _bloom.pLen > 0 ? _bloom.pLen : 5;
    final starts = logged
        .map((c) => _dateOnly(DateTime.parse(c.startDate)))
        .toList()
      ..sort((a, b) => b.compareTo(a));
    final diff = _dateOnly(day).difference(starts.first).inDays;
    if (diff < 0) return 'follicular';

    final cycleDay = diff % cyLen + 1;
    var ovuDay = cyLen - 14;
    if (ovuDay <= pLen) ovuDay = pLen + 1;

    if (cycleDay <= pLen) return 'menstrual';
    if (cycleDay < ovuDay - 1) return 'follicular';
    if (cycleDay <= ovuDay + 1) return 'ovulation';
    return 'luteal';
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
    _dayCache.clear();

    final selected = _visualFor(_selectedDay);
    final nextOvu = _bloom.getNextOvulationDate();
    final daysToOvu =
        nextOvu == null ? null : _dateOnly(nextOvu).difference(_today).inDays;
    final isToday = _selectedDay == _today;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FA),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Atmospheric Top App Bar ──────────────────────────────────────
          SliverAppBar(
            pinned: true,
            elevation: 0,
            scrolledUnderElevation: 0,
            backgroundColor: const Color(0xFFFDF8FA),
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
                  style: _roboto(
                    17.5,
                    w: FontWeight.w800,
                    ls: -0.3,
                  ),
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
                _StaggerReveal(
                  delayMs: 70,
                  child: _buildWeekStrip(),
                ),
                const SizedBox(height: 16),
                _StaggerReveal(
                  delayMs: 130,
                  child: _buildDaySummaryCard(selected),
                ),
                const SizedBox(height: 22),
                _StaggerReveal(
                  delayMs: 190,
                  child: _buildMonthlyCalendar(),
                ),
                const SizedBox(height: 22),
                _StaggerReveal(
                  delayMs: 240,
                  child: _buildDailyIntelligenceCard(),
                ),
                const SizedBox(height: 22),
                _StaggerReveal(
                  delayMs: 290,
                  child: _buildExpandableGuides(),
                ),
                const SizedBox(height: 22),
                _buildDisclaimer(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ── 1. Animated Radial Fertility Hero Card ───────────────────────────────

  Widget _buildAnimatedHeroCard(_FertilityVisual v, int? daysToOvu) {
    final String ovuLabel;
    if (daysToOvu == null) {
      ovuLabel = '—';
    } else if (daysToOvu == 0) {
      ovuLabel = 'Today';
    } else if (daysToOvu > 0) {
      ovuLabel = 'In ${daysToOvu}d';
    } else {
      ovuLabel = '${-daysToOvu}d ago';
    }

    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: v.primary),
      duration: const Duration(milliseconds: 450),
      builder: (context, animColor, _) {
        final primary = animColor ?? v.primary;
        return Container(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.lerp(Colors.white, v.softTint, 0.85) ?? v.softTint,
                Colors.white,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: primary.withValues(alpha: 0.18)),
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: 0.08),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              // Animated Radial Dial + Status Pill
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: v.score),
                duration: const Duration(milliseconds: 750),
                curve: Curves.easeOutCubic,
                builder: (context, animatedScore, _) {
                  return AnimatedBuilder(
                    animation: _ambientCtrl,
                    builder: (context, _) {
                      final pulse = 1.0 + (_ambientCtrl.value * 0.045);
                      return SizedBox(
                        width: 176,
                        height: 176,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Soft breathing ambient glow
                            Transform.scale(
                              scale: pulse,
                              child: Container(
                                width: 150,
                                height: 150,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      primary.withValues(alpha: 0.16),
                                      primary.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Luminous progress arc
                            CustomPaint(
                              size: const Size(168, 168),
                              painter: _FertilityDialPainter(
                                progress: animatedScore,
                                primary: primary,
                                secondary: v.secondary,
                              ),
                            ),
                            // Crisp center typography (Roboto only)
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(v.icon, size: 20, color: primary),
                                const SizedBox(height: 4),
                                Text(
                                  '${(animatedScore * 100).round()}%',
                                  style: _roboto(
                                    38,
                                    w: FontWeight.w800,
                                    h: 1.05,
                                    ls: -1.0,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Fertility Score',
                                  style: _roboto(
                                    11.5,
                                    w: FontWeight.w600,
                                    c: BloomColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 14),

              // Status Pill with smooth AnimatedSwitcher
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: Container(
                  key: ValueKey(v.label),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        v.label,
                        style: _roboto(12.5, w: FontWeight.w700, c: primary),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // 3 Clean Stat Tiles
              Row(
                children: [
                  Expanded(
                    child: _HeroMiniStat(
                      icon: Icons.bolt_rounded,
                      label: 'Chance',
                      value: v.chance,
                      accent: primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _HeroMiniStat(
                      icon: Icons.egg_alt_rounded,
                      label: 'Ovulation',
                      value: ovuLabel,
                      accent: const Color(0xFF2FA8A8),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _HeroMiniStat(
                      icon: Icons.loop_rounded,
                      label: 'Cycle Day',
                      value: (v.cycleDay == null || v.cycleDay! <= 0)
                          ? '—'
                          : 'Day ${v.cycleDay}',
                      accent: BloomColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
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

  // ── 3. Selected Day Summary Card ─────────────────────────────────────────

  Widget _buildDaySummaryCard(_FertilityVisual v) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      child: Container(
        key: ValueKey('${_dayKey(_selectedDay)}_${v.label}'),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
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
                  decoration: BoxDecoration(
                    color: v.softTint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(v.icon, size: 18, color: v.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${DateFormat('MMM d').format(_selectedDay)} · ${v.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _roboto(14.5, w: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Conception chance: ${v.chance}',
                        style: _roboto(12, c: BloomColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              v.summary,
              style: _roboto(13.5, c: const Color(0xFF5D504B), h: 1.5),
            ),
            const SizedBox(height: 14),
            // Animated likelihood progress bar
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: v.score),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (_, val, __) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: val,
                  minHeight: 7,
                  backgroundColor: const Color(0xFFF5EFEA),
                  valueColor: AlwaysStoppedAnimation<Color>(v.primary),
                ),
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
    final daysInMonth =
        DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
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
                final date =
                    DateTime(_currentMonth.year, _currentMonth.month, dayNum);
                final isSelected = date == _selectedDay;
                final isToday = date == _today;
                final v = _visualFor(date);

                final bool isHighlighted =
                    v.status == FertilityStatus.ovulation ||
                        v.status == FertilityStatus.high ||
                        v.status == FertilityStatus.medium ||
                        v.status == FertilityStatus.loggedPeriod ||
                        v.status == FertilityStatus.predictedPeriod;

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
                        if (v.status == FertilityStatus.ovulation &&
                            !isSelected)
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
    final snapshot = HealthDataSnapshot.fromBloomState(_bloom);
    final intelligence = HealthIntelligenceService.fromSnapshot(snapshot);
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
          ...insights.take(2).map(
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
          ...recs.take(2).map(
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

class _HeroMiniStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  const _HeroMiniStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1E7EB)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 16, color: accent),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: Text(
                value,
                key: ValueKey(value),
                maxLines: 1,
                style: _roboto(14, w: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _roboto(10.5, c: BloomColors.textMuted),
          ),
        ],
      ),
    );
  }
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
  final Color primary;
  final Color secondary;

  const _FertilityDialPainter({
    required this.progress,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 10;
    const strokeW = 12.0;

    // Soft track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = primary.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeW,
    );

    // Animated gradient arc
    final rect = Rect.fromCircle(center: center, radius: radius);
    const startAngle = -math.pi / 2;
    final sweepAngle = (2 * math.pi * progress.clamp(0.04, 1.0));

    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + 2 * math.pi,
        colors: [primary, secondary, primary],
        transform: const GradientRotation(startAngle),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);

    // Glowing tip orb
    final tipAngle = startAngle + sweepAngle;
    final tipPos = Offset(
      center.dx + radius * math.cos(tipAngle),
      center.dy + radius * math.sin(tipAngle),
    );
    canvas.drawCircle(tipPos, 7, Paint()..color = Colors.white);
    canvas.drawCircle(tipPos, 4.5, Paint()..color = primary);
  }

  @override
  bool shouldRepaint(covariant _FertilityDialPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary;
}
