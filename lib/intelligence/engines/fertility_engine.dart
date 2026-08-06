import 'dart:math';
import '../models/prediction.dart';
import 'ovulation_engine.dart';

/// Probability-based fertility engine.
///
/// Replaces the fixed fertile window with a daily fertility score
/// based on biological sperm survival window and ovulation prediction.
class FertilityEngine {
  final OvulationEngine ovulationEngine;

  FertilityEngine({required this.ovulationEngine});

  /// Get fertility score for a specific date.
  FertilityScore scoreForDate(DateTime date) {
    final ovulation = ovulationEngine.predict();
    if (ovulation == null) {
      return const FertilityScore(
        level: FertilityLevel.low,
        score: 10,
        confidence: 0.15,
      );
    }

    final dateOnly = DateTime(date.year, date.month, date.day);
    final peakDay = DateTime(
      ovulation.peakDay.year,
      ovulation.peakDay.month,
      ovulation.peakDay.day,
    );

    final diff = dateOnly.difference(peakDay).inDays;

    // Biological fertility window:
    // Sperm can survive up to 5 days. Egg survives 12-24 hours.
    // Peak fertility: day of ovulation and day before
    // High: 2-3 days before ovulation
    // Medium: 4-5 days before, 1 day after
    // Low: everything else

    int score;
    FertilityLevel level;

    if (diff == 0 || diff == -1) {
      // Ovulation day or day before → peak
      score = 95;
      level = FertilityLevel.peak;
    } else if (diff >= -3 && diff <= -2) {
      // 2-3 days before → high
      score = 70 + (3 + diff) * 10; // 70-80
      level = FertilityLevel.high;
    } else if (diff == 1) {
      // Day after ovulation → medium-high (egg may still be viable)
      score = 55;
      level = FertilityLevel.high;
    } else if (diff >= -5 && diff <= -4) {
      // 4-5 days before → medium
      score = 35 + (5 + diff) * 10; // 35-45
      level = FertilityLevel.medium;
    } else if (diff == 2) {
      // 2 days after → low-medium
      score = 20;
      level = FertilityLevel.medium;
    } else {
      // Outside the window
      score = max(5, 15 - (diff.abs() - 5).clamp(0, 10) * 1);
      level = FertilityLevel.low;
    }

    // Adjust confidence based on ovulation prediction confidence
    final confidence = ovulation.confidence * 0.9;

    return FertilityScore(
      level: level,
      score: score,
      confidence: min(0.95, confidence),
    );
  }

  /// Get the fertile window boundaries.
  ({DateTime start, DateTime end, DateTime peak})? fertileWindow() {
    final ovulation = ovulationEngine.predict();
    if (ovulation == null) return null;

    final peak = ovulation.peakDay;
    return (
      start: peak.subtract(const Duration(days: 5)),
      end: peak.add(const Duration(days: 1)),
      peak: peak,
    );
  }
}
