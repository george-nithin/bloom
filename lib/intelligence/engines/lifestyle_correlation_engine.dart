import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';

/// Lifestyle correlation engine.
///
/// Analyses correlations between daily lifestyle factors (sleep, stress,
/// exercise, weight, travel, illness) and cycle outcomes (late periods,
/// spotting, longer cycles).
class LifestyleCorrelationEngine {
  final HealthDataSnapshot snapshot;

  LifestyleCorrelationEngine({required this.snapshot});

  List<CorrelationInsight> compute() {
    final insights = <CorrelationInsight>[];

    _analyzeSleeVsCycleDelay(insights);
    _analyzeStressVsCycleDelay(insights);
    _analyzeExerciseVsSpotting(insights);
    _analyzeWeightVsCycleLength(insights);
    _analyzeTravelVsDisruption(insights);
    _analyzeIllnessVsDelay(insights);

    return insights;
  }

  // ── Sleep vs Cycle Delay ─────────────────────────────────────────────────
  void _analyzeSleeVsCycleDelay(List<CorrelationInsight> out) {
    final cycles = snapshot.sortedCyclesAsc;
    final lengths = snapshot.cycleLengths;
    if (lengths.length < 3) return;

    int poorSleepLongCycles = 0;
    int totalAnalyzed = 0;

    for (int i = 0; i < lengths.length && i + 1 < cycles.length; i++) {
      final cycleStart = DateTime.tryParse(cycles[i].startDate);
      if (cycleStart == null) continue;

      // Average sleep in the 7 days before this period
      double totalSleep = 0;
      int sleepCount = 0;
      for (int d = 1; d <= 7; d++) {
        final log = snapshot.logForDateTime(
            cycleStart.subtract(Duration(days: d)));
        if (log?.sleep != null) {
          totalSleep += log!.sleep!;
          sleepCount++;
        }
      }
      if (sleepCount == 0) continue;

      final avgSleep = totalSleep / sleepCount;
      final avgLen =
          lengths.reduce((a, b) => a + b) / lengths.length;
      totalAnalyzed++;

      if (avgSleep < 6 && lengths[i] > avgLen + 2) {
        poorSleepLongCycles++;
      }
    }

    if (totalAnalyzed < 2) return;
    final rate = poorSleepLongCycles / totalAnalyzed;

    if (rate > 0.4) {
      out.add(CorrelationInsight(
        factor: 'sleep',
        effect: 'Poor sleep (< 6 hrs) before your period tends to delay your next cycle',
        strength: rate > 0.6 ? CorrelationStrength.strong : CorrelationStrength.moderate,
        confidence: (0.4 + rate * 0.4).clamp(0.0, 0.85),
      ));
    }
  }

  // ── Stress vs Cycle Delay ────────────────────────────────────────────────
  void _analyzeStressVsCycleDelay(List<CorrelationInsight> out) {
    final cycles = snapshot.sortedCyclesAsc;
    final lengths = snapshot.cycleLengths;
    if (lengths.length < 3) return;

    int highStressLongCycles = 0;
    int totalAnalyzed = 0;
    final avgLen = lengths.reduce((a, b) => a + b) / lengths.length;

    for (int i = 0; i < lengths.length && i + 1 < cycles.length; i++) {
      final cycleStart = DateTime.tryParse(cycles[i].startDate);
      if (cycleStart == null) continue;

      // Count stressed-mood days in the mid-cycle window
      int stressedDays = 0;
      for (int d = 7; d <= 21; d++) {
        final log = snapshot.logForDateTime(
            cycleStart.add(Duration(days: d)));
        final mood = log?.mood?.toLowerCase();
        if (mood == 'stressed' || mood == 'anxious') stressedDays++;
        // Also check MoodLog stress scores
      }
      totalAnalyzed++;
      if (stressedDays >= 3 && lengths[i] > avgLen + 2) {
        highStressLongCycles++;
      }
    }

    if (totalAnalyzed < 2) return;
    final rate = highStressLongCycles / totalAnalyzed;
    if (rate > 0.35) {
      out.add(CorrelationInsight(
        factor: 'stress',
        effect: 'High stress during mid-cycle tends to delay your next period',
        strength: rate > 0.55 ? CorrelationStrength.strong : CorrelationStrength.moderate,
        confidence: (0.35 + rate * 0.45).clamp(0.0, 0.85),
      ));
    }
  }

  // ── Exercise vs Spotting ─────────────────────────────────────────────────
  void _analyzeExerciseVsSpotting(List<CorrelationInsight> out) {
    int heavyWorkoutSpotting = 0;
    int heavyWorkoutTotal = 0;

    for (final log in snapshot.dailyLogs.values) {
      final activity = log.activity?.toLowerCase() ?? '';
      if (activity.contains('intense') ||
          activity.contains('hiit') ||
          activity.contains('heavy')) {
        heavyWorkoutTotal++;
        if (log.flow == 'spotting' ||
            log.symptoms.any((s) => s.toLowerCase().contains('spot'))) {
          heavyWorkoutSpotting++;
        }
      }
    }

    if (heavyWorkoutTotal < 3) return;
    final rate = heavyWorkoutSpotting / heavyWorkoutTotal;
    if (rate > 0.2) {
      out.add(CorrelationInsight(
        factor: 'exercise',
        effect: 'Intense exercise correlates with spotting on your non-period days',
        strength: rate > 0.4 ? CorrelationStrength.moderate : CorrelationStrength.weak,
        confidence: (0.3 + rate * 0.4).clamp(0.0, 0.80),
      ));
    }
  }

  // ── Weight vs Cycle Length ───────────────────────────────────────────────
  void _analyzeWeightVsCycleLength(List<CorrelationInsight> out) {
    final logsWithWeight = snapshot.sortedLogs
        .where((l) => l.weight != null)
        .toList();
    if (logsWithWeight.length < 5) return;

    final lengths = snapshot.cycleLengths;
    if (lengths.isEmpty) return;

    // Simple: compare weight trend with cycle length trend
    final older = logsWithWeight.sublist(logsWithWeight.length ~/ 2);
    final newer = logsWithWeight.sublist(0, logsWithWeight.length ~/ 2);

    final olderAvgW = older.map((l) => l.weight!).reduce((a, b) => a + b) / older.length;
    final newerAvgW = newer.map((l) => l.weight!).reduce((a, b) => a + b) / newer.length;
    final weightGain = newerAvgW - olderAvgW;

    final avgLen = lengths.reduce((a, b) => a + b) / lengths.length;
    final recentLen = lengths.length > 1
        ? (lengths.last + lengths[lengths.length > 2 ? lengths.length - 2 : 0]) / 2
        : avgLen;

    if (weightGain > 2 && recentLen > avgLen + 1) {
      out.add(CorrelationInsight(
        factor: 'weight',
        effect: 'Recent weight gain appears to correlate with slightly longer cycles',
        strength: CorrelationStrength.weak,
        confidence: 0.45,
      ));
    }
  }

  // ── Travel vs Disruption ─────────────────────────────────────────────────
  void _analyzeTravelVsDisruption(List<CorrelationInsight> out) {
    final travelLogs = snapshot.dailyLogs.values
        .where((l) =>
            l.travelStatus != null &&
            l.travelStatus != 'none')
        .toList();
    if (travelLogs.length < 2) return;

    // Check if cycles near travel are irregular
    int travelCycleIrregular = 0;
    final cycles = snapshot.sortedCyclesAsc;
    final lengths = snapshot.cycleLengths;
    if (lengths.isEmpty) return;
    final avgLen = lengths.reduce((a, b) => a + b) / lengths.length;

    for (final tLog in travelLogs) {
      final tDate = DateTime.tryParse(tLog.date);
      if (tDate == null) continue;

      // Find cycle that contains this travel date
      for (int i = 0; i < cycles.length - 1; i++) {
        final cStart = DateTime.tryParse(cycles[i].startDate);
        final cNext = DateTime.tryParse(cycles[i + 1].startDate);
        if (cStart == null || cNext == null) continue;

        if (tDate.isAfter(cStart) && tDate.isBefore(cNext)) {
          final len = cNext.difference(cStart).inDays;
          if ((len - avgLen).abs() > 3) travelCycleIrregular++;
          break;
        }
      }
    }

    if (travelCycleIrregular >= 2) {
      out.add(CorrelationInsight(
        factor: 'travel',
        effect: 'Travel (especially with timezone changes) tends to disrupt your cycle timing',
        strength: CorrelationStrength.moderate,
        confidence: 0.55,
      ));
    }
  }

  // ── Illness vs Delay ─────────────────────────────────────────────────────
  void _analyzeIllnessVsDelay(List<CorrelationInsight> out) {
    final illnessLogs = snapshot.dailyLogs.values
        .where((l) =>
            l.illnessStatus != null &&
            l.illnessStatus != 'none')
        .toList();
    if (illnessLogs.length < 2) return;

    int illnessThenLate = 0;
    final lengths = snapshot.cycleLengths;
    if (lengths.isEmpty) return;
    final avgLen = lengths.reduce((a, b) => a + b) / lengths.length;
    final cycles = snapshot.sortedCyclesAsc;

    for (final iLog in illnessLogs) {
      final iDate = DateTime.tryParse(iLog.date);
      if (iDate == null) continue;

      for (int i = 0; i < cycles.length - 1; i++) {
        final cStart = DateTime.tryParse(cycles[i].startDate);
        final cNext = DateTime.tryParse(cycles[i + 1].startDate);
        if (cStart == null || cNext == null) continue;

        if (iDate.isAfter(cStart) && iDate.isBefore(cNext)) {
          final len = cNext.difference(cStart).inDays;
          if (len > avgLen + 2) illnessThenLate++;
          break;
        }
      }
    }

    if (illnessThenLate >= 1) {
      out.add(CorrelationInsight(
        factor: 'illness',
        effect: 'Illness during a cycle tends to delay your next period',
        strength: illnessThenLate >= 2 ? CorrelationStrength.moderate : CorrelationStrength.weak,
        confidence: 0.5,
      ));
    }
  }
}
