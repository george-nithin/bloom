import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../state/bloom_state.dart';
import '../../utils/fertility_utils.dart';
import '../../intelligence/health_intelligence_service.dart';
import '../../intelligence/models/health_data_snapshot.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Design tokens
// ─────────────────────────────────────────────────────────────────────────────

class _C {
  static const bg = Color(0xFFF7F2FB);
  static const ink = Color(0xFF2A1B3D);
  static const muted = Color(0xFF8A7F98);
  static const brand = Color(0xFF7B4FA6);
  static const brandLight = Color(0xFFB07FD4);
  static const brandSoft = Color(0xFFF0E6FA);
  static const pink = Color(0xFFFC5C82);
  static const hairline = Color(0xFFEFE8F5);
}

/// Body text.
TextStyle _t(
  double size, {
  FontWeight w = FontWeight.w500,
  Color c = _C.ink,
  double? h,
  double? ls,
}) => GoogleFonts.roboto(
  fontSize: size,
  fontWeight: w,
  color: c,
  height: h,
  letterSpacing: ls,
);

/// Headlines and big numbers: a soft serif gives the screen its personality.
TextStyle _h(double size, {Color c = _C.ink, FontWeight w = FontWeight.w600}) =>
    GoogleFonts.fraunces(fontSize: size, fontWeight: w, color: c, height: 1.1);

final List<BoxShadow> _softShadow = [
  BoxShadow(
    color: const Color(0xFF7B4FA6).withValues(alpha: 0.09),
    blurRadius: 26,
    offset: const Offset(0, 12),
  ),
];

const _brandGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [_C.brand, _C.pink],
);

// ─────────────────────────────────────────────────────────────────────────────
// Screen
// ─────────────────────────────────────────────────────────────────────────────

class FertilityChancesScreen extends StatefulWidget {
  const FertilityChancesScreen({Key? key}) : super(key: key);

  /// `Navigator.push(context, FertilityChancesScreen.route())` gives a soft
  /// fade-and-rise page transition.
  static Route<void> route() => PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 450),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) => const FertilityChancesScreen(),
    transitionsBuilder: (_, anim, __, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.06),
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

class _FertilityChancesScreenState extends State<FertilityChancesScreen> {
  late DateTime _selectedDay;
  late DateTime _currentMonth;
  List<DateTime> _weekDays = [];

  int _monthDir = 1;
  int _weekDir = 1;
  int? _openTip;

  late BloomState _bloom;
  final Map<String, _FertilityData> _cache = {};

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  DateTime get _today => _dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    _selectedDay = _dateOnly(DateTime.now());
    _currentMonth = DateTime(_selectedDay.year, _selectedDay.month);
    _buildWeekDays(_selectedDay);
  }

  void _buildWeekDays(DateTime center) {
    _weekDays = List.generate(
      7,
      (i) => DateTime(center.year, center.month, center.day - 3 + i),
    );
  }

  String _key(DateTime d) => '${d.year}-${d.month}-${d.day}';

  // ── Data ───────────────────────────────────────────────────────────────────

  _FertilityData _getData(DateTime date) {
    return _cache.putIfAbsent(_key(date), () {
      FertilityPrediction? pred;
      try {
        pred = FertilityUtils.predictForDate(date: date, state: _bloom);
      } catch (_) {}
      return _FertilityData.fromPrediction(pred);
    });
  }

  /// Ovulation day is cycle length minus 14 instead of a fixed day 13–16.
  String _phaseFor(DateTime day) {
    final logged = _bloom.cycles.where(
      (c) => DateTime.tryParse(c.startDate) != null,
    );
    if (logged.isEmpty) return 'follicular';

    final cyLen = _bloom.cyLen > 0 ? _bloom.cyLen : 28;
    final pLen = _bloom.pLen > 0 ? _bloom.pLen : 5;

    final starts =
        logged.map((c) => _dateOnly(DateTime.parse(c.startDate))).toList()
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

  String _phaseTitle(String phase) {
    switch (phase) {
      case 'menstrual':
        return 'Menstrual phase';
      case 'ovulation':
        return 'Ovulation window';
      case 'luteal':
        return 'Luteal phase';
      default:
        return 'Follicular phase';
    }
  }

  /// Insight and recommendation text arrives with emoji from the intelligence
  /// service, so we ignore those and pick a matching icon from the wording.
  IconData _iconFor(String text, int i) {
    final s = text.toLowerCase();
    bool has(List<String> keys) => keys.any(s.contains);

    if (has(['water', 'hydrat', 'drink'])) return Icons.water_drop_rounded;
    if (has(['sleep', 'rest', 'nap', 'bed'])) return Icons.bedtime_rounded;
    if (has(['yoga', 'stretch', 'meditat', 'breath'])) {
      return Icons.self_improvement_rounded;
    }
    if (has(['walk', 'exercise', 'workout', 'run', 'move', 'cardio'])) {
      return Icons.directions_walk_rounded;
    }
    if (has(['food', 'eat', 'meal', 'nutri', 'iron', 'protein', 'diet'])) {
      return Icons.restaurant_rounded;
    }
    if (has(['stress', 'calm', 'mood', 'relax', 'anx']))
      return Icons.spa_rounded;
    if (has(['energy', 'energ', 'boost'])) return Icons.bolt_rounded;
    if (has(['temperature', 'temp'])) return Icons.thermostat_rounded;
    if (has(['cramp', 'pain', 'ache', 'heating'])) return Icons.healing_rounded;
    if (has(['ovulat', 'fertile', 'conceiv', 'egg'])) {
      return Icons.favorite_rounded;
    }
    if (has(['period', 'flow', 'bleed'])) return Icons.water_drop_rounded;
    if (has(['log', 'track', 'record', 'note'])) return Icons.edit_note_rounded;
    if (has(['stable', 'regular', 'pattern', 'trend', 'cycle'])) {
      return Icons.insights_rounded;
    }
    const fallback = [
      Icons.auto_awesome_rounded,
      Icons.spa_rounded,
      Icons.favorite_rounded,
      Icons.eco_rounded,
    ];
    return fallback[i % fallback.length];
  }

  // ── Interactions ───────────────────────────────────────────────────────────

  void _selectDay(DateTime date) {
    HapticFeedback.selectionClick();
    final d = _dateOnly(date);
    setState(() {
      if (!_weekDays.contains(d)) {
        _weekDir = d.isAfter(_selectedDay) ? 1 : -1;
        _buildWeekDays(d);
      }
      _selectedDay = d;
    });
  }

  void _syncMonthToSelection() {
    if (_selectedDay.month != _currentMonth.month ||
        _selectedDay.year != _currentMonth.year) {
      final target = DateTime(_selectedDay.year, _selectedDay.month);
      _monthDir = target.isAfter(_currentMonth) ? 1 : -1;
      _currentMonth = target;
    }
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
      _buildWeekDays(_selectedDay);
      _syncMonthToSelection();
    });
  }

  void _goToday() {
    HapticFeedback.selectionClick();
    setState(() {
      final t = _today;
      _weekDir = t.isAfter(_selectedDay) ? 1 : -1;
      _selectedDay = t;
      _buildWeekDays(t);
      _syncMonthToSelection();
    });
  }

  void _shiftMonth(int dir) {
    HapticFeedback.selectionClick();
    setState(() {
      _monthDir = dir;
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + dir);
    });
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    _bloom = context.watch<BloomState>();
    _cache.clear();

    final selected = _getData(_selectedDay);
    final nextOvu = _bloom.getNextOvulationDate();
    final daysToOvu = nextOvu == null
        ? null
        : _dateOnly(nextOvu).difference(_today).inDays;
    final topInset = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: _C.bg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 380 + topInset,
            pinned: true,
            elevation: 0,
            scrolledUnderElevation: 0,
            surfaceTintColor: Colors.transparent,
            backgroundColor: _C.brand,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            centerTitle: true,
            title: Text(
              'Fertility insights',
              style: _t(17, w: FontWeight.w700, c: Colors.white),
            ),
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Material(
                color: Colors.white.withValues(alpha: 0.18),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: _buildHero(selected, daysToOvu),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _Reveal(index: 0, child: _buildDailyInsights()),
                _Reveal(index: 1, child: _buildWeekSection()),
                const SizedBox(height: 16),
                _Reveal(index: 2, child: _buildDayDetailCard(selected)),
                const SizedBox(height: 36),
                _Reveal(index: 3, child: _buildCalendarSection()),
                const SizedBox(height: 36),
                _Reveal(index: 4, child: _buildTipsSection()),
                const SizedBox(height: 28),
                _Reveal(index: 5, child: _buildDisclaimer()),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ── 1. Hero ────────────────────────────────────────────────────────────────

  Widget _buildHero(_FertilityData d, int? daysToOvu) {
    final topPad = MediaQuery.of(context).padding.top + kToolbarHeight;
    final isToday = _selectedDay == _today;

    String ovuText;
    if (daysToOvu == null) {
      ovuText = '—';
    } else if (daysToOvu == 0) {
      ovuText = 'Today';
    } else if (daysToOvu > 0) {
      ovuText = 'In ${daysToOvu}d';
    } else {
      ovuText = '${-daysToOvu}d ago';
    }

    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: d.deep),
      duration: const Duration(milliseconds: 600),
      builder: (context, tint, _) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF4F3180),
                Color.lerp(const Color(0xFF8E5BC0), tint, 0.7) ?? d.deep,
              ],
            ),
          ),
          child: Stack(
            children: [
              const Positioned.fill(child: _PetalField()),
              Padding(
                padding: EdgeInsets.fromLTRB(20, topPad + 8, 20, 24),
                child: Column(
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: d.gaugeValue),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (context, p, _) => Row(
                        children: [
                          SizedBox(
                            width: 172,
                            height: 172,
                            child: _HeroArt(progress: p, accent: d.accent),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  isToday
                                      ? 'Today'
                                      : DateFormat('EEEE').format(_selectedDay),
                                  style: _t(12, c: Colors.white70),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DateFormat('MMMM d').format(_selectedDay),
                                  style: _t(
                                    15,
                                    w: FontWeight.w700,
                                    c: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  '${(p * 100).round()}%',
                                  style: _h(
                                    46,
                                    c: Colors.white,
                                    w: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'fertility score',
                                  style: _t(12, c: Colors.white70),
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 300),
                                    child: Row(
                                      key: ValueKey(d.label),
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.circle,
                                          size: 8,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            d.label,
                                            overflow: TextOverflow.ellipsis,
                                            style: _t(
                                              11,
                                              w: FontWeight.w700,
                                              c: Colors.white,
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
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: _HeroStat(
                            icon: Icons.auto_awesome_rounded,
                            label: 'Chance',
                            value: d.chance,
                            spin: true,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _HeroStat(
                            icon: Icons.egg_alt_rounded,
                            label: 'Ovulation',
                            value: ovuText,
                            pulse:
                                daysToOvu != null &&
                                daysToOvu >= 0 &&
                                daysToOvu <= 2,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _HeroStat(
                            icon: Icons.event_repeat_rounded,
                            label: 'Cycle day',
                            value: (d.cycleDay == null || d.cycleDay! <= 0)
                                ? '—'
                                : 'Day ${d.cycleDay}',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── 2. Daily intelligence ──────────────────────────────────────────────────

  Widget _buildDailyInsights() {
    final snapshot = HealthDataSnapshot.fromBloomState(_bloom);
    final intelligence = HealthIntelligenceService.fromSnapshot(snapshot);

    final phase = _phaseFor(_selectedDay);
    final insights = intelligence.insights(phase);
    final recs = intelligence.recommendations(phase);
    final confidence = intelligence.stability.score.clamp(0, 100);

    if (insights.isEmpty && recs.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 36),
      child: _Card(
        padding: EdgeInsets.zero,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFF6EEFD)],
        ),
        child: Stack(
          children: [
            const Positioned(
              right: -34,
              top: -34,
              child: _BloomArt(size: 160, light: false),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Pulse(
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            gradient: _brandGradient,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: _C.pink.withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: const _Spin(
                            child: Icon(
                              Icons.auto_awesome_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Daily intelligence', style: _h(18)),
                            const SizedBox(height: 3),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: Text(
                                _phaseTitle(phase),
                                key: ValueKey(phase),
                                style: _t(12, c: _C.muted),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _C.hairline),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          size: 14,
                          color: _C.brand,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${confidence.toStringAsFixed(0)}% confident',
                          style: _t(11, w: FontWeight.w700, c: _C.brand),
                        ),
                      ],
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    switchInCurve: Curves.easeOut,
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.04),
                          end: Offset.zero,
                        ).animate(anim),
                        child: child,
                      ),
                    ),
                    child: Column(
                      key: ValueKey('insights-$phase'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (insights.isNotEmpty) ...[
                          const SizedBox(height: 22),
                          ...insights.take(2).toList().asMap().entries.map((e) {
                            final insight = e.value;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _PopIn(
                                    index: e.key,
                                    child: _IconBadge(
                                      icon: _iconFor(insight.text, e.key),
                                      index: e.key,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        insight.text,
                                        style: _t(
                                          14,
                                          c: const Color(0xFF4B4358),
                                          h: 1.55,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                        if (recs.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text('Try today', style: _h(15)),
                          const SizedBox(height: 12),
                          ...recs.take(2).toList().asMap().entries.map((e) {
                            final rec = e.value;
                            return Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: _C.hairline),
                              ),
                              child: Row(
                                children: [
                                  _PopIn(
                                    index: e.key + 2,
                                    child: _IconBadge(
                                      icon: _iconFor(rec.text, e.key + 2),
                                      index: e.key + 2,
                                      size: 34,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      rec.text,
                                      style: _t(
                                        13,
                                        c: const Color(0xFF3F3550),
                                        h: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ],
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

  // ── 3. Week strip ──────────────────────────────────────────────────────────

  Widget _buildWeekSection() {
    final isToday = _selectedDay == _today;
    final range =
        '${DateFormat('MMM d').format(_weekDays.first)} – ${DateFormat('MMM d').format(_weekDays.last)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          icon: Icons.view_week_rounded,
          title: 'This week',
          subtitle: range,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(scale: a, child: c),
                ),
                child: isToday
                    ? const SizedBox(key: ValueKey('no-today'))
                    : Padding(
                        key: const ValueKey('today'),
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: _goToday,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: _brandGradient,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Today',
                              style: _t(
                                11,
                                w: FontWeight.w700,
                                c: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              _RoundBtn(
                icon: Icons.chevron_left_rounded,
                onTap: () => _shiftWeek(-1),
              ),
              const SizedBox(width: 8),
              _RoundBtn(
                icon: Icons.chevron_right_rounded,
                onTap: () => _shiftWeek(1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Card(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutCubic,
            transitionBuilder: (child, anim) {
              final incoming = child.key == ValueKey(_key(_weekDays.first));
              final dx = (incoming ? _weekDir : -_weekDir) * 0.2;
              return FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: Offset(dx, 0),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              );
            },
            child: Row(
              key: ValueKey(_key(_weekDays.first)),
              children: _weekDays.map(_weekItem).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _weekItem(DateTime day) {
    final data = _getData(day);
    final isSel = day == _selectedDay;
    final isToday = day == _today;
    final selColor = data.isLow ? _C.brand : data.accent;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _selectDay(day),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSel ? selColor : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            boxShadow: isSel
                ? [
                    BoxShadow(
                      color: selColor.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : const [],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                DateFormat('E').format(day),
                style: _t(
                  11,
                  w: FontWeight.w600,
                  c: isSel ? Colors.white70 : _C.muted,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${day.day}',
                style: _t(
                  17,
                  w: FontWeight.w700,
                  c: isSel ? Colors.white : (isToday ? _C.pink : _C.ink),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 14,
                height: 14,
                child: Center(
                  child: data.isPeak
                      ? _Ripple(
                          color: isSel ? Colors.white : data.accent,
                          size: 6,
                          child: _dot(isSel ? Colors.white : data.accent),
                        )
                      : _dot(
                          isSel
                              ? Colors.white.withValues(alpha: 0.7)
                              : (data.isLow
                                    ? const Color(0xFFDDD6E6)
                                    : data.accent),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(Color c) => AnimatedContainer(
    duration: const Duration(milliseconds: 250),
    width: 6,
    height: 6,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );

  // ── 4. Selected day detail ─────────────────────────────────────────────────

  Widget _buildDayDetailCard(_FertilityData d) {
    final isToday = _selectedDay == _today;
    final dateLabel = isToday
        ? 'Today'
        : DateFormat('EEEE, MMM d').format(_selectedDay);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOutCubic,
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.06),
            end: Offset.zero,
          ).animate(anim),
          child: child,
        ),
      ),
      child: _Card(
        key: ValueKey(_key(_selectedDay)),
        padding: const EdgeInsets.all(20),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [d.soft, Colors.white],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dateLabel, style: _t(12, c: _C.muted)),
                      const SizedBox(height: 6),
                      Text(d.label, style: _h(24)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _PhaseArt(
                  kind: d.art,
                  size: 92,
                  accent: d.accent,
                  soft: d.soft,
                  deep: d.deep,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              d.description,
              style: _t(14, c: const Color(0xFF5A506B), h: 1.55),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(
                  Icons.favorite_rounded,
                  '${d.chance} chance',
                  Colors.white,
                  d.deep,
                ),
                if (d.cycleDay != null && d.cycleDay! > 0)
                  _chip(
                    Icons.event_repeat_rounded,
                    'Cycle day ${d.cycleDay}',
                    Colors.white,
                    _C.brand,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String text, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: fg.withValues(alpha: 0.15)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: fg),
        const SizedBox(width: 6),
        Text(
          text,
          style: _t(12, w: FontWeight.w700, c: fg),
        ),
      ],
    ),
  );

  // ── 5. Calendar ────────────────────────────────────────────────────────────

  Widget _buildCalendarSection() {
    final monthKey = '${_currentMonth.year}-${_currentMonth.month}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          icon: Icons.calendar_month_rounded,
          title: 'Fertility calendar',
          subtitle: DateFormat('MMMM yyyy').format(_currentMonth),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _RoundBtn(
                icon: Icons.chevron_left_rounded,
                onTap: () => _shiftMonth(-1),
              ),
              const SizedBox(width: 8),
              _RoundBtn(
                icon: Icons.chevron_right_rounded,
                onTap: () => _shiftMonth(1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onHorizontalDragEnd: (details) {
            final v = details.primaryVelocity ?? 0;
            if (v < -300) _shiftMonth(1);
            if (v > 300) _shiftMonth(-1);
          },
          child: _Card(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
            child: Column(
              children: [
                Row(
                  children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                      .map(
                        (d) => Expanded(
                          child: Center(
                            child: Text(
                              d,
                              style: _t(11, w: FontWeight.w700, c: _C.muted),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                ClipRect(
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    alignment: Alignment.topCenter,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      switchInCurve: Curves.easeOutCubic,
                      transitionBuilder: (child, anim) {
                        final incoming = child.key == ValueKey(monthKey);
                        final dx = (incoming ? _monthDir : -_monthDir) * 0.25;
                        return FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: Offset(dx, 0),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey(monthKey),
                        child: _buildMonthRows(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: _C.hairline),
                const SizedBox(height: 14),
                _buildLegend(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthRows() {
    final daysInMonth = DateUtils.getDaysInMonth(
      _currentMonth.year,
      _currentMonth.month,
    );
    final firstOffset =
        DateTime(_currentMonth.year, _currentMonth.month, 1).weekday % 7;
    final rows = ((firstOffset + daysInMonth) / 7).ceil();

    return Column(
      children: List.generate(rows, (r) {
        return Row(
          children: List.generate(7, (c) {
            final day = r * 7 + c - firstOffset + 1;
            if (day < 1 || day > daysInMonth) {
              return const Expanded(child: SizedBox(height: 46));
            }
            return Expanded(
              child: _dayCell(
                DateTime(_currentMonth.year, _currentMonth.month, day),
              ),
            );
          }),
        );
      }),
    );
  }

  Widget _dayCell(DateTime date) {
    final d = _getData(date);
    final isToday = date == _today;
    final isSel = date == _selectedDay;

    Color fill;
    Color text;
    if (isSel) {
      fill = d.isLow ? _C.brand : d.deep;
      text = Colors.white;
    } else if (d.isPeak) {
      fill = d.accent;
      text = Colors.white;
    } else if (d.isLow) {
      fill = Colors.transparent;
      text = _C.ink;
    } else {
      fill = d.soft;
      text = d.deep;
    }

    final circle = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: isToday && !isSel
            ? Border.all(color: _C.brand, width: 1.6)
            : null,
      ),
      child: Text(
        '${date.day}',
        style: _t(
          13,
          w: (isSel || isToday || d.isPeak) ? FontWeight.w800 : FontWeight.w500,
          c: text,
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _selectDay(date),
      child: SizedBox(
        height: 46,
        child: Center(
          child: AnimatedScale(
            scale: isSel ? 1.12 : 1.0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: d.isPeak && !isSel
                ? _Ripple(color: d.accent, size: 36, child: circle)
                : circle,
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    const items = [
      ('Peak', Color(0xFFFC5C82)),
      ('High', Color(0xFFF27AA6)),
      ('Medium', Color(0xFFF5B041)),
      ('Period', Color(0xFFAB47BC)),
      ('Low', Color(0xFFC9C2D3)),
    ];
    return Wrap(
      spacing: 16,
      runSpacing: 10,
      children: items
          .map(
            (i) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: i.$2,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(i.$1, style: _t(12, c: _C.muted)),
              ],
            ),
          )
          .toList(),
    );
  }

  // ── 6. Learn ───────────────────────────────────────────────────────────────

  Widget _buildTipsSection() {
    const tips = [
      _Tip(
        color: Color(0xFFFC5C82),
        icon: Icons.egg_alt_rounded,
        title: 'Peak · Ovulation day',
        body:
            'An egg is released and survives for about 12–24 hours. Ovulation day and the two days before it carry the highest chance of conception.',
      ),
      _Tip(
        color: Color(0xFFB07FD4),
        icon: Icons.local_florist_rounded,
        title: 'High · Fertile window',
        body:
            'The five days before ovulation plus ovulation day. Sperm can survive for up to five days, so timing in this window counts.',
      ),
      _Tip(
        color: Color(0xFFF5B041),
        icon: Icons.nightlight_round,
        title: 'Medium · Edge of the window',
        body:
            'Just outside the core window. Pregnancy is less likely but still possible, especially if your ovulation shifts earlier or later.',
      ),
      _Tip(
        color: Color(0xFF6FA283),
        icon: Icons.eco_rounded,
        title: 'Low · Outside the window',
        body:
            'Your chance is lowest here, but cycles change with stress, travel and sleep. Keep logging to sharpen your predictions.',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
          icon: Icons.lightbulb_rounded,
          title: 'Understand your fertility',
          subtitle: 'Tap a card to read more',
        ),
        const SizedBox(height: 16),
        ...List.generate(tips.length, (i) {
          return Padding(
            padding: EdgeInsets.only(bottom: i == tips.length - 1 ? 0 : 12),
            child: _TipTile(
              tip: tips[i],
              expanded: _openTip == i,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _openTip = _openTip == i ? null : i);
              },
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6E6),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.health_and_safety_rounded,
            size: 20,
            color: Color(0xFFB8860B),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'These predictions are estimates based on your logged cycles and average lengths. They are not a method of contraception. For personal advice, talk to your healthcare provider.',
              style: _t(12, c: const Color(0xFF8B6914), h: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// UI building blocks
// ─────────────────────────────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  const _Card({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.gradient,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: gradient == null ? Colors.white : null,
      gradient: gradient,
      borderRadius: BorderRadius.circular(28),
      boxShadow: _softShadow,
    ),
    child: child,
  );
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  const _SectionHeader({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          gradient: _brandGradient,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: _C.brand.withValues(alpha: 0.28),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Icon(icon, size: 21, color: Colors.white),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: _h(18)),
            if (subtitle != null) ...[
              const SizedBox(height: 3),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  subtitle!,
                  key: ValueKey(subtitle),
                  style: _t(12, c: _C.muted),
                ),
              ),
            ],
          ],
        ),
      ),
      if (trailing != null) trailing!,
    ],
  );
}

class _IconBadge extends StatelessWidget {
  final IconData icon;
  final int index;
  final double size;
  const _IconBadge({required this.icon, required this.index, this.size = 40});

  @override
  Widget build(BuildContext context) {
    const palettes = [
      [Color(0xFF7B4FA6), Color(0xFFB07FD4)],
      [Color(0xFFFC5C82), Color(0xFFF59AB6)],
      [Color(0xFF9B6BD0), Color(0xFFFC5C82)],
      [Color(0xFFB07FD4), Color(0xFFF27AA6)],
    ];
    final p = palettes[index % palettes.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: p,
        ),
        borderRadius: BorderRadius.circular(size * 0.36),
        boxShadow: [
          BoxShadow(
            color: p[0].withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: size * 0.5, color: Colors.white),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: _C.hairline, width: 1.5),
        ),
        child: Icon(icon, size: 20, color: _C.brand),
      ),
    ),
  );
}

class _HeroStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool pulse;
  final bool spin;
  const _HeroStat({
    required this.icon,
    required this.label,
    required this.value,
    this.pulse = false,
    this.spin = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget ic = Icon(icon, size: 20, color: Colors.white);
    if (spin) ic = _Spin(child: ic);
    if (pulse) ic = _Pulse(scale: 1.25, child: ic);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          ic,
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.3),
                  end: Offset.zero,
                ).animate(a),
                child: c,
              ),
            ),
            child: Text(
              value,
              key: ValueKey(value),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _t(14, w: FontWeight.w800, c: Colors.white),
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: _t(11, c: Colors.white70)),
        ],
      ),
    );
  }
}

class _Tip {
  final Color color;
  final IconData icon;
  final String title;
  final String body;
  const _Tip({
    required this.color,
    required this.icon,
    required this.title,
    required this.body,
  });
}

class _TipTile extends StatelessWidget {
  final _Tip tip;
  final bool expanded;
  final VoidCallback onTap;
  const _TipTile({
    required this.tip,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: expanded
                ? tip.color.withValues(alpha: 0.5)
                : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: _softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        tip.color.withValues(alpha: expanded ? 1 : 0.85),
                        tip.color.withValues(alpha: expanded ? 0.7 : 0.55),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: AnimatedRotation(
                    turns: expanded ? 0.08 : 0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutBack,
                    child: Icon(tip.icon, size: 22, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(tip.title, style: _t(14, w: FontWeight.w700)),
                ),
                AnimatedRotation(
                  turns: expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: _C.muted,
                  ),
                ),
              ],
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 300),
              sizeCurve: Curves.easeOutCubic,
              crossFadeState: expanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Padding(
                padding: const EdgeInsets.only(top: 12, left: 58),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    tip.body,
                    style: _t(13, c: const Color(0xFF5A506B), h: 1.55),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animation helpers
// ─────────────────────────────────────────────────────────────────────────────

/// Fade + rise when a section first scrolls into view.
class _Reveal extends StatefulWidget {
  final int index;
  final Widget child;
  const _Reveal({required this.index, required this.child});

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOutCubic,
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 80 + widget.index * 90), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _a,
    child: SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.08),
        end: Offset.zero,
      ).animate(_a),
      child: widget.child,
    ),
  );
}

/// Springy pop-in, later items take slightly longer so they cascade.
class _PopIn extends StatelessWidget {
  final int index;
  final Widget child;
  const _PopIn({required this.index, required this.child});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 450 + index * 140),
    curve: Curves.easeOutBack,
    child: child,
    builder: (_, v, c) => Opacity(
      opacity: v.clamp(0.0, 1.0),
      child: Transform.scale(scale: v, child: c),
    ),
  );
}

/// Looping heartbeat.
class _Pulse extends StatefulWidget {
  final Widget child;
  final double scale;
  const _Pulse({required this.child, this.scale = 1.1});

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween<double>(
      begin: 1.0,
      end: widget.scale,
    ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
    child: widget.child,
  );
}

/// Slow continuous rotation for sparkle icons.
class _Spin extends StatefulWidget {
  final Widget child;
  const _Spin({required this.child});

  @override
  State<_Spin> createState() => _SpinState();
}

class _SpinState extends State<_Spin> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RotationTransition(turns: _c, child: widget.child);
}

/// Expanding ring behind a widget, used to mark peak-fertility days.
class _Ripple extends StatefulWidget {
  final Widget child;
  final Color color;
  final double size;
  const _Ripple({required this.child, required this.color, required this.size});

  @override
  State<_Ripple> createState() => _RippleState();
}

class _RippleState extends State<_Ripple> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    clipBehavior: Clip.none,
    children: [
      IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => Opacity(
            opacity: (1 - _c.value).clamp(0.0, 1.0),
            child: Transform.scale(
              scale: 1 + _c.value * 0.7,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.color.withValues(alpha: 0.7),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      widget.child,
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Illustrations (all drawn in code, no asset files needed)
// ─────────────────────────────────────────────────────────────────────────────

Path _petalPath(double len, double w) => Path()
  ..moveTo(0, 0)
  ..quadraticBezierTo(w, -len * 0.5, 0, -len)
  ..quadraticBezierTo(-w, -len * 0.5, 0, 0)
  ..close();

Path _starPath(Offset c, double r) {
  final p = Path();
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4 - math.pi / 2;
    final rad = i.isEven ? r : r * 0.3;
    final pt = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
    if (i == 0) {
      p.moveTo(pt.dx, pt.dy);
    } else {
      p.lineTo(pt.dx, pt.dy);
    }
  }
  return p..close();
}

Path _dropPath(Offset c, double r) => Path()
  ..moveTo(c.dx, c.dy - r * 1.6)
  ..cubicTo(
    c.dx + r * 0.3,
    c.dy - r * 0.9,
    c.dx + r,
    c.dy - r * 0.3,
    c.dx + r,
    c.dy + r * 0.3,
  )
  ..arcToPoint(
    Offset(c.dx - r, c.dy + r * 0.3),
    radius: Radius.circular(r),
    clockwise: true,
  )
  ..cubicTo(
    c.dx - r,
    c.dy - r * 0.3,
    c.dx - r * 0.3,
    c.dy - r * 0.9,
    c.dx,
    c.dy - r * 1.6,
  )
  ..close();

void _drawPetalLayer(
  Canvas canvas,
  int n,
  double len,
  double w,
  double rot,
  Paint paint,
) {
  final path = _petalPath(len, w);
  for (var i = 0; i < n; i++) {
    canvas.save();
    canvas.rotate(rot + i * 2 * math.pi / n);
    canvas.drawPath(path, paint);
    canvas.restore();
  }
}

void _drawDashed(
  Canvas canvas,
  Path path,
  Paint paint, {
  double dash = 5,
  double gap = 4,
}) {
  for (final m in path.computeMetrics()) {
    var d = 0.0;
    while (d < m.length) {
      canvas.drawPath(m.extractPath(d, math.min(d + dash, m.length)), paint);
      d += dash + gap;
    }
  }
}

// ── Bloom flower ──────────────────────────────────────────────────────────────

/// A layered flower that opens with [open] (0–1) and slowly turns and breathes.
class _BloomArt extends StatefulWidget {
  final double size;
  final double open;
  final bool light; // light = white on gradient, otherwise brand tints
  const _BloomArt({required this.size, this.open = 1, required this.light});

  @override
  State<_BloomArt> createState() => _BloomArtState();
}

class _BloomArtState extends State<_BloomArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, __) => CustomPaint(
      size: Size.square(widget.size),
      painter: _BloomPainter(
        t: _c.value,
        open: widget.open,
        light: widget.light,
      ),
    ),
  );
}

class _BloomPainter extends CustomPainter {
  final double t;
  final double open;
  final bool light;
  _BloomPainter({required this.t, required this.open, required this.light});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final o = 0.4 + 0.6 * open.clamp(0.0, 1.0);
    final breathe = 1 + 0.03 * math.sin(t * 2 * math.pi * 5);

    final outer = light
        ? Colors.white.withValues(alpha: 0.28)
        : _C.brand.withValues(alpha: 0.10);
    final mid = light
        ? Colors.white.withValues(alpha: 0.45)
        : _C.brandLight.withValues(alpha: 0.14);
    final inner = light
        ? Colors.white.withValues(alpha: 0.85)
        : _C.pink.withValues(alpha: 0.18);
    final core = light
        ? const Color(0xFFFFD166)
        : _C.pink.withValues(alpha: 0.45);

    // Soft glow
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            core.withValues(alpha: light ? 0.35 : 0.12),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(breathe);

    _drawPetalLayer(
      canvas,
      8,
      r * 0.95 * o,
      r * 0.40,
      t * 2 * math.pi,
      Paint()..color = outer,
    );
    _drawPetalLayer(
      canvas,
      8,
      r * 0.72 * o,
      r * 0.34,
      -t * 2 * math.pi * 2 + math.pi / 8,
      Paint()..color = mid,
    );
    _drawPetalLayer(
      canvas,
      6,
      r * 0.46 * o,
      r * 0.24,
      t * 2 * math.pi * 3,
      Paint()..color = inner,
    );

    canvas.drawCircle(Offset.zero, r * 0.13, Paint()..color = core);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + t * 2 * math.pi;
      canvas.drawCircle(
        Offset(r * 0.21 * math.cos(a), r * 0.21 * math.sin(a)),
        r * 0.026,
        Paint()..color = core.withValues(alpha: 0.9),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BloomPainter old) =>
      old.t != t || old.open != open || old.light != light;
}

// ── Hero art: progress ring + bloom ───────────────────────────────────────────

class _HeroArt extends StatelessWidget {
  final double progress;
  final Color accent;
  const _HeroArt({required this.progress, required this.accent});

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Positioned.fill(
        child: CustomPaint(
          painter: _RingPainter(progress: progress, color: accent),
        ),
      ),
      _BloomArt(size: 140, open: progress, light: true),
    ],
  );
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  _RingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final radius = size.width / 2 - 9;
    final rect = Rect.fromCircle(center: c, radius: radius);
    const stroke = 11.0;
    const start = -math.pi / 2;
    final sweep = 2 * math.pi * progress;

    canvas.drawCircle(
      c,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke + 8
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );

    final a = start + sweep;
    final thumb = Offset(
      c.dx + radius * math.cos(a),
      c.dy + radius * math.sin(a),
    );
    canvas.drawCircle(thumb, 8.5, Paint()..color = color);
    canvas.drawCircle(thumb, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}

// ── Drifting petals in the hero background ────────────────────────────────────

class _PetalField extends StatefulWidget {
  const _PetalField();

  @override
  State<_PetalField> createState() => _PetalFieldState();
}

class _PetalFieldState extends State<_PetalField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, __) => CustomPaint(painter: _PetalFieldPainter(_c.value)),
    ),
  );
}

class _PetalFieldPainter extends CustomPainter {
  final double t;
  _PetalFieldPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    const count = 14;
    for (var i = 0; i < count; i++) {
      final speed = 1 + (i % 3); // whole numbers keep the loop seamless
      final p = (t * speed + i / count) % 1.0;
      final x =
          size.width * ((i * 0.137 + 0.05) % 1.0) +
          math.sin(t * 2 * math.pi * (1 + i % 2) + i) * 14;
      final y = size.height * (1 - p);
      final alpha = math.sin(p * math.pi) * 0.32;
      final s = 5.0 + (i % 4) * 2.5;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 2 * math.pi * (i.isEven ? 1 : -1) + i);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: s, height: s * 1.8),
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PetalFieldPainter old) => old.t != t;
}

// ── Phase illustrations ───────────────────────────────────────────────────────

enum _ArtKind { peak, high, medium, period, expected, low }

class _PhaseArt extends StatefulWidget {
  final _ArtKind kind;
  final double size;
  final Color accent;
  final Color soft;
  final Color deep;
  const _PhaseArt({
    required this.kind,
    required this.size,
    required this.accent,
    required this.soft,
    required this.deep,
  });

  @override
  State<_PhaseArt> createState() => _PhaseArtState();
}

class _PhaseArtState extends State<_PhaseArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, __) => CustomPaint(
      size: Size.square(widget.size),
      painter: _PhaseArtPainter(
        kind: widget.kind,
        t: _c.value,
        accent: widget.accent,
        soft: widget.soft,
        deep: widget.deep,
      ),
    ),
  );
}

class _PhaseArtPainter extends CustomPainter {
  final _ArtKind kind;
  final double t;
  final Color accent;
  final Color soft;
  final Color deep;
  _PhaseArtPainter({
    required this.kind,
    required this.t,
    required this.accent,
    required this.soft,
    required this.deep,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final tau = 2 * math.pi;

    // Backdrop
    canvas.drawCircle(
      c,
      r,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
    canvas.drawCircle(c, r * 0.86, Paint()..color = soft);

    switch (kind) {
      case _ArtKind.peak:
        final pulse = 0.5 + 0.5 * math.sin(t * tau);
        canvas.drawCircle(
          c,
          r * (0.5 + 0.34 * pulse),
          Paint()..color = accent.withValues(alpha: 0.28 * (1 - pulse)),
        );
        canvas.drawCircle(
          c,
          r * 0.42,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(-0.35, -0.35),
              colors: [const Color(0xFFFFE9F0), accent],
            ).createShader(Rect.fromCircle(center: c, radius: r * 0.42)),
        );
        canvas.drawCircle(
          c,
          r * 0.5,
          Paint()
            ..color = accent.withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        canvas.drawCircle(
          c + Offset(-r * 0.09, -r * 0.07),
          r * 0.13,
          Paint()..color = Colors.white.withValues(alpha: 0.7),
        );
        for (var i = 0; i < 3; i++) {
          final a = t * tau + i * tau / 3;
          final pos = c + Offset(math.cos(a), math.sin(a)) * (r * 0.74);
          final s = r * 0.12 * (0.75 + 0.25 * math.sin(t * tau * 2 + i));
          canvas.drawPath(
            _starPath(pos, s),
            Paint()..color = deep.withValues(alpha: 0.85),
          );
        }
        break;

      case _ArtKind.high:
        final k = 0.92 + 0.08 * math.sin(t * tau);
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(math.sin(t * tau) * 0.12);
        canvas.scale(k);
        _drawPetalLayer(
          canvas,
          6,
          r * 0.64,
          r * 0.3,
          math.pi / 6,
          Paint()..color = deep.withValues(alpha: 0.35),
        );
        _drawPetalLayer(
          canvas,
          6,
          r * 0.56,
          r * 0.27,
          0,
          Paint()..color = accent.withValues(alpha: 0.95),
        );
        _drawPetalLayer(
          canvas,
          6,
          r * 0.3,
          r * 0.15,
          math.pi / 6,
          Paint()..color = Colors.white.withValues(alpha: 0.7),
        );
        canvas.drawCircle(
          Offset.zero,
          r * 0.1,
          Paint()..color = const Color(0xFFFFD166),
        );
        canvas.restore();
        break;

      case _ArtKind.medium:
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(math.sin(t * tau) * 0.12);
        final moon = Path.combine(
          PathOperation.difference,
          Path()..addOval(
            Rect.fromCircle(center: Offset(-r * 0.04, 0), radius: r * 0.44),
          ),
          Path()..addOval(
            Rect.fromCircle(
              center: Offset(r * 0.2, -r * 0.1),
              radius: r * 0.37,
            ),
          ),
        );
        canvas.drawPath(
          moon,
          Paint()
            ..shader =
                LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [accent, deep],
                ).createShader(
                  Rect.fromCircle(center: Offset.zero, radius: r * 0.5),
                ),
        );
        canvas.restore();
        final stars = [
          Offset(c.dx + r * 0.38, c.dy - r * 0.34),
          Offset(c.dx + r * 0.5, c.dy + r * 0.12),
          Offset(c.dx + r * 0.22, c.dy + r * 0.45),
        ];
        for (var i = 0; i < stars.length; i++) {
          final tw = 0.6 + 0.4 * math.sin(t * tau * (i + 1) + i * 2);
          canvas.drawPath(
            _starPath(stars[i], r * (0.1 + i * 0.01) * tw),
            Paint()..color = deep.withValues(alpha: 0.5 + 0.4 * tw),
          );
        }
        break;

      case _ArtKind.period:
        final bob = math.sin(t * tau) * r * 0.04;
        final phase = t % 1.0;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(c.dx, c.dy + r * 0.58),
            width: r * (0.4 + 0.5 * phase),
            height: r * (0.1 + 0.1 * phase),
          ),
          Paint()
            ..color = accent.withValues(alpha: 0.5 * (1 - phase))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        final dropC = Offset(c.dx, c.dy + bob + r * 0.06);
        final path = _dropPath(dropC, r * 0.3);
        canvas.drawPath(
          path,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [accent, deep],
            ).createShader(path.getBounds()),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: dropC + Offset(-r * 0.1, r * 0.06),
            width: r * 0.09,
            height: r * 0.2,
          ),
          Paint()..color = Colors.white.withValues(alpha: 0.55),
        );
        break;

      case _ArtKind.expected:
        final path = _dropPath(Offset(c.dx, c.dy + r * 0.02), r * 0.3);
        _drawDashed(
          canvas,
          path,
          Paint()
            ..color = deep.withValues(alpha: 0.75)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round,
        );
        final a = t * tau;
        final orbit = c + Offset(math.cos(a), math.sin(a)) * (r * 0.62);
        canvas.drawCircle(orbit, r * 0.065, Paint()..color = accent);
        break;

      case _ArtKind.low:
        const leaf = Color(0xFF7FB08F);
        const leafDark = Color(0xFF5E8F6E);
        final base = Offset(c.dx, c.dy + r * 0.5);
        canvas.save();
        canvas.translate(base.dx, base.dy);
        canvas.rotate(math.sin(t * tau) * 0.09);
        canvas.drawLine(
          Offset.zero,
          Offset(0, -r * 0.62),
          Paint()
            ..color = leafDark
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round,
        );
        final lp = _petalPath(r * 0.5, r * 0.2);
        canvas.save();
        canvas.translate(0, -r * 0.22);
        canvas.rotate(-0.9);
        canvas.drawPath(lp, Paint()..color = leaf);
        canvas.restore();
        canvas.save();
        canvas.translate(0, -r * 0.36);
        canvas.rotate(0.9);
        canvas.drawPath(lp, Paint()..color = leafDark.withValues(alpha: 0.85));
        canvas.restore();
        canvas.save();
        canvas.translate(0, -r * 0.62);
        canvas.drawPath(_petalPath(r * 0.38, r * 0.16), Paint()..color = leaf);
        canvas.restore();
        canvas.restore();
        break;
    }
  }

  @override
  bool shouldRepaint(_PhaseArtPainter old) =>
      old.t != t ||
      old.kind != kind ||
      old.accent != accent ||
      old.soft != soft ||
      old.deep != deep;
}

// ─────────────────────────────────────────────────────────────────────────────
// Fertility data model
// ─────────────────────────────────────────────────────────────────────────────

class _FertilityData {
  final String label;
  final String description;
  final String chance;
  final _ArtKind art;
  final Color accent; // main status colour
  final Color soft; // light tint for backgrounds
  final Color deep; // dark tone for text and selected states
  final double gaugeValue;
  final int? cycleDay;
  final bool isPeak;
  final bool isLow;

  const _FertilityData({
    required this.label,
    required this.description,
    required this.chance,
    required this.art,
    required this.accent,
    required this.soft,
    required this.deep,
    required this.gaugeValue,
    this.cycleDay,
    this.isPeak = false,
    this.isLow = false,
  });

  factory _FertilityData.fromPrediction(FertilityPrediction? pred) {
    const lowAccent = Color(0xFF9AA5B1);
    const lowSoft = Color(0xFFEAF2EC);
    const lowDeep = Color(0xFF5F6B78);

    if (pred == null) {
      return const _FertilityData(
        label: 'Not enough data',
        description:
            'Log a few more cycles and your daily fertility predictions will appear here.',
        chance: 'Unknown',
        art: _ArtKind.low,
        accent: lowAccent,
        soft: lowSoft,
        deep: lowDeep,
        gaugeValue: 0.05,
        isLow: true,
      );
    }

    final gauge = (pred.aiScore / 100.0).clamp(0.05, 1.0);

    switch (pred.status) {
      case FertilityStatus.ovulation:
        return _FertilityData(
          label: 'Peak fertility',
          description:
              'Ovulation day. This is your highest chance of conception.',
          chance: 'Very high',
          art: _ArtKind.peak,
          accent: const Color(0xFFFC5C82),
          soft: const Color(0xFFFFE3EC),
          deep: const Color(0xFFC2336F),
          gaugeValue: gauge,
          cycleDay: pred.cycleDay,
          isPeak: true,
        );
      case FertilityStatus.high:
        return _FertilityData(
          label: 'High fertility',
          description:
              'You are inside your fertile window, a good time for conception.',
          chance: 'High',
          art: _ArtKind.high,
          accent: const Color(0xFFF27AA6),
          soft: const Color(0xFFFFE9F1),
          deep: const Color(0xFFB9457F),
          gaugeValue: gauge,
          cycleDay: pred.cycleDay,
        );
      case FertilityStatus.medium:
        return _FertilityData(
          label: 'Medium fertility',
          description:
              'You are close to your fertile window. Pregnancy is possible but less likely.',
          chance: 'Medium',
          art: _ArtKind.medium,
          accent: const Color(0xFFF5B041),
          soft: const Color(0xFFFFF3D6),
          deep: const Color(0xFF9A6A0C),
          gaugeValue: gauge,
          cycleDay: pred.cycleDay,
        );
      case FertilityStatus.loggedPeriod:
        return _FertilityData(
          label: 'Period day',
          description: 'Your logged period. Chance of conception is very low.',
          chance: 'Very low',
          art: _ArtKind.period,
          accent: const Color(0xFFAB47BC),
          soft: const Color(0xFFF3E3F7),
          deep: const Color(0xFF7B1FA2),
          gaugeValue: gauge,
          cycleDay: pred.cycleDay,
        );
      case FertilityStatus.predictedPeriod:
        return _FertilityData(
          label: 'Expected period',
          description:
              'Your period is expected around now. Chance of conception is very low.',
          chance: 'Very low',
          art: _ArtKind.expected,
          accent: const Color(0xFFC79ADB),
          soft: const Color(0xFFF6ECFA),
          deep: const Color(0xFF8E4FB0),
          gaugeValue: gauge,
          cycleDay: pred.cycleDay,
        );
      default:
        return _FertilityData(
          label: 'Low fertility',
          description:
              'Outside your fertile window, so your chance of conception is low.',
          chance: 'Low',
          art: _ArtKind.low,
          accent: lowAccent,
          soft: lowSoft,
          deep: lowDeep,
          gaugeValue: gauge,
          cycleDay: pred.cycleDay,
          isLow: true,
        );
    }
  }
}
