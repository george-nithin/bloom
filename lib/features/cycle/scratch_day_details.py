import sys
import os

day_details_path = "/Users/nithin/bloom/lib/features/cycle/act_day_details.dart"

with open(day_details_path, "r") as f:
    content = f.read()

body_old = """      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, prediction),
            const SizedBox(height: 24),
            _buildFertilityCard(prediction),
            const SizedBox(height: 24),
            if (_hasAnyLogs(log)) _buildHealthSummary(log),
            const SizedBox(height: 24),
            _buildDailyInsights(prediction),
            const SizedBox(height: 24),
            _buildTimelineSection(log),
          ],
        ),
      ),"""

body_new = """      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, prediction),
            const SizedBox(height: 24),
            if (!state.isPregnant) _buildFertilityCard(prediction),
            if (state.isPregnant) _buildPregnancyCard(),
            const SizedBox(height: 24),
            _buildMorningTimeline(log),
            const SizedBox(height: 16),
            _buildAfternoonTimeline(log),
            const SizedBox(height: 16),
            _buildEveningTimeline(log),
          ],
        ),
      ),"""

content = content.replace(body_old, body_new)

pregnancy_card = """
  Widget _buildPregnancyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E5F5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Pregnancy Details",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: BloomColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text("Week 22, Day 4", style: TextStyle(fontSize: 14, color: BloomColors.textMuted)),
          const SizedBox(height: 16),
          _buildCardRow("Baby Size", "Papaya"),
          _buildCardRow("Trimester", "2nd Trimester"),
          const SizedBox(height: 12),
          const Divider(color: Colors.white, thickness: 1),
          const SizedBox(height: 12),
          const Text(
            "Baby is practicing breathing movements and their hearing is getting much better!",
            style: TextStyle(fontSize: 12, color: Colors.black87),
          ),
        ],
      ),
    );
  }
"""

content += pregnancy_card

timeline = """
  Widget _buildMorningTimeline(DailyLog log) {
    if (state.isPregnant) {
       return _buildTimelineBlock("Morning", Icons.wb_sunny_outlined, [
         "Baby Development: Hearing improving",
         "Symptoms: Mild back pain",
         "Weight: Not logged today"
       ]);
    }
    return _buildTimelineBlock("Morning", Icons.wb_sunny_outlined, [
      "Symptoms: ${log.symptoms.isNotEmpty ? log.symptoms.join(', ') : 'None logged'}",
      "Mood: ${log.mood ?? 'Not logged'}",
      "Flow: ${log.flow ?? 'Not logged'}",
      "Pain: ${log.painLevel > 0 ? log.painLevel.toString() : 'None'}",
      "Energy: ${log.energyLevel ?? 'Not logged'}",
    ]);
  }

  Widget _buildAfternoonTimeline(DailyLog log) {
    if (state.isPregnant) {
       return _buildTimelineBlock("Afternoon", Icons.wb_cloudy_outlined, [
         "Supplements: Prenatal Vitamins",
         "Water: 1.5L logged",
         "Exercise: 30m Walk"
       ]);
    }
    return _buildTimelineBlock("Afternoon", Icons.wb_cloudy_outlined, [
      "Medication: None",
      "Exercise: Not logged",
      "Water: ${log.waterAmountMl}ml",
    ]);
  }

  Widget _buildEveningTimeline(DailyLog log) {
    if (state.isPregnant) {
       return _buildTimelineBlock("Evening", Icons.nights_stay_outlined, [
         "Kick Count: 10 kicks in 30m",
         "Mood: Happy",
         "Sleep: Not logged yet",
         "Notes: Feeling great today!"
       ]);
    }
    return _buildTimelineBlock("Evening", Icons.nights_stay_outlined, [
      "Notes: ${log.notes ?? 'None'}",
      "Sleep: Not logged",
    ]);
  }

  Widget _buildTimelineBlock(String title, IconData icon, List<String> details) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: BloomColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: BloomColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...details.map((d) => Padding(
            padding: const EdgeInsets.only(bottom: 6.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("• ", style: TextStyle(color: BloomColors.primary, fontSize: 16)),
                Expanded(child: Text(d, style: const TextStyle(fontSize: 14, color: Colors.black87))),
              ],
            ),
          )).toList(),
        ],
      ),
    );
  }
"""

content += timeline

with open(day_details_path, "w") as f:
    f.write(content)

