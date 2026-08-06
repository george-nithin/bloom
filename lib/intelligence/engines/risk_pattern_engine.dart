import 'dart:math';
import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';
import 'learning_engine.dart';
import 'stability_engine.dart';

/// Risk pattern detection engine.
///
/// NEVER diagnoses. Only detects statistical patterns in cycle and
/// symptom data and surfaces them with confidence scores and a
/// mandatory medical disclaimer.
class RiskPatternEngine {
  final HealthDataSnapshot snapshot;
  final LearningEngine learningEngine;
  final StabilityEngine stabilityEngine;

  static const String _disclaimer =
      'Bloom is not a diagnostic tool or medical device. '
      'This is a detected pattern only. Please consult a qualified healthcare provider.';

  RiskPatternEngine({
    required this.snapshot,
    required this.learningEngine,
    required this.stabilityEngine,
  });

  List<RiskPattern> detect() {
    final patterns = <RiskPattern>[];

    _checkPCOS(patterns);
    _checkEndometriosis(patterns);
    _checkIronDeficiency(patterns);
    _checkThyroid(patterns);
    _checkPossiblePregnancy(patterns);
    _checkHormonalImbalance(patterns);

    // Sort by confidence (highest first)
    patterns.sort((a, b) => b.confidence.compareTo(a.confidence));
    return patterns;
  }

  // ── PCOS Pattern ─────────────────────────────────────────────────────────
  void _checkPCOS(List<RiskPattern> out) {
    final stability = stabilityEngine.compute();
    final matched = <String>[];
    double score = 0;

    // Criterion 1: Highly irregular cycles
    if (stability.label == StabilityLabel.highlyIrregular ||
        stability.label == StabilityLabel.irregular) {
      matched.add('Irregular cycles (CV ${stability.coefficientOfVariation.toStringAsFixed(0)}%)');
      score += 0.35;
    }

    // Criterion 2: Very long cycles (> 35 days)
    final lengths = snapshot.cycleLengths;
    if (lengths.isNotEmpty) {
      final longCycles = lengths.where((l) => l > 35).length;
      if (longCycles / lengths.length > 0.4) {
        matched.add('Frequent long cycles (> 35 days)');
        score += 0.25;
      }
    }

    // Criterion 3: Acne symptom frequency
    final symptomFreq = learningEngine.symptomFrequency;
    final acneCount = symptomFreq.entries
        .where((e) => e.key.toLowerCase().contains('acne'))
        .fold(0, (sum, e) => sum + e.value);
    if (acneCount >= 3) {
      matched.add('Frequent acne logged');
      score += 0.2;
    }

    // Criterion 4: Weight gain trend
    final weightLogs = snapshot.sortedLogs.where((l) => l.weight != null).toList();
    if (weightLogs.length >= 6) {
      final olderAvg = weightLogs.sublist(weightLogs.length ~/ 2)
          .map((l) => l.weight!).reduce((a, b) => a + b) /
          (weightLogs.length - weightLogs.length ~/ 2);
      final newerAvg = weightLogs.sublist(0, weightLogs.length ~/ 2)
          .map((l) => l.weight!).reduce((a, b) => a + b) /
          (weightLogs.length ~/ 2);
      if (newerAvg > olderAvg + 3) {
        matched.add('Gradual weight increase logged');
        score += 0.2;
      }
    }

    if (matched.length >= 2 && score >= 0.4) {
      out.add(RiskPattern(
        name: 'Possible PCOS Pattern',
        confidence: min(0.75, score),
        matchedFactors: matched,
        disclaimer: _disclaimer,
      ));
    }
  }

  // ── Endometriosis Pattern ────────────────────────────────────────────────
  void _checkEndometriosis(List<RiskPattern> out) {
    final matched = <String>[];
    double score = 0;

    // High pain levels during period
    final periodLogs = snapshot.periodLogs;
    if (periodLogs.isNotEmpty) {
      final withPain = periodLogs.where((l) => l.painLevel != null);
      if (withPain.isNotEmpty) {
        final avgPain = withPain.map((l) => l.painLevel!).reduce((a, b) => a + b) /
            withPain.length;
        if (avgPain >= 7) {
          matched.add('Average period pain ≥ 7/10');
          score += 0.3;
        } else if (avgPain >= 5) {
          matched.add('Average period pain ≥ 5/10');
          score += 0.15;
        }
      }
    }

    // Heavy flow
    final heavyDays = snapshot.dailyLogs.values
        .where((l) => l.flow == 'heavy' || l.clots == 'yes' || l.clots == 'large')
        .length;
    if (heavyDays >= 4) {
      matched.add('Frequent heavy flow or clots');
      score += 0.25;
    }

    // Clots
    final clotLogs = snapshot.dailyLogs.values
        .where((l) => l.clots != null && l.clots!.isNotEmpty).length;
    if (clotLogs >= 3) {
      matched.add('Clots logged multiple times');
      score += 0.15;
    }

    // Pelvic pain outside period
    final nonPeriodPain = snapshot.dailyLogs.values
        .where((l) => !l.isPeriodDay && (l.painLevel ?? 0) >= 5)
        .length;
    if (nonPeriodPain >= 2) {
      matched.add('Pelvic pain outside period');
      score += 0.2;
    }

    if (matched.length >= 2 && score >= 0.35) {
      out.add(RiskPattern(
        name: 'Possible Endometriosis Pattern',
        confidence: min(0.70, score),
        matchedFactors: matched,
        disclaimer: _disclaimer,
      ));
    }
  }

  // ── Iron Deficiency Pattern ──────────────────────────────────────────────
  void _checkIronDeficiency(List<RiskPattern> out) {
    final matched = <String>[];
    double score = 0;

    // Heavy flow
    final heavyCount = snapshot.dailyLogs.values
        .where((l) => l.flow == 'heavy').length;
    if (heavyCount >= 3) {
      matched.add('Heavy menstrual flow');
      score += 0.3;
    }

    // Fatigue symptoms
    final fatigueLogs = snapshot.dailyLogs.values
        .where((l) => l.symptoms.any((s) => s.toLowerCase().contains('fatigue') ||
            s.toLowerCase().contains('tired')))
        .length;
    if (fatigueLogs >= 4) {
      matched.add('Frequent fatigue logged');
      score += 0.25;
    }

    // Dizziness
    final dizziness = snapshot.dailyLogs.values
        .where((l) => l.symptoms.any((s) => s.toLowerCase().contains('dizz')))
        .length;
    if (dizziness >= 2) {
      matched.add('Dizziness logged');
      score += 0.2;
    }

    if (matched.length >= 2 && score >= 0.4) {
      out.add(RiskPattern(
        name: 'Possible Iron Deficiency Pattern',
        confidence: min(0.65, score),
        matchedFactors: matched,
        disclaimer: _disclaimer,
      ));
    }
  }

  // ── Thyroid Pattern ──────────────────────────────────────────────────────
  void _checkThyroid(List<RiskPattern> out) {
    final lengths = snapshot.cycleLengths;
    if (lengths.length < 3) return;

    final matched = <String>[];
    double score = 0;

    final longCycles = lengths.where((l) => l > 35).length;
    final shortCycles = lengths.where((l) => l < 21).length;

    if (longCycles / lengths.length > 0.5) {
      matched.add('Consistently long cycles (> 35 days)');
      score += 0.35;
    }
    if (shortCycles / lengths.length > 0.5) {
      matched.add('Consistently short cycles (< 21 days)');
      score += 0.35;
    }

    // Weight changes
    final weightLogs = snapshot.sortedLogs.where((l) => l.weight != null).toList();
    if (weightLogs.length >= 4) {
      final first = weightLogs.last.weight!;
      final last = weightLogs.first.weight!;
      if ((last - first).abs() > 5) {
        matched.add('Significant weight change (${(last - first).abs().toStringAsFixed(1)} kg)');
        score += 0.2;
      }
    }

    if (matched.length >= 1 && score >= 0.35) {
      out.add(RiskPattern(
        name: 'Possible Thyroid Pattern',
        confidence: min(0.60, score),
        matchedFactors: matched,
        disclaimer: _disclaimer,
      ));
    }
  }

  // ── Possible Pregnancy Pattern ───────────────────────────────────────────
  void _checkPossiblePregnancy(List<RiskPattern> out) {
    if (snapshot.isPregnant) return; // already in pregnancy mode

    final latest = snapshot.latestCycle;
    if (latest == null) return;

    final lastStart = DateTime.tryParse(latest.startDate);
    if (lastStart == null) return;

    final daysSince = DateTime.now().difference(lastStart).inDays;
    final avgLen = snapshot.averageCycleLength;

    if (daysSince > avgLen + 7) {
      out.add(RiskPattern(
        name: 'Possible Pregnancy Pattern',
        confidence: min(0.55, 0.3 + ((daysSince - avgLen) * 0.02)),
        matchedFactors: [
          'Period is ${daysSince - avgLen} days late',
          'No new period logged yet',
        ],
        disclaimer:
            'A late period can have many causes. Take a pregnancy test or consult your doctor.',
      ));
    }
  }

  // ── Hormonal Imbalance Pattern ───────────────────────────────────────────
  void _checkHormonalImbalance(List<RiskPattern> out) {
    final stability = stabilityEngine.compute();
    final matched = <String>[];
    double score = 0;

    if (stability.label == StabilityLabel.irregular ||
        stability.label == StabilityLabel.highlyIrregular) {
      matched.add('Irregular cycles');
      score += 0.25;
    }

    // Mood swings
    final moodVariety = snapshot.moodLogs.map((m) => m.mood).toSet().length;
    if (moodVariety >= 5 && snapshot.moodLogs.length >= 10) {
      matched.add('Wide range of mood states logged');
      score += 0.2;
    }

    // Acne
    final acne = snapshot.dailyLogs.values
        .where((l) => l.symptoms.any((s) => s.toLowerCase().contains('acne')))
        .length;
    if (acne >= 3) {
      matched.add('Frequent acne');
      score += 0.2;
    }

    if (matched.length >= 2 && score >= 0.35) {
      out.add(RiskPattern(
        name: 'Possible Hormonal Imbalance Pattern',
        confidence: min(0.60, score),
        matchedFactors: matched,
        disclaimer: _disclaimer,
      ));
    }
  }
}
