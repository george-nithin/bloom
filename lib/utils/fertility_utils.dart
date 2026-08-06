
import '../state/bloom_state.dart';
import '../intelligence/health_intelligence_service.dart';
import '../intelligence/models/health_data_snapshot.dart';
import '../intelligence/models/prediction.dart';

enum FertilityStatus {
  low,
  medium,
  high,
  ovulation,
  predictedPeriod,
  loggedPeriod,
  irregularPeriod,
  unknown
}

class FertilityPrediction {
  final FertilityStatus status;
  final String pregnancyChance;
  final int? cycleDay;
  final DateTime? expectedOvulation;
  final int daysUntilNextPeriod;
  final int daysSinceLastPeriod;
  final int? pregnancyWeek; // Added for pregnancy tracking
  final int aiScore;

  FertilityPrediction({
    required this.status,
    required this.pregnancyChance,
    this.cycleDay,
    this.expectedOvulation,
    required this.daysUntilNextPeriod,
    required this.daysSinceLastPeriod,
    this.pregnancyWeek,
    required this.aiScore,
  });
}

class FertilityUtils {
  /// Analyzes a specific date against a user's cycle history to determine
  /// the fertility prediction and cycle details for that day, using the
  /// AI-powered HealthIntelligenceService.
  static FertilityPrediction predictForDate({
    required DateTime date,
    required BloomState state,
  }) {
    int? pregnancyWeek;
    if (state.pregnancyStartDate != null && !date.isBefore(state.pregnancyStartDate!)) {
      pregnancyWeek = (date.difference(state.pregnancyStartDate!).inDays / 7).floor();
    }

    if (state.cycles.isEmpty) {
      return FertilityPrediction(
        status: FertilityStatus.unknown,
        pregnancyChance: "Unknown",
        daysUntilNextPeriod: -1,
        daysSinceLastPeriod: -1,
        pregnancyWeek: pregnancyWeek,
        aiScore: 5,
      );
    }

    // Build a lightweight snapshot and intelligence service for the prediction.
    final snapshot = HealthDataSnapshot(
      cycles: state.cycles,
      averageCycleLength: state.cyLen > 0 ? state.cyLen : 28,
      averagePeriodLength: state.pLen > 0 ? state.pLen : 5,
      dailyLogs: state.dailyLogs,
      moodLogs: state.moods,
      events: state.events,
      userAge: state.age,
      height: state.height,
      weight: state.weight,
      stressLevel: state.stressLevel,
      dob: state.dob,
      isPregnant: state.isPregnant,
      pregnancyStartDate: state.pregnancyStartDate,
      isPostpartum: state.isPostpartum,
      postpartumStartDate: state.postpartumStartDate,
      tryingToConceive: state.tryingToConceive,
      createdAt: DateTime.now(),
    );
    final intelligenceService = HealthIntelligenceService.fromSnapshot(snapshot);

    final score = intelligenceService.fertilityForDate(date);
    final nextPeriod = intelligenceService.cyclePrediction?.predictedStartDate;
    final ovulation = intelligenceService.ovulationPrediction?.peakDay;

    // We also need `daysSinceLastPeriod`, `daysUntilNextPeriod`, and `cycleDay`.
    final sortedCycles = List.from(state.cycles)..sort((a, b) => b.startDate.compareTo(a.startDate));
    DateTime? lastRealCycleStart;
    for (var cycle in sortedCycles) {
      final start = DateTime.parse(cycle.startDate);
      if (!date.isBefore(start)) {
        lastRealCycleStart = start;
        break;
      }
    }

    int daysSinceLastPeriod = -1;
    int cycleDay = -1;
    if (lastRealCycleStart != null) {
      daysSinceLastPeriod = date.difference(lastRealCycleStart).inDays;
      final avg = snapshot.averageCycleLength;
      DateTime projectedStart = lastRealCycleStart;
      if (daysSinceLastPeriod >= avg) {
        int cyclesBetween = daysSinceLastPeriod ~/ avg;
        projectedStart = lastRealCycleStart.add(Duration(days: cyclesBetween * avg));
      }
      cycleDay = date.difference(projectedStart).inDays + 1;
    }

    int daysUntilNextPeriod = -1;
    if (nextPeriod != null) {
      daysUntilNextPeriod = nextPeriod.difference(date).inDays;
    }

    // Map AI FertilityLevel back to the UI's FertilityStatus
    FertilityStatus status;
    String pregnancyChance;
    
    // First check if it's a logged period day
    final isLoggedPeriodDay = state.getDailyLog(date.toIso8601String().split('T').first).isPeriodDay;
    
    if (isLoggedPeriodDay) {
      status = FertilityStatus.loggedPeriod;
      pregnancyChance = "Low";
    } else {
      switch (score.level) {
        case FertilityLevel.peak:
          status = FertilityStatus.ovulation;
          pregnancyChance = "High";
          break;
        case FertilityLevel.high:
          status = FertilityStatus.high;
          pregnancyChance = "High";
          break;
        case FertilityLevel.medium:
          status = FertilityStatus.medium;
          pregnancyChance = "Medium";
          break;
        case FertilityLevel.low:
          // Check if it's in predicted period
          if (nextPeriod != null && !date.isBefore(nextPeriod) && 
              date.isBefore(nextPeriod.add(Duration(days: snapshot.averagePeriodLength)))) {
            status = FertilityStatus.predictedPeriod;
          } else {
            status = FertilityStatus.low;
          }
          pregnancyChance = "Low";
          break;
      }
    }

    return FertilityPrediction(
      status: status,
      pregnancyChance: pregnancyChance,
      cycleDay: cycleDay,
      expectedOvulation: ovulation,
      daysUntilNextPeriod: daysUntilNextPeriod,
      daysSinceLastPeriod: daysSinceLastPeriod,
      pregnancyWeek: pregnancyWeek,
      aiScore: score.score,
    );
  }

  /// Predicts the start date of the next period based on AI cycle prediction.
  static DateTime? predictNextPeriodStart({
    required List<dynamic> cycles,
    required int averageCycleLength,
  }) {
    // We can leave this fallback as is, since it's mostly a backup if the state is missing.
    if (cycles.isEmpty) return null;
    
    final sortedCycles = List.from(cycles)..sort((a, b) => b.startDate.compareTo(a.startDate));
    final lastCycle = sortedCycles.first;
    final cycleStart = DateTime.parse(lastCycle.startDate);
    
    int daysSinceLastRealCycleStart = DateTime.now().difference(cycleStart).inDays;
    DateTime projectedCycleStart = cycleStart;
    
    if (daysSinceLastRealCycleStart >= averageCycleLength) {
      int cyclesBetween = daysSinceLastRealCycleStart ~/ averageCycleLength;
      projectedCycleStart = cycleStart.add(Duration(days: cyclesBetween * averageCycleLength));
    }
    
    return projectedCycleStart.add(Duration(days: averageCycleLength));
  }
}
