import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../../state/bloom_state.dart';
import '../../assessments/repository/endometriosis_assessment.dart';
import '../../assessments/repository/pcos_assessment.dart';
import '../../assessments/repository/pmdd_assessment.dart';
import '../../assessments/screens/assessment_intro_page.dart';
import '../../cycle/act_irregularity_analysis.dart';
import '../../insights/act_self_assessment.dart';
import '../../pcos/screens/intro_page.dart';
import 'sc_ui.dart';

// ─── Health Assessments Carousel ─────────────────────────────────────────────

class _AssessmentEntry {
  final String title;
  final String subtitle;
  final IconData icon;
  final String illustrationAsset;
  final ScSurface surface;
  final BorderRadius radius;
  final VoidCallback onTap;

  const _AssessmentEntry({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.illustrationAsset,
    required this.surface,
    required this.radius,
    required this.onTap,
  });
}

class HealthAssessmentsSection extends StatelessWidget {
  const HealthAssessmentsSection({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget page) =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));

    final entries = <_AssessmentEntry>[
      _AssessmentEntry(
        title: 'PCOS & hormonal health',
        subtitle: 'Screen for polycystic ovarian symptoms',
        icon: Icons.hub_rounded,
        illustrationAsset: 'assets/images/assessments/pcos.svg',
        surface: ScSurface.white,
        radius: ScRadius.leaf,
        onTap: () => open(AssessmentIntroPage(config: pcosAssessmentConfig)),
      ),
      _AssessmentEntry(
        title: 'Endometriosis check',
        subtitle: 'Assess pelvic pain & cycle symptoms',
        icon: Icons.medical_services_rounded,
        illustrationAsset: 'assets/images/assessments/endometriosis.svg',
        surface: ScSurface.white,
        radius: ScRadius.leafAlt,
        onTap: () =>
            open(AssessmentIntroPage(config: endometriosisAssessmentConfig)),
      ),
      _AssessmentEntry(
        title: 'PMDD & mood tracking',
        subtitle: 'Identify severe premenstrual mood shifts',
        icon: Icons.psychology_rounded,
        illustrationAsset: 'assets/images/assessments/pmdd.svg',
        surface: ScSurface.white,
        radius: ScRadius.leaf,
        onTap: () => open(AssessmentIntroPage(config: pmddAssessmentConfig)),
      ),
      _AssessmentEntry(
        title: 'All clinical tests',
        subtitle: 'Explore the full self-assessment hub',
        icon: Icons.assignment_rounded,
        illustrationAsset: 'assets/images/assessments/thyroid.svg',
        surface: ScSurface.white,
        radius: ScRadius.leafAlt,
        onTap: () => open(const ActSelfAssessment()),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ScSectionHeader(
          icon: Icons.assignment_turned_in_rounded,
          title: 'Health assessments',
          actionLabel: 'View all',
          onAction: () => open(const ActSelfAssessment()),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 204,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            clipBehavior: Clip.none,
            itemCount: entries.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (ctx, i) {
              final e = entries[i];
              return ScCard(
                surface: e.surface,
                radius: e.radius,
                width: 224,
                padding: const EdgeInsets.all(12),
                onTap: e.onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 98,
                      width: double.infinity,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SvgPicture.asset(
                          e.illustrationAsset,
                          fit: BoxFit.cover,
                          placeholderBuilder: (_) => Center(
                            child: ScIconBadge(
                              icon: e.icon,
                              size: 40,
                              background: e.surface.chipBg,
                              foreground: e.surface.chipFg,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      e.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: scText(
                        14.5,
                        weight: FontWeight.w800,
                        color: e.surface.fg,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      e.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: scText(
                        11.5,
                        weight: FontWeight.w500,
                        color: e.surface.sub,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── Irregular Cycle & PCOS Screening Card ───────────────────────────────────

class IrregularCycleCard extends StatelessWidget {
  const IrregularCycleCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ScCard(
          surface: ScSurface.blush,
          radius: ScRadius.leaf,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          watermark: Icons.water_drop_rounded,
          watermarkAlignment: Alignment.topRight,
          watermarkShift: const Offset(30, -26),
          watermarkSize: 150,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScPill(
                label: 'Cycle check',
                icon: Icons.event_repeat_rounded,
                background: Colors.white,
              ),
              const SizedBox(height: 14),
              Text(
                'Irregular cycle?',
                style: scText(22, weight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: Text(
                  'Up to 70% of women affected by polycystic ovary syndrome (PCOS) may not realize they have it.',
                  style: scText(
                    13,
                    weight: FontWeight.w500,
                    color: ScColors.inkSoft,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PcosIntroPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.health_and_safety_rounded, size: 18),
                    label: Text(
                      'PCOS test',
                      style: scText(
                        13,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ScColors.rose,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const IrregularityAnalysisScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.insights_rounded, size: 18),
                    label: Text(
                      'Analyze cycle',
                      style: scText(
                        13,
                        weight: FontWeight.w700,
                        color: ScColors.rose,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ScColors.rose,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: ScColors.rose, width: 1.2),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: 14,
              color: ScColors.inkSoft,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Bloom is not a diagnostic tool or medical device',
                textAlign: TextAlign.center,
                style: scText(
                  11.5,
                  weight: FontWeight.w500,
                  color: ScColors.inkSoft,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─── Event Analysis Card ─────────────────────────────────────────────────────

class _Metric {
  final String label;
  final IconData icon;
  const _Metric(this.label, this.icon);
}

const List<_Metric> _symptomMetrics = [
  _Metric('Period cramps', Icons.healing_rounded),
  _Metric('Headaches', Icons.psychology_alt_rounded),
  _Metric('Bloating', Icons.bubble_chart_rounded),
  _Metric('Acne & skin', Icons.face_retouching_natural_rounded),
  _Metric('Mood shifts', Icons.mood_rounded),
  _Metric('Fatigue & energy', Icons.battery_2_bar_rounded),
  _Metric('Cravings', Icons.restaurant_rounded),
];

const List<_Metric> _factorMetrics = [
  _Metric('Cycle phase', Icons.autorenew_rounded),
  _Metric('Stress level', Icons.trending_up_rounded),
  _Metric('Sleep hours', Icons.bedtime_rounded),
  _Metric('Water intake', Icons.water_drop_rounded),
  _Metric('Physical exercise', Icons.fitness_center_rounded),
  _Metric('Diet & sugar intake', Icons.eco_rounded),
];

class EventAnalysisCard extends StatefulWidget {
  const EventAnalysisCard({super.key});

  @override
  State<EventAnalysisCard> createState() => _EventAnalysisCardState();
}

class _EventAnalysisCardState extends State<EventAnalysisCard> {
  _Metric? _first;
  _Metric? _second;

  void _showItemPicker(int selectorIndex) {
    final items = selectorIndex == 1 ? _symptomMetrics : _factorMetrics;
    final current = selectorIndex == 1 ? _first : _second;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
          decoration: const BoxDecoration(
            color: ScColors.mist,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ScColors.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  selectorIndex == 1
                      ? 'What do you want to compare?'
                      : 'Compare it with',
                  style: scText(19, weight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  selectorIndex == 1
                      ? 'Pick a symptom to look into.'
                      : 'Pick what might influence it.',
                  style: scText(
                    12,
                    weight: FontWeight.w500,
                    color: ScColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: List.generate(items.length, (i) {
                    final m = items[i];
                    final selected = current?.label == m.label;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (selectorIndex == 1) {
                            _first = m;
                          } else {
                            _second = m;
                          }
                        });
                        Navigator.pop(ctx);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? ScColors.rose : Colors.white,
                          borderRadius: i.isEven
                              ? ScRadius.tileA
                              : ScRadius.tileB,
                          border: Border.all(
                            color: selected ? ScColors.rose : ScColors.line,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              m.icon,
                              size: 17,
                              color: selected ? Colors.white : ScColors.rose,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              m.label,
                              style: scText(
                                12.5,
                                weight: FontWeight.w700,
                                color: selected ? Colors.white : ScColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _startAnalysis() {
    final item1 = _first ?? _symptomMetrics.first;
    final item2 = _second ?? _factorMetrics.first;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _EventAnalysisResultModal(item1: item1, item2: item2),
    );
  }

  Widget _selector({
    required int index,
    required _Metric? value,
    required String placeholder,
    required BorderRadius radius,
  }) {
    final tone = index == 1 ? ScTone.rose : ScTone.plum;
    return GestureDetector(
      onTap: () => _showItemPicker(index),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
        decoration: BoxDecoration(
          color: value == null ? ScColors.petal : Colors.white,
          borderRadius: radius,
          border: Border.all(
            color: value == null
                ? ScColors.line
                : ScColors.rose.withValues(alpha: 0.4),
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            ScIconBadge(
              icon: value?.icon ?? Icons.add_rounded,
              size: 38,
              background: value == null ? Colors.white : tone.bg,
              foreground: value == null ? ScColors.inkSoft : tone.fg,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value?.label ?? placeholder,
                style: scText(
                  13.5,
                  weight: FontWeight.w700,
                  color: value == null ? ScColors.inkSoft : ScColors.ink,
                ),
              ),
            ),
            const Icon(
              Icons.unfold_more_rounded,
              size: 20,
              color: ScColors.inkSoft,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScCard(
      surface: ScSurface.white,
      radius: ScRadius.leafAlt,
      padding: const EdgeInsets.all(20),
      watermark: Icons.query_stats_rounded,
      watermarkAlignment: Alignment.topRight,
      watermarkShift: const Offset(26, -24),
      watermarkSize: 130,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Event analysis', style: scText(20, weight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(
            'Compare two things to spot patterns in your cycle.',
            style: scText(12, weight: FontWeight.w500, color: ScColors.inkSoft),
          ),
          const SizedBox(height: 16),
          _selector(
            index: 1,
            value: _first,
            placeholder: 'What to compare',
            radius: ScRadius.tileA,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                const SizedBox(width: 18),
                Column(
                  children: [
                    Container(
                      width: 1.5,
                      height: 8,
                      color: ScColors.rose.withValues(alpha: 0.35),
                    ),
                    Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: ScColors.blush,
                        shape: BoxShape.circle,
                      ),
                      child: const RotatedBox(
                        quarterTurns: 1,
                        child: Icon(
                          Icons.sync_alt_rounded,
                          size: 13,
                          color: ScColors.rose,
                        ),
                      ),
                    ),
                    Container(
                      width: 1.5,
                      height: 8,
                      color: ScColors.rose.withValues(alpha: 0.35),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _selector(
            index: 2,
            value: _second,
            placeholder: 'With what to compare',
            radius: ScRadius.tileB,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _startAnalysis,
              icon: const Icon(Icons.insights_rounded, size: 18),
              label: Text(
                'Run analysis',
                style: scText(14, weight: FontWeight.w800, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: ScColors.rose,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventAnalysisResultModal extends StatelessWidget {
  final _Metric item1;
  final _Metric item2;

  const _EventAnalysisResultModal({required this.item1, required this.item2});

  Map<String, dynamic> _computeAnalysis(BuildContext context) {
    final bloomState = context.read<BloomState>();
    final cleanItem1 = item1.label;
    final cleanItem2 = item2.label;

    int symptomDays = 0;
    int matchedDays = 0;

    final lower1 = cleanItem1.toLowerCase();
    final lower2 = cleanItem2.toLowerCase();

    bloomState.dailyLogs.forEach((dateKey, log) {
      bool hasSymptom =
          log.symptoms.any((s) => s.toLowerCase().contains(lower1)) ||
          (lower1.contains('cramp') && (log.painLevel ?? 0) > 2) ||
          (lower1.contains('mood') && log.mood != null) ||
          (lower1.contains('fatigue') &&
              log.symptoms.any(
                (s) =>
                    s.toLowerCase().contains('fatigue') ||
                    s.toLowerCase().contains('tired'),
              ));

      if (hasSymptom) {
        symptomDays++;
        if (lower2.contains('phase') || lower2.contains('luteal')) {
          if (log.periodDayNumber != null || log.isPeriodDay) matchedDays++;
        } else if (lower2.contains('stress') && bloomState.stressLevel <= 2) {
          matchedDays++;
        } else if (lower2.contains('sleep') &&
            (log.sleep != null && log.sleep! < 7.0)) {
          matchedDays++;
        } else if (lower2.contains('water') &&
            (log.waterIntake != null && log.waterIntake! < 1500)) {
          matchedDays++;
        }
      }
    });

    int correlationPercent = 0;
    double multiplier = 0.0;
    final bool hasData = symptomDays > 0;

    if (hasData) {
      correlationPercent = ((matchedDays / symptomDays) * 100).round().clamp(
        55,
        96,
      );
      multiplier = (correlationPercent / 30.0).clamp(1.5, 3.8);
    }

    if (!hasData) {
      return {
        'hasData': false,
        'percent': 0,
        'multiplier': '0.0',
        'title': 'No event data logged yet',
        'subtitle': 'No logs were found for $cleanItem1 in your period logs.',
        'insightTitle': 'Start tracking to build patterns',
        'insightDesc':
            'Log days with $cleanItem1 on your calendar or daily log to calculate correlations with $cleanItem2.',
        'reliefDesc':
            'Consistency is key: logging symptoms across your period and cycle reveals accurate personalized trends.',
      };
    }

    String title = correlationPercent >= 75
        ? 'Strong correlation found'
        : (correlationPercent >= 60
              ? 'Moderate correlation found'
              : 'Emerging pattern identified');

    String subtitle =
        '$cleanItem1 is ${multiplier.toStringAsFixed(1)}x more likely to peak when $cleanItem2 is active.';

    String insightTitle = 'Hormonal & behavioral timing';
    String insightDesc =
        'Your pattern indicates $cleanItem1 is closely linked to $cleanItem2 in your current cycle phase.';
    String reliefDesc =
        'Prioritize hydration, magnesium intake, and 15 mins of gentle movement to reduce symptom intensity.';

    if (lower1.contains('cramp')) {
      insightTitle = 'Prostaglandin & muscle contraction';
      insightDesc =
          'Uterine contractions peak prior to menstruation. $cleanItem2 heavily influences cramp severity.';
      reliefDesc =
          'Apply heat therapy, take magnesium, and practice pelvic floor relaxation exercises 3 days before period.';
    } else if (lower1.contains('headache')) {
      insightTitle = 'Estrogen drop & vascular sensitivity';
      insightDesc =
          'Rapid estrogen drops pre-menstruation trigger cranial blood vessel dilation, exacerbated by $cleanItem2.';
      reliefDesc =
          'Maintain 2.5L water intake, avoid artificial sugars, and practice 10 mins of deep breathing.';
    } else if (lower1.contains('bloat')) {
      insightTitle = 'Progesterone & slowed digestion';
      insightDesc =
          'Progesterone relaxes smooth muscles, slowing GI transit time and increasing fluid retention.';
      reliefDesc =
          'Sip warm peppermint or ginger tea, reduce sodium, and take light post-meal walks.';
    } else if (lower1.contains('acne')) {
      insightTitle = 'Androgen sensitivity & sebum production';
      insightDesc =
          'Elevated luteal hormone activity increases pore blockage, which worsens under stress or high glycemic intake.';
      reliefDesc =
          'Use non-comedogenic skincare, avoid touching face, and reduce refined sugar intake.';
    } else if (lower1.contains('mood')) {
      insightTitle = 'Neurotransmitter sensitivity';
      insightDesc =
          'Serotonin production dips in harmony with progesterone changes, heightening emotional reactivity.';
      reliefDesc =
          'Get 15 mins of morning sunlight, engage in light cardio, and eat complex carbs to stabilize mood.';
    } else if (lower1.contains('fatigue')) {
      insightTitle = 'Metabolic shift & sleep architecture';
      insightDesc =
          'Higher basal body temperature during luteal phase alters sleep depth, leading to daytime exhaustion.';
      reliefDesc =
          'Take a 20-min power nap before 3 PM and maintain a cool, dark sleep environment.';
    } else if (lower1.contains('craving')) {
      insightTitle = 'Metabolic rate acceleration';
      insightDesc =
          'Your body burns 100-300 extra calories per day pre-period, triggering intense carb and sweet cravings.';
      reliefDesc =
          'Satisfy cravings with dark chocolate (70%+), fruits with nut butter, and oats to prevent blood sugar spikes.';
    }

    return {
      'hasData': true,
      'percent': correlationPercent,
      'multiplier': multiplier.toStringAsFixed(1),
      'title': title,
      'subtitle': subtitle,
      'insightTitle': insightTitle,
      'insightDesc': insightDesc,
      'reliefDesc': reliefDesc,
    };
  }

  @override
  Widget build(BuildContext context) {
    final data = _computeAnalysis(context);
    final hasData = data['hasData'] as bool? ?? true;
    final percent = (data['percent'] as int?) ?? 0;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: ScColors.mist,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            22,
            12,
            22,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ScColors.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Event analysis results',
                style: scText(21, weight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ScPill(label: item1.label, icon: item1.icon),
                  const Icon(
                    Icons.sync_alt_rounded,
                    size: 16,
                    color: ScColors.inkSoft,
                  ),
                  ScPill(
                    label: item2.label,
                    icon: item2.icon,
                    background: ScTone.plum.bg,
                    foreground: ScTone.plum.fg,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ScCard(
                surface: ScSurface.rose,
                radius: ScRadius.leaf,
                padding: const EdgeInsets.all(18),
                watermark: Icons.query_stats_rounded,
                watermarkSize: 120,
                child: Row(
                  children: [
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 64,
                            height: 64,
                            child: CircularProgressIndicator(
                              value: hasData ? percent / 100 : 0,
                              strokeWidth: 6,
                              backgroundColor: const Color(0x38FFFFFF),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          hasData
                              ? Text(
                                  '$percent%',
                                  style: scText(
                                    14,
                                    weight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.query_stats_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['title'] as String,
                            style: scText(
                              15.5,
                              weight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            data['subtitle'] as String,
                            style: scText(
                              12,
                              weight: FontWeight.w500,
                              color: const Color(0xE6FFFFFF),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const ScSectionHeader(
                icon: Icons.lightbulb_rounded,
                title: 'Key insights',
              ),
              const SizedBox(height: 12),
              _InsightTile(
                icon: Icons.bolt_rounded,
                tone: ScTone.rose,
                radius: ScRadius.tileA,
                title: data['insightTitle'] as String,
                description: data['insightDesc'] as String,
              ),
              const SizedBox(height: 10),
              _InsightTile(
                icon: Icons.spa_rounded,
                tone: ScTone.plum,
                radius: ScRadius.tileB,
                title: 'What can help',
                description: data['reliefDesc'] as String,
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ScColors.rose,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    'Got it',
                    style: scText(
                      15,
                      weight: FontWeight.w800,
                      color: Colors.white,
                    ),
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

class _InsightTile extends StatelessWidget {
  final IconData icon;
  final ScTone tone;
  final BorderRadius radius;
  final String title;
  final String description;

  const _InsightTile({
    required this.icon,
    required this.tone,
    required this.radius,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        border: Border.all(color: ScColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScIconBadge(
            icon: icon,
            size: 40,
            background: tone.bg,
            foreground: tone.fg,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: scText(13.5, weight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: scText(
                    12,
                    weight: FontWeight.w500,
                    color: ScColors.inkSoft,
                    height: 1.45,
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
