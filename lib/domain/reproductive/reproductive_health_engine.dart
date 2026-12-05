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
  HealthResult<PeriodPrediction> predictNextPeriod(
    NormalizedCycleHistory history, {
    CycleStatistics? statistics,
    CalendarDate? asOf,
  }) {
    final stats = statistics ?? computeStatistics(history).value!;
    return periodPredictionCalculator.predict(history, stats, asOf: asOf);
  }

  /// Step 4: Estimate ovulation for the current (latest) cycle.
  HealthResult<OvulationEstimate> estimateCurrentOvulation(
    NormalizedCycleHistory history, {
    CycleStatistics? statistics,
  }) {
    final latest = history.latestCycle;
    final stats = statistics ?? computeStatistics(history).value!;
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
    CycleStatistics? statistics,
  }) {
    final latest = history.latestCycle;
    final ov = estimateCurrentOvulation(history, statistics: statistics);
    if (latest == null) {
      return fertilityWindowCalculator.computeWindow(
        ovulationResult: ov,
        bleedingEndDate: clock.today(),
      );
    }
    return fertilityWindowCalculator.computeWindow(
      ovulationResult: ov,
      bleedingEndDate: latest.effectiveEndDate,
    );
  }

  /// Step 6: Resolve complete reproductive state for any [CalendarDate].
  DayReproductiveState resolveDay(
    NormalizedCycleHistory history,
    CalendarDate date, {
    CycleStatistics? statistics,
    HealthResult<PeriodPrediction>? periodPrediction,
    CalendarDate? asOf,
  }) {
    final stats = statistics ?? computeStatistics(history).value!;
    final pred = periodPrediction ??
        periodPredictionCalculator.predict(history, stats, asOf: asOf);
    return dayPhaseResolver.resolveDay(
      history: history,
      stats: stats,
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
