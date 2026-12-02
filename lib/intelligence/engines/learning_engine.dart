import 'dart:math';
import '../models/health_data_snapshot.dart';


/// Learns from historical cycle data to compute rolling statistics,
/// trends, and patterns that improve predictions over time.
///
/// Every completed cycle updates: mean, median, variance, seasonality,
/// trend direction, and symptom/flow/pain trends.
class LearningEngine {
  final HealthDataSnapshot snapshot;

  LearningEngine({required this.snapshot});

  // ── Cycle Lengths ────────────────────────────────────────────────────────

  List<int> get cycleLengths => snapshot.cycleLengths;

  List<int> get periodLengths => snapshot.periodLengths;

  // ── Statistical Measures ─────────────────────────────────────────────────

  double get mean {
    final l = cycleLengths;
    if (l.isEmpty) return 28;
    return l.reduce((a, b) => a + b) / l.length;
  }

  double get median {
    final l = List<int>.from(cycleLengths)..sort();
    if (l.isEmpty) return 28;
    if (l.length.isOdd) return l[l.length ~/ 2].toDouble();
    return (l[l.length ~/ 2 - 1] + l[l.length ~/ 2]) / 2;
  }

  double get variance {
    final l = cycleLengths;
    if (l.length < 2) return 0;
    final m = mean;
    return l.map((v) => pow(v - m, 2)).reduce((a, b) => a + b) / (l.length - 1);
  }

  double get standardDeviation => sqrt(variance);

  // ── Trend Direction ──────────────────────────────────────────────────────

  /// Returns 'shortening', 'stable', or 'lengthening' based on recent trend.
  String get trendDirection {
    final l = cycleLengths;
    if (l.length < 3) return 'stable';

    // Simple linear regression slope
    final n = l.length;
    double sumX = 0, sumY = 0, sumXY = 0, sumX2 = 0;
    for (int i = 0; i < n; i++) {
      sumX += i;
      sumY += l[i];
      sumXY += i * l[i];
      sumX2 += i * i;
    }
    final slope = (n * sumXY - sumX * sumY) / (n * sumX2 - sumX * sumX);

    if (slope > 0.5) return 'lengthening';
    if (slope < -0.5) return 'shortening';
    return 'stable';
  }

  // ── Seasonality ──────────────────────────────────────────────────────────

  /// Average cycle length by month of cycle start.
  Map<int, double> get seasonalityPattern {
    final sorted = snapshot.sortedCyclesAsc;
    final monthLengths = <int, List<int>>{};

    for (int i = 1; i < sorted.length; i++) {
      final prev = DateTime.tryParse(sorted[i - 1].startDate);
      final curr = DateTime.tryParse(sorted[i].startDate);
      if (prev != null && curr != null) {
        final days = curr.difference(prev).inDays;
        if (days > 0 && days <= 100) {
          final month = prev.month;
          monthLengths.putIfAbsent(month, () => []).add(days);
        }
      }
    }

    return monthLengths.map(
      (month, lengths) => MapEntry(
        month,
        lengths.reduce((a, b) => a + b) / lengths.length,
      ),
    );
  }

  // ── Pain Trends ──────────────────────────────────────────────────────────

  /// Average pain level per cycle (newest first).
  List<double> get painTrends {
    final sorted = snapshot.sortedCyclesDesc;
    return sorted.map((cycle) {
      final logs = snapshot.logsForCycle(cycle);
      final pains = logs.where((l) => l.painLevel != null).map((l) => l.painLevel!);
      if (pains.isEmpty) return 0.0;
      return pains.reduce((a, b) => a + b) / pains.length;
    }).toList();
  }

  /// Returns 'improving', 'stable', or 'worsening'.
  String get painTrend {
    final trends = painTrends;
    if (trends.length < 3) return 'stable';
    final recent = (trends[0] + trends[1]) / 2;
    final older = (trends[trends.length - 1] + trends[trends.length - 2]) / 2;
    if (recent < older - 0.5) return 'improving';
    if (recent > older + 0.5) return 'worsening';
    return 'stable';
  }

  // ── Flow Trends ──────────────────────────────────────────────────────────

  /// Maps flow intensity to a numeric value for trend analysis.
  static int _flowToInt(String? flow) {
    switch (flow?.toLowerCase()) {
      case 'spotting': return 1;
      case 'light': return 2;
      case 'medium': return 3;
      case 'heavy': return 4;
      default: return 0;
    }
  }

  /// Average flow intensity per cycle (newest first).
  List<double> get flowTrends {
    final sorted = snapshot.sortedCyclesDesc;
    return sorted.map((cycle) {
      final logs = snapshot.logsForCycle(cycle);
      final flows = logs.where((l) => l.flow != null).map((l) => _flowToInt(l.flow));
      if (flows.isEmpty) return 0.0;
      return flows.reduce((a, b) => a + b) / flows.length;
    }).toList();
  }

  String get flowTrend {
    final trends = flowTrends;
    if (trends.length < 3) return 'stable';
    final recent = (trends[0] + trends[1]) / 2;
    final older = (trends[trends.length - 1] + trends[trends.length - 2]) / 2;
    if (recent < older - 0.3) return 'lighter';
    if (recent > older + 0.3) return 'heavier';
    return 'stable';
  }

  // ── Mood Trends ──────────────────────────────────────────────────────────

  /// Returns 'improving', 'stable', or 'declining' based on mood log energy.
  String get moodTrend {
    final moods = snapshot.moodLogs;
    if (moods.length < 6) return 'stable';
    final sorted = List.from(moods)..sort((a, b) => a.date.compareTo(b.date));
    final half = sorted.length ~/ 2;
    final olderAvg = sorted.sublist(0, half).map((m) => m.energy).reduce((a, b) => a + b) / half;
    final newerAvg = sorted.sublist(half).map((m) => m.energy).reduce((a, b) => a + b) / (sorted.length - half);
    if (newerAvg > olderAvg + 0.5) return 'improving';
    if (newerAvg < olderAvg - 0.5) return 'declining';
    return 'stable';
  }

  // ── Sleep Trends ─────────────────────────────────────────────────────────

  String get sleepTrend {
    final logs = snapshot.sortedLogs.where((l) => l.sleep != null).toList();
    if (logs.length < 10) return 'stable';
    final half = logs.length ~/ 2;
    final olderAvg = logs.sublist(half).map((l) => l.sleep!).reduce((a, b) => a + b) / (logs.length - half);
    final newerAvg = logs.sublist(0, half).map((l) => l.sleep!).reduce((a, b) => a + b) / half;
    if (newerAvg > olderAvg + 0.3) return 'improving';
    if (newerAvg < olderAvg - 0.3) return 'declining';
    return 'stable';
  }

  // ── Stress Trends ────────────────────────────────────────────────────────

  String get stressTrend {
    final moods = snapshot.moodLogs;
    if (moods.length < 6) return 'stable';
    final sorted = List.from(moods)..sort((a, b) => a.date.compareTo(b.date));
    final half = sorted.length ~/ 2;
    final olderAvg = sorted.sublist(0, half).map((m) => m.stress).reduce((a, b) => a + b) / half;
    final newerAvg = sorted.sublist(half).map((m) => m.stress).reduce((a, b) => a + b) / (sorted.length - half);
    if (newerAvg < olderAvg - 0.5) return 'improving';
    if (newerAvg > olderAvg + 0.5) return 'worsening';
    return 'stable';
  }

  // ── Symptom Trends ───────────────────────────────────────────────────────

  /// Top symptoms across all period logs, with frequency.
  Map<String, int> get symptomFrequency {
    final freq = <String, int>{};
    for (final log in snapshot.periodLogs) {
      for (final s in log.symptoms) {
        freq[s] = (freq[s] ?? 0) + 1;
      }
    }
    return freq;
  }

  /// PMS symptoms: symptoms logged in the 7 days before each period.
  Map<String, int> get pmsSymptomFrequency {
    final freq = <String, int>{};
    for (final cycle in snapshot.sortedCyclesAsc) {
      final start = DateTime.tryParse(cycle.startDate);
      if (start == null) continue;

      for (int d = 1; d <= 7; d++) {
        final day = start.subtract(Duration(days: d));
        final log = snapshot.logForDateTime(day);
        if (log != null) {
          for (final s in log.symptoms) {
            freq[s] = (freq[s] ?? 0) + 1;
          }
        }
      }
    }
    return freq;
  }

  // ── Ovulation Day Pattern ────────────────────────────────────────────────

  /// Estimated ovulation days (as cycle day numbers) for each cycle.
  List<int> get estimatedOvulationDays {
    final lengths = cycleLengths;
    final minOvDay = max(snapshot.averagePeriodLength + 2, 8);
    return lengths
        .map((l) => max(minOvDay, l - 14))
        .toList();
  }

  double get averageOvulationDay {
    final minOvDay = max(snapshot.averagePeriodLength + 2, 8);
    final defaultOvDay = max(minOvDay, snapshot.averageCycleLength - 14).toDouble();
    final days = estimatedOvulationDays;
    if (days.isEmpty) return defaultOvDay;
    final avg = days.reduce((a, b) => a + b) / days.length;
    return max(minOvDay.toDouble(), avg);
  }
}
