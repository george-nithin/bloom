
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

  FertilityPrediction({
    required this.status,
    required this.pregnancyChance,
    this.cycleDay,
    this.expectedOvulation,
    required this.daysUntilNextPeriod,
    required this.daysSinceLastPeriod,
    this.pregnancyWeek,
  });
}

class FertilityUtils {
  /// Analyzes a specific date against a user's cycle history to determine
  /// the fertility prediction and cycle details for that day.
  static FertilityPrediction predictForDate({
    required DateTime date,
    required List<dynamic> cycles, // Expects List<Cycle>
    required int averageCycleLength,
    required int averagePeriodLength,
    required bool isLoggedPeriodDay,
    DateTime? pregnancyStartDate,
  }) {
    int? pregnancyWeek;
    if (pregnancyStartDate != null && !date.isBefore(pregnancyStartDate)) {
      pregnancyWeek = (date.difference(pregnancyStartDate).inDays / 7).floor();
    }

    if (cycles.isEmpty) {
      return FertilityPrediction(
        status: isLoggedPeriodDay ? FertilityStatus.loggedPeriod : FertilityStatus.unknown,
        pregnancyChance: "Unknown",
        daysUntilNextPeriod: -1,
        daysSinceLastPeriod: -1,
        pregnancyWeek: pregnancyWeek,
      );
    }

    // Sort cycles by start date (descending)
    final sortedCycles = List.from(cycles)..sort((a, b) => b.startDate.compareTo(a.startDate));

    // Find the cycle that the given date belongs to
    dynamic currentCycle;
    for (var cycle in sortedCycles) {
      final start = DateTime.parse(cycle.startDate);
      if (date.isAfter(start.subtract(const Duration(days: 1)))) {
        currentCycle = cycle;
        break;
      }
    }

    // If date is before all cycles, return unknown
    if (currentCycle == null) {
      return FertilityPrediction(
        status: FertilityStatus.unknown,
        pregnancyChance: "Unknown",
        daysUntilNextPeriod: -1,
        daysSinceLastPeriod: -1,
        pregnancyWeek: pregnancyWeek,
      );
    }

    final cycleStart = DateTime.parse(currentCycle.startDate);
    
    // Project the cycle start date forward to the cycle containing the queried date
    int daysSinceLastRealCycleStart = date.difference(cycleStart).inDays;
    
    // If we're past the average cycle length, we project future cycles
    DateTime projectedCycleStart = cycleStart;
    if (daysSinceLastRealCycleStart >= averageCycleLength) {
      int cyclesBetween = daysSinceLastRealCycleStart ~/ averageCycleLength;
      projectedCycleStart = cycleStart.add(Duration(days: cyclesBetween * averageCycleLength));
    }
    
    // Cycle Day relative to the projected cycle start
    final cycleDay = date.difference(projectedCycleStart).inDays + 1;
    
    // Days since last real period (user might want to know this, or relative to projected)
    // We'll keep it relative to the projected one for consistency in the UI
    final daysSinceLastPeriod = date.difference(cycleStart).inDays; // Actually, maybe keep this absolute

    // Estimate the end of this projected cycle based on average cycle length
    final expectedNextPeriodStart = projectedCycleStart.add(Duration(days: averageCycleLength));
    
    // Days until next period
    final daysUntilNextPeriod = expectedNextPeriodStart.difference(date).inDays;

    // Ovulation is typically 14 days before the start of the next period
    final expectedOvulation = expectedNextPeriodStart.subtract(const Duration(days: 14));
    
    // Fertile window: Ovulation day + 5 days before
    final fertileWindowStart = expectedOvulation.subtract(const Duration(days: 5));
    final fertileWindowEnd = expectedOvulation;

    FertilityStatus status;
    String pregnancyChance;

    if (isLoggedPeriodDay) {
      status = FertilityStatus.loggedPeriod;
      pregnancyChance = "Low";
    } else if (date.isAfter(expectedNextPeriodStart.subtract(const Duration(days: 1))) && 
               date.isBefore(expectedNextPeriodStart.add(Duration(days: averagePeriodLength)))) {
      // It's in the predicted period window of the next cycle
      status = FertilityStatus.predictedPeriod;
      pregnancyChance = "Low";
    } else if (date.year == expectedOvulation.year && 
               date.month == expectedOvulation.month && 
               date.day == expectedOvulation.day) {
      status = FertilityStatus.ovulation;
      pregnancyChance = "High";
    } else if (date.isAfter(fertileWindowStart.subtract(const Duration(days: 1))) && 
               date.isBefore(fertileWindowEnd.add(const Duration(days: 1)))) {
      status = FertilityStatus.high;
      pregnancyChance = "High";
    } else if (date.isAfter(fertileWindowStart.subtract(const Duration(days: 3))) && 
               date.isBefore(fertileWindowStart)) {
      status = FertilityStatus.medium;
      pregnancyChance = "Medium";
    } else {
      status = FertilityStatus.low;
      pregnancyChance = "Low";
    }

    // Overrides if it's the current cycle but the date is within the average period length
    // and hasn't been logged yet.
    if (!isLoggedPeriodDay && cycleDay <= averagePeriodLength) {
       status = FertilityStatus.predictedPeriod;
       pregnancyChance = "Low";
    }

    return FertilityPrediction(
      status: status,
      pregnancyChance: pregnancyChance,
      cycleDay: cycleDay,
      expectedOvulation: expectedOvulation,
      daysUntilNextPeriod: daysUntilNextPeriod,
      daysSinceLastPeriod: daysSinceLastPeriod,
      pregnancyWeek: pregnancyWeek,
    );
  }

  /// Predicts the start date of the next period based on cycle history.
  static DateTime? predictNextPeriodStart({
    required List<dynamic> cycles,
    required int averageCycleLength,
  }) {
    if (cycles.isEmpty) return null;
    
    final sortedCycles = List.from(cycles)..sort((a, b) => b.startDate.compareTo(a.startDate));
    final lastCycle = sortedCycles.first;
    final cycleStart = DateTime.parse(lastCycle.startDate);
    
    // Simplistic projection based on last cycle + average length
    // For a more advanced engine, we project forward if we're past the average length
    int daysSinceLastRealCycleStart = DateTime.now().difference(cycleStart).inDays;
    DateTime projectedCycleStart = cycleStart;
    
    if (daysSinceLastRealCycleStart >= averageCycleLength) {
      int cyclesBetween = daysSinceLastRealCycleStart ~/ averageCycleLength;
      projectedCycleStart = cycleStart.add(Duration(days: cyclesBetween * averageCycleLength));
    }
    
    return projectedCycleStart.add(Duration(days: averageCycleLength));
  }
}
