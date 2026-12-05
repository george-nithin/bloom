import 'calendar_date.dart';
import 'reproductive_models.dart';

/// Non-destructive normalizer for raw cycle records, daily biomarker logs,
/// and pregnancy history.
///
/// Design invariants:
/// 1. Original user records are NEVER modified or deleted.
/// 2. Duplicate start dates and overlapping periods are explicitly FLAGGED via
///    [CycleDataIssue] rather than silently merged or discarded.
/// 3. Null `endDate` entries are bounded safely to a finite effective end date
///    (`start + fallbackPeriodLength - 1`, capped at [maxPeriodLengthDays]) so
///    an open-ended period can never poison future dates.
/// 4. Inter-cycle intervals outside `[minValidCycleDays, maxValidCycleDays]` or
///    spanning a recorded pregnancy are excluded from statistical averages and
///    explicitly flagged.
final class CycleHistoryNormalizer {
  static const int minValidCycleDays = 15;
  static const int maxValidCycleDays = 90;
  static const int maxPeriodLengthDays = 15;

  const CycleHistoryNormalizer();

  NormalizedCycleHistory normalize(ReproductiveInput input) {
    final safeFallbackCycle = input.fallbackCycleLength.clamp(15, 90);
    final safeFallbackPeriod =
        input.fallbackPeriodLength.clamp(1, maxPeriodLengthDays);

    final issues = <CycleDataIssue>[];
    final parsed = <NormalizedCycle>[];

    for (final raw in input.cycles) {
      final start = CalendarDate.tryParse(raw.startDateRaw);
      if (start == null) {
        issues.add(CycleDataIssue(
          type: CycleDataIssueType.invalidStartDate,
          recordIds: [raw.id],
          message: 'Cycle ${raw.id} has an unparseable start date: "${raw.startDateRaw}".',
        ));
        continue;
      }

      CalendarDate? observedEnd;
      if (raw.endDateRaw != null && raw.endDateRaw!.trim().isNotEmpty) {
        final parsedEnd = CalendarDate.tryParse(raw.endDateRaw);
        if (parsedEnd == null) {
          issues.add(CycleDataIssue(
            type: CycleDataIssueType.invalidEndDate,
            recordIds: [raw.id],
            message: 'Cycle ${raw.id} has an unparseable end date: "${raw.endDateRaw}".',
          ));
        } else if (parsedEnd.isBefore(start)) {
          issues.add(CycleDataIssue(
            type: CycleDataIssueType.endBeforeStart,
            recordIds: [raw.id],
            message: 'Cycle ${raw.id} end date ($parsedEnd) precedes start date ($start).',
          ));
        } else {
          observedEnd = parsedEnd;
        }
      }

      final bool isEndAssumed;
      final CalendarDate effectiveEnd;
      final int? observedPeriodLen;

      if (observedEnd != null) {
        final spanDays = observedEnd.daysSince(start) + 1;
        final clampedSpan = spanDays.clamp(1, maxPeriodLengthDays);
        effectiveEnd = start.addDays(clampedSpan - 1);
        isEndAssumed = false;
        observedPeriodLen = spanDays <= maxPeriodLengthDays ? spanDays : null;
      } else {
        final recordedLen = raw.recordedPeriodLength;
        final fallbackLen =
            (recordedLen != null && recordedLen >= 1 && recordedLen <= maxPeriodLengthDays)
                ? recordedLen
                : safeFallbackPeriod;
        effectiveEnd = start.addDays(fallbackLen - 1);
        isEndAssumed = true;
        observedPeriodLen =
            (recordedLen != null && recordedLen >= 1 && recordedLen <= maxPeriodLengthDays)
                ? recordedLen
                : null;
        issues.add(CycleDataIssue(
          type: CycleDataIssueType.missingEndDate,
          recordIds: [raw.id],
          message:
              'Cycle ${raw.id} (${start.toIsoDateString()}) has no end date; bounded to $fallbackLen days for safe display.',
        ));
      }

      parsed.add(NormalizedCycle(
        original: raw,
        id: raw.id,
        startDate: start,
        observedEndDate: observedEnd,
        effectiveEndDate: effectiveEnd,
        isEndDateAssumed: isEndAssumed,
        observedPeriodLength: observedPeriodLen,
      ));
    }

    // Sort deterministically ascending by startDate, then observedEndDate, then id.
    parsed.sort((a, b) {
      final cmp = a.startDate.compareTo(b.startDate);
      if (cmp != 0) return cmp;
      if (a.observedEndDate != null && b.observedEndDate == null) return -1;
      if (a.observedEndDate == null && b.observedEndDate != null) return 1;
      return a.id.compareTo(b.id);
    });

    // Detect duplicate start dates and overlaps without deleting records.
    final startCounts = <CalendarDate, List<NormalizedCycle>>{};
    for (final c in parsed) {
      startCounts.putIfAbsent(c.startDate, () => []).add(c);
    }

    final duplicateIds = <String>{};
    for (final entry in startCounts.entries) {
      if (entry.value.length > 1) {
        final ids = entry.value.map((c) => c.id).toList();
        duplicateIds.addAll(ids);
        issues.add(CycleDataIssue(
          type: CycleDataIssueType.duplicateStartDate,
          recordIds: ids,
          message:
              'Multiple cycle records share start date ${entry.key.toIsoDateString()}; flagged for review rather than silently merged.',
        ));
      }
    }

    final overlappingIds = <String>{};
    for (int i = 0; i < parsed.length; i++) {
      for (int j = i + 1; j < parsed.length; j++) {
        final a = parsed[i];
        final b = parsed[j];
        if (a.startDate == b.startDate) continue; // already flagged as duplicate
        // Overlap if b.startDate <= a.effectiveEndDate
        if (b.startDate.isOnOrBefore(a.effectiveEndDate)) {
          overlappingIds.add(a.id);
          overlappingIds.add(b.id);
          issues.add(CycleDataIssue(
            type: CycleDataIssueType.overlappingCycle,
            recordIds: [a.id, b.id],
            message:
                'Cycle ${b.id} (${b.startDate}) overlaps with cycle ${a.id} (${a.startDate}..${a.effectiveEndDate}).',
          ));
        } else {
          break; // sorted by startDate, so no further j can overlap a
        }
      }
    }

    final flaggedAll = parsed
        .map((c) => NormalizedCycle(
              original: c.original,
              id: c.id,
              startDate: c.startDate,
              observedEndDate: c.observedEndDate,
              effectiveEndDate: c.effectiveEndDate,
              isEndDateAssumed: c.isEndDateAssumed,
              observedPeriodLength: c.observedPeriodLength,
              isDuplicateStart: duplicateIds.contains(c.id),
              isOverlapping: overlappingIds.contains(c.id),
            ))
        .toList(growable: false);

    // Build canonical statistical view (one representative per unique startDate)
    // without removing duplicates from allCyclesAsc.
    final seenStarts = <CalendarDate>{};
    final statisticalCycles = <NormalizedCycle>[];
    for (final c in flaggedAll) {
      if (seenStarts.add(c.startDate)) {
        statisticalCycles.add(c);
      }
    }

    // Collect pregnancy spans (active + historical) so gestation gaps do not
    // distort cycle length averages.
    final pregnancySpans = <PregnancySpan>[
      ...input.pregnancy.history,
      if (input.pregnancy.isPregnant && input.pregnancy.lmpDate != null)
        PregnancySpan(
          id: input.pregnancy.lmpRecordId ?? 'active_pregnancy',
          lmpDate: input.pregnancy.lmpDate!,
          endDate: null,
        ),
    ];

    final validIntervals = <CycleInterval>[];
    for (int i = 1; i < statisticalCycles.length; i++) {
      final prev = statisticalCycles[i - 1];
      final curr = statisticalCycles[i];
      final diff = curr.startDate.daysSince(prev.startDate);

      if (_spansPregnancy(prev.startDate, curr.startDate, pregnancySpans)) {
        issues.add(CycleDataIssue(
          type: CycleDataIssueType.pregnancyGapExcluded,
          recordIds: [prev.id, curr.id],
          message:
              'Interval ${prev.startDate}..${curr.startDate} ($diff days) spans a recorded pregnancy and was excluded from cycle averages.',
        ));
        continue;
      }

      if (diff < minValidCycleDays) {
        issues.add(CycleDataIssue(
          type: CycleDataIssueType.subMinimumIntervalExcluded,
          recordIds: [prev.id, curr.id],
          message:
              'Interval ${prev.startDate}..${curr.startDate} ($diff days) is below $minValidCycleDays days and was excluded from cycle averages.',
        ));
        continue;
      }

      if (diff > maxValidCycleDays) {
        issues.add(CycleDataIssue(
          type: CycleDataIssueType.longUntrackedGapExcluded,
          recordIds: [prev.id, curr.id],
          message:
              'Interval ${prev.startDate}..${curr.startDate} ($diff days) exceeds $maxValidCycleDays days (likely untracked gap) and was excluded from cycle averages.',
        ));
        continue;
      }

      validIntervals.add(CycleInterval(
        fromCycleId: prev.id,
        toCycleId: curr.id,
        startDate: prev.startDate,
        nextStartDate: curr.startDate,
        lengthDays: diff,
      ));
    }

    return NormalizedCycleHistory(
      allCyclesAsc: flaggedAll,
      statisticalCyclesAsc: List.unmodifiable(statisticalCycles),
      validIntervals: List.unmodifiable(validIntervals),
      issues: List.unmodifiable(issues),
      biomarkerLogs: Map.unmodifiable(input.biomarkerLogs),
      fallbackCycleLength: safeFallbackCycle,
      fallbackPeriodLength: safeFallbackPeriod,
      tryingToConceive: input.tryingToConceive,
      pregnancy: input.pregnancy,
    );
  }

  bool _spansPregnancy(
    CalendarDate intervalStart,
    CalendarDate intervalEnd,
    List<PregnancySpan> spans,
  ) {
    for (final span in spans) {
      // If a pregnancy LMP falls on or inside [intervalStart, intervalEnd),
      // this gap represents gestation/postpartum rather than a menstrual cycle.
      if (span.lmpDate.isOnOrAfter(intervalStart) &&
          span.lmpDate.isBefore(intervalEnd)) {
        return true;
      }
    }
    return false;
  }
}
