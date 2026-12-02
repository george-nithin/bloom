import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';

import '../../state/bloom_state.dart';
import '../assessments/screens/assessment_intro_page.dart';
import '../assessments/repository/pcos_assessment.dart';
import '../assessments/repository/pcod_assessment.dart';
import '../assessments/repository/endometriosis_assessment.dart';
import '../assessments/repository/pmdd_assessment.dart';
import '../assessments/repository/thyroid_assessment.dart';
import '../assessments/repository/pelvic_floor_assessment.dart';

class AssessmentData {
  final String title;
  final String subtitle;
  final String emoji;
  final IconData icon;
  final Color accent;
  final void Function(BuildContext) onTap;
  final String? lastResult;
  final DateTime? lastTaken;

  AssessmentData({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.lastResult,
    this.lastTaken,
  });
}

class ActSelfAssessment extends StatelessWidget {
  const ActSelfAssessment({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.read<BloomState>();

    String? lastResult(String id) {
      final hist = state.assessmentHistory[id];
      if (hist == null || hist.isEmpty) return null;
      return hist.last.summary;
    }

    DateTime? lastTaken(String id) {
      final hist = state.assessmentHistory[id];
      if (hist == null || hist.isEmpty) return null;
      return hist.last.completedAt;
    }

    final featuredTests = [
      AssessmentData(
        title: "PCOD",
        subtitle: "Polycystic Ovarian Disease",
        emoji: "🌙",
        icon: Icons.shield_moon_rounded,
        accent: const Color(0xFF64B5F6),
        lastResult: lastResult('pcod_assessment'),
        lastTaken: lastTaken('pcod_assessment'),
        onTap: (ctx) => Navigator.push(ctx, MaterialPageRoute(
            builder: (_) => AssessmentIntroPage(config: pcodAssessmentConfig))),
      ),
      AssessmentData(
        title: "PCOS",
        subtitle: "Polycystic Ovary Syndrome",
        emoji: "⭕",
        icon: Icons.shield_moon_rounded,
        accent: const Color(0xFF9575CD),
        lastResult: lastResult('pcos_risk_assessment'),
        lastTaken: lastTaken('pcos_risk_assessment'),
        onTap: (ctx) => Navigator.push(ctx, MaterialPageRoute(
            builder: (_) => AssessmentIntroPage(config: pcosAssessmentConfig))),
      ),
      AssessmentData(
        title: "Endometriosis",
        subtitle: "Endometrial tissue growth",
        emoji: "🔴",
        icon: Icons.shield_rounded,
        accent: const Color(0xFFFC5C82),
        lastResult: lastResult('endometriosis_risk_assessment'),
        lastTaken: lastTaken('endometriosis_risk_assessment'),
        onTap: (ctx) => Navigator.push(ctx, MaterialPageRoute(
            builder: (_) => AssessmentIntroPage(config: endometriosisAssessmentConfig))),
      ),
      AssessmentData(
        title: "PMDD",
        subtitle: "Premenstrual Dysphoric Disorder",
        emoji: "🌊",
        icon: Icons.shield_outlined,
        accent: const Color(0xFFFFA751),
        lastResult: lastResult('pmdd_risk_assessment'),
        lastTaken: lastTaken('pmdd_risk_assessment'),
        onTap: (ctx) => Navigator.push(ctx, MaterialPageRoute(
            builder: (_) => AssessmentIntroPage(config: pmddAssessmentConfig))),
      ),
    ];

    final additionalTests = [
      AssessmentData(
        title: "Thyroid Risk",
        subtitle: "Assess potential thyroid imbalances that can affect your cycle, energy, and weight",
        emoji: "🦋",
        icon: Icons.monitor_weight_outlined,
        accent: const Color(0xFF4DBDB5),
        lastResult: lastResult('thyroid_risk_assessment'),
        lastTaken: lastTaken('thyroid_risk_assessment'),
        onTap: (ctx) => Navigator.push(ctx, MaterialPageRoute(
            builder: (_) => AssessmentIntroPage(config: thyroidAssessmentConfig))),
      ),
      AssessmentData(
        title: "Pelvic Floor Health",
        subtitle: "Evaluate your pelvic floor strength and identify weakness or tension patterns",
        emoji: "💪",
        icon: Icons.accessibility_new_rounded,
        accent: const Color(0xFFE57373),
        lastResult: lastResult('pelvic_floor_assessment'),
        lastTaken: lastTaken('pelvic_floor_assessment'),
        onTap: (ctx) => Navigator.push(ctx, MaterialPageRoute(
            builder: (_) => AssessmentIntroPage(config: pelvicFloorAssessmentConfig))),
      ),
    ];

    final bool hasTakenAny =
        featuredTests.any((t) => t.lastTaken != null) ||
        additionalTests.any((t) => t.lastTaken != null);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF8F5),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2D1B14)),
        title: Text(
          "Self Assessments",
          style: GoogleFonts.roboto(
            color: const Color(0xFF2D1B14),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            // Radar chart
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(children: [
                  Text(
                    "Health Insights Radar",
                    style: GoogleFonts.roboto(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Complete assessments to see your profile",
                    style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFFA89B94)),
                  ),
                  const SizedBox(height: 24),
                  if (hasTakenAny)
                    SizedBox(
                      height: 240,
                      child: RadarChart(RadarChartData(
                        dataSets: [
                          RadarDataSet(
                            fillColor: const Color(0xFF6B8AFF).withValues(alpha: 0.4),
                            borderColor: const Color(0xFF6B8AFF),
                            entryRadius: 4,
                            dataEntries: const [
                              RadarEntry(value: 50),
                              RadarEntry(value: 60),
                              RadarEntry(value: 85),
                              RadarEntry(value: 55),
                              RadarEntry(value: 65),
                            ],
                          ),
                        ],
                        radarBackgroundColor: Colors.transparent,
                        borderData: FlBorderData(show: false),
                        radarBorderData: const BorderSide(color: Colors.transparent),
                        tickBorderData: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
                        gridBorderData: BorderSide(color: Colors.grey.withValues(alpha: 0.3), width: 1),
                        tickCount: 3,
                        ticksTextStyle: const TextStyle(color: Colors.transparent),
                        getTitle: (index, angle) {
                          const titles = ["Cycles", "Pain", "Hormones", "Mood", "Weight"];
                          return RadarChartTitle(text: titles[index], angle: angle);
                        },
                      )),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 36.0),
                      child: Column(children: [
                        const Text("🧬", style: TextStyle(fontSize: 40)),
                        const SizedBox(height: 12),
                        Text(
                          "Take an assessment below\nto unlock your health radar",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.roboto(
                            fontSize: 14,
                            color: const Color(0xFFA89B94),
                            height: 1.5,
                          ),
                        ),
                      ]),
                    ),
                ]),
              ),
            ),

            const SizedBox(height: 32),

            // CHECK YOURSELF
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                "CHECK YOURSELF",
                style: GoogleFonts.roboto(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: const Color(0xFFA89B94),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 130,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                clipBehavior: Clip.none,
                itemCount: featuredTests.length,
                itemBuilder: (ctx, i) => _CheckCard(data: featuredTests[i]),
              ),
            ),

            const SizedBox(height: 32),

            // ADDITIONAL ASSESSMENTS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                "ADDITIONAL ASSESSMENTS",
                style: GoogleFonts.roboto(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: const Color(0xFFA89B94),
                ),
              ),
            ),
            const SizedBox(height: 10),
            ...additionalTests.map((t) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: _AssessmentListTile(data: t),
            )),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _CheckCard extends StatelessWidget {
  final AssessmentData data;
  const _CheckCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final taken = data.lastTaken != null;
    return GestureDetector(
      onTap: () => data.onTap(context),
      child: Container(
        width: 112,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [data.accent, data.accent.withValues(alpha: 0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: data.accent.withValues(alpha: 0.35),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(children: [
          Positioned(
            right: -8,
            bottom: -8,
            child: Text(data.emoji, style: TextStyle(fontSize: 52, color: Colors.white.withValues(alpha: 0.18))),
          ),
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(data.emoji, style: const TextStyle(fontSize: 18)),
                ),
                const Spacer(),
                Text(
                  data.title,
                  style: GoogleFonts.roboto(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                if (taken) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      data.lastResult ?? '',
                      style: GoogleFonts.roboto(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _AssessmentListTile extends StatelessWidget {
  final AssessmentData data;
  const _AssessmentListTile({required this.data});

  String _formatDate(DateTime d) => "${d.day}/${d.month}/${d.year}";

  @override
  Widget build(BuildContext context) {
    final taken = data.lastResult != null;
    return GestureDetector(
      onTap: () => data.onTap(context),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF2E9E6)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [data.accent.withValues(alpha: 0.15), data.accent.withValues(alpha: 0.05)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(child: Text(data.emoji, style: const TextStyle(fontSize: 26))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: GoogleFonts.roboto(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    data.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(fontSize: 12, color: const Color(0xFFA89B94), height: 1.4),
                  ),
                  if (taken) ...[
                    const SizedBox(height: 6),
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: data.accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          data.lastResult ?? '',
                          style: GoogleFonts.roboto(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: data.accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatDate(data.lastTaken!),
                        style: GoogleFonts.roboto(fontSize: 11, color: const Color(0xFFC4B8B3)),
                      ),
                    ]),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: taken ? Colors.white : data.accent,
                borderRadius: BorderRadius.circular(12),
                border: taken ? Border.all(color: data.accent.withValues(alpha: 0.4)) : null,
                boxShadow: taken
                    ? null
                    : [BoxShadow(color: data.accent.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: Text(
                taken ? "Retake" : "Start",
                style: GoogleFonts.roboto(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: taken ? data.accent : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
