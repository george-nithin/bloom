import 'dart:math';
import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';
import 'cycle_prediction_engine.dart';
import 'learning_engine.dart';

/// Multi-month forecast engine.
///
/// Projects 3 / 6 / 12 months of future cycles where confidence
/// decreases the further out the prediction.
class ForecastEngine {
  final HealthDataSnapshot snapshot;
  final CyclePredictionEngine predictionEngine;
  final LearningEngine learningEngine;

  ForecastEngine({
    required this.snapshot,
    required this.predictionEngine,
    required this.learningEngine,
  });

  /// Forecast [count] future cycles starting from [fromDate].
  /// Defaults to the next predicted period start.
  List<ForecastedCycle> forecast({int count = 6, DateTime? fromDate}) {
    final nextPeriod = _nextPeriodStart(fromDate);
    if (nextPeriod == null) return [];

    final avgLen = predictionEngine.weightedAverageCycleLength;
    final avgPeriodLen =
        snapshot.averagePeriodLength > 0 ? snapshot.averagePeriodLength : 5;

    // Base confidence from the prediction engine (short-term)
    final baseConfidence = predictionEngine.confidence;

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
    final prediction = predictionEngine.predict();
    return prediction?.predictedStartDate;
  }
}
