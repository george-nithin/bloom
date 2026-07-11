import 'package:flutter/material.dart';

enum FertilityStatus {
  low,
  medium,
  high,
  ovulation,
  predictedPeriod,
  loggedPeriod,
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
    
    // Cycle Day
    final cycleDay = date.difference(cycleStart).inDays + 1;
    
    // Days since last period
    final daysSinceLastPeriod = cycleDay - 1;

    // Estimate the end of this cycle based on average cycle length
    final expectedNextPeriodStart = cycleStart.add(Duration(days: averageCycleLength));
    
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
}
