import 'dart:math';
import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';
import 'learning_engine.dart';

/// Multi-factor ovulation prediction engine.
///
/// Replaces the simple `cycleLength - 14` formula with a Bayesian-style
/// probability model that incorporates temperature, cervical mucus,
/// LH test results, symptoms, and historical patterns.
class OvulationEngine {
  final HealthDataSnapshot snapshot;
  final LearningEngine learningEngine;

  OvulationEngine({
    required this.snapshot,
    required this.learningEngine,
  });

  /// Predict ovulation for the current/upcoming cycle.
  OvulationPrediction? predict() {
    final latest = snapshot.latestCycle;
    if (latest == null) return null;

    final lastStart = DateTime.tryParse(latest.startDate);
    if (lastStart == null) return null;

    final avgLen = snapshot.averageCycleLength.clamp(21, 90);
    final periodLen = snapshot.averagePeriodLength.clamp(1, 10);

    // Project forward if we're past the cycle length
    final daysSince = DateTime.now().difference(lastStart).inDays;
    DateTime cycleStart = lastStart;
    if (daysSince >= avgLen) {
      final n = daysSince ~/ avgLen;
      cycleStart = lastStart.add(Duration(days: n * avgLen));
    }

    // Base ovulation day from learning engine, clamped strictly after period
    final minOvDay = max(periodLen + 2, 8);
    final maxOvDay = max(minOvDay, avgLen - 10);
    final baseOvDay = learningEngine.averageOvulationDay
        .clamp(minOvDay.toDouble(), maxOvDay.toDouble());

    // Build probability map for a window strictly after the menstrual period
    final probMap = <DateTime, double>{};
    final windowStart = max(periodLen + 1, baseOvDay.round() - 5);
    final windowEnd = min(avgLen - 1, baseOvDay.round() + 4);

    for (int day = windowStart; day <= windowEnd; day++) {
      final date = cycleStart.add(Duration(days: day - 1));
      double prob = _baseProbability(day, baseOvDay);

      // Adjust based on daily log signals if available
      prob = _adjustForTemperature(date, prob);
      prob = _adjustForCervicalMucus(date, prob);
      prob = _adjustForLHTest(date, prob);
      prob = _adjustForSymptoms(date, prob);
      prob = _adjustForLifestyle(date, prob);

      probMap[_dateOnly(date)] = min(1.0, max(0.0, prob));
    }

    // Find peak day
    DateTime peakDay = cycleStart.add(Duration(days: baseOvDay.round() - 1));
    double peakProb = 0;
    probMap.forEach((date, prob) {
      if (prob > peakProb) {
        peakProb = prob;
        peakDay = date;
      }
    });

    // Confidence based on data quantity + consistency
    final ovDays = learningEngine.estimatedOvulationDays;
    double confidence = 0.3; // base
    if (ovDays.length >= 3) {
      final mean = ovDays.reduce((a, b) => a + b) / ovDays.length;
      final variance =
          ovDays.map((d) => pow(d - mean, 2)).reduce((a, b) => a + b) /
              ovDays.length;
      final cv = mean > 0 ? sqrt(variance) / mean : 1;
      confidence = min(
          0.9, 0.3 + (1 - cv) * 0.4 + min(0.2, ovDays.length * 0.025));
    }

    return OvulationPrediction(
      probabilityByDay: probMap,
      peakDay: peakDay,
      confidence: confidence,
    );
  }

  // ── Probability Distribution ─────────────────────────────────────────────

  /// Gaussian-like probability centered on the expected ovulation day.
  double _baseProbability(int cycleDay, double expectedDay) {
    final diff = (cycleDay - expectedDay).abs();
    // Narrow bell curve: sigma ~1.8 days
    return exp(-pow(diff, 2) / (2 * pow(1.8, 2)));
  }

  // ── Adjustment Factors ───────────────────────────────────────────────────

  /// Temperature rise suggests ovulation just occurred.
  double _adjustForTemperature(DateTime date, double prob) {
    final log = snapshot.logForDateTime(date);
    if (log == null || log.temperature == null) return prob;

    // Check for temperature rise compared to previous day
    final prevLog = snapshot.logForDateTime(date.subtract(const Duration(days: 1)));
    if (prevLog == null || prevLog.temperature == null) return prob;

    final rise = log.temperature! - prevLog.temperature!;
    if (rise >= 0.3) {
      // Significant rise → ovulation likely happened yesterday/today
      return min(1.0, prob + 0.15);
    }
    return prob;
  }

  /// Cervical mucus is one of the strongest ovulation indicators.
  double _adjustForCervicalMucus(DateTime date, double prob) {
    final log = snapshot.logForDateTime(date);
    if (log == null || log.cervicalMucus == null) return prob;

    switch (log.cervicalMucus?.toLowerCase()) {
      case 'egg_white':
      case 'egg white':
        return min(1.0, prob + 0.2); // strongest indicator
      case 'watery':
        return min(1.0, prob + 0.12);
      case 'creamy':
        return min(1.0, prob + 0.05);
      case 'sticky':
      case 'dry':
        return max(0.0, prob - 0.05);
      default:
        return prob;
    }
  }

  /// LH test is a direct hormonal indicator.
  double _adjustForLHTest(DateTime date, double prob) {
    final log = snapshot.logForDateTime(date);
    if (log == null || log.lhTestResult == null) return prob;

    switch (log.lhTestResult?.toLowerCase()) {
      case 'peak':
        return min(1.0, prob + 0.25); // ovulation within 24-36 hours
      case 'positive':
        return min(1.0, prob + 0.2);
      case 'negative':
        return max(0.0, prob - 0.05);
      default:
        return prob;
    }
  }

  /// Mid-cycle symptoms that correlate with ovulation.
  double _adjustForSymptoms(DateTime date, double prob) {
    final log = snapshot.logForDateTime(date);
    if (log == null) return prob;

    double adjustment = 0;

    final lowerSymptoms = log.symptoms.map((s) => s.toLowerCase()).toList();

    if (lowerSymptoms.any((s) =>
        s.contains('mittelschmerz') ||
        s.contains('ovulation pain') ||
        s.contains('one-sided pain'))) {
      adjustment += 0.1;
    }
    if (lowerSymptoms.any((s) => s.contains('spotting'))) {
      adjustment += 0.05; // mid-cycle spotting
    }

    // Libido from the new field
    if (log.libido?.toLowerCase() == 'high') {
      adjustment += 0.05;
    }

    return min(1.0, prob + adjustment);
  }

  /// Stress, illness, and poor sleep lower ovulation probability / may delay.
  double _adjustForLifestyle(DateTime date, double prob) {
    final log = snapshot.logForDateTime(date);
    if (log == null) return prob;

    double adjustment = 0;

    // Poor sleep might delay ovulation
    if (log.sleep != null && log.sleep! < 5) {
      adjustment -= 0.05;
    }

    // High stress
    final mood = log.mood?.toLowerCase();
    if (mood == 'stressed' || mood == 'angry') {
      adjustment -= 0.05;
    }

    // Illness
    if (log.illnessStatus != null && log.illnessStatus != 'none') {
      adjustment -= 0.08;
    }

    // Travel with timezone change
    if (log.travelStatus == 'timezone_change') {
      adjustment -= 0.05;
    }

    return max(0.0, prob + adjustment);
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
}
