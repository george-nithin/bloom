import '../models/cycle.dart';
import 'date_extensions.dart';

class CycleValidationError implements Exception {
  final String message;
  CycleValidationError(this.message);

  @override
  String toString() => message;
}

class CycleValidator {
  static const int minPeriodLength = 2;
  static const int maxPeriodLength = 10;
  static const int maxCycleLength = 100; // Realistic upper limit for cycles

  /// Validates a single cycle before insertion or update.
  /// Throws [CycleValidationError] if invalid.
  static void validateCycle(
    Cycle newCycle,
    List<Cycle> existingCycles, {
    String? currentCycleIdToIgnore,
  }) {
    if (newCycle.startDate.isEmpty) {
      throw CycleValidationError('Period start date cannot be empty.');
    }

    final startDate = DateTime.tryParse(newCycle.startDate)?.dateOnly;
    if (startDate == null) {
      throw CycleValidationError('Invalid start date format.');
    }

    if (startDate.isAfter(DateTime.now().dateOnly)) {
      throw CycleValidationError('Period start date cannot be in the future.');
    }

    final endDate = newCycle.endDate != null && newCycle.endDate!.isNotEmpty
        ? DateTime.tryParse(newCycle.endDate!)?.dateOnly
        : null;

    if (endDate != null) {
      if (endDate.isBefore(startDate)) {
        throw CycleValidationError('End date cannot be before start date.');
      }

      final periodLength = endDate.difference(startDate).inDays + 1;
      if (periodLength < minPeriodLength) {
        throw CycleValidationError('Period length must be at least $minPeriodLength days.');
      }
      if (periodLength > maxPeriodLength) {
        throw CycleValidationError('Period length cannot exceed $maxPeriodLength days.');
      }
    }

    // Check for overlaps with existing cycles
    for (final cycle in existingCycles) {
      // If we are editing an existing cycle, ignore it in the overlap check
      if (currentCycleIdToIgnore != null && cycle.id == currentCycleIdToIgnore) {
        continue;
      }

      if (cycle.startDate.isEmpty) continue;

      final existingStart = DateTime.tryParse(cycle.startDate)?.dateOnly;
      if (existingStart == null) continue;

      final existingEnd = cycle.endDate != null && cycle.endDate!.isNotEmpty
          ? DateTime.tryParse(cycle.endDate!)?.dateOnly
          : null;

      // If the existing cycle has no end date, we assume a default length (e.g., 5 days) for overlap purposes.
      // Or we can just block overlaps strictly.
      final effectiveExistingEnd = existingEnd ?? existingStart.add(const Duration(days: 4));
      final effectiveNewEnd = endDate ?? startDate.add(const Duration(days: 4));

      // Overlap condition:
      // (Start A <= End B) and (End A >= Start B)
      if (!startDate.isAfter(effectiveExistingEnd) && !effectiveNewEnd.isBefore(existingStart)) {
        throw CycleValidationError('This period overlaps with an existing period.');
      }
    }
  }
}
