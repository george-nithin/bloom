import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../theme/bloom_theme.dart';
import '../../utils/fertility_utils.dart';
import 'act_cycle_insights.dart';
import '../../models/daily_log.dart';
import 'act_daily_health_log.dart';
import '../../intelligence/health_intelligence_service.dart';
import '../../intelligence/models/health_data_snapshot.dart';
import 'act_fertility_chances.dart';
import 'package:provider/provider.dart';
class DayDetailsScreen extends StatelessWidget {
  final String dateStr;

  const DayDetailsScreen({Key? key, required this.dateStr}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final date = DateTime.parse(dateStr);
    final log = state.getDailyLog(dateStr);
    final prediction = FertilityUtils.predictForDate(
      date: date, state: state,
      );

    final snapshot = HealthDataSnapshot.fromBloomState(state);
    final intelligenceService = HealthIntelligenceService.fromSnapshot(snapshot);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BloomColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _formatHeaderDate(date),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: BloomColors.textDark,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, prediction, state),
            const SizedBox(height: 24),
            if (!state.isPregnant) _buildFertilityCard(prediction),
            if (state.isPregnant) _buildPregnancyCard(),
            const SizedBox(height: 12),
            Center(
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FertilityChancesScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3EEFF),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE8D5FF)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('✨', style: TextStyle(fontSize: 14)),
                      const SizedBox(width: 8),
                      Text(
                        'Tap for AI Insights',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF8A55C8),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right, size: 16, color: Color(0xFF8A55C8)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildMorningTimeline(log, state),
            const SizedBox(height: 16),
            _buildAfternoonTimeline(log, state),
            const SizedBox(height: 16),
            _buildEveningTimeline(log, state),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: BloomColors.primary,
        icon: const Icon(Icons.edit, color: Colors.white),
        label: const Text("Edit Log", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DailyHealthLogScreen(initialDate: date),
            ),
          ).then((_) {
            // Re-render when returned to show updated data
            (context as Element).markNeedsBuild();
          });
        },
      ),
    );
  }

  String _formatHeaderDate(DateTime date) {
    final months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    final days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"];
    return "${days[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}";
  }

  Widget _buildHeader(BuildContext context, FertilityPrediction prediction, BloomState state) {
    String phaseText = "Unknown Phase";
    if (prediction.status == FertilityStatus.loggedPeriod || prediction.status == FertilityStatus.predictedPeriod) {
      phaseText = state.tryingToConceive ? "Low Fertility Window" : "Menstrual Phase";
    } else if (prediction.status == FertilityStatus.high || prediction.status == FertilityStatus.ovulation) {
      phaseText = "Ovulation Window";
    } else if (prediction.cycleDay != null && prediction.cycleDay! < 14) {
      phaseText = state.tryingToConceive ? "Pre-Ovulation Window" : "Follicular Phase";
    } else if (prediction.cycleDay != null && prediction.cycleDay! > 14) {
      phaseText = state.tryingToConceive ? "Post-Ovulation Window" : "Luteal Phase";
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (prediction.cycleDay != null)
          Text(
            "Cycle Day ${prediction.cycleDay}",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: BloomColors.textDark,
            ),
          ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: () {
            if (prediction.cycleDay != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CycleInsightsScreen(
                    dayNumber: prediction.cycleDay!,
                    phase: phaseText,
                  ),
                ),
              );
            }
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Current Phase: $phaseText",
                style: TextStyle(
                  fontSize: 16,
                  color: BloomColors.textMuted,
                  decoration: TextDecoration.underline,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.info_outline, size: 16, color: BloomColors.textMuted),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFertilityCard(FertilityPrediction prediction) {
    Color cardColor = const Color(0xFFFFF0E6);
    String statusTitle = "Low Fertility";
    String ovulPrediction = "";

    switch (prediction.status) {
      case FertilityStatus.low:
        cardColor = Colors.blue.shade50;
        break;
      case FertilityStatus.medium:
        cardColor = Colors.orange.shade50;
        statusTitle = "Medium Fertility";
        break;
      case FertilityStatus.high:
        cardColor = Colors.orange.shade100;
        statusTitle = "High Fertility";
        ovulPrediction = "Estimated Ovulation Soon";
        break;
      case FertilityStatus.ovulation:
        cardColor = Colors.green.shade100;
        statusTitle = "Ovulation Day";
        ovulPrediction = "Highest Chance of Pregnancy";
        break;
      case FertilityStatus.loggedPeriod:
      case FertilityStatus.predictedPeriod:
      case FertilityStatus.irregularPeriod:
        cardColor = Colors.red.shade50;
        statusTitle = "Menstrual Period";
        break;
      case FertilityStatus.unknown:
        break;
    }

    if (prediction.expectedOvulation != null && prediction.status != FertilityStatus.ovulation && prediction.status != FertilityStatus.loggedPeriod && prediction.status != FertilityStatus.predictedPeriod) {
      final daysToOvulation = prediction.expectedOvulation!.difference(DateTime.parse(dateStr)).inDays;
      if (daysToOvulation > 0) {
        ovulPrediction = "Estimated Ovulation in $daysToOvulation days";
      } else if (daysToOvulation == 0) {
         ovulPrediction = "Estimated Ovulation Today";
      } else {
         ovulPrediction = "Ovulation Passed";
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            statusTitle,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: BloomColors.textDark,
            ),
          ),
          if (ovulPrediction.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              ovulPrediction,
              style: TextStyle(fontSize: 14, color: BloomColors.textMuted),
            ),
          ],
          const SizedBox(height: 16),
          _buildCardRow("Pregnancy Chance", prediction.pregnancyChance),
          if (prediction.daysUntilNextPeriod > 0)
            _buildCardRow("Days until next period", "${prediction.daysUntilNextPeriod}"),
          if (prediction.daysSinceLastPeriod >= 0)
            _buildCardRow("Days since last period started", "${prediction.daysSinceLastPeriod}"),
          const SizedBox(height: 12),
          const Divider(color: Colors.white, thickness: 1),
          const SizedBox(height: 12),
          Text(
            "Predictions are based on your logged menstrual cycle history. These predictions should not be used as a substitute for medical advice or as a reliable method of contraception.",
            style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildCardRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14, color: BloomColors.textDark),
          ),
          Text(
            value,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: BloomColors.textDark),
          ),
        ],
      ),
    );
  }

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

  Widget _buildMorningTimeline(DailyLog log, BloomState state) {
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
      "Pain: ${(log.painLevel != null && log.painLevel! > 0) ? log.painLevel.toString() : 'None'}",
    ]);
  }

  Widget _buildAfternoonTimeline(DailyLog log, BloomState state) {
    if (state.isPregnant) {
       return _buildTimelineBlock("Afternoon", Icons.wb_cloudy_outlined, [
         "Supplements: Prenatal Vitamins",
         "Water: 1.5L logged",
         "Exercise: 30m Walk"
       ]);
    }
    return _buildTimelineBlock("Afternoon", Icons.wb_cloudy_outlined, [
      "Medication: ${log.medicines.isNotEmpty ? log.medicines.join(', ') : 'None'}",
      "Exercise: ${log.activity ?? 'Not logged'}",
      "Water: ${log.waterIntake ?? 0}ml",
    ]);
  }

  Widget _buildEveningTimeline(DailyLog log, BloomState state) {
    if (state.isPregnant) {
       return _buildTimelineBlock("Evening", Icons.nights_stay_outlined, [
         "Kick Count: 10 kicks in 30m",
         "Mood: Happy",
         "Sleep: Not logged yet",
         "Notes: Feeling great today!"
       ]);
    }
    return _buildTimelineBlock("Evening", Icons.nights_stay_outlined, [
      "Notes: ${log.notes.isNotEmpty ? log.notes.map((n) => n.text).join(' | ') : 'None'}",
      "Sleep: ${log.sleep ?? 'Not logged'}",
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
}
