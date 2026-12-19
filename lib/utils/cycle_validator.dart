import '../models/cycle.dart';

class CycleValidationError implements Exception {
  final String message;
  CycleValidationError(this.message);

  @override
  String toString() => message;
}

enum CycleValidationSeverity { error, warning }

enum CycleValidationIssueCode {
  missingStartDate,
  invalidStartDate,
  futureStartDate,
  invalidEndDate,
  endBeforeStart,
  periodLengthOutOfRange,
  duplicateStartDate,
  overlappingCycle,
}

class CycleValidationIssue {
  final CycleValidationIssueCode code;
  final CycleValidationSeverity severity;
  final String message;
  final String? conflictingCycleId;

  const CycleValidationIssue({
    required this.code,
    required this.severity,
    required this.message,
    this.conflictingCycleId,
  });
}

class CycleValidationResult {
  final List<CycleValidationIssue> errors;
  final List<CycleValidationIssue> warnings;
  final String? duplicateOfCycleId;
  final List<String> overlappingCycleIds;

  const CycleValidationResult({
    required this.errors,
    required this.warnings,
    this.duplicateOfCycleId,
    this.overlappingCycleIds = const [],
  });

  bool get isValid => errors.isEmpty;
  bool get hasWarnings => warnings.isNotEmpty;
  bool get hasOverlap => overlappingCycleIds.isNotEmpty;
  bool get isDuplicateStartDate => duplicateOfCycleId != null;

  String? get firstMessage {
    if (errors.isNotEmpty) return errors.first.message;
    if (warnings.isNotEmpty) return warnings.first.message;
    return null;
  }
}

class CycleWriteResult {
  final bool saved;
  final Cycle? savedCycle;
  final CycleValidationResult validation;
  final bool resolvedDuplicateByStartDate;

  const CycleWriteResult({
    required this.saved,
    this.savedCycle,
    required this.validation,
    this.resolvedDuplicateByStartDate = false,
  });
}

class CycleValidator {
  /// A 1-day period is clinically valid and must be accepted.
  static const int minPeriodLength = 1;

  /// Aligns with the Phase 2.1 bounded effective-end-date upper limit (1..15 days).
  static const int maxPeriodLength = 15;

  /// Fallback period length used only when computing bounded intervals for
  /// open-ended (`endDate == null`) cycles without a valid recorded periodLength.
  static const int defaultFallbackPeriodLength = 5;

  static const int maxCycleLength = 100;

  static final RegExp _isoDatePrefix = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Strictly parses a `YYYY-MM-DD` (or ISO-8601 timestamp prefix) into a
  /// UTC date-only [DateTime]. Rejects impossible calendar dates such as
  /// `2026-02-30` that `DateTime.tryParse` would otherwise roll forward.
  static DateTime? parseUtcDateOnly(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final datePart = trimmed.contains('T') ? trimmed.split('T').first : trimmed;
    final match = _isoDatePrefix.firstMatch(datePart);
    if (match == null) return null;

    final year = int.tryParse(match.group(1)!);
    final month = int.tryParse(match.group(2)!);
    final day = int.tryParse(match.group(3)!);
    if (year == null || month == null || day == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;

    final utc = DateTime.utc(year, month, day);
    if (utc.year != year || utc.month != month || utc.day != day) {
      return null;
    }
    return utc;
  }

  /// Formats a [DateTime] as a canonical `YYYY-MM-DD` string.
  static String formatUtcDateOnly(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  /// Resolves a bounded UTC date-only interval for [cycle] for calculation and
  /// overlap detection only, without mutating [cycle.endDate].
  ///
  /// Mirrors the Phase 2.1 bounded effective-end-date policy:
  /// 1. Explicit valid `endDate >= startDate` → `(startUtc, endUtc, isEndAssumed: false)`
  /// 2. Null/empty `endDate` → bounded by valid `periodLength` (`1..15`), else
  ///    `fallbackPeriodLength.clamp(1, 15)` → `(startUtc, assumedEndUtc, isEndAssumed: true)`
  static ({DateTime startUtc, DateTime effectiveEndUtc, bool isEndAssumed})?
      resolveBoundedInterval(
    Cycle cycle, {
    int fallbackPeriodLength = defaultFallbackPeriodLength,
  }) {
    final startUtc = parseUtcDateOnly(cycle.startDate);
    if (startUtc == null) return null;

    final rawEnd = cycle.endDate?.trim();
    if (rawEnd != null && rawEnd.isNotEmpty) {
      final endUtc = parseUtcDateOnly(rawEnd);
      if (endUtc != null && !endUtc.isBefore(startUtc)) {
        return (
          startUtc: startUtc,
          effectiveEndUtc: endUtc,
          isEndAssumed: false,
        );
      }
    }

    final recorded = cycle.periodLength;
    final int boundedLen;
    if (recorded != null &&
        recorded >= minPeriodLength &&
        recorded <= maxPeriodLength) {
      boundedLen = recorded;
    } else {
      boundedLen = (fallbackPeriodLength > 0
              ? fallbackPeriodLength
              : defaultFallbackPeriodLength)
          .clamp(minPeriodLength, maxPeriodLength);
    }

    final effectiveEndUtc = DateTime.utc(
      startUtc.year,
      startUtc.month,
      startUtc.day + boundedLen - 1,
    );
    return (
      startUtc: startUtc,
      effectiveEndUtc: effectiveEndUtc,
      isEndAssumed: true,
    );
  }

  /// Validates [newCycle] against [existingCycles] and returns a structured
  /// [CycleValidationResult] distinguishing blocking [errors] from reviewable
  /// [warnings] (such as duplicate start dates or overlapping intervals).
  static CycleValidationResult validate(
    Cycle newCycle,
    List<Cycle> existingCycles, {
    String? currentCycleIdToIgnore,
    bool allowFutureStartDate = false,
    DateTime? referenceDate,
    int fallbackPeriodLength = defaultFallbackPeriodLength,
  }) {
    final List<CycleValidationIssue> errors = [];
    final List<CycleValidationIssue> warnings = [];

    if (newCycle.startDate.trim().isEmpty) {
      errors.add(
        const CycleValidationIssue(
          code: CycleValidationIssueCode.missingStartDate,
          severity: CycleValidationSeverity.error,
          message: 'Period start date cannot be empty.',
        ),
      );
      return CycleValidationResult(errors: errors, warnings: warnings);
    }

    final startUtc = parseUtcDateOnly(newCycle.startDate);
    if (startUtc == null) {
      errors.add(
        const CycleValidationIssue(
          code: CycleValidationIssueCode.invalidStartDate,
          severity: CycleValidationSeverity.error,
          message: 'Invalid start date format.',
        ),
      );
      return CycleValidationResult(errors: errors, warnings: warnings);
    }

    final ref = referenceDate ?? DateTime.now();
    final todayUtc = DateTime.utc(ref.year, ref.month, ref.day);
    if (!allowFutureStartDate && startUtc.isAfter(todayUtc)) {
      errors.add(
        const CycleValidationIssue(
          code: CycleValidationIssueCode.futureStartDate,
          severity: CycleValidationSeverity.error,
          message: 'Period start date cannot be in the future.',
        ),
      );
    }

    final rawEnd = newCycle.endDate?.trim();
    if (rawEnd != null && rawEnd.isNotEmpty) {
      final endUtc = parseUtcDateOnly(rawEnd);
      if (endUtc == null) {
        errors.add(
          const CycleValidationIssue(
            code: CycleValidationIssueCode.invalidEndDate,
            severity: CycleValidationSeverity.error,
            message: 'Invalid end date format.',
          ),
        );
      } else if (endUtc.isBefore(startUtc)) {
        errors.add(
          const CycleValidationIssue(
            code: CycleValidationIssueCode.endBeforeStart,
            severity: CycleValidationSeverity.error,
            message: 'End date cannot be before start date.',
          ),
        );
      } else {
        final periodLength = endUtc.difference(startUtc).inDays + 1;
        if (periodLength < minPeriodLength || periodLength > maxPeriodLength) {
          errors.add(
            const CycleValidationIssue(
              code: CycleValidationIssueCode.periodLengthOutOfRange,
              severity: CycleValidationSeverity.error,
              message:
                  'Period length must be between $minPeriodLength and $maxPeriodLength days.',
            ),
          );
        }
      }
    } else if (newCycle.periodLength != null &&
        (newCycle.periodLength! < minPeriodLength ||
            newCycle.periodLength! > maxPeriodLength)) {
      errors.add(
        const CycleValidationIssue(
          code: CycleValidationIssueCode.periodLengthOutOfRange,
          severity: CycleValidationSeverity.error,
          message:
              'Period length must be between $minPeriodLength and $maxPeriodLength days.',
        ),
      );
    }

    if (errors.isNotEmpty) {
      return CycleValidationResult(errors: errors, warnings: warnings);
    }

    final startKey = formatUtcDateOnly(startUtc);
    String? duplicateOfCycleId;

    // 1. Check for an existing cycle with the same normalized UTC start date.
    for (final existing in existingCycles) {
      if (currentCycleIdToIgnore != null &&
          existing.id == currentCycleIdToIgnore) {
        continue;
      }
      if (newCycle.id.isNotEmpty && existing.id == newCycle.id) {
        continue;
      }
      final existingStart = parseUtcDateOnly(existing.startDate);
      if (existingStart == null) continue;
      if (formatUtcDateOnly(existingStart) == startKey) {
        duplicateOfCycleId = existing.id;
        warnings.add(
          CycleValidationIssue(
            code: CycleValidationIssueCode.duplicateStartDate,
            severity: CycleValidationSeverity.warning,
            message:
                'A period starting on $startKey already exists and will be updated.',
            conflictingCycleId: existing.id,
          ),
        );
        break;
      }
    }

    // 2. Check for overlapping intervals using bounded effective end dates.
    final newInterval = resolveBoundedInterval(
      newCycle,
      fallbackPeriodLength: fallbackPeriodLength,
    );
    final List<String> overlappingIds = [];

    if (newInterval != null) {
      for (final existing in existingCycles) {
        if (currentCycleIdToIgnore != null &&
            existing.id == currentCycleIdToIgnore) {
          continue;
        }
        if (newCycle.id.isNotEmpty && existing.id == newCycle.id) {
          continue;
        }
        if (duplicateOfCycleId != null && existing.id == duplicateOfCycleId) {
          continue;
        }

        final existingInterval = resolveBoundedInterval(
          existing,
          fallbackPeriodLength: fallbackPeriodLength,
        );
        if (existingInterval == null) continue;

        final overlaps =
            !newInterval.startUtc.isAfter(existingInterval.effectiveEndUtc) &&
            !newInterval.effectiveEndUtc.isBefore(existingInterval.startUtc);
        if (overlaps) {
          overlappingIds.add(existing.id);
          warnings.add(
            CycleValidationIssue(
              code: CycleValidationIssueCode.overlappingCycle,
              severity: CycleValidationSeverity.warning,
              message:
                  'This period overlaps with an existing period starting on '
                  '${formatUtcDateOnly(existingInterval.startUtc)}.',
              conflictingCycleId: existing.id,
            ),
          );
        }
      }
    }

    return CycleValidationResult(
      errors: errors,
      warnings: warnings,
      duplicateOfCycleId: duplicateOfCycleId,
      overlappingCycleIds: overlappingIds,
    );
  }

  /// Validates a single cycle before insertion or update.
  /// Throws [CycleValidationError] if invalid (or overlapping when [allowOverlap] is false).
  static void validateCycle(
    Cycle newCycle,
    List<Cycle> existingCycles, {
    String? currentCycleIdToIgnore,
    bool allowFutureStartDate = false,
    bool allowOverlap = false,
    DateTime? referenceDate,
    int fallbackPeriodLength = defaultFallbackPeriodLength,
  }) {
    final result = validate(
      newCycle,
      existingCycles,
      currentCycleIdToIgnore: currentCycleIdToIgnore,
      allowFutureStartDate: allowFutureStartDate,
      referenceDate: referenceDate,
      fallbackPeriodLength: fallbackPeriodLength,
    );
    if (!result.isValid) {
      throw CycleValidationError(result.errors.first.message);
    }
    if (result.hasOverlap && !allowOverlap) {
      throw CycleValidationError(
        result.warnings
            .firstWhere((w) => w.code == CycleValidationIssueCode.overlappingCycle)
            .message,
      );
    }
  }
}
