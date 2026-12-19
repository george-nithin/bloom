import 'calendar_date.dart';
import 'cycle_history_normalizer.dart';
import 'evidence_models.dart';
import 'fertility_window_calculator.dart';
import 'gestational_age_calculator.dart';
import 'ovulation_calculator.dart';
import 'reproductive_models.dart';

/// Authoritative per-date resolver for cycle day, cycle phase, bleeding status,
/// fertile window membership, and pregnancy/postpartum override.
///
/// Guarantees that Home, Calendar, Day Details, and Fertility views all receive
/// the exact same [DayReproductiveState] for any `(history, date, asOf)`.
final class CycleDayPhaseResolver {
  static const String methodId = 'unified_day_phase_resolver_v1';
  static const String version = '1.1.0';

  final Clock clock;
  final OvulationCalculator ovulationCalculator;
  final FertilityWindowCalculator fertilityCalculator;
  final GestationalAgeCalculator gestationalAgeCalculator;

  const CycleDayPhaseResolver({
    this.clock = const SystemClock(),
    required this.ovulationCalculator,
    required this.fertilityCalculator,
    required this.gestationalAgeCalculator,
  });

  DayReproductiveState resolveDay({
    required NormalizedCycleHistory history,
    required CycleStatistics stats,
    required HealthResult<PeriodPrediction> periodPrediction,
    required CalendarDate date,
    CalendarDate? asOf,
  }) {
    final today = asOf ?? clock.today();

    // 1. Active pregnancy override.
    if (history.pregnancy.isPregnant) {
      final pregRes =
          gestationalAgeCalculator.resolve(history.pregnancy, asOf: date);
      final anchor = pregRes.value?.effectiveDatingAnchor ??
          history.pregnancy.lmpDate;
      if (anchor == null || date.isOnOrAfter(anchor)) {
        return _pregnancyOrPostpartumDay(
          date: date,
          phase: CyclePhase.pregnant,
          pregRes: pregRes,
        );
      }
    }

    // 2. Postpartum override (H2):
    // Respects isPostpartum & postpartumStartDate; never classifies postpartum
    // days as late menstrual-cycle days. Once a new cycle is recorded on/after
    // postpartumStartDate, dates on/after that new cycle resume normal tracking.
    if (!history.pregnancy.isPregnant &&
        history.pregnancy.isPostpartum &&
        history.pregnancy.postpartumStartDate != null) {
      final ppStart = history.pregnancy.postpartumStartDate!;
      if (date.isOnOrAfter(ppStart)) {
        NormalizedCycle? firstPostpartumCycle;
        for (final c in history.statisticalCyclesAsc) {
          if (c.startDate.isOnOrAfter(ppStart)) {
            firstPostpartumCycle = c;
            break;
          }
        }
        if (firstPostpartumCycle == null ||
            date.isBefore(firstPostpartumCycle.startDate)) {
          final pregRes =
              gestationalAgeCalculator.resolve(history.pregnancy, asOf: date);
          return _pregnancyOrPostpartumDay(
            date: date,
            phase: CyclePhase.postpartum,
            pregRes: pregRes,
          );
        }
      }
    }

    // 2b. Completed historical pregnancy span lookup (Defect 3C):
    // Recognizes dates falling inside a completed historical PregnancySpan
    // (e.g. querying a date during pregnancy while now postpartum before a new
    // period is logged) so they are never misclassified as CyclePhase.latePeriod.
    for (final span in history.pregnancy.history) {
      final afterStart = date.isOnOrAfter(span.lmpDate);
      final beforeEnd = span.endDate == null || date.isBefore(span.endDate!);
      if (afterStart && beforeEnd) {
        final historicalStatus = PregnancyStatus(
          isPregnant: false,
          isPostpartum: false,
          originalLmpDate: span.lmpDate,
          effectiveDatingAnchor: span.lmpDate,
        );
        final historicalRes = HealthResult<PregnancyStatus>(
          value: historicalStatus,
          evidenceType: EvidenceType.observed,
          source: EvidenceSource.userLog,
          inputRecordIds: [span.id],
          calculationMethod: methodId,
          calculationVersion: version,
          calculatedAt: clock.nowUtc(),
          applicableRange: span.endDate != null
              ? DateRange(start: span.lmpDate, end: span.endDate!)
              : null,
          limitations: [
            span.endDate != null
                ? 'Date falls within a completed historical pregnancy (${span.lmpDate}..${span.endDate}).'
                : 'Date falls within a recorded historical pregnancy starting ${span.lmpDate}.',
          ],
        );
        return _pregnancyOrPostpartumDay(
          date: date,
          phase: CyclePhase.pregnant,
          pregRes: historicalRes,
        );
      }
    }

    // 3. Empty history -> unknown state with explicit MissingDataReason.
    final cycles = history.statisticalCyclesAsc;
    if (cycles.isEmpty) {
      return _emptyDayState(date, periodPrediction: periodPrediction);
    }

    // 4. Date precedes the earliest recorded cycle.
    if (date.isBefore(cycles.first.startDate)) {
      return _emptyDayState(
        date,
        beforeFirstCycle: true,
        periodPrediction: periodPrediction,
      );
    }

    // 5. Find the recorded cycle covering `date` (latest cycle with startDate <= date).
    int ownerIndex = cycles.length - 1;
    for (int i = cycles.length - 1; i >= 0; i--) {
      if (cycles[i].startDate.isOnOrBefore(date)) {
        ownerIndex = i;
        break;
      }
    }

    final ownerCycle = cycles[ownerIndex];
    final isHistoricalCycle = ownerIndex < cycles.length - 1;

    // 6. Historical cycle handling (including M5: long untracked / pregnancy gaps).
    if (isHistoricalCycle) {
      final nextCycle = cycles[ownerIndex + 1];
      final actualCycleLen =
          nextCycle.startDate.daysSince(ownerCycle.startDate);

      final excludedMatch = _findExcludedInterval(
        history.excludedIntervals,
        fromId: ownerCycle.id,
        toId: nextCycle.id,
      );

      if (excludedMatch != null ||
          actualCycleLen > CycleHistoryNormalizer.maxValidCycleDays ||
          actualCycleLen < CycleHistoryNormalizer.minValidCycleDays) {
        return _resolveExcludedHistoricalSpan(
          date: date,
          ownerCycle: ownerCycle,
          nextCycle: nextCycle,
          excludedInterval: excludedMatch,
          history: history,
        );
      }

      return _resolveWithinSingleCycle(
        date: date,
        cycleStart: ownerCycle.startDate,
        cycleLength: actualCycleLen,
        bleedingEnd: ownerCycle.effectiveEndDate,
        isEndAssumed: ownerCycle.isEndDateAssumed,
        isPredictedCycle: false,
        relevantCycleIds: [ownerCycle.id, nextCycle.id],
        upstreamMissing: const [],
        upstreamReviewFlags: const [],
        history: history,
        stats: stats,
      );
    }

    // 7. Latest (current) cycle or future projected cycles.
    final nextPredictedStart = periodPrediction.value?.predictedStartDate ??
        ownerCycle.startDate.addDays(stats.effectiveCycleLength);

    // 7a. Inside current cycle window (`date < nextPredictedStart`).
    if (date.isBefore(nextPredictedStart)) {
      return _resolveWithinSingleCycle(
        date: date,
        cycleStart: ownerCycle.startDate,
        cycleLength: stats.effectiveCycleLength,
        bleedingEnd: ownerCycle.effectiveEndDate,
        isEndAssumed: ownerCycle.isEndDateAssumed,
        isPredictedCycle: false,
        relevantCycleIds: periodPrediction.inputRecordIds.isNotEmpty
            ? periodPrediction.inputRecordIds
            : [ownerCycle.id],
        upstreamMissing: periodPrediction.missingData,
        upstreamReviewFlags: periodPrediction.clinicalReviewFlags,
        history: history,
        stats: stats,
      );
    }

    // 7b. Exact predicted start date (`date == nextPredictedStart`) when `date <= today` (H3):
    // Consistent with PeriodPredictionCalculator (`isLate == false`, `daysLate == 0`, `isDueToday == true`).
    if (date == nextPredictedStart && date.isOnOrBefore(today)) {
      final cycleDayNum = date.daysSince(ownerCycle.startDate) + 1;
      final ids = _dedupeStrings(
        periodPrediction.inputRecordIds.isNotEmpty
            ? periodPrediction.inputRecordIds
            : [ownerCycle.id],
      );
      final missing = _dedupeMissing(periodPrediction.missingData);
      final reviewFlags = _dedupeStrings(periodPrediction.clinicalReviewFlags);
      final limitations = _dedupeStrings([
        ...periodPrediction.limitations,
        'Expected period start date — log bleeding if your period begins today.',
      ]);

      return DayReproductiveState(
        date: date,
        phase: HealthResult<CyclePhase>(
          value: CyclePhase.menstrual,
          evidenceType: EvidenceType.predicted,
          source: EvidenceSource.periodPredictionModel,
          inputRecordIds: ids,
          calculationMethod: methodId,
          calculationVersion: version,
          confidence: periodPrediction.confidence,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: date, end: date),
          missingData: missing,
          limitations: limitations,
          clinicalReviewFlags: reviewFlags,
        ),
        cycleDay: HealthResult<int>(
          value: cycleDayNum,
          evidenceType: EvidenceType.calculated,
          source: EvidenceSource.cycleStatistics,
          inputRecordIds: [ownerCycle.id],
          calculationMethod: methodId,
          calculationVersion: version,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: date, end: date),
          missingData: missing,
          clinicalReviewFlags: reviewFlags,
        ),
        fertilityBand: HealthResult<FertilityBand>(
          value: FertilityBand.low,
          evidenceType: EvidenceType.predicted,
          source: EvidenceSource.fertilityWindowModel,
          inputRecordIds: ids,
          calculationMethod: methodId,
          calculationVersion: version,
          confidence: periodPrediction.confidence,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: date, end: date),
          missingData: missing,
          limitations: const [
            'Fertility is typically low on the expected period start date.',
          ],
          clinicalReviewFlags: reviewFlags,
        ),
        isObservedPeriodDay: false,
        isAssumedPeriodDay: false,
        isPredictedPeriodDay: true,
        isOvulationDay: false,
        isFertileWindowDay: false,
      );
    }

    // 7c. Strictly past predicted start date (`date > nextPredictedStart`) and `date <= today` => LATE PERIOD!
    if (date.isAfter(nextPredictedStart) && date.isOnOrBefore(today)) {
      final cycleDayNum = date.daysSince(ownerCycle.startDate) + 1;
      final daysLate = date.daysSince(nextPredictedStart);
      final ids = _dedupeStrings(
        periodPrediction.inputRecordIds.isNotEmpty
            ? periodPrediction.inputRecordIds
            : [ownerCycle.id],
      );
      final missing = _dedupeMissing(periodPrediction.missingData);
      final reviewFlags = _dedupeStrings(periodPrediction.clinicalReviewFlags);
      final lateLimitations = _dedupeStrings([
        ...periodPrediction.limitations,
        'Period is $daysLate ${daysLate == 1 ? 'day' : 'days'} past the predicted start date; cycle day is not rolled over until bleeding is logged.',
      ]);

      return DayReproductiveState(
        date: date,
        phase: HealthResult<CyclePhase>(
          value: CyclePhase.latePeriod,
          evidenceType: EvidenceType.predicted,
          source: EvidenceSource.periodPredictionModel,
          inputRecordIds: ids,
          calculationMethod: methodId,
          calculationVersion: version,
          confidence: periodPrediction.confidence,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: date, end: date),
          missingData: missing,
          limitations: lateLimitations,
          clinicalReviewFlags: reviewFlags,
        ),
        cycleDay: HealthResult<int>(
          value: cycleDayNum,
          evidenceType: EvidenceType.calculated,
          source: EvidenceSource.cycleStatistics,
          inputRecordIds: [ownerCycle.id],
          calculationMethod: methodId,
          calculationVersion: version,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: date, end: date),
          missingData: missing,
          clinicalReviewFlags: reviewFlags,
        ),
        fertilityBand: HealthResult<FertilityBand>(
          value: FertilityBand.low,
          evidenceType: EvidenceType.predicted,
          source: EvidenceSource.fertilityWindowModel,
          inputRecordIds: ids,
          calculationMethod: methodId,
          calculationVersion: version,
          confidence: ConfidenceLevel.low,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: date, end: date),
          missingData: missing,
          limitations: const [
            'Fertility timing is uncertain while a period is late.',
          ],
          clinicalReviewFlags: reviewFlags,
        ),
        isObservedPeriodDay: false,
        isAssumedPeriodDay: false,
        isPredictedPeriodDay: false,
        isOvulationDay: false,
        isFertileWindowDay: false,
      );
    }

    // 7d. Future date (`date > today`) while the current period is ALREADY late (H1):
    // NEVER project a phantom menstrual, ovulation, or fertile phase from an
    // overdue predicted start date in the past!
    final isCurrentlyLate = today.isAfter(nextPredictedStart);
    if (isCurrentlyLate) {
      final ids = _dedupeStrings(
        periodPrediction.inputRecordIds.isNotEmpty
            ? periodPrediction.inputRecordIds
            : [ownerCycle.id],
      );
      final missing = _dedupeMissing([
        ...periodPrediction.missingData,
        MissingDataReason.latePeriodFutureUncertain,
      ]);
      final reviewFlags = _dedupeStrings(periodPrediction.clinicalReviewFlags);
      final limitations = _dedupeStrings([
        ...periodPrediction.limitations,
        'Future cycle phases cannot be reliably projected while the current period is overdue. Log your next period start date to resume future projections.',
      ]);

      return DayReproductiveState(
        date: date,
        phase: HealthResult<CyclePhase>(
          value: CyclePhase.unknown,
          evidenceType: EvidenceType.predicted,
          source: EvidenceSource.periodPredictionModel,
          inputRecordIds: ids,
          calculationMethod: methodId,
          calculationVersion: version,
          confidence: ConfidenceLevel.low,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: date, end: date),
          missingData: missing,
          limitations: limitations,
          clinicalReviewFlags: reviewFlags,
        ),
        cycleDay: HealthResult<int>(
          value: null,
          evidenceType: EvidenceType.predicted,
          source: EvidenceSource.periodPredictionModel,
          inputRecordIds: ids,
          calculationMethod: methodId,
          calculationVersion: version,
          confidence: ConfidenceLevel.low,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: date, end: date),
          missingData: missing,
          limitations: limitations,
          clinicalReviewFlags: reviewFlags,
        ),
        fertilityBand: HealthResult<FertilityBand>(
          value: null,
          evidenceType: EvidenceType.predicted,
          source: EvidenceSource.fertilityWindowModel,
          inputRecordIds: ids,
          calculationMethod: methodId,
          calculationVersion: version,
          confidence: ConfidenceLevel.low,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: date, end: date),
          missingData: missing,
          limitations: limitations,
          clinicalReviewFlags: reviewFlags,
        ),
        isObservedPeriodDay: false,
        isAssumedPeriodDay: false,
        isPredictedPeriodDay: false,
        isOvulationDay: false,
        isFertileWindowDay: false,
      );
    }

    // 7e. Future calendar date (`date > today` and `date >= nextPredictedStart`,
    // and current cycle is NOT overdue): project cleanly into future cycle spans.
    final cycleLen = stats.effectiveCycleLength;
    final offsetFromNext = date.daysSince(nextPredictedStart);
    final futureCycleIndex = offsetFromNext ~/ cycleLen;
    final projectedStart =
        nextPredictedStart.addDays(futureCycleIndex * cycleLen);
    final projectedBleedEnd =
        projectedStart.addDays(stats.effectivePeriodLength - 1);

    return _resolveWithinSingleCycle(
      date: date,
      cycleStart: projectedStart,
      cycleLength: cycleLen,
      bleedingEnd: projectedBleedEnd,
      isEndAssumed: true,
      isPredictedCycle: true,
      relevantCycleIds: periodPrediction.inputRecordIds.isNotEmpty
          ? periodPrediction.inputRecordIds
          : [ownerCycle.id],
      upstreamMissing: periodPrediction.missingData,
      upstreamReviewFlags: periodPrediction.clinicalReviewFlags,
      history: history,
      stats: stats,
    );
  }

  DayReproductiveState _resolveExcludedHistoricalSpan({
    required CalendarDate date,
    required NormalizedCycle ownerCycle,
    required NormalizedCycle nextCycle,
    required ExcludedCycleInterval? excludedInterval,
    required NormalizedCycleHistory history,
  }) {
    final log = history.biomarkerLogs[date];
    final explicitLogBleeding = log?.isPeriodDay ?? false;
    final inBleedSpan = date.isOnOrAfter(ownerCycle.startDate) &&
        date.isOnOrBefore(ownerCycle.effectiveEndDate);
    final cycleDayNum = date.daysSince(ownerCycle.startDate) + 1;

    final isObservedBleed =
        explicitLogBleeding || (inBleedSpan && !ownerCycle.isEndDateAssumed);
    final isAssumedBleed =
        !isObservedBleed && inBleedSpan && ownerCycle.isEndDateAssumed;

    final reason = excludedInterval?.reason;
    final missingReason = switch (reason) {
      IntervalExclusionReason.pregnancySpan =>
        MissingDataReason.pregnancyGapExcluded,
      IntervalExclusionReason.subMinimumGap =>
        MissingDataReason.subMinimumGapExcluded,
      _ => MissingDataReason.untrackedLongGapExcluded,
    };

    final ids = [ownerCycle.id, nextCycle.id];
    final spanDays = nextCycle.startDate.daysSince(ownerCycle.startDate);
    final limitation = reason == IntervalExclusionReason.pregnancySpan
        ? 'Historical interval ($spanDays days) spans a recorded pregnancy; menstrual phases are not fabricated across gestation.'
        : 'Historical interval ($spanDays days) exceeds normal cycle bounds; post-bleeding phases are marked unknown rather than fabricated.';

    if (isObservedBleed || isAssumedBleed) {
      return DayReproductiveState(
        date: date,
        phase: HealthResult<CyclePhase>(
          value: CyclePhase.menstrual,
          evidenceType:
              isObservedBleed ? EvidenceType.observed : EvidenceType.predicted,
          source: isObservedBleed
              ? EvidenceSource.userLog
              : EvidenceSource.periodPredictionModel,
          inputRecordIds: [ownerCycle.id],
          calculationMethod: methodId,
          calculationVersion: version,
          confidence: isObservedBleed ? null : ConfidenceLevel.low,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: date, end: date),
          missingData: [
            if (ownerCycle.isEndDateAssumed)
              MissingDataReason.openEndedPeriodAssumed,
            missingReason,
          ],
          limitations: [limitation],
        ),
        cycleDay: HealthResult<int>(
          value: cycleDayNum,
          evidenceType: EvidenceType.calculated,
          source: EvidenceSource.cycleStatistics,
          inputRecordIds: [ownerCycle.id],
          calculationMethod: methodId,
          calculationVersion: version,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: date, end: date),
        ),
        fertilityBand: HealthResult<FertilityBand>(
          value: FertilityBand.low,
          evidenceType: EvidenceType.predicted,
          source: EvidenceSource.fertilityWindowModel,
          inputRecordIds: ids,
          calculationMethod: methodId,
          calculationVersion: version,
          confidence: ConfidenceLevel.low,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: date, end: date),
          missingData: [missingReason],
          limitations: [limitation],
        ),
        isObservedPeriodDay: isObservedBleed,
        isAssumedPeriodDay: isAssumedBleed,
        isPredictedPeriodDay: false,
        isOvulationDay: false,
        isFertileWindowDay: false,
      );
    }

    return DayReproductiveState(
      date: date,
      phase: HealthResult<CyclePhase>(
        value: CyclePhase.unknown,
        evidenceType: EvidenceType.predicted,
        source: EvidenceSource.cycleStatistics,
        inputRecordIds: ids,
        calculationMethod: methodId,
        calculationVersion: version,
        confidence: ConfidenceLevel.insufficientData,
        calculatedAt: clock.nowUtc(),
        applicableRange: DateRange(start: date, end: date),
        missingData: [missingReason],
        limitations: [limitation],
      ),
      cycleDay: HealthResult<int>(
        value: cycleDayNum,
        evidenceType: EvidenceType.calculated,
        source: EvidenceSource.cycleStatistics,
        inputRecordIds: [ownerCycle.id],
        calculationMethod: methodId,
        calculationVersion: version,
        calculatedAt: clock.nowUtc(),
        applicableRange: DateRange(start: date, end: date),
        missingData: [missingReason],
        limitations: [limitation],
      ),
      fertilityBand: HealthResult<FertilityBand>(
        value: null,
        evidenceType: EvidenceType.predicted,
        source: EvidenceSource.fertilityWindowModel,
        inputRecordIds: ids,
        calculationMethod: methodId,
        calculationVersion: version,
        confidence: ConfidenceLevel.insufficientData,
        calculatedAt: clock.nowUtc(),
        applicableRange: DateRange(start: date, end: date),
        missingData: [missingReason],
        limitations: [limitation],
      ),
      isObservedPeriodDay: false,
      isAssumedPeriodDay: false,
      isPredictedPeriodDay: false,
      isOvulationDay: false,
      isFertileWindowDay: false,
    );
  }

  DayReproductiveState _resolveWithinSingleCycle({
    required CalendarDate date,
    required CalendarDate cycleStart,
    required int cycleLength,
    required CalendarDate bleedingEnd,
    required bool isEndAssumed,
    required bool isPredictedCycle,
    required List<String> relevantCycleIds,
    required List<MissingDataReason> upstreamMissing,
    required List<String> upstreamReviewFlags,
    required NormalizedCycleHistory history,
    required CycleStatistics stats,
  }) {
    final cycleDayNum = date.daysSince(cycleStart) + 1;
    final periodLen = bleedingEnd.daysSince(cycleStart) + 1;

    final log = history.biomarkerLogs[date];
    final explicitLogBleeding = log?.isPeriodDay ?? false;
    final inCycleBleedingSpan =
        date.isOnOrAfter(cycleStart) && date.isOnOrBefore(bleedingEnd);

    final bool isObservedPeriod;
    final bool isAssumedPeriod;
    final bool isPredictedPeriod;

    if (isPredictedCycle) {
      isObservedPeriod = false;
      isAssumedPeriod = false;
      isPredictedPeriod = inCycleBleedingSpan;
    } else if (explicitLogBleeding || (inCycleBleedingSpan && !isEndAssumed)) {
      isObservedPeriod = true;
      isAssumedPeriod = false;
      isPredictedPeriod = false;
    } else if (inCycleBleedingSpan && isEndAssumed) {
      isObservedPeriod = false;
      isAssumedPeriod = true;
      isPredictedPeriod = false;
    } else {
      isObservedPeriod = false;
      isAssumedPeriod = false;
      isPredictedPeriod = false;
    }

    final isAnyBleeding =
        isObservedPeriod || isAssumedPeriod || isPredictedPeriod;

    final ovResult = ovulationCalculator.estimateForCycle(
      cycleStart: cycleStart,
      cycleLength: cycleLength,
      periodLength: periodLen,
      history: history,
      stats: stats,
      relevantCycleRecordIds: relevantCycleIds,
    );
    final windowResult = fertilityCalculator.computeWindow(
      ovulationResult: ovResult,
      bleedingEndDate: bleedingEnd,
      isBleedingEndAssumed: isEndAssumed || isPredictedCycle,
    );
    final bandResult = fertilityCalculator.bandForDate(
      date: date,
      windowResult: windowResult,
      isBleedingDay: isAnyBleeding,
      isBleedingAssumed: isAssumedPeriod || isPredictedPeriod,
    );

    final ovDate = ovResult.value?.estimatedOvulationDate;
    final inFertileWindow = windowResult.value?.contains(date) ?? false;
    final isOvDay = ovDate != null && date == ovDate;
    // M1: Preserve full O-5..O fertile window even when overlapping bleeding;
    // distinguish overlap explicitly via `fertileOverlapsBleeding`.
    final fertileOverlapsBleeding = isAnyBleeding && inFertileWindow;

    final CyclePhase phase;
    final EvidenceType phaseEvidence;
    final ConfidenceLevel? phaseConfidence;

    if (isAnyBleeding) {
      phase = CyclePhase.menstrual;
      phaseEvidence =
          isObservedPeriod ? EvidenceType.observed : EvidenceType.predicted;
      phaseConfidence = isObservedPeriod ? null : ovResult.confidence;
    } else if (isOvDay) {
      phase = CyclePhase.ovulation;
      phaseEvidence = EvidenceType.predicted;
      phaseConfidence = ovResult.confidence;
    } else if (inFertileWindow) {
      phase = CyclePhase.fertileWindow;
      phaseEvidence = EvidenceType.predicted;
      phaseConfidence = ovResult.confidence;
    } else if (ovDate != null && date.isBefore(ovDate)) {
      phase = CyclePhase.follicular;
      phaseEvidence = EvidenceType.predicted;
      phaseConfidence = ovResult.confidence;
    } else {
      phase = CyclePhase.luteal;
      phaseEvidence = EvidenceType.predicted;
      phaseConfidence = ovResult.confidence;
    }

    // H5: Propagate upstream missingData, clinicalReviewFlags, inputRecordIds,
    // and limitations without duplicating entries.
    final mergedMissing = _dedupeMissing([
      ...upstreamMissing,
      if (!isPredictedCycle && isEndAssumed)
        MissingDataReason.openEndedPeriodAssumed,
      ...ovResult.missingData,
    ]);
    final mergedReviewFlags = _dedupeStrings([
      ...upstreamReviewFlags,
      ...ovResult.clinicalReviewFlags,
      ...windowResult.clinicalReviewFlags,
    ]);
    final mergedIds = _dedupeStrings([
      ...relevantCycleIds,
      ...ovResult.inputRecordIds,
    ]);
    final mergedLimitations = _dedupeStrings([
      if (fertileOverlapsBleeding) ...bandResult.limitations,
      if (!isObservedPeriod) ...ovResult.limitations,
    ]);

    return DayReproductiveState(
      date: date,
      phase: HealthResult<CyclePhase>(
        value: phase,
        evidenceType: phaseEvidence,
        source: isObservedPeriod
            ? EvidenceSource.userLog
            : EvidenceSource.periodPredictionModel,
        inputRecordIds: mergedIds,
        calculationMethod: methodId,
        calculationVersion: version,
        confidence: phaseConfidence,
        calculatedAt: clock.nowUtc(),
        applicableRange: DateRange(start: date, end: date),
        missingData: mergedMissing,
        limitations: mergedLimitations,
        clinicalReviewFlags: mergedReviewFlags,
      ),
      cycleDay: HealthResult<int>(
        value: cycleDayNum,
        evidenceType:
            isPredictedCycle ? EvidenceType.predicted : EvidenceType.calculated,
        source: isPredictedCycle
            ? EvidenceSource.periodPredictionModel
            : EvidenceSource.cycleStatistics,
        inputRecordIds: mergedIds,
        calculationMethod: methodId,
        calculationVersion: version,
        confidence: isPredictedCycle ? ovResult.confidence : null,
        calculatedAt: clock.nowUtc(),
        applicableRange: DateRange(start: date, end: date),
        missingData: isPredictedCycle ? mergedMissing : const [],
        clinicalReviewFlags: isPredictedCycle ? mergedReviewFlags : const [],
      ),
      fertilityBand: HealthResult<FertilityBand>(
        value: bandResult.value,
        evidenceType: bandResult.evidenceType,
        source: bandResult.source,
        inputRecordIds: mergedIds,
        calculationMethod: bandResult.calculationMethod,
        calculationVersion: bandResult.calculationVersion,
        confidence: bandResult.confidence,
        calculatedAt: bandResult.calculatedAt,
        applicableRange: bandResult.applicableRange,
        missingData: mergedMissing,
        limitations: bandResult.limitations,
        clinicalReviewFlags: mergedReviewFlags,
      ),
      isObservedPeriodDay: isObservedPeriod,
      isAssumedPeriodDay: isAssumedPeriod,
      isPredictedPeriodDay: isPredictedPeriod,
      isOvulationDay: isOvDay,
      isFertileWindowDay: inFertileWindow,
      fertileOverlapsBleeding: fertileOverlapsBleeding,
    );
  }

  DayReproductiveState _pregnancyOrPostpartumDay({
    required CalendarDate date,
    required CyclePhase phase,
    required HealthResult<PregnancyStatus> pregRes,
  }) {
    return DayReproductiveState(
      date: date,
      phase: HealthResult<CyclePhase>(
        value: phase,
        evidenceType: EvidenceType.observed,
        source: EvidenceSource.userLog,
        inputRecordIds: pregRes.inputRecordIds,
        calculationMethod: methodId,
        calculationVersion: version,
        calculatedAt: clock.nowUtc(),
        applicableRange: DateRange(start: date, end: date),
        missingData: pregRes.missingData,
        limitations: pregRes.limitations,
        clinicalReviewFlags: pregRes.clinicalReviewFlags,
      ),
      cycleDay: HealthResult<int>(
        value: null,
        evidenceType: EvidenceType.observed,
        source: EvidenceSource.userLog,
        inputRecordIds: pregRes.inputRecordIds,
        calculationMethod: methodId,
        calculationVersion: version,
        calculatedAt: clock.nowUtc(),
      ),
      fertilityBand: HealthResult<FertilityBand>(
        value: null,
        evidenceType: EvidenceType.observed,
        source: EvidenceSource.userLog,
        inputRecordIds: pregRes.inputRecordIds,
        calculationMethod: methodId,
        calculationVersion: version,
        calculatedAt: clock.nowUtc(),
      ),
      isObservedPeriodDay: false,
      isAssumedPeriodDay: false,
      isPredictedPeriodDay: false,
      isOvulationDay: false,
      isFertileWindowDay: false,
      pregnancyStatus: pregRes,
    );
  }

  DayReproductiveState _emptyDayState(
    CalendarDate date, {
    bool beforeFirstCycle = false,
    required HealthResult<PeriodPrediction> periodPrediction,
  }) {
    final missing = beforeFirstCycle
        ? const <MissingDataReason>[]
        : _dedupeMissing([
            MissingDataReason.noCyclesLogged,
            ...periodPrediction.missingData,
          ]);
    final limitations = beforeFirstCycle
        ? const ['Date precedes the earliest recorded cycle.']
        : const ['No period records have been logged yet.'];

    return DayReproductiveState(
      date: date,
      phase: HealthResult<CyclePhase>(
        value: CyclePhase.unknown,
        evidenceType: EvidenceType.predicted,
        source: EvidenceSource.onboardingBaseline,
        inputRecordIds: const [],
        calculationMethod: methodId,
        calculationVersion: version,
        confidence: ConfidenceLevel.insufficientData,
        calculatedAt: clock.nowUtc(),
        applicableRange: DateRange(start: date, end: date),
        missingData: missing,
        limitations: limitations,
      ),
      cycleDay: HealthResult<int>(
        value: null,
        evidenceType: EvidenceType.calculated,
        source: EvidenceSource.cycleStatistics,
        inputRecordIds: const [],
        calculationMethod: methodId,
        calculationVersion: version,
        calculatedAt: clock.nowUtc(),
        missingData: missing,
        limitations: limitations,
      ),
      fertilityBand: HealthResult<FertilityBand>(
        value: null,
        evidenceType: EvidenceType.predicted,
        source: EvidenceSource.fertilityWindowModel,
        inputRecordIds: const [],
        calculationMethod: methodId,
        calculationVersion: version,
        confidence: ConfidenceLevel.insufficientData,
        calculatedAt: clock.nowUtc(),
        missingData: missing,
        limitations: limitations,
      ),
      isObservedPeriodDay: false,
      isAssumedPeriodDay: false,
      isPredictedPeriodDay: false,
      isOvulationDay: false,
      isFertileWindowDay: false,
    );
  }

  ExcludedCycleInterval? _findExcludedInterval(
    List<ExcludedCycleInterval> excluded, {
    required String fromId,
    required String toId,
  }) {
    for (final e in excluded) {
      if (e.fromCycleId == fromId && e.toCycleId == toId) return e;
    }
    return null;
  }

  List<MissingDataReason> _dedupeMissing(Iterable<MissingDataReason> items) =>
      List.unmodifiable(items.toSet());

  List<String> _dedupeStrings(Iterable<String> items) =>
      List.unmodifiable(items.toSet());
}
