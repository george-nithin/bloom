import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../widgets/notification_promo_dialog.dart';
import '../../widgets/whoop_analytics_card.dart';
import 'act_mood_analytics.dart';
import 'act_weight_analytics.dart';
import 'package:provider/provider.dart';

class AnalysisTab extends StatelessWidget {

  const AnalysisTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final ci = state.cycInfo();

    int avgCycle = state.cyLen;
    int avgPeriod = state.pLen;
    int cycleDay = ci.day;
    String pregnancyChance = ci.phase == "Ovulation" ? "HIGH" : "LOW";

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Header Bar
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 12,
                        backgroundColor: BloomColors.primary,
                        child: Text(
                          "B",
                          style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        state.name,
                        style: GoogleFonts.spaceMono(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D1B14),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  "< Today >",
                  style: GoogleFonts.spaceMono(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D1B14),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.notifications_none_outlined, size: 26, color: Color(0xFF2D1B14)),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => NotificationPromoDialog(onTurnOn: () {}),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // WHOOP CONCEPT CARD 1: Sleep & Recovery Architecture
          WhoopWaveCard(
            title: "Sleep",
            score: "85",
            startTime: "00:55",
            startLabel: "recommended\nbedtime",
            endTime: "09:30",
            endLabel: "alarm\ntime",
            peakLabel: "deep faze",
            peakValue: "4h",
            buttonText: "set alarm",
            theme: WhoopCardTheme.cyanSleep,
            showStackedHeaders: true,
            stackedHeader1Score: "58",
            stackedHeader2Score: "92",
            onButtonPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Bedtime alarm set for 09:30")),
              );
            },
          ),
          const SizedBox(height: 36),

          // WHOOP CONCEPT CARD 2: Cycle Energy & Phase Wave
          WhoopWaveCard(
            title: "Cycle Harmony",
            score: "94%",
            startTime: "Day 1",
            startLabel: "follicular\nphase",
            endTime: "Day 28",
            endLabel: "luteal\nphase",
            peakLabel: "ovulation peak",
            peakValue: "94%",
            buttonText: "view phase details",
            theme: WhoopCardTheme.pinkCycle,
            showStackedHeaders: false,
            onButtonPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Cycle Day $cycleDay - $pregnancyChance Pregnancy Chance")),
              );
            },
          ),
          const SizedBox(height: 32),

          // WHOOP CONCEPT CARD 3: Stress & Recovery Rhythm
          WhoopWaveCard(
            title: "Stress & Recovery",
            score: "24%",
            startTime: "08:00",
            startLabel: "morning\ncortisol",
            endTime: "22:00",
            endLabel: "evening\nmelatonin",
            peakLabel: "recovery peak",
            peakValue: "88%",
            buttonText: "log stress level",
            theme: WhoopCardTheme.amberEnergy,
            showStackedHeaders: false,
            onButtonPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MoodAnalyticsScreen(allLogs: state.dailyLogs.values.toList()),
                ),
              );
            },
          ),
          const SizedBox(height: 32),

          // Cycle Metrics Overview Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Cycle Statistics",
                style: GoogleFonts.spaceMono(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14)),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFF2D1B14)),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE4EC),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Align(
                        alignment: Alignment.topRight,
                        child: Icon(Icons.water_drop, color: Color(0xFFFC5C82), size: 26),
                      ),
                      const SizedBox(height: 12),
                      Text("$avgPeriod Days", style: GoogleFonts.spaceMono(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFFFC5C82))),
                      Text("Average period", style: TextStyle(fontSize: 13, color: const Color(0xFFFC5C82))),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF5D1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Align(
                        alignment: Alignment.topRight,
                        child: Icon(Icons.data_usage, color: BloomColors.gradientBottom, size: 26),
                      ),
                      const SizedBox(height: 12),
                      Text("$avgCycle Days", style: GoogleFonts.spaceMono(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF9E6535))),
                      Text("Average cycle", style: TextStyle(fontSize: 13, color: const Color(0xFF9E6535))),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Health Tracker Action Cards
          _buildTrackerTile(
            title: "Body Weight & Metrics",
            subtitle: "Track weight, BMI & body composition",
            icon: Icons.monitor_weight_outlined,
            iconColor: Colors.deepPurple,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => WeightAnalyticsScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          _buildTrackerTile(
            title: "Mood & Mental Wellness",
            subtitle: "Track emotional health & stress waves",
            icon: Icons.psychology_outlined,
            iconColor: const Color(0xFFFC5C82),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MoodAnalyticsScreen(allLogs: state.dailyLogs.values.toList()),
                ),
              );
            },
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildTrackerTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        title: Text(
          title,
          style: GoogleFonts.spaceMono(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14)),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Color(0xFFA89B94)),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF2D1B14)),
        onTap: onTap,
      ),
    );
  }
}
