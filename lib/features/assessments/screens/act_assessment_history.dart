import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../theme/bloom_theme.dart';
import '../../../state/bloom_state.dart';
import '../models/assessment_config.dart';
import '../models/assessment_result.dart';
import 'assessment_result_page.dart';
import 'assessment_disclaimer_page.dart';
import 'package:provider/provider.dart';

class AssessmentHistoryPage extends StatelessWidget {
  final AssessmentConfig config;

  const AssessmentHistoryPage({Key? key, required this.config}) : super(key: key);

  Color _getLevelColor(int level) {
    if (level == 1) return const Color(0xFF4CAF50);
    if (level == 2) return const Color(0xFF8BC34A);
    if (level == 3) return const Color(0xFFFFEB3B);
    if (level == 4) return const Color(0xFFFF9800);
    return const Color(0xFFE57373);
  }

  String _getLevelTitle(int level) {
    if (level == 1) return "Excellent";
    if (level == 2) return "Good";
    if (level == 3) return "Moderate";
    if (level == 4) return "Elevated";
    return "High Priority";
  }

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
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: isDark ? Colors.white : BloomColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Assessment History',
          style: TextStyle(
            color: isDark ? Colors.white : BloomColors.textDark,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, child) {
          final history = state.assessmentHistory[config.id] ?? [];
          if (history.isEmpty) {
            return const Center(child: Text('No history found.'));
          }

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              children: [
                if (history.length >= 2) ...[
                  _buildComparisonCard(history[0], history[1], isDark),
                  const SizedBox(height: 32),
                ],
                Text(
                  'Past Assessments',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : BloomColors.textDark,
                  ),
                ),
                const SizedBox(height: 16),
                ...history.map((res) => _buildHistoryCard(context, res, isDark)).toList(),
                const SizedBox(height: 32),
                BloomDarkButton(
                  label: 'Retake Assessment',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AssessmentDisclaimerPage(config: config, )),
                    );
                  },
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildComparisonCard(AssessmentResult current, AssessmentResult previous, bool isDark) {
    int diff = current.normalizedScore - previous.normalizedScore;
    String title = "Holding Steady";
    String subtitle = "Your score hasn't changed significantly since last time.";
    IconData icon = Icons.trending_flat_rounded;
    Color color = Colors.blue;

    if (diff > 5) {
      title = "Needs Attention";
      subtitle = "Your score has increased by ${diff}% since your last assessment.";
      icon = Icons.trending_up_rounded;
      color = const Color(0xFFE57373);
    } else if (diff < -5) {
      title = "Improving!";
      subtitle = "Your score has decreased by ${diff.abs()}% since your last assessment.";
      icon = Icons.trending_down_rounded;
      color = const Color(0xFF4CAF50);
    }

    return Container(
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : BloomColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : BloomColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, AssessmentResult res, bool isDark) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AssessmentResultPage(config: config, result: res)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A3E) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _getLevelColor(res.resultLevel).withOpacity(0.2),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('MMMM d, yyyy').format(res.completedAt),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : BloomColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _getLevelTitle(res.resultLevel),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _getLevelColor(res.resultLevel),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              '${res.normalizedScore}%',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: _getLevelColor(res.resultLevel),
              ),
            ),
            const SizedBox(width: 12),
            Icon(Icons.arrow_forward_ios_rounded, size: 16, color: BloomColors.textMuted),
          ],
        ),
      ),
    );
  }
}
