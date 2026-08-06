import '../models/health_data_snapshot.dart';

import 'learning_engine.dart';
import 'stability_engine.dart';
import 'cycle_prediction_engine.dart';

/// Analytics Engine 2.0
///
/// Enriches existing analytics with trend lines, prediction accuracy
/// history, symptom heatmaps, consistency scores, and correlation data.
class AnalyticsEngine {
  final HealthDataSnapshot snapshot;
  final LearningEngine learningEngine;
  final StabilityEngine stabilityEngine;
  final CyclePredictionEngine predictionEngine;

  AnalyticsEngine({
    required this.snapshot,
    required this.learningEngine,
    required this.stabilityEngine,
    required this.predictionEngine,
  });

  // ── Cycle Length Trend Line ──────────────────────────────────────────────

  /// Returns (cycleNumber, cycleLength) pairs for charting.
  List<({int cycle, int length})> get cycleLengthTrend {
    final lengths = snapshot.cycleLengths;
    return List.generate(
      lengths.length,
      (i) => (cycle: i + 1, length: lengths[i]),
    );
  }

  // ── Prediction Accuracy History ──────────────────────────────────────────

  /// For each cycle where both predicted and actual starts exist,
  /// compute the error in days.
  List<({int cycleNumber, int errorDays})> get predictionAccuracyHistory {
    final cycles = snapshot.sortedCyclesAsc;
    final results = <({int cycleNumber, int errorDays})>[];
    int cycleNum = 1;

    for (int i = 1; i < cycles.length; i++) {
      final actual = DateTime.tryParse(cycles[i].startDate);
      final predicted =
          DateTime.tryParse(cycles[i - 1].predictedStartDate ?? '');
      if (actual != null && predicted != null) {
        results.add((
          cycleNumber: cycleNum,
          errorDays: actual.difference(predicted).inDays.abs(),
        ));
        cycleNum++;
      }
    }

    return results;
  }

  // ── Symptom Heatmap ──────────────────────────────────────────────────────

  /// Returns Map<symptom, Map<cycleDay(1-35), frequency>> for heatmap display.
  Map<String, Map<int, double>> get symptomHeatmap {
    final heatmap = <String, Map<int, double>>{};
    final cycles = snapshot.sortedCyclesAsc;

    for (final cycle in cycles) {
      final start = DateTime.tryParse(cycle.startDate);
      if (start == null) continue;

      for (int day = 1; day <= 35; day++) {
        final log = snapshot.logForDateTime(start.add(Duration(days: day - 1)));
        if (log == null) continue;

        for (final symptom in log.symptoms) {
          heatmap.putIfAbsent(symptom, () => {});
          heatmap[symptom]![day] = (heatmap[symptom]![day] ?? 0) + 1;
        }
      }
    }

    // Normalise by total cycles
    final total = cycles.length.toDouble().clamp(1, double.infinity);
    for (final symptom in heatmap.keys) {
      for (final day in heatmap[symptom]!.keys) {
        heatmap[symptom]![day] = heatmap[symptom]![day]! / total;
      }
    }

    return heatmap;
  }

  // ── Cycle Consistency Over Time ──────────────────────────────────────────

  /// Stability score per cycle (rolling window of 3 cycles).
  List<({int cycleNumber, int stabilityScore})> get cycleConsistencyOverTime {
    final lengths = snapshot.cycleLengths;
    final results = <({int cycleNumber, int stabilityScore})>[];

    for (int i = 2; i < lengths.length; i++) {
      final window = lengths.sublist(i - 2, i + 1);
      final mean = window.reduce((a, b) => a + b) / window.length;
      final variance = window
              .map((l) => (l - mean) * (l - mean))
              .reduce((a, b) => a + b) /
          window.length;
      final cv = mean > 0 ? (variance / (mean * mean)) * 100 : 50;
      final score = (100 - cv).clamp(0, 100).round();
      results.add((cycleNumber: i + 1, stabilityScore: score));
    }

    return results;
  }

  // ── Seasonality ──────────────────────────────────────────────────────────

  /// Returns average cycle length per month (1=Jan..12=Dec).
  Map<int, double> get seasonalityData => learningEngine.seasonalityPattern;

  // ── Monthly Summary ──────────────────────────────────────────────────────

  String monthSummary() {
    final lengths = snapshot.cycleLengths;
    if (lengths.isEmpty) return 'Not enough data yet. Keep logging!';

    final stability = stabilityEngine.compute();
    final painTrend = learningEngine.painTrend;
    final flowTrend = learningEngine.flowTrend;
    final trend = learningEngine.trendDirection;

    final parts = <String>[];
    parts.add('Your cycle averages ${learningEngine.mean.toStringAsFixed(1)} days.');
    parts.add('Stability: ${stability.labelText} (${stability.score}/100).');

    if (trend != 'stable') {
      parts.add('Cycles are ${trend == 'lengthening' ? 'getting longer' : 'getting shorter'}.');
    }
    if (painTrend == 'worsening') {
      parts.add('Pain is increasing — consider speaking to your doctor.');
    } else if (painTrend == 'improving') {
      parts.add('Pain has been improving. 🌟');
    }
    if (flowTrend == 'heavier') {
      parts.add('Flow has been heavier recently.');
    }

    return parts.join(' ');
  }
}
