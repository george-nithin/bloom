import 'package:flutter_test/flutter_test.dart';
import 'package:bloom/features/cycle/cycle_engine.dart';
import 'package:bloom/intelligence/engines/fertility_engine.dart';
import 'package:bloom/intelligence/engines/learning_engine.dart';
import 'package:bloom/intelligence/engines/ovulation_engine.dart';
import 'package:bloom/intelligence/models/health_data_snapshot.dart';
import 'package:bloom/intelligence/models/prediction.dart';
import 'package:bloom/models/cycle.dart';

void main() {
  group('Period Start & Ovulation/Fertility Prediction Guards', () {
    test(
      'Short duplicate/adjacent period logs do not put ovulation on previous day or fertile on next day',
      () {
        final today = DateTime(2026, 12, 2);
        final prevDay = today.subtract(const Duration(days: 1));
        final nextDay = today.add(const Duration(days: 1));

        // Simulate user logging a period 4 days ago and then confirming period started today
        final cycles = [
          Cycle(
            id: 'c1',
            startDate: '2026-11-28',
            endDate: '2026-11-28',
            createdAt: '2026-11-28T08:00:00Z',
          ),
          Cycle(
            id: 'c2',
            startDate: '2026-12-02',
            endDate: null,
            createdAt: '2026-12-02T08:00:00Z',
          ),
        ];

        final snapshot = HealthDataSnapshot(
          cycles: cycles,
          averageCycleLength: 28,
          averagePeriodLength: 5,
          dailyLogs: const {},
          moodLogs: const [],
          events: const [],
          createdAt: today,
        );

        // Sub-15-day gap must be ignored
        expect(snapshot.cycleLengths, isEmpty);

        final learning = LearningEngine(snapshot: snapshot);
        final ovEngine = OvulationEngine(
          snapshot: snapshot,
          learningEngine: learning,
        );
        final fertEngine = FertilityEngine(ovulationEngine: ovEngine);

        final ovPred = ovEngine.predict();
        expect(ovPred, isNotNull);

        // Peak ovulation must be strictly after the 5-day period (around Day 14)
        expect(
          ovPred!.peakDay.isAfter(today.add(const Duration(days: 6))),
          isTrue,
        );

        // Next day after period start must have LOW fertility, never high/peak
        final nextDayFertility = fertEngine.scoreForDate(nextDay);
        expect(nextDayFertility.level, FertilityLevel.low);

        // CycleEngine must also reject any stale/invalid smartOvulationDay before/during period
        final engine = CycleEngine(
          cycles: cycles,
          averageCycleLength: 28,
          averagePeriodLength: 5,
          smartOvulationDay: prevDay, // stale/bad override on previous day
        );

        expect(engine.getDayState(prevDay).isOvulation, isFalse);
        expect(engine.getDayState(today).isLoggedPeriod, isTrue);
        expect(engine.getDayState(nextDay).isLoggedPeriod, isTrue);
        expect(engine.getDayState(nextDay).isFertile, isFalse);
        expect(engine.getDayState(nextDay).isOvulation, isFalse);
      },
    );
  });
}
