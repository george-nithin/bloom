// lib/screens/cycle/act_cycle_insights.dart
//
// Redesigned Cycle Insights screen.
// Needs `cycle_phase_info.dart` in the same folder (timing maths, hormone
// curves, chart painter and the revised copy).

import 'dart:math' as math;
import 'package:bloom/features/cycle/dialogs/act_cycle_phase_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../theme/bloom_theme.dart';
import '../../state/bloom_state.dart';
import '../../models/yoga_models.dart';
import '../yoga/act_yoga_home.dart';
import '../yoga/act_workout_player.dart';
import 'act_mood_checkin.dart';

class CycleInsightsScreen extends StatefulWidget {
  final int dayNumber;
  final int cycleLength;
  final int periodLength;

  // Legacy params kept so existing call sites still compile. They are ignored:
  // the phase, fertility label and date range are now derived from the cycle.
  final String phase;
  final String phaseDateRange;
  final String pregnancyChanceLabel;

  const CycleInsightsScreen({
    Key? key,
    required this.dayNumber,
    this.cycleLength = 28,
    this.periodLength = 5,
    this.phase = '',
    this.phaseDateRange = '',
    this.pregnancyChanceLabel = '',
  }) : super(key: key);

  @override
  State<CycleInsightsScreen> createState() => _CycleInsightsScreenState();
}

// ===========================================================================
// Static visual styling per phase (text lives in kPhaseCopy)
// ===========================================================================
class _Symptom {
  final String label;
  final IconData icon;
  final String? asset;
  const _Symptom(this.label, this.icon, [this.asset]);
}

class _PhaseStyle {
  final List<Color> gradient;
  final Color accent;
  final IconData icon;
  final List<_Symptom> symptoms;
  const _PhaseStyle(this.gradient, this.accent, this.icon, this.symptoms);
}

const Map<String, _PhaseStyle> _phaseStyles = {
  'menstruation': _PhaseStyle(
    [Color(0xFFFFD7D2), Color(0xFFFFF1EE)],
    Color(0xFFE85D75),
    Icons.nightlight_round,
    [
      _Symptom(
        'Cramping',
        Icons.waves_rounded,
        'assets/images/pregnancy/symptoms/cramps.png',
      ),
      _Symptom(
        'Lower Back',
        Icons.accessibility_new_rounded,
        'assets/images/pregnancy/symptoms/backpain.png',
      ),
      _Symptom(
        'Tenderness',
        Icons.favorite_border_rounded,
        'assets/images/pregnancy/symptoms/breasttenderness.png',
      ),
    ],
  ),
  'follicular phase': _PhaseStyle(
    [Color(0xFFDCEFD3), Color(0xFFF1F8EC)],
    Color(0xFF6BAA5C),
    Icons.spa_rounded,
    [
      _Symptom(
        'Clearer Skin',
        Icons.auto_awesome_rounded,
        'assets/images/pregnancy/symptoms/clear-skin.png',
      ),
      _Symptom(
        'Resilience',
        Icons.trending_up_rounded,
        'assets/images/pregnancy/symptoms/resilience.png',
      ),
      _Symptom(
        'Strength',
        Icons.fitness_center_rounded,
        'assets/images/pregnancy/symptoms/physicalstrength.png',
      ),
    ],
  ),
  'ovulation': _PhaseStyle(
    [Color(0xFFD9C7F0), Color(0xFFF1E9FA)],
    Color(0xFF7B5EA7),
    Icons.wb_sunny_rounded,
    [
      _Symptom(
        'Libido Up',
        Icons.favorite_rounded,
        'assets/images/pregnancy/symptoms/increased-libido.png',
      ),
      _Symptom(
        'Fertile Signs',
        Icons.water_drop_rounded,
        'assets/images/pregnancy/symptoms/discharge.png',
      ),
      _Symptom(
        'Peak Glow',
        Icons.wb_twilight_rounded,
        'assets/images/pregnancy/symptoms/clear-skin.png',
      ),
    ],
  ),
  'early luteal phase': _PhaseStyle(
    [Color(0xFFFFEDD2), Color(0xFFFFF9EE)],
    Color(0xFFF2A65A),
    Icons.eco_rounded,
    [
      _Symptom(
        'Digestion Shift',
        Icons.restaurant_rounded,
        'assets/images/pregnancy/symptoms/constipation.png',
      ),
      _Symptom(
        'Tenderness',
        Icons.favorite_border_rounded,
        'assets/images/pregnancy/symptoms/breasttenderness.png',
      ),
      _Symptom(
        'Grounding',
        Icons.self_improvement_rounded,
        'assets/images/pregnancy/symptoms/resilience.png',
      ),
    ],
  ),
  'late luteal phase': _PhaseStyle(
    [Color(0xFFFFE3D1), Color(0xFFFFF6EE)],
    Color(0xFFF2A65A),
    Icons.air_rounded,
    [
      _Symptom(
        'Bloating',
        Icons.bubble_chart_rounded,
        'assets/images/pregnancy/symptoms/bloating.png',
      ),
      _Symptom(
        'Breakouts',
        Icons.blur_on_rounded,
        'assets/images/pregnancy/symptoms/acne.png',
      ),
      _Symptom(
        'Cravings',
        Icons.restaurant_rounded,
        'assets/images/pregnancy/symptoms/food cravings.png',
      ),
    ],
  ),
};

const List<Color> _stripColors = [
  Color(0xFFE85D75), // menstrual
  Color(0xFF6BAA5C), // follicular
  Color(0xFF7B5EA7), // ovulation
  Color(0xFFF2A65A), // luteal
];
const List<String> _stripNames = [
  'Menstrual',
  'Follicular',
  'Ovulation',
  'Luteal',
];

const Color _estrogenColor = Color(0xFFE85D75);
const Color _progesteroneColor = Color(0xFF7B5EA7);
const Color _moodColor = Color(0xFFCB6FA9);
const Color _bodyColor = Color(0xFF3F9E96);

// ===========================================================================
// Screen state
// ===========================================================================
class _CycleInsightsScreenState extends State<CycleInsightsScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entrance;
  late final AnimationController _pulse;
  late CycleTiming _t;

  CycleTiming _buildTiming() => CycleTiming(
    dayNumber: widget.dayNumber,
    cycleLength: widget.cycleLength,
    periodLength: widget.periodLength,
  );

  @override
  void initState() {
    super.initState();
    _t = _buildTiming();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant CycleInsightsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _t = _buildTiming();
  }

  @override
  void dispose() {
    _entrance.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Widget _reveal(double start, Widget child) => _Reveal(
    controller: _entrance,
    start: start,
    end: math.min(1.0, start + 0.4),
    child: child,
  );

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final t = _t;
    final style = _phaseStyles[t.phaseKey]!;
    final copy = kPhaseCopy[t.phaseKey]!;

    return Scaffold(
      backgroundColor: BloomColors.surface,
      body: Stack(
        children: [
          // soft phase-tinted wash behind the top of the page
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 420,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    style.gradient.first.withOpacity(0.8),
                    BloomColors.surface,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _topBar(context),
                  const SizedBox(height: 18),
                  _reveal(0.0, _hero(t, style, copy)),
                  const SizedBox(height: 14),
                  _reveal(0.1, _cycleStrip(t)),
                  if (t.attentionNote != null) ...[
                    const SizedBox(height: 14),
                    _reveal(0.15, _attentionCard(t.attentionNote!)),
                  ],
                  const SizedBox(height: 30),
                  _reveal(
                    0.2,
                    _sectionHeader(
                      'How You Might Feel',
                      'Typical patterns for this phase',
                      Icons.favorite_rounded,
                      _moodColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _reveal(0.25, _feelSection(t, style, copy)),
                  const SizedBox(height: 30),
                  _reveal(
                    0.35,
                    _sectionHeader(
                      "What's Happening Inside",
                      'Your hormones across this cycle',
                      Icons.biotech_rounded,
                      _progesteroneColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _reveal(0.4, _hormoneCard(t, copy)),
                  ..._yogaSection(t),
                  const SizedBox(height: 30),
                  _reveal(
                    0.5,
                    _sectionHeader(
                      'Your Toolkit',
                      'Small things that help today',
                      Icons.auto_awesome_rounded,
                      const Color(0xFFE07A3E),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _reveal(0.55, _toolkitGrid(context, copy)),
                  const SizedBox(height: 24),
                  _footer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Top bar
  // -------------------------------------------------------------------------
  Widget _topBar(BuildContext context) {
    return Row(
      children: [
        _roundButton(
          Icons.arrow_back_ios_new_rounded,
          () => Navigator.of(context).pop(),
        ),
        const Expanded(
          child: Center(
            child: Text(
              'Cycle Insights',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: BloomColors.textDark,
              ),
            ),
          ),
        ),
        _roundButton(Icons.content_copy_rounded, _copySummary),
      ],
    );
  }

  Widget _roundButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, size: 17, color: BloomColors.textDark),
      ),
    );
  }

  void _copySummary() {
    final t = _t;
    final title = kPhaseCopy[t.phaseKey]!['title'];
    final text =
        'Day ${t.dayNumber} of ${t.cycleLength} · $title\n'
        'Fertility: ${t.fertilityLabel}\n'
        'Next period: ${t.nextPeriodLabel}\n\n'
        'Shared from Bloom';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Summary copied to clipboard')),
    );
  }

  // -------------------------------------------------------------------------
  // Hero
  // -------------------------------------------------------------------------
  Widget _hero(CycleTiming t, _PhaseStyle style, Map<String, String> copy) {
    final accent = style.accent;
    final phaseName = copy['title']!.replaceFirst('The ', '');
    final fertColor = (t.fertilityLabel == 'Peak' || t.fertilityLabel == 'High')
        ? _progesteroneColor
        : Colors.grey.shade600;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: style.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.18),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -50,
            right: -30,
            child: _blob(170, Colors.white.withOpacity(0.25)),
          ),
          Positioned(
            bottom: -70,
            left: -40,
            child: _blob(150, Colors.white.withOpacity(0.15)),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _pill(style.icon, phaseName, accent, filled: true),
                          const SizedBox(height: 14),
                          Text(
                            copy['subtitle']!,
                            style: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                              color: BloomColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            copy['description']!,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.45,
                              color: BloomColors.textDark.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    _DayRing(
                      progress: t.progress,
                      day: t.dayNumber,
                      caption: t.isLate
                          ? '${t.daysLate}d late'
                          : 'of ${t.cycleLength}',
                      accent: accent,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _statTile(
                        Icons.favorite_rounded,
                        fertColor,
                        'Fertility',
                        t.fertilityLabel,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statTile(
                        Icons.water_drop_rounded,
                        _estrogenColor,
                        'Next period',
                        t.nextPeriodLabel,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _statTile(
                        Icons.egg_alt_rounded,
                        _progesteroneColor,
                        'Est. ovulation',
                        'Day ${t.ovulationDay}',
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
  }

  Widget _blob(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
  );

  Widget _statTile(IconData icon, Color color, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.62),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _iconBadge(icon, color, 24),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              color: BloomColors.textDark.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: BloomColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Cycle at a glance (proportional to the user's real cycle)
  // -------------------------------------------------------------------------
  Widget _cycleStrip(CycleTiming t) {
    final lens = <int>[
      math.max(1, t.periodLength),
      math.max(1, t.ovulationDay - 2 - t.periodLength),
      3,
      math.max(1, t.cycleLength - t.ovulationDay - 1),
    ];
    final currentGroup = switch0(t.phaseKey);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Your cycle at a glance',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                  ),
                ),
              ),
              Text(
                'Day ${t.dayNumber} of ${t.cycleLength}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, c) {
              final w = c.maxWidth;
              final day = math.min(t.cycleLength, math.max(1, t.dayNumber));
              final x = (day - 0.5) / t.cycleLength * w;
              return SizedBox(
                height: 36,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: 13,
                      left: 0,
                      right: 0,
                      child: Row(
                        children: List.generate(4, (i) {
                          return Expanded(
                            flex: lens[i],
                            child: Container(
                              height: 10,
                              margin: EdgeInsets.only(right: i == 3 ? 0 : 3),
                              decoration: BoxDecoration(
                                color: i == currentGroup
                                    ? _stripColors[i]
                                    : _stripColors[i].withOpacity(0.28),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    Positioned(
                      left: x - 9,
                      top: 9,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _stripColors[currentGroup],
                            width: 3.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _stripColors[currentGroup].withOpacity(
                                0.4,
                              ),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: List.generate(4, (i) {
              return _legendDot(_stripColors[i], _stripNames[i]);
            }),
          ),
        ],
      ),
    );
  }

  /// Which of the four broad strip groups the phase key belongs to.
  int switch0(String key) {
    switch (key) {
      case 'menstruation':
        return 0;
      case 'follicular phase':
        return 1;
      case 'ovulation':
        return 2;
      default:
        return 3;
    }
  }

  Widget _attentionCard(String note) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E0),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF2A65A).withOpacity(0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 20,
            color: Color(0xFFD9822B),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              note,
              style: TextStyle(
                fontSize: 12,
                height: 1.45,
                color: Colors.brown.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // How you might feel
  // -------------------------------------------------------------------------
  Widget _feelSection(
    CycleTiming t,
    _PhaseStyle style,
    Map<String, String> copy,
  ) {
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _energyCard(t.typicalEnergy, copy['energy']!)),
              const SizedBox(width: 12),
              Expanded(child: _moodCard(copy)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _physicalCard(copy, style),
      ],
    );
  }

  Color _energyColor(double p) {
    if (p <= 0.35) return const Color(0xFFE85D75);
    if (p <= 0.65) return const Color(0xFFF2A65A);
    return const Color(0xFF6BAA5C);
  }

  Widget _energyCard(double percent, String description) {
    final color = _energyColor(percent);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBadge(Icons.bolt_rounded, color, 28),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Typical energy',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${(percent * 100).round()}%',
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              height: 1,
              color: color,
            ),
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: percent),
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: v,
                minHeight: 8,
                backgroundColor: color.withOpacity(0.15),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.4,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _moodCard(Map<String, String> copy) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBadge(Icons.mood_rounded, _moodColor, 28),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Emotional state',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            copy['mood']!,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: BloomColors.textDark,
            ),
          ),
          const Spacer(),
          const SizedBox(height: 12),
          _pill(Icons.favorite_rounded, copy['moodChip']!, _moodColor),
        ],
      ),
    );
  }

  Widget _physicalCard(Map<String, String> copy, _PhaseStyle style) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBadge(Icons.spa_rounded, _bodyColor, 38),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Physical changes',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                  ),
                ),
              ),
              _pill(Icons.eco_rounded, copy['physicalChip']!, _bodyColor),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            copy['physical']!,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(style.symptoms.length, (i) {
              return Expanded(
                child: _SymptomItem(
                  symptom: style.symptoms[i],
                  color: _bodyColor,
                  index: i,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Hormones
  // -------------------------------------------------------------------------
  Widget _hormoneCard(CycleTiming t, Map<String, String> copy) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  "Today's hormonal activity",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _showHormoneInfo,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.question_mark_rounded,
                    size: 14,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            copy['hormoneNote']!,
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 120,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) => CustomPaint(
                size: Size.infinite,
                painter: HormoneChartPainter(
                  estrogen: t.estrogenCurve,
                  progesterone: t.progesteroneCurve,
                  todayIndex: t.todayIndex,
                  fertileStartIndex: t.fertileStart - 1,
                  fertileEndIndex: t.fertileEnd - 1,
                  pulseValue: _pulse.value,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Day 1',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
              ),
              Text(
                'Day ${t.cycleLength}',
                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _legendDot(_estrogenColor, 'Estrogen'),
              _legendDot(_progesteroneColor, 'Progesterone'),
              _legendDot(_estrogenColor.withOpacity(0.25), 'Fertile window'),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: _estrogenColor.withOpacity(0.07),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.event_available_rounded,
                  size: 16,
                  color: _estrogenColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t.isFertileWindow
                        ? 'You are in your estimated fertile window (days ${t.fertileStart}–${t.fertileEnd}).'
                        : 'Estimated fertile window: days ${t.fertileStart}–${t.fertileEnd}.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showHormoneInfo() {
    const infos = [
      _HormoneInfo(
        'Estrogen',
        'Builds the uterine lining and tends to lift energy, mood and focus.',
        _estrogenColor,
        'Higher energy, clearer skin, stronger libido and sharper focus.',
        'Steadier mood and energy, feeling more sociable.',
        'Tiredness, headaches, low mood or dry skin.',
      ),
      _HormoneInfo(
        'Progesterone',
        'Rises after ovulation to maintain the uterine lining.',
        _progesteroneColor,
        'Calmer and sleepier, bigger appetite, bloating or breast tenderness.',
        'Relaxed and grounded.',
        'Falling levels are linked with PMS mood changes, poor sleep and the start of your period.',
      ),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (ctx, scroll) {
            return Container(
              decoration: const BoxDecoration(
                color: BloomColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  Center(child: _sheetHandle()),
                  const SizedBox(height: 20),
                  const Text(
                    'Hormone guide',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'How estrogen and progesterone commonly affect how you feel. Bloom estimates these patterns; it does not measure your hormone levels.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (final h in infos) ...[
                    _hormoneInfoCard(h),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _hormoneInfoCard(_HormoneInfo h) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBadge(Icons.auto_awesome_rounded, h.color, 34),
              const SizedBox(width: 12),
              Text(
                h.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: BloomColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            h.role,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.45,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 16),
          _levelRow('When high', h.high, h.color),
          const SizedBox(height: 12),
          _levelRow('When balanced', h.mid, h.color.withOpacity(0.6)),
          const SizedBox(height: 12),
          _levelRow('When low', h.low, h.color.withOpacity(0.3)),
        ],
      ),
    );
  }

  Widget _levelRow(String level, String text, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                level,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                text,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Recommended yoga
  // -------------------------------------------------------------------------
  List<Widget> _yogaSection(CycleTiming t) {
    final key = t.phaseKey;
    // Accept the likely key variants used in the exercise data.
    final keys = <String>{
      key,
      if (key == 'menstruation') 'menstrual phase',
      if (key == 'ovulation') 'ovulation phase',
      if (key.endsWith('luteal phase')) 'luteal phase',
    };

    final sessions = context.read<BloomState>().exercises.where((s) {
      final m = s.menstrualCycle;
      if (m == null) return false;
      for (final k in keys) {
        final v = m[k];
        if (v != null) return v.status != 'avoid';
      }
      return false;
    }).toList();

    if (sessions.isEmpty) return const [];

    return [
      const SizedBox(height: 30),
      _reveal(
        0.45,
        _sectionHeader(
          'Recommended Yoga',
          'Matched to your current phase',
          Icons.self_improvement_rounded,
          const Color(0xFF6BAA5C),
        ),
      ),
      const SizedBox(height: 14),
      SizedBox(
        height: 96,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: sessions.length,
          itemBuilder: (context, index) => _yogaCard(sessions[index]),
        ),
      ),
    ];
  }

  Widget _yogaCard(dynamic session) {
    final String displayImage = session.imageUrl.isNotEmpty
        ? session.imageUrl
        : session.thumbnailUrl;
    final bool hasImage = displayImage.isNotEmpty;
    final int durationMinutes = session.durationOptionsSeconds.isNotEmpty
        ? session.durationOptionsSeconds.first ~/ 60
        : 0;

    return GestureDetector(
      onTap: () {
        final workout = YogaWorkout(
          id: session.id,
          title: session.name,
          durationMinutes: durationMinutes,
          difficulty: session.difficulty.isNotEmpty
              ? session.difficulty
              : 'All Levels',
          calories: 100,
          equipment: session.equipmentRequired
              ? session.equipment.join(', ')
              : 'Mat',
          illustration: hasImage ? displayImage : '🧘',
          exercises: [],
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkoutPlayerScreen(workout: workout),
          ),
        );
      },
      child: Container(
        width: 236,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: _cardDecoration(),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 70,
                height: 70,
                color: const Color(0xFFFFF0E6),
                child: hasImage
                    ? Image.network(
                        displayImage,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Center(
                          child: Text('🧘', style: TextStyle(fontSize: 28)),
                        ),
                      )
                    : const Center(
                        child: Text('🧘', style: TextStyle(fontSize: 28)),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      color: BloomColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 12,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$durationMinutes min',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Toolkit
  // -------------------------------------------------------------------------
  Widget _toolkitGrid(BuildContext context, Map<String, String> copy) {
    final items = <_ToolkitItem>[
      _ToolkitItem(
        title: 'Move With Your Body',
        description: copy['movement']!,
        icon: Icons.self_improvement_rounded,
        color: const Color(0xFF6BAA5C),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => YogaHomeScreen()),
        ),
      ),
      _ToolkitItem(
        title: 'Fuel Your Cycle',
        description: copy['nutritionShort']!,
        icon: Icons.restaurant_rounded,
        color: const Color(0xFFE07A3E),
        onTap: () => _showInfoSheet(
          title: 'Nutrition',
          heading: 'What to eat',
          body: copy['nutrition']!,
          icon: Icons.restaurant_rounded,
          color: const Color(0xFFE07A3E),
        ),
      ),
      _ToolkitItem(
        title: 'Reflect Today',
        description:
            'Track your mood, symptoms and thoughts to see patterns in your cycle over time.',
        icon: Icons.edit_note_rounded,
        color: const Color(0xFF7B5EA7),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => MoodCheckinScreen()),
        ),
      ),
      _ToolkitItem(
        title: 'Self-Care Ideas',
        description: copy['support']!,
        icon: Icons.spa_rounded,
        color: const Color(0xFF4A76D4),
        onTap: () => _showInfoSheet(
          title: 'Self-care',
          heading: 'Gentle ideas for today',
          body: copy['support']!,
          icon: Icons.spa_rounded,
          color: const Color(0xFF4A76D4),
        ),
      ),
      _ToolkitItem(
        title: 'Take a Deep Breath',
        description:
            'A 2-minute guided breathing exercise to help you slow down and unwind.',
        icon: Icons.air_rounded,
        color: const Color(0xFF9B7FD4),
        soon: true,
        onTap: () => _showComingSoon('Breathing exercises'),
      ),
      _ToolkitItem(
        title: 'Stay Hydrated',
        description:
            'Drinking enough water supports energy and can ease headaches and bloating.',
        icon: Icons.water_drop_rounded,
        color: const Color(0xFF3FA9B0),
        soon: true,
        onTap: () => _showComingSoon('Water tracking'),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 190,
      ),
      itemBuilder: (context, i) => _ToolkitCard(item: items[i]),
    );
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$feature is coming soon 💛')));
  }

  void _showInfoSheet({
    required String title,
    required String heading,
    required String body,
    required IconData icon,
    required Color color,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          decoration: const BoxDecoration(
            color: BloomColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: _sheetHandle()),
                const SizedBox(height: 22),
                Row(
                  children: [
                    _iconBadge(icon, color, 48),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  heading,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: SingleChildScrollView(
                    child: Text(
                      body,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.55,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                BloomDarkButton(
                  label: 'Got it',
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sheetHandle() => Container(
    width: 44,
    height: 5,
    decoration: BoxDecoration(
      color: Colors.grey.shade300,
      borderRadius: BorderRadius.circular(10),
    ),
  );

  // -------------------------------------------------------------------------
  // Footer
  // -------------------------------------------------------------------------
  Widget _footer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.favorite_rounded,
              size: 15,
              color: Color(0xFFE85D75),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              kCycleDisclaimer,
              style: TextStyle(
                fontSize: 11,
                height: 1.5,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Shared bits
  // -------------------------------------------------------------------------
  Widget _sectionHeader(
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        _iconBadge(icon, color, 38),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: BloomColors.textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}

// ===========================================================================
// Top-level helpers & small widgets
// ===========================================================================

BoxDecoration _cardDecoration() => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(24),
  border: Border.all(color: Colors.grey.shade100),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 18,
      offset: const Offset(0, 8),
    ),
  ],
);

Widget _iconBadge(IconData icon, Color color, double size) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withOpacity(0.14),
      borderRadius: BorderRadius.circular(size * 0.34),
    ),
    child: Icon(icon, size: size * 0.52, color: color),
  );
}

Widget _pill(IconData icon, String label, Color color, {bool filled = false}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: filled ? Colors.white.withOpacity(0.7) : color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}

class _HormoneInfo {
  final String name;
  final String role;
  final Color color;
  final String high;
  final String mid;
  final String low;
  const _HormoneInfo(
    this.name,
    this.role,
    this.color,
    this.high,
    this.mid,
    this.low,
  );
}

/// Fade + slide-up, staggered by Interval on a shared controller.
class _Reveal extends StatelessWidget {
  final Animation<double> controller;
  final double start;
  final double end;
  final Widget child;
  const _Reveal({
    required this.controller,
    required this.start,
    required this.end,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final curved = controller.drive(
      CurveTween(curve: Interval(start, end, curve: Curves.easeOutCubic)),
    );
    return AnimatedBuilder(
      animation: curved,
      child: child,
      builder: (context, child) => Opacity(
        opacity: curved.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, (1 - curved.value) * 22),
          child: child,
        ),
      ),
    );
  }
}

/// Animated ring showing the day of the cycle.
class _DayRing extends StatelessWidget {
  final double progress;
  final int day;
  final String caption;
  final Color accent;
  const _DayRing({
    required this.progress,
    required this.day,
    required this.caption,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 98,
      height: 98,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress),
        duration: const Duration(milliseconds: 1300),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => CustomPaint(
          painter: _RingPainter(progress: v, color: accent),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Day',
                  style: TextStyle(
                    fontSize: 10,
                    color: BloomColors.textDark.withOpacity(0.55),
                  ),
                ),
                Text(
                  '$day',
                  style: const TextStyle(
                    fontSize: 28,
                    height: 1.05,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                  ),
                ),
                Text(
                  caption,
                  style: TextStyle(
                    fontSize: 10,
                    color: BloomColors.textDark.withOpacity(0.55),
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

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  _RingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 7;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..color = Colors.white.withOpacity(0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9,
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * math.min(1.0, math.max(0.0, progress)),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.color != color;
}

/// Symptom badge: uses the project's PNG if present, icon otherwise.
class _SymptomItem extends StatelessWidget {
  final _Symptom symptom;
  final Color color;
  final int index;
  const _SymptomItem({
    required this.symptom,
    required this.color,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(symptom.icon, size: 22, color: color);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + index * 150),
      curve: Curves.easeOutBack,
      builder: (context, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.7 + 0.3 * v, child: child),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.1),
            ),
            child: symptom.asset != null
                ? Image.asset(
                    symptom.asset!,
                    errorBuilder: (_, __, ___) => fallback,
                  )
                : fallback,
          ),
          const SizedBox(height: 6),
          Text(
            symptom.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolkitItem {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool soon;
  const _ToolkitItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onTap,
    this.soon = false,
  });
}

class _ToolkitCard extends StatefulWidget {
  final _ToolkitItem item;
  const _ToolkitCard({required this.item});

  @override
  State<_ToolkitCard> createState() => _ToolkitCardState();
}

class _ToolkitCardState extends State<_ToolkitCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: item.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _iconBadge(item.icon, item.color, 40),
                  const Spacer(),
                  if (item.soon)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Soon',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: item.color.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: item.color,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: BloomColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  item.description,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.35,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
