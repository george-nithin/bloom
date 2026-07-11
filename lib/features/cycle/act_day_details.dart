import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../utils/fertility_utils.dart';
import 'act_cycle_insights.dart';
import '../../models/daily_log.dart';
import '../../widgets/daily_log_dialog.dart';

class DayDetailsScreen extends StatelessWidget {
  final BloomState state;
  final String dateStr;

  const DayDetailsScreen({Key? key, required this.state, required this.dateStr}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final date = DateTime.parse(dateStr);
    final log = state.getDailyLog(dateStr);
    final prediction = FertilityUtils.predictForDate(
      date: date,
      cycles: state.cycles,
      averageCycleLength: state.cyLen,
      averagePeriodLength: state.pLen,
      isLoggedPeriodDay: log.isPeriodDay,
    );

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
          style: GoogleFonts.outfit(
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
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: BloomColors.primary,
        icon: const Icon(Icons.edit, color: Colors.white),
        label: Text("Edit Log", style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => DailyLogDialog(state: state, date: dateStr),
          ).then((_) {
            // Re-render when dialog is closed to show updated data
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

  Widget _buildHeader(BuildContext context, FertilityPrediction prediction) {
    String phaseText = "Unknown Phase";
    if (prediction.status == FertilityStatus.loggedPeriod || prediction.status == FertilityStatus.predictedPeriod) {
      phaseText = "Menstrual Phase";
    } else if (prediction.status == FertilityStatus.high || prediction.status == FertilityStatus.ovulation) {
      phaseText = "Ovulation Phase";
    } else if (prediction.cycleDay != null && prediction.cycleDay! < 14) {
      phaseText = "Follicular Phase";
    } else if (prediction.cycleDay != null && prediction.cycleDay! > 14) {
      phaseText = "Luteal Phase";
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (prediction.cycleDay != null)
          Text(
            "Cycle Day ${prediction.cycleDay}",
            style: GoogleFonts.outfit(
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
                    state: state,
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
                style: GoogleFonts.outfit(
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
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: BloomColors.textDark,
            ),
          ),
          if (ovulPrediction.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              ovulPrediction,
              style: GoogleFonts.outfit(fontSize: 14, color: BloomColors.textMuted),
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
            style: GoogleFonts.outfit(fontSize: 11, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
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
            style: GoogleFonts.outfit(fontSize: 14, color: BloomColors.textDark),
          ),
          Text(
            value,
            style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: BloomColors.textDark),
          ),
        ],
      ),
    );
  }

  bool _hasAnyLogs(DailyLog log) {
    return log.flow != null || log.painLevel != null || log.symptoms.isNotEmpty || log.weight != null || log.temperature != null;
  }

  Widget _buildHealthSummary(DailyLog log) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Health Summary",
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: BloomColors.textDark,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (log.flow != null) _buildSummaryItem("Flow", log.flow!),
              if (log.painLevel != null) _buildSummaryItem("Pain Level", log.painLevel!.toString()),
              if (log.weight != null) _buildSummaryItem("Weight", "${log.weight} kg"),
              if (log.temperature != null) _buildSummaryItem("Temperature", "${log.temperature} °C"),
              if (log.symptoms.isNotEmpty) _buildSummaryItem("Symptoms", log.symptoms.join(", ")),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: GoogleFonts.outfit(fontSize: 14, color: BloomColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w600, color: BloomColors.textDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyInsights(FertilityPrediction prediction) {
    String insight = "Track your daily logs to see patterns over time.";
    if (prediction.status == FertilityStatus.high || prediction.status == FertilityStatus.ovulation) {
      insight = "You are currently in your fertile window. Energy levels may naturally be higher during this phase.";
    } else if (prediction.status == FertilityStatus.predictedPeriod) {
      insight = "Based on your history, your period is expected soon.";
    } else if (prediction.status == FertilityStatus.loggedPeriod) {
      insight = "Rest and hydrate. Your body is working hard during the menstrual phase.";
    } else if (prediction.cycleDay != null && prediction.cycleDay! > 14) {
       insight = "You are in the luteal phase. You might experience natural energy dips.";
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3E8FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline, color: Color(0xFF9333EA)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              insight,
              style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFF4C1D95)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineSection(DailyLog log) {
    // Collect all timeline events
    List<Map<String, dynamic>> events = [];
    
    // For simplicity, we just show Notes in the timeline, 
    // but this can be expanded to include exact timestamps of symptom logs, mood logs, etc.
    for (var note in log.notes) {
      events.add({
        "time": note.timestamp,
        "title": "Note Added",
        "desc": note.text,
      });
    }

    if (events.isEmpty) return const SizedBox.shrink();

    // Sort events by time
    events.sort((a, b) => a['time'].compareTo(b['time']));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Timeline",
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: BloomColors.textDark,
          ),
        ),
        const SizedBox(height: 16),
        ...events.map((e) {
          final timeStr = e['time'].toString().split("T").last.substring(0, 5); // Just HH:mm
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 60,
                  child: Text(
                    timeStr,
                    style: GoogleFonts.outfit(fontSize: 12, color: BloomColors.textMuted, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  width: 2,
                  height: 40,
                  color: BloomColors.primary.withOpacity(0.3),
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e['title'],
                        style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: BloomColors.textDark),
                      ),
                      Text(
                        e['desc'],
                        style: GoogleFonts.outfit(fontSize: 14, color: BloomColors.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }
}
