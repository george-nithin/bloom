import 'calendar_date.dart';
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
  static const String version = '1.0.0';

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

    // 1. Pregnancy / Postpartum override if active for this date.
    if (history.pregnancy.isPregnant) {
      final pregRes =
          gestationalAgeCalculator.resolve(history.pregnancy, asOf: date);
      final anchor = pregRes.value?.effectiveDatingAnchor ??
          history.pregnancy.lmpDate;
      if (anchor == null || date.isOnOrAfter(anchor)) {
        return DayReproductiveState(
          date: date,
          phase: HealthResult<CyclePhase>(
            value: CyclePhase.pregnant,
            evidenceType: EvidenceType.observed,
            source: EvidenceSource.userLog,
            inputRecordIds: pregRes.inputRecordIds,
            calculationMethod: methodId,
            calculationVersion: version,
            calculatedAt: clock.nowUtc(),
            applicableRange: DateRange(start: date, end: date),
          ),
          cycleDay: HealthResult<int>(
            value: null,
            evidenceType: EvidenceType.observed,
            source: EvidenceSource.userLog,
            inputRecordIds: const [],
            calculationMethod: methodId,
            calculationVersion: version,
            calculatedAt: clock.nowUtc(),
          ),
          fertilityBand: HealthResult<FertilityBand>(
            value: null,
            evidenceType: EvidenceType.observed,
            source: EvidenceSource.userLog,
            inputRecordIds: const [],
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
    }

    // 2. Empty history -> unknown state with explicit MissingDataReason.
    final cycles = history.statisticalCyclesAsc;
    if (cycles.isEmpty) {
      return _emptyDayState(date);
    }

    // 3. Check if date falls before the earliest recorded cycle.
    if (date.isBefore(cycles.first.startDate)) {
      return _emptyDayState(date, beforeFirstCycle: true);
    }

    // 4. Find the recorded cycle covering `date` (latest cycle with startDate <= date).
    int ownerIndex = cycles.length - 1;
    for (int i = cycles.length - 1; i >= 0; i--) {
      if (cycles[i].startDate.isOnOrBefore(date)) {
        ownerIndex = i;
        break;
      }
    }

    final ownerCycle = cycles[ownerIndex];
    final isHistoricalCycle = ownerIndex < cycles.length - 1;

    if (isHistoricalCycle) {
      final nextCycle = cycles[ownerIndex + 1];
      final actualCycleLen =
          nextCycle.startDate.daysSince(ownerCycle.startDate);
      return _resolveWithinSingleCycle(
        date: date,
        cycleStart: ownerCycle.startDate,
        cycleLength: actualCycleLen.clamp(15, 90),
        bleedingEnd: ownerCycle.effectiveEndDate,
        isEndAssumed: ownerCycle.isEndDateAssumed,
        isPredictedCycle: false,
        cycleId: ownerCycle.id,
        history: history,
        stats: stats,
      );
    }

    // 5. Latest (current) cycle or future projected cycles.
    final nextPredictedStart = periodPrediction.value?.predictedStartDate ??
        ownerCycle.startDate.addDays(stats.effectiveCycleLength);

    // 5a. Inside current cycle window (< nextPredictedStart)
    if (date.isBefore(nextPredictedStart)) {
      return _resolveWithinSingleCycle(
        date: date,
        cycleStart: ownerCycle.startDate,
        cycleLength: stats.effectiveCycleLength,
        bleedingEnd: ownerCycle.effectiveEndDate,
        isEndAssumed: ownerCycle.isEndDateAssumed,
        isPredictedCycle: false,
        cycleId: ownerCycle.id,
        history: history,
        stats: stats,
      );
    }

    // 5b. On or after nextPredictedStart, and `date <= today` => LATE PERIOD!
    // Never fabricate a phantom Cycle Day 1 while late.
    if (date.isOnOrBefore(today)) {
      final cycleDayNum = date.daysSince(ownerCycle.startDate) + 1;
      final daysLate = date.daysSince(nextPredictedStart);
      final lateLimitations = <String>[
        daysLate == 0
            ? 'Expected period date reached without a logged start.'
            : 'Period is $daysLate ${daysLate == 1 ? 'day' : 'days'} past the predicted start date; cycle day is not rolled over until bleeding is logged.',
      ];

      return DayReproductiveState(
        date: date,
        phase: HealthResult<CyclePhase>(
          value: CyclePhase.latePeriod,
          evidenceType: EvidenceType.predicted,
          source: EvidenceSource.periodPredictionModel,
          inputRecordIds: [ownerCycle.id],
          calculationMethod: methodId,
          calculationVersion: version,
          confidence: periodPrediction.confidence,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: date, end: date),
          limitations: lateLimitations,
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
          inputRecordIds: [ownerCycle.id],
          calculationMethod: methodId,
          calculationVersion: version,
          confidence: ConfidenceLevel.low,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: date, end: date),
          limitations: const [
            'Fertility timing is uncertain while a period is late.',
          ],
        ),
        isObservedPeriodDay: false,
        isAssumedPeriodDay: false,
        isPredictedPeriodDay: false,
        isOvulationDay: false,
        isFertileWindowDay: false,
      );
    }

    // 5c. Future calendar date (`date > today` and `date >= nextPredictedStart`):
    // Project cleanly into the matching future cycle span.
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
      cycleId: ownerCycle.id,
      history: history,
      stats: stats,
    );
  }

  DayReproductiveState _resolveWithinSingleCycle({
    required CalendarDate date,
    required CalendarDate cycleStart,
    required int cycleLength,
    required CalendarDate bleedingEnd,
    required bool isEndAssumed,
    required bool isPredictedCycle,
    required String cycleId,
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
    );
    final windowResult = fertilityCalculator.computeWindow(
      ovulationResult: ovResult,
      bleedingEndDate: bleedingEnd,
    );
    final bandResult = fertilityCalculator.bandForDate(
      date: date,
      windowResult: windowResult,
      isBleedingDay: isAnyBleeding,
    );

    final ovDate = ovResult.value?.estimatedOvulationDate;
    final isOvDay = !isAnyBleeding && ovDate != null && date == ovDate;
    final isFertile = !isAnyBleeding &&
        (windowResult.value?.contains(date) ?? false);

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
    } else if (isFertile) {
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

    return DayReproductiveState(
      date: date,
      phase: HealthResult<CyclePhase>(
        value: phase,
        evidenceType: phaseEvidence,
        source: isObservedPeriod
            ? EvidenceSource.userLog
            : EvidenceSource.periodPredictionModel,
        inputRecordIds: [cycleId],
        calculationMethod: methodId,
        calculationVersion: version,
        confidence: phaseConfidence,
        calculatedAt: clock.nowUtc(),
        applicableRange: DateRange(start: date, end: date),
      ),
      cycleDay: HealthResult<int>(
        value: cycleDayNum,
        evidenceType:
            isPredictedCycle ? EvidenceType.predicted : EvidenceType.calculated,
        source: isPredictedCycle
            ? EvidenceSource.periodPredictionModel
            : EvidenceSource.cycleStatistics,
        inputRecordIds: [cycleId],
        calculationMethod: methodId,
        calculationVersion: version,
        confidence: isPredictedCycle ? ovResult.confidence : null,
        calculatedAt: clock.nowUtc(),
        applicableRange: DateRange(start: date, end: date),
      ),
      fertilityBand: bandResult,
      isObservedPeriodDay: isObservedPeriod,
      isAssumedPeriodDay: isAssumedPeriod,
      isPredictedPeriodDay: isPredictedPeriod,
      isOvulationDay: isOvDay,
      isFertileWindowDay: isFertile,
    );
  }

  DayReproductiveState _emptyDayState(
    CalendarDate date, {
    bool beforeFirstCycle = false,
  }) {
    final missing = beforeFirstCycle
        ? const <MissingDataReason>[]
        : const [MissingDataReason.noCyclesLogged];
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
}
