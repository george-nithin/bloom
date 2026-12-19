import 'dart:math';
import '../../domain/reproductive/reproductive.dart';
import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';
import 'learning_engine.dart';

/// Multi-month forecast engine.
///
/// Projects 3 / 6 / 12 months of future cycles where confidence
/// decreases the further out the prediction.
class ForecastEngine {
  final HealthDataSnapshot snapshot;
  final LearningEngine learningEngine;

  ForecastEngine({
    required this.snapshot,
    required this.learningEngine,
  });

  double _confidenceToDouble(ConfidenceLevel? level) {
    return switch (level) {
      ConfidenceLevel.high => 0.85,
      ConfidenceLevel.moderate => 0.65,
      ConfidenceLevel.low => 0.40,
      ConfidenceLevel.insufficientData || null => 0.25,
    };
  }

  /// Forecast [count] future cycles starting from [fromDate].
  /// Defaults to the next predicted period start (anchored to SSOT when present
  /// on [snapshot] and suppressed during pregnancy or pre-first-period postpartum).
  List<ForecastedCycle> forecast({int count = 6, DateTime? fromDate}) {
    if (snapshot.isPregnant) return [];
    final ssotPredRes = snapshot.ssotPeriodPrediction;
    if (fromDate == null && ssotPredRes != null && ssotPredRes.value == null) {
      return [];
    }

    final nextPeriod = _nextPeriodStart(fromDate);
    if (nextPeriod == null) return [];

    final ssotStats = snapshot.ssotStatistics?.value;
    final avgLen = ssotStats != null
        ? ssotStats.effectiveCycleLength.toDouble()
        : (snapshot.averageCycleLength > 0
            ? snapshot.averageCycleLength.toDouble()
            : 28.0);
    final avgPeriodLen = ssotStats != null
        ? ssotStats.effectivePeriodLength
        : (snapshot.averagePeriodLength > 0 ? snapshot.averagePeriodLength : 5);

    // Base confidence from SSOT period prediction confidence (short-term)
    final baseConfidence = _confidenceToDouble(ssotPredRes?.confidence);

    // Seasonality to adjust each month's prediction
    final seasonality = learningEngine.seasonalityPattern;

    final forecasted = <ForecastedCycle>[];
    DateTime currentStart = nextPeriod;

    for (int i = 1; i <= count; i++) {
      // Confidence decays exponentially with each cycle out
      final decayFactor = pow(0.85, i - 1).toDouble();
      final confidence = (baseConfidence * decayFactor).clamp(0.1, 0.95);

      // Optionally adjust cycle length based on seasonal pattern
      final monthOfStart = currentStart.month;
      final seasonalLen =
          seasonality[monthOfStart] ?? avgLen;
      final effectiveLen = (avgLen * 0.7 + seasonalLen * 0.3);

      final end = currentStart.add(Duration(days: avgPeriodLen - 1));

      forecasted.add(ForecastedCycle(
        predictedStart: currentStart,
        predictedEnd: end,
        confidence: double.parse(confidence.toStringAsFixed(2)),
        cycleNumber: i,
      ));

      currentStart = currentStart.add(Duration(days: effectiveLen.round()));
    }

    return forecasted;
  }

  DateTime? _nextPeriodStart(DateTime? override) {
    if (override != null) return override;
    final ssotPred = snapshot.ssotPeriodPrediction?.value;
    if (ssotPred != null) {
      final d = ssotPred.predictedStartDate;
      return DateTime(d.year, d.month, d.day);
    }
    return null;
  }
}
