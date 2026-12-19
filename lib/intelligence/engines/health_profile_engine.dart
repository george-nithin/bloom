import '../../domain/reproductive/reproductive.dart';
import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';
import 'learning_engine.dart';
import 'stability_engine.dart';

/// Personal health profile engine.
///
/// Aggregates all engine outputs into a continuously updated
/// [HealthProfile] that summarises a user's menstrual health patterns.
class HealthProfileEngine {
  final HealthDataSnapshot snapshot;
  final LearningEngine learningEngine;
  final StabilityEngine stabilityEngine;

  HealthProfileEngine({
    required this.snapshot,
    required this.learningEngine,
    required this.stabilityEngine,
  });

  double _confToDouble(ConfidenceLevel? level) {
    return switch (level) {
      ConfidenceLevel.high => 0.85,
      ConfidenceLevel.moderate => 0.65,
      ConfidenceLevel.low => 0.40,
      ConfidenceLevel.insufficientData || null => 0.25,
    };
  }

  HealthProfile compute() {
    final stability = stabilityEngine.compute();
    final ssotStats = snapshot.ssotStatistics?.value;
    final ssotOvRes = snapshot.ssotOvulation;
    final ssotPredRes = snapshot.ssotPeriodPrediction;

    return HealthProfile(
      averageCycleLength: ssotStats != null
          ? ssotStats.effectiveCycleLength.toDouble()
          : learningEngine.mean,
      averagePeriodLength: ssotStats != null
          ? ssotStats.effectivePeriodLength.toDouble()
          : _avgPeriodLength(),
      cycleStabilityScore: stability.score,
      painSeverityTrend: learningEngine.painTrend,
      flowTrend: learningEngine.flowTrend,
      moodTrend: learningEngine.moodTrend,
      sleepTrend: learningEngine.sleepTrend,
      stressTrend: learningEngine.stressTrend,
      predictionAccuracy: _estimatePredictionAccuracy(),
      ovulationConfidence: ssotOvRes?.value != null
          ? _confToDouble(ssotOvRes!.confidence)
          : 0.0,
      fertilityConfidence: ssotPredRes?.value != null
          ? _confToDouble(ssotPredRes!.confidence)
          : 0.0,
      totalCyclesTracked: snapshot.cycles.length,
    );
  }

  double _avgPeriodLength() {
    final lengths = snapshot.periodLengths;
    if (lengths.isEmpty) return 5;
    return lengths.reduce((a, b) => a + b) / lengths.length;
  }

  /// Estimate prediction accuracy by comparing past predicted starts
  /// with actual recorded starts.
  double _estimatePredictionAccuracy() {
    final cycles = snapshot.sortedCyclesAsc;
    if (cycles.length < 3) return 0.5; // not enough data

    int accurate = 0;
    int total = 0;

    for (int i = 1; i < cycles.length - 1; i++) {
      final actual = DateTime.tryParse(cycles[i + 1].startDate);
      final predicted = DateTime.tryParse(cycles[i].predictedStartDate ?? '');
      if (actual == null || predicted == null) continue;

      final error = (actual.difference(predicted).inDays).abs();
      total++;
      if (error <= 3) accurate++; // within 3 days = accurate
    }

    if (total == 0) return 0.5;
    return accurate / total;
  }
}
