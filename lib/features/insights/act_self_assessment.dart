import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../assessments/models/assessment_config.dart';
import '../assessments/repository/endometriosis_assessment.dart';
import '../assessments/repository/pcod_assessment.dart';
import '../assessments/repository/pcos_assessment.dart';
import '../assessments/repository/pelvic_floor_assessment.dart';
import '../assessments/repository/pmdd_assessment.dart';
import '../assessments/repository/thyroid_assessment.dart';
import '../assessments/screens/assessment_intro_page.dart';

class _AssessmentOption {
  final String id;
  final String title;
  final String subtitle;
  final String duration;
  final String illustrationAsset;
  final IconData icon;
  final Color accent;
  final Color softTint;
  final AssessmentConfig config;

  const _AssessmentOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.illustrationAsset,
    required this.icon,
    required this.accent,
    required this.softTint,
    required this.config,
  });
}

class ActSelfAssessment extends StatelessWidget {
  const ActSelfAssessment({super.key});

  List<_AssessmentOption> _allOptions() => [
        _AssessmentOption(
          id: 'pcos_risk_assessment',
          title: 'PCOS',
          subtitle: 'Cycle irregularity, hormones & skin',
          duration: pcosAssessmentConfig.estimatedTime,
          illustrationAsset: 'assets/images/assessments/pcos.svg',
          icon: Icons.bubble_chart_rounded,
          accent: const Color(0xFF8C5CF2),
          softTint: const Color(0xFFF3EEFF),
          config: pcosAssessmentConfig,
        ),
        _AssessmentOption(
          id: 'pcod_assessment',
          title: 'PCOD',
          subtitle: 'Ovarian wellness & cycle patterns',
          duration: pcodAssessmentConfig.estimatedTime,
          illustrationAsset: 'assets/images/assessments/pcod.svg',
          icon: Icons.nights_stay_rounded,
          accent: const Color(0xFF4A90D9),
          softTint: const Color(0xFFEDF5FC),
          config: pcodAssessmentConfig,
        ),
        _AssessmentOption(
          id: 'endometriosis_risk_assessment',
          title: 'Endometriosis',
          subtitle: 'Pelvic pain & period symptom check',
          duration: endometriosisAssessmentConfig.estimatedTime,
          illustrationAsset: 'assets/images/assessments/endometriosis.svg',
          icon: Icons.favorite_rounded,
          accent: BloomColors.primary,
          softTint: const Color(0xFFFFEEF4),
          config: endometriosisAssessmentConfig,
        ),
        _AssessmentOption(
          id: 'pmdd_risk_assessment',
          title: 'PMDD',
          subtitle: 'Premenstrual mood & energy shifts',
          duration: pmddAssessmentConfig.estimatedTime,
          illustrationAsset: 'assets/images/assessments/pmdd.svg',
          icon: Icons.waves_rounded,
          accent: const Color(0xFFE58A48),
          softTint: const Color(0xFFFFF3E8),
          config: pmddAssessmentConfig,
        ),
        _AssessmentOption(
          id: 'thyroid_risk_assessment',
          title: 'Thyroid Risk',
          subtitle: 'Energy, cycle & metabolic balance',
          duration: thyroidAssessmentConfig.estimatedTime,
          illustrationAsset: 'assets/images/assessments/thyroid.svg',
          icon: Icons.monitor_heart_rounded,
          accent: const Color(0xFF3DA6A6),
          softTint: const Color(0xFFE8F6F6),
          config: thyroidAssessmentConfig,
        ),
        _AssessmentOption(
          id: 'pelvic_floor_assessment',
          title: 'Pelvic Floor',
          subtitle: 'Core strength, comfort & support',
          duration: pelvicFloorAssessmentConfig.estimatedTime,
          illustrationAsset: 'assets/images/assessments/pelvic_floor.svg',
          icon: Icons.self_improvement_rounded,
          accent: const Color(0xFF56A86B),
          softTint: const Color(0xFFEDF8F0),
          config: pelvicFloorAssessmentConfig,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final options = _allOptions();

    int completedCount = 0;
    for (final opt in options) {
      final hist = state.assessmentHistory[opt.id];
      if (hist != null && hist.isNotEmpty) completedCount++;
    }
    final progress = completedCount / options.length;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: BloomColors.textDark,
                size: 16,
              ),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [BloomColors.primary, Color(0xFFFF7A90)],
          ).createShader(bounds),
          child: Text(
            'Self-Assessments',
            style: GoogleFonts.roboto(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
        children: [
          // ── Compact Progress Header Card ──────────────────────────────────
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFEEF4), Color(0xFFFFF7F2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: BloomColors.primary.withValues(alpha: 0.14),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: BloomColors.primary.withValues(alpha: 0.16),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/logo.png',
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.health_and_safety_rounded,
                          color: BloomColors.primary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Check Yourself',
                            style: GoogleFonts.roboto(
                              fontSize: 17.5,
                              fontWeight: FontWeight.w800,
                              color: BloomColors.textDark,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            completedCount == 0
                                ? 'Quick, private symptom check-ins'
                                : '$completedCount of ${options.length} assessments completed',
                            style: GoogleFonts.roboto(
                              fontSize: 12.5,
                              color: BloomColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '$completedCount/${options.length}',
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: BloomColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.06, 1.0),
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.85),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      BloomColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── All 6 Self-Assessment Options (Clean 2-Column Bento Grid) ────
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 248,
            ),
            itemCount: options.length,
            itemBuilder: (context, index) {
              final opt = options[index];
              final hist = state.assessmentHistory[opt.id];
              final latest =
                  (hist != null && hist.isNotEmpty) ? hist.first : null;

              return _AssessmentGridCard(
                option: opt,
                lastScore: latest?.normalizedScore,
                lastDate: latest?.completedAt,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AssessmentIntroPage(config: opt.config),
                    ),
                  );
                },
              );
            },
          ),

          // ── Health Radar Card (shown once user completes >= 1 assessment) ─
          if (completedCount > 0) ...[
            const SizedBox(height: 22),
            _buildRadarCard(state, options),
          ],

          const SizedBox(height: 20),

          // ── Minimal Medical Awareness Footer ──────────────────────────────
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
                  'For awareness only — always consult a doctor for a diagnosis.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    fontSize: 11.5,
                    color: BloomColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRadarCard(BloomState state, List<_AssessmentOption> options) {
    double scoreFor(String id) {
      final hist = state.assessmentHistory[id];
      if (hist == null || hist.isEmpty) return 20.0;
      return hist.first.normalizedScore.toDouble().clamp(15.0, 100.0);
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF0E6EA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Wellness Radar',
            style: GoogleFonts.roboto(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: BloomColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Based on your completed self-assessments',
            style: GoogleFonts.roboto(
              fontSize: 12,
              color: BloomColors.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 210,
            child: RadarChart(
              RadarChartData(
                dataSets: [
                  RadarDataSet(
                    fillColor: BloomColors.primary.withValues(alpha: 0.22),
                    borderColor: BloomColors.primary,
                    borderWidth: 2,
                    entryRadius: 3.5,
                    dataEntries: [
                      RadarEntry(value: scoreFor('pcos_risk_assessment')),
                      RadarEntry(value: scoreFor('endometriosis_risk_assessment')),
                      RadarEntry(value: scoreFor('pmdd_risk_assessment')),
                      RadarEntry(value: scoreFor('thyroid_risk_assessment')),
                      RadarEntry(value: scoreFor('pelvic_floor_assessment')),
                    ],
                  ),
                ],
                radarBackgroundColor: Colors.transparent,
                borderData: FlBorderData(show: false),
                radarBorderData: const BorderSide(color: Colors.transparent),
                tickBorderData: BorderSide(
                  color: const Color(0xFFE5D8DC).withValues(alpha: 0.6),
                ),
                gridBorderData: const BorderSide(
                  color: Color(0xFFEDE2E6),
                  width: 1,
                ),
                tickCount: 3,
                ticksTextStyle: const TextStyle(color: Colors.transparent),
                titleTextStyle: GoogleFonts.roboto(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: BloomColors.textMuted,
                ),
                getTitle: (index, angle) {
                  const labels = ['PCOS', 'Endo', 'PMDD', 'Thyroid', 'Pelvic'];
                  return RadarChartTitle(text: labels[index], angle: angle);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AssessmentGridCard extends StatelessWidget {
  final _AssessmentOption option;
  final int? lastScore;
  final DateTime? lastDate;
  final VoidCallback onTap;

  const _AssessmentGridCard({
    required this.option,
    required this.lastScore,
    required this.lastDate,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final completed = lastDate != null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: completed
                ? option.accent.withValues(alpha: 0.35)
                : const Color(0xFFF0E6EA),
            width: completed ? 1.4 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2D1B14).withValues(alpha: 0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bespoke vector illustration banner + floating duration pill
            SizedBox(
              height: 92,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: option.softTint),
                    SvgPicture.asset(
                      option.illustrationAsset,
                      fit: BoxFit.cover,
                      placeholderBuilder: (_) => Center(
                        child: Icon(option.icon, color: option.accent, size: 28),
                      ),
                    ),
                    Positioned(
                      top: 7,
                      right: 7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.90),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          option.duration
                              .replaceAll(' minutes', 'm')
                              .replaceAll(' mins', 'm'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.roboto(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: BloomColors.textDark,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Text(
                option.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.roboto(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: BloomColors.textDark,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Text(
                option.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.roboto(
                  fontSize: 11.5,
                  color: BloomColors.textMuted,
                  height: 1.32,
                ),
              ),
            ),
            const Spacer(),
            const SizedBox(height: 6),
            // Footer status / action pill
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: completed
                            ? option.accent.withValues(alpha: 0.12)
                            : option.softTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        completed
                            ? DateFormat('MMM d').format(lastDate!)
                            : 'Start check',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: option.accent,
                        ),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: option.accent,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
