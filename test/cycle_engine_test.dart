import 'package:flutter_test/flutter_test.dart';
import 'package:bloom/features/cycle/cycle_engine.dart';
import 'package:bloom/models/cycle.dart';

void main() {
  group('CycleEngine', () {
    test('predicts period correctly', () {
      final cycles = [
        Cycle(
          id: '1',
          startDate: '2026-08-01',
          endDate: '2026-08-05',
          createdAt: '2026-08-01T12:00:00Z',
        ),
      ];

      final engine = CycleEngine(
        cycles: cycles,
        averageCycleLength: 28,
        averagePeriodLength: 5,
        isPregnancyMode: false,
      );

      // Current logged period
      final state1 = engine.getDayState(DateTime(2026, 8, 2));
      expect(state1.isLoggedPeriod, isTrue);

      // Predicted next period start: Aug 1 + 28 days = Aug 29
      final state2 = engine.getDayState(DateTime(2026, 8, 29));
      expect(state2.isPredictedPeriod, isTrue);

      // Predicted next period end: Aug 29 + 4 days = Sept 2
      final state3 = engine.getDayState(DateTime(2026, 9, 2));
      expect(state3.isPredictedPeriod, isTrue);

      // Ovulation: Aug 29 - 14 days = Aug 15
      final state4 = engine.getDayState(DateTime(2026, 8, 15));
      expect(state4.isOvulation, isTrue);
    });
  });
}
