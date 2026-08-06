import 'dart:math';
import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';

/// Symptom prediction engine for pre-menstrual syndrome.
///
/// Learns which symptoms appear in the days before each period,
/// then predicts what's likely for the upcoming cycle instead of
/// using a fixed 4-day PMS window.
class PMSEngine {
  final HealthDataSnapshot snapshot;

  PMSEngine({required this.snapshot});

  /// Predict PMS symptoms for the current/upcoming cycle.
  PMSPrediction? predict({required DateTime nextPeriodStart}) {
    final cycles = snapshot.sortedCyclesAsc;
    if (cycles.length < 2) return null;

    // ── Learn: examine the 10 days before each past period ──────────────
    // Track: symptom → {daysBefore: count}
    final symptomDayMap = <String, Map<int, int>>{};
    int totalCyclesWithData = 0;

    for (final cycle in cycles) {
      final start = DateTime.tryParse(cycle.startDate);
      if (start == null) continue;

      bool hasAnyData = false;
      for (int d = 1; d <= 10; d++) {
        final day = start.subtract(Duration(days: d));
        final log = snapshot.logForDateTime(day);
        if (log != null && log.symptoms.isNotEmpty) {
          hasAnyData = true;
          for (final symptom in log.symptoms) {
            symptomDayMap.putIfAbsent(symptom, () => {});
            symptomDayMap[symptom]![d] = (symptomDayMap[symptom]![d] ?? 0) + 1;
          }
        }

        // Also check mood as a "symptom"
        if (log != null && log.mood != null) {
          final moodSymptom = 'mood:${log.mood}';
          symptomDayMap.putIfAbsent(moodSymptom, () => {});
          symptomDayMap[moodSymptom]![d] =
              (symptomDayMap[moodSymptom]![d] ?? 0) + 1;
          hasAnyData = true;
        }
      }
      if (hasAnyData) totalCyclesWithData++;
    }

    if (totalCyclesWithData == 0) {
      // No historical data — fall back to a generic 4-day window
      return PMSPrediction(
        windowStart: nextPeriodStart.subtract(const Duration(days: 4)),
        windowEnd: nextPeriodStart.subtract(const Duration(days: 1)),
        symptoms: [],
        confidence: 0.15,
      );
    }

    // ── Predict: build symptom predictions ──────────────────────────────
    final predictions = <SymptomPrediction>[];

    symptomDayMap.forEach((symptom, dayMap) {
      // Find the most common "days before" for this symptom
      int bestDay = 1;
      int bestCount = 0;
      int totalCount = 0;
      dayMap.forEach((day, count) {
        totalCount += count;
        if (count > bestCount) {
          bestCount = count;
          bestDay = day;
        }
      });

      final probability = totalCount / totalCyclesWithData;
      if (probability >= 0.25) {
        // Only predict symptoms that appear at least 25% of the time
        predictions.add(SymptomPrediction(
          symptom: symptom,
          daysBefore: bestDay,
          probability: min(1.0, probability),
        ));
      }
    });

    // Sort by probability (highest first)
    predictions.sort((a, b) => b.probability.compareTo(a.probability));

    // ── Dynamic window size ──────────────────────────────────────────────
    // The earliest day any symptom typically appears
    int earliestDay = 4; // minimum
    if (predictions.isNotEmpty) {
      earliestDay = predictions.map((p) => p.daysBefore).reduce(max);
      earliestDay = max(earliestDay, 2); // at least 2 days
      earliestDay = min(earliestDay, 10); // at most 10 days
    }

    return PMSPrediction(
      windowStart: nextPeriodStart.subtract(Duration(days: earliestDay)),
      windowEnd: nextPeriodStart.subtract(const Duration(days: 1)),
      symptoms: predictions,
      confidence: min(0.85, 0.3 + (totalCyclesWithData / 12) * 0.55),
    );
  }
}
