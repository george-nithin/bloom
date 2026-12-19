import 'dart:math' as math;

import 'calendar_date.dart';
import 'cycle_history_normalizer.dart';
import 'evidence_models.dart';
import 'reproductive_models.dart';

/// Authoritative calculator for cycle length and period length statistics.
///
/// Methodology:
/// - Valid inter-cycle intervals (`15..90` days, excluding pregnancy gaps) are
///   combined with an exponential recency-weighted average (`weight = 1.5^i`)
///   and rounded to the nearest whole day for [CycleStatistics.effectiveCycleLength].
/// - Arithmetic mean, median, sample standard deviation, shortest, longest, and
///   spread (`longest - shortest`) are exposed for analytics and predictions.
/// - Period length average is derived strictly from cycles with observed end
///   dates within the 15-day calculation boundary (never from assumed open-ended
///   fallback defaults or prolonged bleeding episodes).
/// - When fewer than 2 valid cycles exist, the user-provided/onboarding baseline
///   is classified as [EvidenceType.observed] from [EvidenceSource.onboardingBaseline]
///   (with `confidence: null` and explicit [MissingDataReason] flags), keeping
///   user-reported baselines strictly distinct from statistical predictions.
final class CycleStatisticsCalculator {
  static const String methodId = 'weighted_ema_15_90d_v1';
  static const String version = '1.1.0';
  static const double recencyDecayBase = 1.5;

  final Clock clock;

  const CycleStatisticsCalculator({this.clock = const SystemClock()});

  HealthResult<CycleStatistics> compute(NormalizedCycleHistory history) {
    final intervals = history.validIntervals;
    final lengths = intervals.map((e) => e.lengthDays).toList(growable: false);
    final missing = <MissingDataReason>[];
    final limitations = <String>[];
    final reviewFlags = <String>[
      'Exponential recency weighting (1.5^i) and 15–90 day interval filter require clinical review for irregular/PCOS populations.',
    ];

    if (history.statisticalCyclesAsc.isEmpty) {
      missing.add(MissingDataReason.noCyclesLogged);
    } else if (lengths.isEmpty) {
      missing.add(MissingDataReason.fewerThanTwoCycles);
    } else if (lengths.length < 2) {
      missing.add(MissingDataReason.fewerThanThreeCycles);
    }

    if (history.hasDuplicates) {
      missing.add(MissingDataReason.duplicateCycleStartFlagged);
    }
    if (history.hasOverlaps) {
      missing.add(MissingDataReason.overlappingCycleFlagged);
    }
    if (history.hasProlongedBleeding) {
      missing.add(MissingDataReason.prolongedBleedingFlagged);
      reviewFlags.add(
        'Prolonged observed bleeding (> ${CycleHistoryNormalizer.calculationPeriodBoundaryDays} days) uses an application-level review boundary and is excluded from normal period-length averages.',
      );
    }
    if (history.issues
        .any((i) => i.type == CycleDataIssueType.longUntrackedGapExcluded)) {
      missing.add(MissingDataReason.untrackedLongGapExcluded);
    }
    if (history.issues
        .any((i) => i.type == CycleDataIssueType.subMinimumIntervalExcluded)) {
      missing.add(MissingDataReason.subMinimumGapExcluded);
    }
    if (history.issues
        .any((i) => i.type == CycleDataIssueType.pregnancyGapExcluded)) {
      missing.add(MissingDataReason.pregnancyGapExcluded);
    }

    final bool usedFallbackCycle = lengths.isEmpty;
    final double weightedAvg;
    final double? arithmeticMean;
    final double? median;
    final double? stdDev;
    final int? shortest;
    final int? longest;
    final int? spread;

    if (usedFallbackCycle) {
      weightedAvg = history.fallbackCycleLength.toDouble();
      arithmeticMean = null;
      median = null;
      stdDev = null;
      shortest = null;
      longest = null;
      spread = null;
      limitations.add(
        'Fewer than two valid cycle starts recorded; using user/onboarding baseline cycle length (${history.fallbackCycleLength} days).',
      );
    } else {
      double weightedSum = 0;
      double totalWeight = 0;
      for (int i = 0; i < lengths.length; i++) {
        final w = math.pow(recencyDecayBase, i).toDouble();
        weightedSum += lengths[i] * w;
        totalWeight += w;
      }
      weightedAvg = weightedSum / totalWeight;
      arithmeticMean = lengths.reduce((a, b) => a + b) / lengths.length;

      final sorted = List<int>.from(lengths)..sort();
      median = sorted.length.isOdd
          ? sorted[sorted.length ~/ 2].toDouble()
          : (sorted[sorted.length ~/ 2 - 1] + sorted[sorted.length ~/ 2]) / 2.0;

      shortest = sorted.first;
      longest = sorted.last;
      spread = longest - shortest;

      if (lengths.length >= 2) {
        final variance = lengths
                .map((l) => math.pow(l - arithmeticMean!, 2))
                .reduce((a, b) => a + b) /
            (lengths.length - 1);
        stdDev = math.sqrt(variance);
      } else {
        stdDev = null;
      }
    }

    // Period length from observed/explicitly recorded periods within normal bounds.
    final observedPeriods = history.statisticalCyclesAsc
        .map((c) => c.observedPeriodLength)
        .whereType<int>()
        .toList(growable: false);

    final bool usedFallbackPeriod = observedPeriods.isEmpty;
    final double? observedMeanPeriod;
    final int effectivePeriodLen;
    if (usedFallbackPeriod) {
      observedMeanPeriod = null;
      effectivePeriodLen = history.fallbackPeriodLength;
      missing.add(MissingDataReason.noObservedPeriodLengths);
    } else {
      observedMeanPeriod =
          observedPeriods.reduce((a, b) => a + b) / observedPeriods.length;
      effectivePeriodLen = observedMeanPeriod
          .round()
          .clamp(1, CycleHistoryNormalizer.calculationPeriodBoundaryDays);
    }

    final stats = CycleStatistics(
      effectiveCycleLength: weightedAvg.round().clamp(
          CycleHistoryNormalizer.minValidCycleDays,
          CycleHistoryNormalizer.maxValidCycleDays),
      weightedAverageCycleLength: weightedAvg,
      arithmeticMeanCycleLength: arithmeticMean,
      medianCycleLength: median,
      standardDeviationDays: stdDev,
      shortestCycleDays: shortest,
      longestCycleDays: longest,
      variationSpreadDays: spread,
      effectivePeriodLength: effectivePeriodLen,
      observedMeanPeriodLength: observedMeanPeriod,
      validIntervalCount: lengths.length,
      observedPeriodCount: observedPeriods.length,
      usedFallbackCycleLength: usedFallbackCycle,
      usedFallbackPeriodLength: usedFallbackPeriod,
    );

    final recordIds = history.statisticalCyclesAsc
        .map((c) => c.id)
        .toList(growable: false);

    return HealthResult<CycleStatistics>(
      value: stats,
      evidenceType:
          usedFallbackCycle ? EvidenceType.observed : EvidenceType.calculated,
      source: usedFallbackCycle
          ? EvidenceSource.onboardingBaseline
          : EvidenceSource.cycleStatistics,
      inputRecordIds: recordIds,
      calculationMethod: methodId,
      calculationVersion: version,
      confidence: null, // Observed baseline or deterministic calculation
      calculatedAt: clock.nowUtc(),
      missingData: List.unmodifiable(missing),
      limitations: List.unmodifiable(limitations),
      clinicalReviewFlags: List.unmodifiable(reviewFlags),
    );
  }
}
