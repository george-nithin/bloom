import 'dart:math' as math;

import 'calendar_date.dart';
import 'evidence_models.dart';
import 'reproductive_models.dart';

/// Authoritative next-period predictor with explicit late-period semantics.
///
/// Key invariants:
/// - Never fabricates a "phantom" cycle when a period is late.
/// - Reports explicit [LatePeriodStatus] (`daysLate`, `isLongAbsence`,
///   `suggestPregnancyTestCheck`) so UI and clinical messaging stay accurate.
/// - Produces a qualitative [ConfidenceLevel] rather than invented probability
///   percentages.
final class PeriodPredictionCalculator {
  static const String methodId = 'anchored_period_prediction_v1';
  static const String version = '1.0.0';
  static const int longAbsenceDaysLateThreshold = 30;
  static const int longAbsenceElapsedThreshold = 60;

  final Clock clock;

  const PeriodPredictionCalculator({this.clock = const SystemClock()});

  HealthResult<PeriodPrediction> predict(
    NormalizedCycleHistory history,
    CycleStatistics stats, {
    CalendarDate? asOf,
  }) {
    final today = asOf ?? clock.today();
    final latest = history.latestCycle;

    if (latest == null) {
      return HealthResult<PeriodPrediction>(
        value: null,
        evidenceType: EvidenceType.predicted,
        source: EvidenceSource.periodPredictionModel,
        inputRecordIds: const [],
        calculationMethod: methodId,
        calculationVersion: version,
        confidence: ConfidenceLevel.insufficientData,
        calculatedAt: clock.nowUtc(),
        missingData: const [MissingDataReason.noCyclesLogged],
        limitations: const [
          'At least one period start date is required to estimate the next period.',
        ],
      );
    }

    final cycleLen = stats.effectiveCycleLength;
    final periodLen = stats.effectivePeriodLength;
    final predictedStart = latest.startDate.addDays(cycleLen);

    final sd = stats.standardDeviationDays ?? 0.0;
    final marginDays = math.max(1, (sd * 1.5).round());
    final earliest = predictedStart.subtractDays(marginDays);
    final latestExpected = predictedStart.addDays(marginDays);

    final daysUntil = predictedStart.daysSince(today);
    final elapsedSinceStart = today.daysSince(latest.startDate);
    final isLate = daysUntil < 0;
    final daysLate = isLate ? -daysUntil : 0;
    final isLongAbsence = isLate &&
        (daysLate > longAbsenceDaysLateThreshold ||
            elapsedSinceStart > longAbsenceElapsedThreshold);
    final suggestTest =
        history.tryingToConceive && isLate && daysLate >= 1;

    final lateStatus = LatePeriodStatus(
      isLate: isLate,
      daysLate: daysLate,
      isLongAbsence: isLongAbsence,
      suggestPregnancyTestCheck: suggestTest,
    );

    final confidence = _classifyConfidence(stats, isLongAbsence: isLongAbsence);
    final missing = <MissingDataReason>[];
    final limitations = <String>[];

    if (stats.usedFallbackCycleLength) {
      missing.add(MissingDataReason.fewerThanTwoCycles);
      limitations.add(
        'Prediction is based on your baseline cycle length (${stats.effectiveCycleLength} days) until at least two periods are logged.',
      );
    } else if (stats.validIntervalCount < 3) {
      missing.add(MissingDataReason.fewerThanThreeCycles);
      limitations.add(
        'Logging 3 or more cycles improves prediction stability.',
      );
    }

    if (isLongAbsence) {
      limitations.add(
        'More than $longAbsenceDaysLateThreshold days have elapsed past the expected date; prediction uncertainty is high until a new period or pregnancy is recorded.',
      );
    }

    final prediction = PeriodPrediction(
      anchorCycleStart: latest.startDate,
      predictedStartDate: predictedStart,
      earliestExpectedDate: earliest,
      latestExpectedDate: latestExpected,
      predictedPeriodLength: periodLen,
      daysUntilPredictedStart: daysUntil,
      lateStatus: lateStatus,
    );

    return HealthResult<PeriodPrediction>(
      value: prediction,
      evidenceType: EvidenceType.predicted,
      source: EvidenceSource.periodPredictionModel,
      inputRecordIds:
          history.statisticalCyclesAsc.map((c) => c.id).toList(growable: false),
      calculationMethod: methodId,
      calculationVersion: version,
      confidence: confidence,
      calculatedAt: clock.nowUtc(),
      applicableRange: prediction.predictedPeriodRange,
      missingData: List.unmodifiable(missing),
      limitations: List.unmodifiable(limitations),
      clinicalReviewFlags: const [
        'Expected start window uses ±max(1, round(1.5 * SD)); long-absence threshold (>30d late / >60d elapsed) should be reviewed clinically.',
      ],
    );
  }

  ConfidenceLevel _classifyConfidence(
    CycleStatistics stats, {
    required bool isLongAbsence,
  }) {
    if (stats.validIntervalCount == 0) return ConfidenceLevel.insufficientData;
    if (isLongAbsence || stats.validIntervalCount == 1) {
      return ConfidenceLevel.low;
    }

    final mean = stats.arithmeticMeanCycleLength ?? stats.effectiveCycleLength.toDouble();
    final sd = stats.standardDeviationDays ?? 0.0;
    final cvPct = mean > 0 ? (sd / mean) * 100.0 : 100.0;
    final spread = stats.variationSpreadDays ?? 0;

    if (cvPct >= 15.0 || spread > 9) return ConfidenceLevel.low;
    if (stats.validIntervalCount < 3 || cvPct >= 8.0 || spread > 5) {
      return ConfidenceLevel.moderate;
    }
    return ConfidenceLevel.high;
  }
}
