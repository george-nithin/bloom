import 'calendar_date.dart';
import 'reproductive_models.dart';

/// Non-destructive normalizer for raw cycle records, daily biomarker logs,
/// and pregnancy history.
///
/// Design invariants:
/// 1. Original user records are NEVER modified or deleted (`allCyclesAsc`).
/// 2. Duplicate start dates and overlapping cycles are explicitly FLAGGED via
///    [CycleDataIssue] rather than silently merged or discarded.
/// 3. Statistical cycle representatives (`statisticalCyclesAsc`) follow a
///    deterministic policy: one representative per unique start date (preferring
///    observed end date, then lexicographic ID), and anchored to the earliest
///    start of an overlapping bleeding cluster so overlapping records do not
///    falsely shift subsequent cycle-length intervals.
/// 4. Null `endDate` entries are bounded safely to a finite effective end date
///    (`start + fallbackPeriodLength - 1`, capped at [calculationPeriodBoundaryDays]).
/// 5. Observed bleeding exceeding [calculationPeriodBoundaryDays] (15 days —
///    an application-level review threshold, not a clinical diagnosis) preserves
///    the raw duration in [NormalizedCycle.rawObservedBleedingDays] and emits
///    [CycleDataIssueType.prolongedBleedingFlagged].
/// 6. Inter-cycle intervals excluded from statistical averages (`<15d`, `>90d`,
///    or spanning pregnancy) are preserved structurally in [excludedIntervals].
final class CycleHistoryNormalizer {
  static const int minValidCycleDays = 15;
  static const int maxValidCycleDays = 90;

  /// Application-level calculation boundary for bleeding duration (requires
  /// clinical review; NOT a universal clinical diagnostic threshold).
  static const int calculationPeriodBoundaryDays = 15;

  const CycleHistoryNormalizer();

  NormalizedCycleHistory normalize(ReproductiveInput input) {
    final safeFallbackCycle = input.fallbackCycleLength.clamp(15, 90);
    final safeFallbackPeriod =
        input.fallbackPeriodLength.clamp(1, calculationPeriodBoundaryDays);

    final issues = <CycleDataIssue>[];
    final parsed = <NormalizedCycle>[];

    for (final raw in input.cycles) {
      final start = CalendarDate.tryParse(raw.startDateRaw);
      if (start == null) {
        issues.add(CycleDataIssue(
          type: CycleDataIssueType.invalidStartDate,
          recordIds: [raw.id],
          message:
              'Cycle ${raw.id} has an unparseable start date: "${raw.startDateRaw}".',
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
            message:
                'Cycle ${raw.id} has an unparseable end date: "${raw.endDateRaw}".',
          ));
        } else if (parsedEnd.isBefore(start)) {
          issues.add(CycleDataIssue(
            type: CycleDataIssueType.endBeforeStart,
            recordIds: [raw.id],
            message:
                'Cycle ${raw.id} end date ($parsedEnd) precedes start date ($start).',
          ));
        } else {
          observedEnd = parsedEnd;
        }
      }

      final bool isEndAssumed;
      final CalendarDate effectiveEnd;
      final int? rawObservedDays;
      final bool isProlonged;
      final int? observedPeriodLen;

      if (observedEnd != null) {
        final spanDays = observedEnd.daysSince(start) + 1;
        rawObservedDays = spanDays;
        isEndAssumed = false;
        if (spanDays > calculationPeriodBoundaryDays) {
          isProlonged = true;
          effectiveEnd = start.addDays(calculationPeriodBoundaryDays - 1);
          observedPeriodLen = null; // Excluded from normal period-length mean
          issues.add(CycleDataIssue(
            type: CycleDataIssueType.prolongedBleedingFlagged,
            recordIds: [raw.id],
            message:
                'Cycle ${raw.id} (${start.toIsoDateString()}) records $spanDays bleeding days, exceeding the $calculationPeriodBoundaryDays-day application review boundary; raw duration preserved.',
          ));
        } else {
          isProlonged = false;
          effectiveEnd = observedEnd;
          observedPeriodLen = spanDays;
        }
      } else {
        final recordedLen = raw.recordedPeriodLength;
        final hasValidRecordedLen = recordedLen != null &&
            recordedLen >= 1 &&
            recordedLen <= calculationPeriodBoundaryDays;
        final fallbackLen =
            hasValidRecordedLen ? recordedLen : safeFallbackPeriod;
        effectiveEnd = start.addDays(fallbackLen - 1);
        isEndAssumed = true;
        rawObservedDays = recordedLen;
        isProlonged =
            recordedLen != null && recordedLen > calculationPeriodBoundaryDays;
        observedPeriodLen = hasValidRecordedLen ? recordedLen : null;
        issues.add(CycleDataIssue(
          type: CycleDataIssueType.missingEndDate,
          recordIds: [raw.id],
          message:
              'Cycle ${raw.id} (${start.toIsoDateString()}) has no end date; bounded to $fallbackLen days for safe calculation.',
        ));
        if (isProlonged) {
          issues.add(CycleDataIssue(
            type: CycleDataIssueType.prolongedBleedingFlagged,
            recordIds: [raw.id],
            message:
                'Cycle ${raw.id} recorded periodLength ($recordedLen days) exceeds the $calculationPeriodBoundaryDays-day application review boundary.',
          ));
        }
      }

      parsed.add(NormalizedCycle(
        original: raw,
        id: raw.id,
        startDate: start,
        observedEndDate: observedEnd,
        effectiveEndDate: effectiveEnd,
        isEndDateAssumed: isEndAssumed,
        rawObservedBleedingDays: rawObservedDays,
        isProlongedBleeding: isProlonged,
        observedPeriodLength: observedPeriodLen,
      ));
    }

    // Sort deterministically ascending by startDate:
    // 1. Earlier startDate first
    // 2. Observed endDate preferred over null endDate
    // 3. Among conflicting non-null observedEndDates on the same startDate,
    //    prefer the later observedEndDate (most complete observed bleeding span)
    // 4. Tie-break by lexicographic id
    parsed.sort((a, b) {
      final cmp = a.startDate.compareTo(b.startDate);
      if (cmp != 0) return cmp;
      if (a.observedEndDate != null && b.observedEndDate == null) return -1;
      if (a.observedEndDate == null && b.observedEndDate != null) return 1;
      if (a.observedEndDate != null && b.observedEndDate != null) {
        final endCmp = b.observedEndDate!.compareTo(a.observedEndDate!);
        if (endCmp != 0) return endCmp;
      }
      return a.id.compareTo(b.id);
    });

    // Detect duplicate start dates and conflicting observed end dates without deleting records.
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

        final distinctObservedEnds = entry.value
            .map((c) => c.observedEndDate)
            .whereType<CalendarDate>()
            .toSet();
        if (distinctObservedEnds.length > 1) {
          final sortedEnds = distinctObservedEnds.toList()..sort();
          issues.add(CycleDataIssue(
            type: CycleDataIssueType.conflictingDuplicateEndDates,
            recordIds: ids,
            message:
                'Duplicate cycle records on ${entry.key.toIsoDateString()} have conflicting observed end dates (${sortedEnds.map((d) => d.toIsoDateString()).join(', ')}); latest observed end date selected deterministically for statistical anchor.',
          ));
        }
      }
    }

    // Detect overlapping cycles (different start dates where b.startDate <= a.effectiveEndDate).
    final overlappingIds = <String>{};
    for (int i = 0; i < parsed.length; i++) {
      for (int j = i + 1; j < parsed.length; j++) {
        final a = parsed[i];
        final b = parsed[j];
        if (a.startDate == b.startDate) continue;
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
          break;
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
              rawObservedBleedingDays: c.rawObservedBleedingDays,
              isProlongedBleeding: c.isProlongedBleeding,
              observedPeriodLength: c.observedPeriodLength,
              isDuplicateStart: duplicateIds.contains(c.id),
              isOverlapping: overlappingIds.contains(c.id),
            ))
        .toList(growable: false);

    // Deterministic statistical representatives with chained overlap-cluster tracking:
    // - One representative per unique startDate (first in deterministic sort).
    // - Maintains a running maximum effective end date (`clusterMaxEnd`) across
    //   each overlapping bleeding cluster so chained overlaps (e.g. May 1–5,
    //   May 3–7, May 6–10) stay anchored to the earliest start (May 1) without
    //   shifting subsequent cycle intervals. All original records remain intact
    //   in `allCyclesAsc`.
    final statisticalCycles = <NormalizedCycle>[];
    CalendarDate? clusterMaxEnd;
    for (final c in flaggedAll) {
      if (statisticalCycles.isEmpty) {
        statisticalCycles.add(c);
        clusterMaxEnd = c.effectiveEndDate;
        continue;
      }
      final anchor = statisticalCycles.last;
      if (c.startDate == anchor.startDate ||
          c.startDate.isOnOrBefore(clusterMaxEnd!)) {
        if (c.effectiveEndDate.isAfter(clusterMaxEnd!)) {
          clusterMaxEnd = c.effectiveEndDate;
        }
        continue;
      }
      statisticalCycles.add(c);
      clusterMaxEnd = c.effectiveEndDate;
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
    final excludedIntervals = <ExcludedCycleInterval>[];

    for (int i = 1; i < statisticalCycles.length; i++) {
      final prev = statisticalCycles[i - 1];
      final curr = statisticalCycles[i];
      final diff = curr.startDate.daysSince(prev.startDate);
      final hasQualityIssue = prev.isDuplicateStart ||
          prev.isOverlapping ||
          curr.isDuplicateStart ||
          curr.isOverlapping;

      if (_spansPregnancy(prev.startDate, curr.startDate, pregnancySpans)) {
        excludedIntervals.add(ExcludedCycleInterval(
          fromCycleId: prev.id,
          toCycleId: curr.id,
          startDate: prev.startDate,
          nextStartDate: curr.startDate,
          lengthDays: diff,
          reason: IntervalExclusionReason.pregnancySpan,
          involvesPregnancy: true,
          involvesDataQualityIssue: hasQualityIssue,
        ));
        issues.add(CycleDataIssue(
          type: CycleDataIssueType.pregnancyGapExcluded,
          recordIds: [prev.id, curr.id],
          message:
              'Interval ${prev.startDate}..${curr.startDate} ($diff days) spans a recorded pregnancy and was excluded from cycle averages.',
        ));
        continue;
      }

      if (diff < minValidCycleDays) {
        excludedIntervals.add(ExcludedCycleInterval(
          fromCycleId: prev.id,
          toCycleId: curr.id,
          startDate: prev.startDate,
          nextStartDate: curr.startDate,
          lengthDays: diff,
          reason: IntervalExclusionReason.subMinimumGap,
          involvesPregnancy: false,
          involvesDataQualityIssue: true,
        ));
        issues.add(CycleDataIssue(
          type: CycleDataIssueType.subMinimumIntervalExcluded,
          recordIds: [prev.id, curr.id],
          message:
              'Interval ${prev.startDate}..${curr.startDate} ($diff days) is below $minValidCycleDays days and was excluded from cycle averages.',
        ));
        continue;
      }

      if (diff > maxValidCycleDays) {
        excludedIntervals.add(ExcludedCycleInterval(
          fromCycleId: prev.id,
          toCycleId: curr.id,
          startDate: prev.startDate,
          nextStartDate: curr.startDate,
          lengthDays: diff,
          reason: IntervalExclusionReason.longUntrackedGap,
          involvesPregnancy: false,
          involvesDataQualityIssue: hasQualityIssue,
        ));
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
      excludedIntervals: List.unmodifiable(excludedIntervals),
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
      if (span.lmpDate.isOnOrAfter(intervalStart) &&
          span.lmpDate.isBefore(intervalEnd)) {
        return true;
      }
    }
    return false;
  }
}
