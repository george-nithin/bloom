import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../theme/bloom_theme.dart';
import '../../models/daily_log.dart';
import '../../widgets/whoop_analytics_card.dart';

class MoodAnalyticsScreen extends StatelessWidget {
  final List<DailyLog> allLogs;

  const MoodAnalyticsScreen({Key? key, required this.allLogs}) : super(key: key);

  Map<String, int> _getMoodCounts() {
    final counts = <String, int>{};
    for (final log in allLogs) {
      if (log.mood != null) {
        // This is a simplistic way to count if the item belongs to Mood
        if ([
          "Calm", "Happy", "Energetic", "Frisky", "Mood swings", 
          "Irritated", "Sad", "Anxious", "Depressed", "Feeling guilty", 
          "Obsessive thoughts", "Low energy", "Apathetic", "Confused", "Very self-critical"
        ].contains(log.mood)) {
          counts[log.mood!] = (counts[log.mood!] ?? 0) + 1;
        }
      }
    }
    return counts;
  }

  void _showInsightsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'How to Improve Your Mood',
                style: GoogleFonts.roboto(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: BloomColors.textDark,
                ),
              ),
              const SizedBox(height: 16),
              _TipItem(
                icon: Icons.water_drop,
                title: 'Stay Hydrated',
                desc: 'Drinking enough water can prevent fatigue and mood swings.',
              ),
              const SizedBox(height: 12),
              _TipItem(
                icon: Icons.nightlight_round,
                title: 'Prioritize Sleep',
                desc: 'Aim for 7-9 hours to help regulate your emotions naturally.',
              ),
              const SizedBox(height: 12),
              _TipItem(
                icon: Icons.directions_walk,
                title: 'Daily Movement',
                desc: 'Even a 10-minute walk boosts endorphins and reduces stress.',
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Got it',
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final counts = _getMoodCounts();
    final sortedMoods = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    // Take top 5 moods
    final topMoods = sortedMoods.take(5).toList();

    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: BloomColors.scaffoldBg,
        elevation: 0,
        iconTheme: const IconThemeData(color: BloomColors.textDark),
        title: Text(
          'Mood Statistics',
          style: GoogleFonts.roboto(
            color: BloomColors.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WhoopWaveCard(
              title: "Mood Harmony",
              score: "88%",
              startTime: "Mon",
              startLabel: "weekly\nstart",
              endTime: "Sun",
              endLabel: "weekly\nend",
              peakLabel: "calm wave",
              peakValue: "7.5h",
              buttonText: "view insights",
              theme: WhoopCardTheme.purpleMood,
              showStackedHeaders: false,
              onButtonPressed: () => _showInsightsSheet(context),
            ),
            const SizedBox(height: 28),
            Text(
              'Your Recent Moods',
              style: GoogleFonts.roboto(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Based on your daily logs.',
              style: GoogleFonts.roboto(
                fontSize: 14,
                color: BloomColors.textMuted,
              ),
            ),
            const SizedBox(height: 24),
            if (topMoods.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Text(
                    'No mood data logged yet.',
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      color: BloomColors.textMuted,
                    ),
                  ),
                ),
              )
            else
              Container(
                height: 300,
                padding: const EdgeInsets.only(top: 24, right: 16, left: 0, bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: BloomColors.primary.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: (topMoods.first.value.toDouble() + 2).roundToDouble(),
                    barTouchData: BarTouchData(enabled: false),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            if (value.toInt() >= 0 && value.toInt() < topMoods.length) {
                              // Truncate long names
                              String name = topMoods[value.toInt()].key;
                              if (name.length > 7) name = name.substring(0, 7) + '..';
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  name,
                                  style: GoogleFonts.roboto(
                                    color: BloomColors.textMuted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            if (value % 1 == 0) {
                              return Text(
                                value.toInt().toString(),
                                style: GoogleFonts.roboto(
                                  color: BloomColors.textMuted,
                                  fontSize: 10,
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 1,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: Colors.grey[200]!,
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: topMoods.asMap().entries.map((entry) {
                      final i = entry.key;
                      final mood = entry.value;
                      return BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: mood.value.toDouble(),
                            color: BloomColors.primary,
                            width: 16,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            
            const SizedBox(height: 40),
            
            GestureDetector(
              onTap: () => _showInsightsSheet(context),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [BloomColors.gradientTop, BloomColors.gradientMid],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white24,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.auto_awesome, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Need a mood boost?',
                            style: GoogleFonts.roboto(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap to see personalized insights and tips based on your data.',
                            style: GoogleFonts.roboto(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.white),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;

  const _TipItem({required this.icon, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: BloomColors.primaryLight.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: BloomColors.primary, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.roboto(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: BloomColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                desc,
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  color: BloomColors.textMuted,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
