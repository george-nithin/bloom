import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';

/// Lifestyle assessment engine.
///
/// Scores current sleep, stress, and activity levels; then produces
/// adjustment factors that the CyclePrediction and Ovulation engines
/// can use to modify their output.
class LifestyleEngine {
  final HealthDataSnapshot snapshot;

  LifestyleEngine({required this.snapshot});

  LifestyleAssessment assess() {
    final sleepScore = _sleepScore();
    final stressScore = _stressScore();
    final activityScore = _activityScore();
    final overallScore = ((sleepScore + stressScore + activityScore) / 3).round();

    final adjustments = <String>[];

    if (sleepScore < 50) {
      adjustments.add('Poor sleep detected — predictions may be less accurate');
    }
    if (stressScore < 40) {
      adjustments.add('High stress may delay ovulation');
    }
    if (activityScore < 30) {
      adjustments.add('Low activity detected — consider gentle movement');
    }
    if (snapshot.stressLevel >= 4) {
      adjustments.add('Your stress level is set high — this can affect cycle regularity');
    }

    return LifestyleAssessment(
      sleepScore: sleepScore,
      stressScore: stressScore,
      activityScore: activityScore,
      overallScore: overallScore,
      adjustments: adjustments,
    );
  }

  // ── Sleep Score ──────────────────────────────────────────────────────────
  int _sleepScore() {
    final recent = snapshot.sortedLogs.take(14).where((l) => l.sleep != null).toList();
    if (recent.isEmpty) return 60; // unknown, assume neutral

    final avg = recent.map((l) => l.sleep!).reduce((a, b) => a + b) / recent.length;

    // 7-9 hours = ideal (100), less or more = lower score
    if (avg >= 7 && avg <= 9) return 95;
    if (avg >= 6.5 && avg < 7) return 75;
    if (avg > 9 && avg <= 10) return 70;
    if (avg >= 6 && avg < 6.5) return 55;
    if (avg > 10) return 50;
    if (avg >= 5 && avg < 6) return 35;
    return 15;
  }

  // ── Stress Score ─────────────────────────────────────────────────────────
  int _stressScore() {
    // Use MoodLog stress levels
    final recent = snapshot.moodLogs.take(14).toList();
    if (recent.isEmpty) {
      // Fall back to global stress level setting
      return ((5 - snapshot.stressLevel) / 4 * 100).round().clamp(10, 90);
    }

    final avg =
        recent.map((m) => m.stress.toDouble()).reduce((a, b) => a + b) / recent.length;
    // Stress is 1-10 where 10 = very stressed
    // Invert so high stress → low score
    return ((10 - avg) / 9 * 100).round().clamp(10, 100);
  }

  // ── Activity Score ───────────────────────────────────────────────────────
  int _activityScore() {
    final recent = snapshot.sortedLogs.take(14).toList();
    if (recent.isEmpty) return 50;

    final activeDays = recent
        .where((l) => l.activity != null && l.activity!.isNotEmpty && l.activity != 'none')
        .length;

    // Target: 4-5 active days per 14 days
    final rate = activeDays / 14;
    if (rate >= 0.5) return 90;
    if (rate >= 0.35) return 70;
    if (rate >= 0.2) return 50;
    if (rate >= 0.1) return 30;
    return 15;
  }

  /// Compute a combined prediction confidence adjustment factor (0.7–1.0)
  /// based on lifestyle scores. Poor lifestyle = lower confidence.
  double predictionAdjustmentFactor() {
    final a = assess();
    final normalized = a.overallScore / 100.0;
    // Clamp between 0.7 (worst) and 1.0 (best)
    return 0.7 + normalized * 0.3;
  }
}
