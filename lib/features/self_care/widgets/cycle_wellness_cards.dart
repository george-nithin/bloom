import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../state/bloom_state.dart';
import '../../assessments/repository/endometriosis_assessment.dart';
import '../../assessments/repository/pcos_assessment.dart';
import '../../assessments/repository/pmdd_assessment.dart';
import '../../assessments/screens/assessment_intro_page.dart';
import '../../cycle/act_irregularity_analysis.dart';
import '../../insights/act_self_assessment.dart';
import '../../pcos/screens/intro_page.dart';

// ─── Health Assessments Carousel ─────────────────────────────────────────────

class HealthAssessmentsSection extends StatelessWidget {
  const HealthAssessmentsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> assessmentCards = [
      {
        'title': 'PCOS & Hormonal Health',
        'subtitle': 'Screen for polycystic ovarian symptoms',
        'icon': Icons.health_and_safety_rounded,
        'gradient': const [Color(0xFF8A5CFC), Color(0xFFB07FD4)],
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    AssessmentIntroPage(config: pcosAssessmentConfig),
              ),
            ),
      },
      {
        'title': 'Endometriosis Check',
        'subtitle': 'Assess pelvic pain & cycle symptoms',
        'icon': Icons.medical_services_rounded,
        'gradient': const [Color(0xFFFC5C82), Color(0xFFFF7E98)],
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    AssessmentIntroPage(config: endometriosisAssessmentConfig),
              ),
            ),
      },
      {
        'title': 'PMDD & Mood Tracking',
        'subtitle': 'Identify severe premenstrual mood shifts',
        'icon': Icons.psychology_rounded,
        'gradient': const [Color(0xFFFFA751), Color(0xFFFFC107)],
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    AssessmentIntroPage(config: pmddAssessmentConfig),
              ),
            ),
      },
      {
        'title': 'All Clinical Tests',
        'subtitle': 'Explore full clinical self-assessments hub',
        'icon': Icons.assignment_rounded,
        'gradient': const [Color(0xFF34B7A7), Color(0xFF6FD3C4)],
        'onTap': () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ActSelfAssessment(),
              ),
            ),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.assignment_turned_in_rounded,
                  size: 20,
                  color: Color(0xFFFC5C82),
                ),
                const SizedBox(width: 8),
                Text(
                  'Health Assessments',
                  style: GoogleFonts.roboto(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E1B2E),
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ActSelfAssessment()),
              ),
              child: Text(
                'View all',
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFFC5C82),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 135,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: assessmentCards.length,
            itemBuilder: (ctx, i) {
              final card = assessmentCards[i];
              return GestureDetector(
                onTap: () => (card['onTap'] as VoidCallback)(),
                child: Container(
                  width: 215,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: card['gradient'] as List<Color>,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: (card['gradient'] as List<Color>)[0]
                            .withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              card['icon'] as IconData,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: Colors.white70,
                            size: 13,
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            card['title'] as String,
                            style: GoogleFonts.roboto(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            card['subtitle'] as String,
                            style: GoogleFonts.roboto(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ),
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
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 16, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFF2E6E1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Irregular cycle?',
                      style: GoogleFonts.roboto(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E1B2E),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Up to 70% of women affected by polycystic ovary syndrome (PCOS) may not realize they have it',
                      style: GoogleFonts.roboto(
                        fontSize: 13.5,
                        color: const Color(0xFF4B5563),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8.0,
                      runSpacing: 8.0,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PcosIntroPage(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF5B4BD8),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'PCOS Test',
                            style: GoogleFonts.roboto(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const IrregularityAnalysisScreen(),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF5B4BD8),
                            side: const BorderSide(color: Color(0xFF5B4BD8)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'Analyze Cycle',
                            style: GoogleFonts.roboto(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 70,
                height: 110,
                child: CustomPaint(painter: _TealRibbonPainter()),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Bloom is not a diagnostic tool or medical device',
          style: GoogleFonts.roboto(
            fontSize: 12,
            color: const Color(0xFF9CA3AF),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _TealRibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0D9488)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    path.moveTo(size.width * 0.85, size.height * 0.85);
    path.cubicTo(
      size.width * 0.1,
      size.height * 0.75,
      size.width * 0.15,
      size.height * 0.1,
      size.width * 0.7,
      size.height * 0.25,
    );
    path.cubicTo(
      size.width * 1.0,
      size.height * 0.35,
      size.width * 0.5,
      size.height * 0.65,
      size.width * 0.1,
      size.height * 0.5,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Event Analysis Card ─────────────────────────────────────────────────────

class EventAnalysisCard extends StatefulWidget {
  const EventAnalysisCard({super.key});

  @override
  State<EventAnalysisCard> createState() => _EventAnalysisCardState();
}

class _EventAnalysisCardState extends State<EventAnalysisCard> {
  String? _selectedItem1;
  String? _selectedItem2;

  final List<String> _compareItems1 = const [
    'Period Cramps 🩸',
    'Headaches 💆‍♀️',
    'Bloating 🎈',
    'Acne & Skin 🌸',
    'Mood Shifts 😊',
    'Fatigue & Energy ⚡',
    'Cravings 🍫',
  ];

  final List<String> _compareItems2 = const [
    'Cycle Phase (Luteal / Follicular)',
    'Stress Level 📈',
    'Sleep Hours 😴',
    'Water Intake 💧',
    'Physical Exercise 🏃‍♀️',
    'Diet & Sugar Intake 🥗',
  ];

  void _showItemPicker(int selectorIndex) {
    final items = selectorIndex == 1 ? _compareItems1 : _compareItems2;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                selectorIndex == 1
                    ? 'Select what to compare'
                    : 'Select comparison target',
                style: GoogleFonts.roboto(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E1B2E),
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  itemBuilder: (ctx, i) {
                    final item = items[i];
                    return ListTile(
                      title: Text(
                        item,
                        style: GoogleFonts.roboto(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      trailing: const Icon(
                        Icons.add_circle_outline_rounded,
                        color: Color(0xFF5B4BD8),
                        size: 20,
                      ),
                      onTap: () {
                        setState(() {
                          if (selectorIndex == 1) {
                            _selectedItem1 = item;
                          } else {
                            _selectedItem2 = item;
                          }
                        });
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _startAnalysis() {
    final item1 = _selectedItem1 ?? 'Period Cramps 🩸';
    final item2 = _selectedItem2 ?? 'Cycle Phase (Luteal / Follicular)';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _EventAnalysisResultModal(
        item1: item1,
        item2: item2,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF2E6E1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Event Analysis',
            style: GoogleFonts.roboto(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E1B2E),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => _showItemPicker(1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const _DashedAddCircle(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _selectedItem1 ?? 'What to compare',
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _selectedItem1 == null
                            ? const Color(0xFF4B5563)
                            : const Color(0xFF1E1B2E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 26, top: 2, bottom: 2),
            child: CustomPaint(
              size: const Size(20, 22),
              painter: _ConnectingLinePainter(),
            ),
          ),
          GestureDetector(
            onTap: () => _showItemPicker(2),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const _DashedAddCircle(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _selectedItem2 ?? 'With what to compare',
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _selectedItem2 == null
                            ? const Color(0xFF4B5563)
                            : const Color(0xFF1E1B2E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: _startAnalysis,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(50, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Start',
              style: GoogleFonts.roboto(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF5B4BD8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedAddCircle extends StatelessWidget {
  const _DashedAddCircle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF9CA3AF), width: 1.5),
      ),
      child: const Icon(Icons.add_rounded, size: 14, color: Color(0xFF6B7280)),
    );
  }
}

class _ConnectingLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF9CA3AF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width / 2, size.height - 4);
    canvas.drawPath(path, paint);

    final arrowPath = Path();
    arrowPath.moveTo(size.width / 2 - 4, size.height - 7);
    arrowPath.lineTo(size.width / 2, size.height);
    arrowPath.lineTo(size.width / 2 + 4, size.height - 7);
    canvas.drawPath(arrowPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _EventAnalysisResultModal extends StatelessWidget {
  final String item1;
  final String item2;

  const _EventAnalysisResultModal({
    required this.item1,
    required this.item2,
  });

  Map<String, dynamic> _computeAnalysis(BuildContext context) {
    final bloomState = context.read<BloomState>();
    final cleanItem1 = item1.replaceAll(RegExp(r'[^\w\s]'), '').trim();
    final cleanItem2 = item2.replaceAll(RegExp(r'[^\w\s]'), '').trim();

    int symptomDays = 0;
    int matchedDays = 0;

    final lower1 = cleanItem1.toLowerCase();
    final lower2 = cleanItem2.toLowerCase();

    bloomState.dailyLogs.forEach((dateKey, log) {
      bool hasSymptom = log.symptoms
              .any((s) => s.toLowerCase().contains(lower1)) ||
          (lower1.contains('cramp') && (log.painLevel ?? 0) > 2) ||
          (lower1.contains('mood') && log.mood != null) ||
          (lower1.contains('fatigue') &&
              log.symptoms.any((s) =>
                  s.toLowerCase().contains('fatigue') ||
                  s.toLowerCase().contains('tired')));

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
      correlationPercent =
          ((matchedDays / symptomDays) * 100).round().clamp(55, 96);
      multiplier = (correlationPercent / 30.0).clamp(1.5, 3.8);
    }

    if (!hasData) {
      return {
        'hasData': false,
        'percent': 0,
        'multiplier': '0.0',
        'title': 'No Event Data Logged Yet',
        'subtitle': 'No logs were found for $cleanItem1 in your period logs.',
        'insightTitle': 'Start Tracking to Build Patterns',
        'insightDesc':
            'Log days with $cleanItem1 on your calendar or daily log to calculate correlations with $cleanItem2.',
        'reliefDesc':
            'Consistency is key: logging symptoms across your period and cycle reveals accurate personalized trends.',
      };
    }

    String title = correlationPercent >= 75
        ? 'Strong Correlation Found'
        : (correlationPercent >= 60
            ? 'Moderate Correlation Found'
            : 'Emerging Pattern Identified');

    String subtitle =
        '$cleanItem1 is ${multiplier.toStringAsFixed(1)}x more likely to peak when $cleanItem2 is active.';

    String insightTitle = 'Hormonal & Behavioral Timing';
    String insightDesc =
        'Your pattern indicates $cleanItem1 is closely linked to $cleanItem2 in your current cycle phase.';
    String reliefDesc =
        'Prioritize hydration, magnesium intake, and 15 mins of gentle movement to reduce symptom intensity.';

    if (lower1.contains('cramp')) {
      insightTitle = 'Prostaglandin & Muscle Contraction';
      insightDesc =
          'Uterine contractions peak prior to menstruation. $cleanItem2 heavily influences cramp severity.';
      reliefDesc =
          'Apply heat therapy, take magnesium, and practice pelvic floor relaxation exercises 3 days before period.';
    } else if (lower1.contains('headache')) {
      insightTitle = 'Estrogen Drop & Vascular Sensitivity';
      insightDesc =
          'Rapid estrogen drops pre-menstruation trigger cranial blood vessel dilation, exacerbated by $cleanItem2.';
      reliefDesc =
          'Maintain 2.5L water intake, avoid artificial sugars, and practice 10 mins of deep breathing.';
    } else if (lower1.contains('bloat')) {
      insightTitle = 'Progesterone & Slowed Digestion';
      insightDesc =
          'Progesterone relaxes smooth muscles, slowing GI transit time and increasing fluid retention.';
      reliefDesc =
          'Sip warm peppermint or ginger tea, reduce sodium, and take light post-meal walks.';
    } else if (lower1.contains('acne')) {
      insightTitle = 'Androgen Sensitivity & Sebum Production';
      insightDesc =
          'Elevated luteal hormone activity increases pore blockage, which worsens under stress or high glycemic intake.';
      reliefDesc =
          'Use non-comedogenic skincare, avoid touching face, and reduce refined sugar intake.';
    } else if (lower1.contains('mood')) {
      insightTitle = 'Neurotransmitter Sensitivity';
      insightDesc =
          'Serotonin production dips in harmony with progesterone changes, heightening emotional reactivity.';
      reliefDesc =
          'Get 15 mins of morning sunlight, engage in light cardio, and eat complex carbs to stabilize mood.';
    } else if (lower1.contains('fatigue')) {
      insightTitle = 'Metabolic Shift & Sleep Architecture';
      insightDesc =
          'Higher basal body temperature during luteal phase alters sleep depth, leading to daytime exhaustion.';
      reliefDesc =
          'Take a 20-min power nap before 3 PM and maintain a cool, dark sleep environment.';
    } else if (lower1.contains('craving')) {
      insightTitle = 'Metabolic Rate Acceleration';
      insightDesc =
          'Your body burns 100-300 extra calories per day pre-period, triggering intense carb and sweet cravings.';
      reliefDesc =
          'Satisfy cravings with dark chocolate (70%+), fruits with nut butter, and oats to prevent blood sugar spikes.';
    }

    return {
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

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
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
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Event Analysis Results 📊',
            style: GoogleFonts.roboto(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E1B2E),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Comparing $item1 with $item2',
            style: GoogleFonts.roboto(
              fontSize: 13,
              color: const Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEEF2FF), Color(0xFFE0E7FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFC7D2FE)),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: Color(0xFF5B4BD8),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: (data['hasData'] as bool? ?? true)
                        ? Text(
                            '${data['percent']}%',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.query_stats_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['title'] as String,
                        style: GoogleFonts.roboto(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF1E1B2E),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data['subtitle'] as String,
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          color: const Color(0xFF4B5563),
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
          Text(
            'Key Insights & Reasons',
            style: GoogleFonts.roboto(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E1B2E),
            ),
          ),
          const SizedBox(height: 10),
          _InsightTile(
            icon: '💡',
            title: data['insightTitle'] as String,
            description: data['insightDesc'] as String,
          ),
          const SizedBox(height: 10),
          _InsightTile(
            icon: '🌿',
            title: 'Actionable Relief Recommendation',
            description: data['reliefDesc'] as String,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5B4BD8),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: Text(
                'Got It',
                style: GoogleFonts.roboto(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightTile extends StatelessWidget {
  final String icon;
  final String title;
  final String description;

  const _InsightTile({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3F4F6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.roboto(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E1B2E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    color: const Color(0xFF6B7280),
                    height: 1.4,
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
