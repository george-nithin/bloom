import 'package:flutter_test/flutter_test.dart';
import 'package:bloom/intelligence/engines/stability_engine.dart';
import 'package:bloom/intelligence/models/health_data_snapshot.dart';
import 'package:bloom/intelligence/models/prediction.dart';
import 'package:bloom/models/cycle.dart';

void main() {
  group('Core Intelligence Engines (Non-Reproductive)', () {
    late HealthDataSnapshot emptySnapshot;
    late HealthDataSnapshot stableSnapshot;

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
  });
}
