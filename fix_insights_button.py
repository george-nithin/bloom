import re

with open("lib/features/cycle/frag_cycle.dart", "r") as f:
    content = f.read()

# Add import for act_cycle_insights.dart if not present
if "act_cycle_insights.dart" not in content:
    content = content.replace("import 'act_log_history.dart';", "import 'act_log_history.dart';\nimport 'act_cycle_insights.dart';")

# Add a button in _buildCycleStats
insights_replacement = """  Widget _buildCycleStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Cycle Overview",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D1B14),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.sync,
                title: "Average cycle\\nlength",
                value: "${widget.state.cyLen} days",
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                icon: Icons.water_drop,
                title: "Average period\\nlength",
                value: "${widget.state.pLen} days",
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildStatCard(
           icon: Icons.history,
           title: "Days since last period",
           value: _getDaysSinceLastPeriod(),
           isWide: true,
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
             onPressed: () {
               final date = DateTime.now();
               String dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
               final dailyLog = widget.state.getDailyLog(dateStr);
               final prediction = FertilityUtils.predictForDate(
                 date: date,
                 cycles: widget.state.cycles,
                 averageCycleLength: widget.state.cyLen > 0 ? widget.state.cyLen : 28,
                 averagePeriodLength: widget.state.pLen > 0 ? widget.state.pLen : 5,
                 isLoggedPeriodDay: dailyLog.isPeriodDay,
                 pregnancyStartDate: widget.state.pregnancyStartDate,
               );
               String phase = "unknown";
               if (prediction.status == FertilityStatus.predictedPeriod || prediction.status == FertilityStatus.loggedPeriod || prediction.status == FertilityStatus.irregularPeriod) {
                 phase = "menstruation";
               } else if (prediction.status == FertilityStatus.high || prediction.status == FertilityStatus.ovulation) {
                 phase = "ovulation";
               } else if (prediction.cycleDay != null && prediction.cycleDay! > widget.state.cyLen - 5) {
                 phase = "luteal";
               } else {
                 phase = "follicular";
               }
               Navigator.push(context, MaterialPageRoute(builder: (context) => CycleInsightsScreen(
                 state: widget.state,
                 dayNumber: prediction.cycleDay ?? 0,
                 phase: phase,
                 phaseDateRange: "Today",
                 pregnancyChanceLabel: prediction.pregnancyChance,
               )));
             },
             icon: const Icon(Icons.analytics, color: Colors.white),
             label: const Text("View Irregularity Analysis & Insights", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
             style: ElevatedButton.styleFrom(
               backgroundColor: const Color(0xFFB07FD4),
               padding: const EdgeInsets.symmetric(vertical: 16),
               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
             ),
          ),
        ),
      ],
    );
  }"""
content = re.sub(r"  Widget _buildCycleStats\(\) \{.*?(?=  String _getDaysSinceLastPeriod)", insights_replacement + "\n\n", content, flags=re.DOTALL)

with open("lib/features/cycle/frag_cycle.dart", "w") as f:
    f.write(content)
