import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../theme/bloom_theme.dart';
import '../../../state/bloom_state.dart';
import '../models/assessment_config.dart';
import 'assessment_disclaimer_page.dart';
import 'act_assessment_history.dart';
import '../widgets/wellness_gauge.dart';
import 'package:provider/provider.dart';

class AssessmentIntroPage extends StatelessWidget {
  final AssessmentConfig config;

  const AssessmentIntroPage({Key? key, required this.config}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1A2E) : BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close_rounded,
              color: isDark ? Colors.white : BloomColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Builder(
        builder: (context) {
          final history = state.assessmentHistory[config.id] ?? [];
          final hasHistory = history.isNotEmpty;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Spacer(),
                  // Icon/Illustration placeholder
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2A2A3E) : Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: BloomColors.primary.withOpacity(0.15),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        config.iconEmoji,
                        style: TextStyle(
                          fontSize: 70,
                          color: BloomColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  Text(
                    config.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : BloomColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Text(
                    config.description,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: isDark ? Colors.white70 : BloomColors.textMuted,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 40),

                  if (!hasHistory) ...[
                    // Features list
                    _FeatureRow(icon: '⏱️', text: 'Takes around ${config.estimatedTime}', isDark: isDark),
                    const SizedBox(height: 16),
                    _FeatureRow(icon: '🩺', text: 'Based on established medical guidelines', isDark: isDark),
                    const SizedBox(height: 16),
                    _FeatureRow(icon: '🔒', text: 'Completely private', isDark: isDark),
                    const SizedBox(height: 16),
                    _FeatureRow(icon: '💾', text: 'Save progress anytime', isDark: isDark),
                    
                    const Spacer(),
                    
                    BloomDarkButton(
                      label: 'Start Assessment',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AssessmentDisclaimerPage(config: config, ),
                          ),
                        );
                      },
                    ),
                  ] else ...[
                    // Last Assessment Card
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => AssessmentHistoryPage(config: config, )),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2A2A3E) : Colors.white,
                          borderRadius: BorderRadius.circular(24),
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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Last Assessment',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? Colors.white : BloomColors.textDark,
                                  ),
                                ),
                                Text(
                                  DateFormat('MMM d, yyyy').format(history.first.completedAt),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: BloomColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            WellnessGauge(score: history.first.normalizedScore, size: 200),
                            const SizedBox(height: 16),
                            Text(
                              'Tap to view details and history',
                              style: TextStyle(
                                fontSize: 14,
                                color: BloomColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const Spacer(),
                    
                    BloomGradientButton(
                      label: 'Retake Assessment',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AssessmentDisclaimerPage(config: config, ),
                          ),
                        );
                      },
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String icon;
  final String text;
  final bool isDark;

  const _FeatureRow({
    required this.icon,
    required this.text,
    required this.isDark});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Text(
          text,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : BloomColors.textDark,
          ),
        ),
      ],
    );
  }
}
