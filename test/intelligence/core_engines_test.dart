import 'package:flutter_test/flutter_test.dart';
import 'package:bloom/intelligence/engines/learning_engine.dart';
import 'package:bloom/intelligence/engines/cycle_prediction_engine.dart';
import 'package:bloom/intelligence/engines/ovulation_engine.dart';
import 'package:bloom/intelligence/engines/fertility_engine.dart';
import 'package:bloom/intelligence/engines/stability_engine.dart';
import 'package:bloom/intelligence/models/health_data_snapshot.dart';
import 'package:bloom/intelligence/models/prediction.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';

void main() {
  group('Core Intelligence Engines', () {
    late HealthDataSnapshot emptySnapshot;
    late HealthDataSnapshot stableSnapshot;
    late HealthDataSnapshot irregularSnapshot;

    setUp(() {
      emptySnapshot = HealthDataSnapshot(
        cycles: [],
        averageCycleLength: 28,
        averagePeriodLength: 5,
        dailyLogs: {},
        moodLogs: [],
        events: [],
        userAge: 30,
        height: 165,
        weight: 60,
        stressLevel: 1,
        dob: '1995-01-01',
        createdAt: DateTime.now(),
      );

      // Stable 28-day cycles
      final now = DateTime.now();
      stableSnapshot = HealthDataSnapshot(
        cycles: [
          Cycle(
            id: '1',
            startDate: now.subtract(const Duration(days: 10)).toIso8601String().split('T')[0],
            endDate: now.subtract(const Duration(days: 5)).toIso8601String().split('T')[0],
            createdAt: now.toIso8601String(),
          ),
          Cycle(
            id: '2',
            startDate: now.subtract(const Duration(days: 38)).toIso8601String().split('T')[0],
            endDate: now.subtract(const Duration(days: 33)).toIso8601String().split('T')[0],
            createdAt: now.toIso8601String(),
          ),
          Cycle(
            id: '3',
            startDate: now.subtract(const Duration(days: 66)).toIso8601String().split('T')[0],
            endDate: now.subtract(const Duration(days: 61)).toIso8601String().split('T')[0],
            createdAt: now.toIso8601String(),
          ),
        ],
        averageCycleLength: 28,
        averagePeriodLength: 5,
        dailyLogs: {},
        moodLogs: [],
        events: [],
        userAge: 30,
        height: 165,
        weight: 60,
        stressLevel: 1,
        dob: '1995-01-01',
        createdAt: now,
      );

      // Irregular cycles (varying from 20 to 45 days)
      irregularSnapshot = HealthDataSnapshot(
        cycles: [
          Cycle(
            id: '1',
            startDate: now.subtract(const Duration(days: 45)).toIso8601String().split('T')[0],
            endDate: now.subtract(const Duration(days: 40)).toIso8601String().split('T')[0],
            createdAt: now.toIso8601String(),
          ),
          Cycle(
            id: '2',
            startDate: now.subtract(const Duration(days: 70)).toIso8601String().split('T')[0],
            endDate: now.subtract(const Duration(days: 65)).toIso8601String().split('T')[0], // 25 days length
            createdAt: now.toIso8601String(),
          ),
        ],
        averageCycleLength: 35, // Average of 45 and 25
        averagePeriodLength: 5,
        dailyLogs: {},
        moodLogs: [],
        events: [],
        userAge: 30,
        height: 165,
        weight: 60,
        stressLevel: 3,
        dob: '1995-01-01',
        createdAt: now,
      );
    });

    test('StabilityEngine - Empty data returns moderately variable', () {
      final engine = StabilityEngine(snapshot: emptySnapshot);
      final result = engine.compute();
      expect(result.label, StabilityLabel.moderatelyVariable);
    });

    test('StabilityEngine - Stable cycles return highly stable or stable', () {
      final engine = StabilityEngine(snapshot: stableSnapshot);
      final result = engine.compute();
      expect(
        result.label == StabilityLabel.highlyStable || result.label == StabilityLabel.stable,
        isTrue,
      );
      expect(result.score, greaterThan(80));
    });

    test('CyclePredictionEngine - Predicts next cycle correctly on stable data', () {
      final engine = CyclePredictionEngine(snapshot: stableSnapshot);
      final prediction = engine.predict();
      
      expect(prediction, isNotNull);
      
      final expectedDate = DateTime.parse(stableSnapshot.cycles.first.startDate)
          .add(const Duration(days: 28));
          
      expect(
        prediction!.predictedStartDate.difference(expectedDate).inDays.abs(),
        lessThanOrEqualTo(2), // Allow small margin for AI engine calculations
      );
      expect(prediction.confidence, greaterThan(0.6)); // Should be fairly confident
    });

    test('CyclePredictionEngine - Handles empty cycles', () {
      final engine = CyclePredictionEngine(snapshot: emptySnapshot);
      final prediction = engine.predict();
      expect(prediction, isNull);
    });

    test('OvulationEngine - Predicts ovulation correctly on stable data', () {
      final learningEngine = LearningEngine(snapshot: stableSnapshot);
      final engine = OvulationEngine(
        snapshot: stableSnapshot,
        learningEngine: learningEngine,
      );
      
      final prediction = engine.predict();
      expect(prediction, isNotNull);
      
      // Typical ovulation is ~14 days before next period
      final cycleEngine = CyclePredictionEngine(snapshot: stableSnapshot);
      final nextPeriod = cycleEngine.predict()!.predictedStartDate;
      final expectedOvulation = nextPeriod.subtract(const Duration(days: 14));
      
      expect(
        prediction!.peakDay.difference(expectedOvulation).inDays.abs(),
        lessThanOrEqualTo(1), // Should be very close
      );
    });

    test('FertilityEngine - Returns Peak on ovulation day', () {
      final learningEngine = LearningEngine(snapshot: stableSnapshot);
      final ovulationEngine = OvulationEngine(
        snapshot: stableSnapshot,
        learningEngine: learningEngine,
      );
      final engine = FertilityEngine(
        ovulationEngine: ovulationEngine,
      );
      
      final ovulationDay = ovulationEngine.predict()!.peakDay;
      final score = engine.scoreForDate(ovulationDay);
      
      expect(score.level, FertilityLevel.peak);
    });

    test('FertilityEngine - Returns Low far away from fertile window', () {
      final learningEngine = LearningEngine(snapshot: stableSnapshot);
      final ovulationEngine = OvulationEngine(
        snapshot: stableSnapshot,
        learningEngine: learningEngine,
      );
      final engine = FertilityEngine(
        ovulationEngine: ovulationEngine,
      );
      
      // Period start date + 1 day should be low fertility
      final periodStart = DateTime.parse(stableSnapshot.cycles.first.startDate);
      final score = engine.scoreForDate(periodStart.add(const Duration(days: 1)));
      
      expect(score.level, FertilityLevel.low);
    });
  });
}
