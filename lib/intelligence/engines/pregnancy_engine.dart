import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';
import '../data/pregnancy_data.dart';

/// Pregnancy intelligence engine.
///
/// Enriches the existing pregnancy mode with trimester milestones,
/// baby growth data, appointment reminders, warning signs, and
/// daily insights — all from static data, no network calls.
class PregnancyEngine {
  final HealthDataSnapshot snapshot;

  PregnancyEngine({required this.snapshot});

  PregnancyInsight? compute() {
    if (!snapshot.isPregnant || snapshot.pregnancyStartDate == null) {
      return null;
    }

    final start = snapshot.pregnancyStartDate!;
    final today = DateTime.now();
    final startUtc = DateTime.utc(start.year, start.month, start.day);
    final todayUtc = DateTime.utc(today.year, today.month, today.day);
    final elapsedDays = todayUtc.difference(startUtc).inDays;
    final currentWeek = elapsedDays < 0 ? 1 : ((elapsedDays ~/ 7) + 1).clamp(1, 42);
    final daysUntilDue = 280 - elapsedDays;

    final trimester = currentWeek <= 13
        ? 1
        : (currentWeek <= 27 ? 2 : 3);

    final measurements = PregnancyData.measurementsForWeek(currentWeek);
    final dueDate = start.add(const Duration(days: 280));

    return PregnancyInsight(
      currentWeek: currentWeek,
      currentTrimester: trimester,
      babySize: PregnancyData.babySizeForWeek(currentWeek),
      babyWeight: measurements.weight,
      babyLength: measurements.length,
      developmentalMilestones: PregnancyData.milestonesForWeek(currentWeek),
      suggestedAppointments: PregnancyData.upcomingAppointments(currentWeek)
          .map((a) => '${a.title} (Week ${a.week}): ${a.description}')
          .toList(),
      warningSignsForWeek: PregnancyData.warningSignsForWeek(currentWeek),
      nutritionTips: PregnancyData.nutritionTipsForWeek(currentWeek),
      exerciseTips: PregnancyData.exerciseTipsForWeek(currentWeek),
      dailyInsight: PregnancyData.dailyInsightForWeek(currentWeek),
      dueDate: dueDate,
      daysUntilDue: daysUntilDue.clamp(0, 280),
    );
  }
}
