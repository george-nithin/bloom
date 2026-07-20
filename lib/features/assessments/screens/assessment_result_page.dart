import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';
import '../models/assessment_result.dart';
import '../models/assessment_config.dart';
import '../widgets/wellness_gauge.dart';

class AssessmentResultPage extends StatelessWidget {
  final AssessmentConfig config;
  final AssessmentResult result;

  const AssessmentResultPage({
    Key? key,
    required this.config,
    required this.result,
  }) : super(key: key);

  String _getLevelTitle(int level) {
    if (level == 1) return "Excellent";
    if (level == 2) return "Good";
    if (level == 3) return "Moderate";
    if (level == 4) return "Elevated";
    return "High Priority";
  }

  Color _getLevelColor(int level) {
    if (level == 1) return const Color(0xFF4CAF50); // Green
    if (level == 2) return const Color(0xFF8BC34A); // Light Green
    if (level == 3) return const Color(0xFFFFEB3B); // Yellow
    if (level == 4) return const Color(0xFFFF9800); // Orange
    return const Color(0xFFE57373); // Soft Red
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1A2E) : BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(Icons.close_rounded, color: isDark ? Colors.white : BloomColors.textDark),
            onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '${config.title} Result',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : BloomColors.textDark,
                ),
              ),
              const SizedBox(height: 32),

              // Gauge Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2A2A3E) : Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: BloomColors.primary.withOpacity(0.05),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    WellnessGauge(score: result.normalizedScore, size: 240),
                    const SizedBox(height: 16),
                    Text(
                      result.summary,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark ? Colors.white70 : BloomColors.textDark,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Doctor Recommendation Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _getLevelColor(result.resultLevel).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: _getLevelColor(result.resultLevel).withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.medical_services_rounded, color: _getLevelColor(result.resultLevel)),
                        const SizedBox(width: 12),
                        Text(
                          'Doctor Recommendation',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: _getLevelColor(result.resultLevel),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      result.doctorRecommendation,
                      style: TextStyle(
                        fontSize: 15,
                        color: isDark ? Colors.white : BloomColors.textDark,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Detailed Breakdown
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Detailed Breakdown',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : BloomColors.textDark,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ...result.answers.map((ans) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2A2A3E) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ans.question,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : BloomColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: BloomColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              ans.answer,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: BloomColors.primary,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Score: ${ans.score}',
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? Colors.white54 : BloomColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),

              const SizedBox(height: 32),

              // Disclaimer
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2A2A3E) : const Color(0xFFF5F5F7),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, color: BloomColors.textMuted, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        result.disclaimer,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.white70 : BloomColors.textMuted,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Buttons
              BloomGradientButton(
                label: 'Save & Close',
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
