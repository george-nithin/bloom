import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../widgets/notification_promo_dialog.dart';
import '../../widgets/whoop_analytics_card.dart';
import '../../widgets/bloom_dial_chart.dart';
import '../cycle/dialogs/log_period_dialog.dart';
import 'act_mood_analytics.dart';
import 'act_weight_analytics.dart';
import 'package:provider/provider.dart';
import '../../models/cycle.dart';

class AnalysisTab extends StatelessWidget {

  const AnalysisTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final ci = state.cycInfo();

    final hasPeriodLogs = state.cycles.isNotEmpty ||
        state.dailyLogs.values.any((l) => l.isPeriodDay || (l.flow != null && l.flow!.isNotEmpty));

    final periodCycles = state.cycles.where((c) => c.periodLength != null).toList();
    final int avgPeriod = periodCycles.isNotEmpty
        ? (periodCycles.fold<int>(0, (sum, c) => sum + c.periodLength!) / periodCycles.length).round()
        : (state.pLen > 0 ? state.pLen : 5);

    final sortedCycles = List<Cycle>.from(state.cycles)..sort((a, b) => a.startDate.compareTo(b.startDate));
    final List<int> cycleIntervals = [];
    for (int i = 1; i < sortedCycles.length; i++) {
      final prev = DateTime.tryParse(sortedCycles[i - 1].startDate);
      final curr = DateTime.tryParse(sortedCycles[i].startDate);
      if (prev != null && curr != null) {
        cycleIntervals.add(curr.difference(prev).inDays);
      }
    }
    final int avgCycle = cycleIntervals.isNotEmpty
        ? (cycleIntervals.reduce((a, b) => a + b) / cycleIntervals.length).round()
        : (state.cyLen > 0 ? state.cyLen : 28);

    final int cycleDay = ci.day;
    final String pregnancyChance = ci.phase == "Ovulation" ? "HIGH" : "LOW";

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

          // WHOOP CONCEPT CARD 2: Cycle Energy & Phase Wave (or Empty State)
          if (!hasPeriodLogs)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFFFD6E4)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFF0F5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      size: 36,
                      color: Color(0xFFF9388F),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Period Logs Yet',
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No period logs yet. No cycles logged yet. Log your period to unlock cycle harmony, phase analysis, and personalized health metrics.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: const Color(0xFFA89B94),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: () {
                      showLogPeriodDialog(context, state, () {});
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Log Period'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF9388F),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFF0EAE6)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Cycle Harmony Dial',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D1B14),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          ci.phase,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFF9388F),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  BloomArcGauge(
                    progress: (ci.day / avgCycle.clamp(1, 100)).clamp(0.0, 1.0),
                    heroValue: "${((ci.day / avgCycle.clamp(1, 100)) * 100).round().clamp(1, 100)}%",
                    subtitle: "Cycle Harmony",
                    statusLabel: "${ci.phase} Phase",
                    statusIcon: Icons.spa_rounded,
                    thumbLabel: "Day $cycleDay",
                    minLabel: "Day 1",
                    maxLabel: "Day $avgCycle",
                    activeGradient: const [
                      Color(0xFFFC5C82),
                      Color(0xFFFFA751),
                    ],
                    size: 260,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      BloomMetricPill(
                        icon: Icons.water_drop_rounded,
                        label: "Day $cycleDay Period",
                      ),
                      const SizedBox(width: 12),
                      BloomMetricPill(
                        icon: Icons.wb_sunny_rounded,
                        label: "$pregnancyChance Chance",
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  BloomSegmentedTickBar(
                    progress: (ci.day / avgCycle.clamp(1, 100)).clamp(0.0, 1.0),
                    icon: Icons.graphic_eq_rounded,
                    activeColor: const Color(0xFFF9388F),
                    trailingText: "$cycleDay / $avgCycle days",
                  ),
                ],
              ),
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
                      Text(
                        hasPeriodLogs ? "$avgPeriod Days" : "—",
                        style: GoogleFonts.spaceMono(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFFC5C82),
                        ),
                      ),
                      Text(
                        hasPeriodLogs ? "Average period" : "No period logs yet",
                        style: const TextStyle(fontSize: 12, color: Color(0xFFFC5C82)),
                      ),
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
                      Text(
                        hasPeriodLogs ? "$avgCycle Days" : "—",
                        style: GoogleFonts.spaceMono(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF9E6535),
                        ),
                      ),
                      Text(
                        hasPeriodLogs ? "Average cycle" : "No cycles logged yet",
                        style: const TextStyle(fontSize: 12, color: Color(0xFF9E6535)),
                      ),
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
