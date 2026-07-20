import re

with open("lib/features/cycle/frag_cycle.dart", "r") as f:
    content = f.read()

# 1. Dynamic Header & Glassmorphic History
header_replacement = """  Widget _buildHeader() {
    String title = widget.state.isPregnant ? "Pregnancy" : "Period Cycle";
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
        ),
        Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const LogHistoryScreen()));
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFF6E5), Color(0xFFFFE4CC)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFD194)),
                ),
                child: const Icon(Icons.history, color: Color(0xFFE08D5B)),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
              },
              child: const Icon(Icons.settings, color: Color(0xFF2D1B14)),
            ),
          ],
        )
      ],
    );
  }"""
content = re.sub(r"  Widget _buildHeader\(\) \{.*?(?=  Widget _buildCalendar\(\) \{)", header_replacement + "\n\n", content, flags=re.DOTALL)

# 2. _buildCalendar and _buildMonthGrid
from pathlib import Path
with open("scratch_replace.dart", "r") as f:
    scratch_content = f.read()

content = re.sub(r"  Widget _buildCalendar\(\) \{.*?(?=  Widget _buildCalendarLegend\(\) \{)", scratch_content + "\n\n", content, flags=re.DOTALL)

# 3. _buildRegularityInsights
insights_replacement = """        const SizedBox(height: 16),
        _buildStatCard(
           icon: Icons.spa,
           title: "Current Hormonal Phase",
           value: "Luteal Phase", // Mock for now
           isWide: true,
        ),
        const SizedBox(height: 24),
        _buildRegularityInsights(),
      ],
    );
  }

  Widget _buildRegularityInsights() {
    if (widget.state.cycles.isEmpty) return const SizedBox.shrink();

    int total = widget.state.cycles.length;
    int regularCount = widget.state.cycles.where((c) => c.isIrregular != true).length;
    int irregularCount = total - regularCount;
    
    double regPercent = total == 0 ? 0 : (regularCount / total);
    
    String insightText = "Your cycles are very consistent!";
    if (regPercent < 0.5) {
       insightText = "Your cycles vary frequently. Consider discussing with a doctor if you have other symptoms.";
    } else if (regPercent < 0.8) {
       insightText = "Your cycles have some variability. This is common due to stress, travel, or diet.";
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF6E5), Color(0xFFFFE4CC)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFD194).withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Regularity Insights",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D1B14),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: regPercent,
                      strokeWidth: 8,
                      backgroundColor: const Color(0xFFFFB067),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6BAA5C)),
                    ),
                    Text(
                      "${(regPercent * 100).toInt()}%",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _legendItem("Regular ($regularCount)", color: const Color(0xFF6BAA5C)),
                    const SizedBox(height: 8),
                    _legendItem("Irregular ($irregularCount)", color: const Color(0xFFFFB067)),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
               color: Colors.white.withValues(alpha: 0.5),
               borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("💡", style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    insightText,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF2D1B14),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }"""

content = re.sub(r"        const SizedBox\(height: 16\),\n        _buildStatCard\(\n           icon: Icons\.spa,\n           title: \"Current Hormonal Phase\",\n           value: \"Luteal Phase\", // Mock for now\n           isWide: true,\n        \),\n      \],\n    \);\n  \}", insights_replacement, content)

with open("lib/features/cycle/frag_cycle.dart", "w") as f:
    f.write(content)
