import 'dart:math';
import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';

/// Cycle stability engine.
///
/// Replaces simple "Regular/Irregular" classification with a scored
/// model based on the coefficient of variation (CV) of cycle lengths.
class StabilityEngine {
  final HealthDataSnapshot snapshot;

  StabilityEngine({required this.snapshot});

  StabilityResult compute() {
    final lengths = snapshot.cycleLengths;

    if (lengths.length < 2) {
      return const StabilityResult(
        score: 50,
        label: StabilityLabel.moderatelyVariable,
        trend: 'stable',
        coefficientOfVariation: 0,
      );
    }

    // ── Coefficient of Variation ─────────────────────────────────────────
    final mean = lengths.reduce((a, b) => a + b) / lengths.length;
    final variance =
        lengths.map((l) => pow(l - mean, 2)).reduce((a, b) => a + b) /
            (lengths.length - 1);
    final stdDev = sqrt(variance);
    final cv = mean > 0 ? (stdDev / mean) * 100 : 50; // as percentage

    // ── Score & Label ────────────────────────────────────────────────────
    int score;
    StabilityLabel label;

    if (cv < 5) {
      score = (95 - (cv * 1)).round().clamp(90, 100);
      label = StabilityLabel.highlyStable;
    } else if (cv < 10) {
      score = (85 - ((cv - 5) * 3)).round().clamp(70, 89);
      label = StabilityLabel.stable;
    } else if (cv < 20) {
      score = (65 - ((cv - 10) * 2.5)).round().clamp(40, 69);
      label = StabilityLabel.moderatelyVariable;
    } else if (cv < 30) {
      score = (35 - ((cv - 20) * 1.5)).round().clamp(20, 39);
      label = StabilityLabel.irregular;
    } else {
      score = max(5, (20 - ((cv - 30) * 0.5)).round());
      label = StabilityLabel.highlyIrregular;
    }

    // ── Trend: is stability improving or declining? ──────────────────────
    final trend = _computeTrend(lengths);

    return StabilityResult(
      score: score,
      label: label,
      trend: trend,
      coefficientOfVariation: cv.toDouble(),
    );
  }

  /// Check if a specific cycle is irregular relative to the average.
  /// Returns true if the cycle length deviates more than 2 days from average.
  bool isCycleIrregular(int cycleIndex) {
    final lengths = snapshot.cycleLengths;
    if (cycleIndex < 0 || cycleIndex >= lengths.length) return false;
    if (lengths.length < 2) return false;

    final mean = lengths.reduce((a, b) => a + b) / lengths.length;
    return (lengths[cycleIndex] - mean).abs() > 2;
  }

  String _computeTrend(List<int> lengths) {
    if (lengths.length < 4) return 'stable';

    // Split into two halves and compare their CV
    final half = lengths.length ~/ 2;
    final older = lengths.sublist(0, half);
    final newer = lengths.sublist(half);

    final olderCV = _cv(older);
    final newerCV = _cv(newer);

    if (newerCV < olderCV - 2) return 'improving';
    if (newerCV > olderCV + 2) return 'declining';
    return 'stable';
  }

  double _cv(List<int> values) {
    if (values.length < 2) return 0;
    final mean = values.reduce((a, b) => a + b) / values.length;
    final variance =
        values.map((v) => pow(v - mean, 2)).reduce((a, b) => a + b) /
            (values.length - 1);
    return mean > 0 ? (sqrt(variance) / mean) * 100 : 0;
  }
}
