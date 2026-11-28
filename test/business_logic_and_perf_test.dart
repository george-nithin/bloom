import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/cycle/cycle_engine.dart';
import 'package:bloom/intelligence/engines/pregnancy_engine.dart';
import 'package:bloom/intelligence/models/health_data_snapshot.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  BloomState makeState() {
    SharedPreferences.setMockInitialValues({});
    final state = BloomState();
    state.attachControllers(
      yoga: YogaState(),
      cycle: CycleState(),
      pregnancy: PregnancyState(),
      partner: PartnerState(),
      journal: JournalState(),
      assessment: AssessmentState(),
    );
    return state;
  }

  group('Business Logic Audit — Cycle, Ovulation, Late Period & Edge Cases', () {
    test('cycInfo reports actual cycle day > 7 without clamping to 7', () {
      final state = makeState();
      state.addOrUpdateCycle(Cycle(
        id: 'c1',
        startDate: '2026-11-01',
        endDate: '2026-11-05',
        periodLength: 5,
        cycleLength: 28,
        createdAt: '2026-11-01T00:00:00.000Z',
      ));

      // Day 3: Period
      final day3 = state.cycInfo(referenceDate: DateTime(2026, 11, 3));
      expect(day3.day, 3);
      expect(day3.phase, contains('PERIOD'));

      // Day 8: Follicular (previously clamped to 7!)
      final day8 = state.cycInfo(referenceDate: DateTime(2026, 11, 8));
      expect(day8.day, 8);
      expect(day8.phase, 'FOLLICULAR PHASE');

      // Day 15: Ovulation Week (previously clamped to 7!)
      final day15 = state.cycInfo(referenceDate: DateTime(2026, 11, 15));
      expect(day15.day, 15);
      expect(day15.phase, 'OVULATION WEEK');

      // Day 24: Luteal Phase (previously clamped to 7!)
      final day24 = state.cycInfo(referenceDate: DateTime(2026, 11, 24));
      expect(day24.day, 24);
      expect(day24.phase, 'LUTEAL PHASE');
      expect(day24.status, '5 Days Until Next Cycle');

      state.dispose();
    });

    test('cycInfo handles late and missing periods without negative day counts', () {
      final state = makeState();
      state.addOrUpdateCycle(Cycle(
        id: 'c1',
        startDate: '2026-10-01',
        endDate: '2026-10-05',
        periodLength: 5,
        cycleLength: 28,
        createdAt: '2026-10-01T00:00:00.000Z',
      ));

      // Exactly 28 days later -> Period Expected Today
      final expectedToday = state.cycInfo(referenceDate: DateTime(2026, 10, 29));
      expect(expectedToday.phase, 'LATE PERIOD');
      expect(expectedToday.status, 'Period Expected Today');
      expect(expectedToday.day, 29);

      // 5 days late -> "5 Days Late" (previously "-5 Days Until Next Cycle"!)
      final fiveLate = state.cycInfo(referenceDate: DateTime(2026, 11, 3));
      expect(fiveLate.phase, 'LATE PERIOD');
      expect(fiveLate.status, '5 Days Late');
      expect(fiveLate.day, 34);

      state.dispose();
    });

    test('cycInfo handles empty cycles, future dates, and unusually short cycles', () {
      final state = makeState();
      expect(state.cycInfo().phase, 'NO DATA YET');
      expect(state.cycInfo().day, 0);

      state.addOrUpdateCycle(Cycle(
        id: 'c-future',
        startDate: '2026-12-20',
        createdAt: '2026-11-01T00:00:00.000Z',
      ));
      expect(state.cycInfo(referenceDate: DateTime(2026, 11, 28)).phase, 'FUTURE DATE');

      // Short cycle (18 days)
      final shortState = makeState();
      shortState.updateCyclePreferences(5, cycleLength: 18);
      shortState.addOrUpdateCycle(Cycle(
        id: 'c-short',
        startDate: '2026-11-01',
        endDate: '2026-11-05',
        periodLength: 5,
        cycleLength: 18,
        createdAt: '2026-11-01T00:00:00.000Z',
      ));
      final shortDay10 = shortState.cycInfo(referenceDate: DateTime(2026, 11, 10));
      expect(shortDay10.day, 10);
      expect(shortDay10.status.contains('-'), isFalse);

      shortState.dispose();
      state.dispose();
    });

    test('CycleEngine safely handles malformed/inverted endDates and distinguishes actual vs predicted', () {
      final engine = CycleEngine(
        cycles: [
          Cycle(id: 'bad-end', startDate: '2026-10-01', endDate: 'INVALID', createdAt: ''),
          Cycle(id: 'inverted', startDate: '2026-11-01', endDate: '2026-10-25', createdAt: ''),
        ],
        averageCycleLength: 28,
        averagePeriodLength: 5,
      );

      // Actual logged period day
      final logged = engine.getDayState(DateTime(2026, 11, 1));
      expect(logged.isLoggedPeriod, isTrue);
      expect(logged.isPredictedPeriod, isFalse);

      // Predicted next period 28 days later
      final predicted = engine.getDayState(DateTime(2026, 11, 29));
      expect(predicted.isPredictedPeriod, isTrue);
      expect(predicted.isLoggedPeriod, isFalse);
    });

    test('PregnancyEngine computes consistent 1-indexed weeks, trimesters, and clamps extremes', () {
      final now = DateTime.now();

      // Week 13 -> Trimester 1
      final snapT1 = HealthDataSnapshot(
        cycles: const [],
        averageCycleLength: 28,
        averagePeriodLength: 5,
        dailyLogs: const {},
        moodLogs: const [],
        events: const [],
        isPregnant: true,
        pregnancyStartDate: now.subtract(const Duration(days: 12 * 7)),
        createdAt: now,
      );
      final resT1 = PregnancyEngine(snapshot: snapT1).compute()!;
      expect(resT1.currentWeek, 13);
      expect(resT1.currentTrimester, 1);

      // Week 14 -> Trimester 2
      final snapT2 = HealthDataSnapshot(
        cycles: const [],
        averageCycleLength: 28,
        averagePeriodLength: 5,
        dailyLogs: const {},
        moodLogs: const [],
        events: const [],
        isPregnant: true,
        pregnancyStartDate: now.subtract(const Duration(days: 13 * 7)),
        createdAt: now,
      );
      final resT2 = PregnancyEngine(snapshot: snapT2).compute()!;
      expect(resT2.currentWeek, 14);
      expect(resT2.currentTrimester, 2);

      // Future start date -> clamped to Week 1
      final snapFuture = HealthDataSnapshot(
        cycles: const [],
        averageCycleLength: 28,
        averagePeriodLength: 5,
        dailyLogs: const {},
        moodLogs: const [],
        events: const [],
        isPregnant: true,
        pregnancyStartDate: now.add(const Duration(days: 10)),
        createdAt: now,
      );
      expect(PregnancyEngine(snapshot: snapFuture).compute()!.currentWeek, 1);

      // Overdue > 45 weeks -> clamped to Week 42
      final snapOver = HealthDataSnapshot(
        cycles: const [],
        averageCycleLength: 28,
        averagePeriodLength: 5,
        dailyLogs: const {},
        moodLogs: const [],
        events: const [],
        isPregnant: true,
        pregnancyStartDate: now.subtract(const Duration(days: 320)),
        createdAt: now,
      );
      expect(PregnancyEngine(snapshot: snapOver).compute()!.currentWeek, 42);
    });
  });
}
