import 'dart:math';
import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';

/// Adaptive cycle prediction engine.
///
/// Replaces the simple `averageCycleLength` approach with a weighted
/// moving average that gives more weight to recent cycles, accounts for
/// variance, and produces a confidence-scored prediction.
class CyclePredictionEngine {
  final HealthDataSnapshot snapshot;

  CyclePredictionEngine({required this.snapshot});

  // ── Core: compute cycle lengths ──────────────────────────────────────────

  List<int> get _cycleLengths => snapshot.cycleLengths;

  // ── Weighted moving average ──────────────────────────────────────────────

  /// Compute a weighted average where recent cycles count more.
  /// Weights decay exponentially: most-recent gets weight N, next N-1, etc.
  double get weightedAverageCycleLength {
    final lengths = _cycleLengths;
    if (lengths.isEmpty) return snapshot.averageCycleLength.toDouble();
    if (lengths.length == 1) return lengths.first.toDouble();

    double weightedSum = 0;
    double totalWeight = 0;
    for (int i = 0; i < lengths.length; i++) {
      // Exponential recency: most recent cycle (last in list) gets highest weight
      final weight = pow(1.5, i).toDouble();
      weightedSum += lengths[i] * weight;
      totalWeight += weight;
    }
    return weightedSum / totalWeight;
  }

  // ── Variance & Standard Deviation ────────────────────────────────────────

  double get _variance {
    final lengths = _cycleLengths;
    if (lengths.length < 2) return 0;
    final mean = lengths.reduce((a, b) => a + b) / lengths.length;
    return lengths.map((l) => pow(l - mean, 2)).reduce((a, b) => a + b) /
        (lengths.length - 1);
  }

  double get standardDeviation => sqrt(_variance);

  // ── Confidence ───────────────────────────────────────────────────────────

  /// Confidence decreases with high variance and few data points.
  double get confidence {
    final lengths = _cycleLengths;
    if (lengths.isEmpty) return 0.15;
    if (lengths.length == 1) return 0.35;

    // Factor 1: data quantity (more cycles = more confident)
    final dataFactor = min(1.0, lengths.length / 12.0); // caps at 12 cycles

    // Factor 2: consistency (low CV = more confident)
    final mean = lengths.reduce((a, b) => a + b) / lengths.length;
    final cv = mean > 0 ? (standardDeviation / mean) : 1.0;
    final consistencyFactor = max(0.0, 1.0 - cv);

    // Combined: weighted 40% data, 60% consistency
    return min(0.95, (dataFactor * 0.4 + consistencyFactor * 0.6));
  }

  // ── Stability Score ──────────────────────────────────────────────────────

  int get cycleStabilityScore {
    final lengths = _cycleLengths;
    if (lengths.length < 2) return 50; // not enough data

    final mean = lengths.reduce((a, b) => a + b) / lengths.length;
    final cv = mean > 0 ? (standardDeviation / mean) * 100 : 50;

    if (cv < 5) return 95;
    if (cv < 10) return 80;
    if (cv < 20) return 55;
    if (cv < 30) return 30;
    return 10;
  }

  // ── Main Prediction ──────────────────────────────────────────────────────

  CyclePrediction? predict() {
    final latest = snapshot.latestCycle;
    if (latest == null) return null;

    final lastStart = DateTime.tryParse(latest.startDate);
    if (lastStart == null) return null;

    final avgLen = weightedAverageCycleLength;
    final stdDev = standardDeviation;

    // Project forward if we're past the predicted date
    final daysSince = DateTime.now().difference(lastStart).inDays;
    DateTime projectedStart = lastStart;
    if (daysSince >= avgLen.round()) {
      final cyclesBetween = daysSince ~/ avgLen.round();
      projectedStart =
          lastStart.add(Duration(days: (cyclesBetween * avgLen).round()));
    }

    final predictedStart =
        projectedStart.add(Duration(days: avgLen.round()));

    // Range based on standard deviation (±1.5 σ)
    final rangeMargin = max(1, (stdDev * 1.5).round());
    final earliest = predictedStart.subtract(Duration(days: rangeMargin));
    final latest2 = predictedStart.add(Duration(days: rangeMargin));

    // Expected delay: if recent cycles are trending longer, expect delay
    final expectedDelay = _computeExpectedDelay();

    return CyclePrediction(
      predictedStartDate: predictedStart,
      earliestExpected: earliest,
      latestExpected: latest2,
      confidence: confidence,
      expectedDelayDays: expectedDelay,
      cycleStabilityScore: cycleStabilityScore,
      weightedAverageCycleLength: avgLen,
    );
  }

  int _computeExpectedDelay() {
    final lengths = _cycleLengths;
    if (lengths.length < 3) return 0;

    // Compare last 2 cycles against the overall average
    final overall = lengths.reduce((a, b) => a + b) / lengths.length;
    final recentAvg =
        (lengths[lengths.length - 1] + lengths[lengths.length - 2]) / 2;
    return (recentAvg - overall).round();
  }
}
