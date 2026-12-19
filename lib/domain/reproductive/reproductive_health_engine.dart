import 'calendar_date.dart';
import 'cycle_day_phase_resolver.dart';
import 'cycle_history_normalizer.dart';
import 'cycle_statistics_calculator.dart';
import 'evidence_models.dart';
import 'fertility_window_calculator.dart';
import 'gestational_age_calculator.dart';
import 'ovulation_calculator.dart';
import 'period_prediction_calculator.dart';
import 'reproductive_models.dart';

/// Composed Single Source of Truth (SSOT) facade for all shared reproductive
/// health calculations in Bloom.
///
/// Pure Dart, zero Flutter/Provider dependencies, fully deterministic via
/// injected [Clock].
final class ReproductiveHealthEngine {
  final Clock clock;
  final CycleHistoryNormalizer normalizer;
  final CycleStatisticsCalculator statisticsCalculator;
  final PeriodPredictionCalculator periodPredictionCalculator;
  final OvulationCalculator ovulationCalculator;
  final FertilityWindowCalculator fertilityWindowCalculator;
  final GestationalAgeCalculator gestationalAgeCalculator;
  final CycleDayPhaseResolver dayPhaseResolver;

  ReproductiveHealthEngine({
    Clock clock = const SystemClock(),
  }) : this._(
          clock: clock,
          normalizer: const CycleHistoryNormalizer(),
          statisticsCalculator: CycleStatisticsCalculator(clock: clock),
          periodPredictionCalculator: PeriodPredictionCalculator(clock: clock),
          ovulationCalculator: OvulationCalculator(clock: clock),
          fertilityWindowCalculator: FertilityWindowCalculator(clock: clock),
          gestationalAgeCalculator: GestationalAgeCalculator(clock: clock),
        );

  ReproductiveHealthEngine._({
    required this.clock,
    required this.normalizer,
    required this.statisticsCalculator,
    required this.periodPredictionCalculator,
    required this.ovulationCalculator,
    required this.fertilityWindowCalculator,
    required this.gestationalAgeCalculator,
  }) : dayPhaseResolver = CycleDayPhaseResolver(
          clock: clock,
          ovulationCalculator: ovulationCalculator,
          fertilityCalculator: fertilityWindowCalculator,
          gestationalAgeCalculator: gestationalAgeCalculator,
        );

  /// Step 1: Non-destructively normalize raw user input.
  NormalizedCycleHistory normalize(ReproductiveInput input) =>
      normalizer.normalize(input);

  /// Step 2: Compute authoritative cycle & period statistics.
  HealthResult<CycleStatistics> computeStatistics(
    NormalizedCycleHistory history,
  ) =>
      statisticsCalculator.compute(history);

  /// Step 3: Predict next period start, window, and late status.
  ///
  /// Automatically suspends predictions during active pregnancy or postpartum
  /// recovery prior to the first newly recorded postpartum cycle, and preserves
  /// full upstream statistics provenance.
  HealthResult<PeriodPrediction> predictNextPeriod(
    NormalizedCycleHistory history, {
    HealthResult<CycleStatistics>? statisticsResult,
    CalendarDate? asOf,
  }) {
    final statsRes = statisticsResult ?? computeStatistics(history);
    return periodPredictionCalculator.predict(history, statsRes, asOf: asOf);
  }

  /// Step 4: Estimate ovulation for the current (latest) cycle.
  ///
  /// Automatically suspends estimation during active pregnancy or postpartum
  /// recovery prior to the first newly recorded postpartum cycle.
  HealthResult<OvulationEstimate> estimateCurrentOvulation(
    NormalizedCycleHistory history, {
    HealthResult<CycleStatistics>? statisticsResult,
  }) {
    final statsRes = statisticsResult ?? computeStatistics(history);

    if (PeriodPredictionCalculator.isSuspendedForPregnancyOrPostpartum(history)) {
      final isPreg = history.pregnancy.isPregnant;
      return HealthResult<OvulationEstimate>(
        value: null,
        evidenceType: EvidenceType.predicted,
        source: EvidenceSource.ovulationEstimateModel,
        inputRecordIds: List.unmodifiable(<String>{
          if (history.pregnancy.lmpRecordId != null)
            history.pregnancy.lmpRecordId!,
          if (history.pregnancy.clinicianEddRecordId != null)
            history.pregnancy.clinicianEddRecordId!,
        }),
        calculationMethod: OvulationCalculator.methodId,
        calculationVersion: OvulationCalculator.version,
        confidence: ConfidenceLevel.insufficientData,
        calculatedAt: clock.nowUtc(),
        missingData: statsRes.missingData,
        limitations: [
          isPreg
              ? 'Ovulation estimation is paused during active pregnancy.'
              : 'Ovulation estimation is paused during postpartum recovery until your first postpartum period is recorded.',
        ],
        clinicalReviewFlags: statsRes.clinicalReviewFlags,
      );
    }

    final latest = history.latestCycle;
    final stats = statsRes.value!;
    if (latest == null) {
      return HealthResult<OvulationEstimate>(
        value: null,
        evidenceType: EvidenceType.predicted,
        source: EvidenceSource.ovulationEstimateModel,
        inputRecordIds: const [],
        calculationMethod: OvulationCalculator.methodId,
        calculationVersion: OvulationCalculator.version,
        confidence: ConfidenceLevel.insufficientData,
        calculatedAt: clock.nowUtc(),
        missingData: const [MissingDataReason.noCyclesLogged],
        limitations: const [
          'At least one period start date is required to estimate ovulation.',
        ],
      );
    }

    final periodLen = latest.effectiveEndDate.daysSince(latest.startDate) + 1;
    return ovulationCalculator.estimateForCycle(
      cycleStart: latest.startDate,
      cycleLength: stats.effectiveCycleLength,
      periodLength: periodLen,
      history: history,
      stats: stats,
    );
  }

  /// Step 5: Compute the clinical 6-day fertile window for the current cycle.
  HealthResult<FertilityWindow> computeCurrentFertileWindow(
    NormalizedCycleHistory history, {
    HealthResult<CycleStatistics>? statisticsResult,
  }) {
    final latest = history.latestCycle;
    final ov =
        estimateCurrentOvulation(history, statisticsResult: statisticsResult);
    if (latest == null || ov.value == null) {
      return fertilityWindowCalculator.computeWindow(
        ovulationResult: ov,
        bleedingEndDate: clock.today(),
      );
    }
    return fertilityWindowCalculator.computeWindow(
      ovulationResult: ov,
      bleedingEndDate: latest.effectiveEndDate,
      isBleedingEndAssumed: latest.isEndDateAssumed,
    );
  }

  /// Step 6: Resolve complete reproductive state for any [CalendarDate].
  DayReproductiveState resolveDay(
    NormalizedCycleHistory history,
    CalendarDate date, {
    HealthResult<CycleStatistics>? statisticsResult,
    HealthResult<PeriodPrediction>? periodPrediction,
    CalendarDate? asOf,
  }) {
    final statsRes = statisticsResult ?? computeStatistics(history);
    final pred = periodPrediction ??
        periodPredictionCalculator.predict(history, statsRes, asOf: asOf);
    return dayPhaseResolver.resolveDay(
      history: history,
      stats: statsRes.value!,
      periodPrediction: pred,
      date: date,
      asOf: asOf,
    );
  }

  /// Step 7: Resolve gestational age, trimester, and EDD with clinician precedence.
  HealthResult<PregnancyStatus> resolvePregnancy(
    PregnancyInput input, {
    CalendarDate? asOf,
  }) =>
      gestationalAgeCalculator.resolve(input, asOf: asOf);
}
