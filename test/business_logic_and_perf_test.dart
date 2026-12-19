import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

      // Day 14: Ovulation Week on a 28-day cycle (previously clamped to 7!)
      final day14 = state.cycInfo(referenceDate: DateTime(2026, 11, 14));
      expect(day14.day, 14);
      expect(day14.phase, 'OVULATION WEEK');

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

      state.addOrUpdateCycle(
        Cycle(
          id: 'c-future',
          startDate: '2026-12-20',
          createdAt: '2026-11-01T00:00:00.000Z',
        ),
        allowFutureStartDate: true,
      );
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
  });
}
