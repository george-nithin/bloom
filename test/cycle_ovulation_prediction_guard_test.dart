import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/features/cycle/cycle_repository.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

BloomState _createWiredState({required CalendarDate referenceDate}) {
  SharedPreferences.setMockInitialValues({});
  final state = BloomState();
  state.setReproductiveClockForTesting(
    FixedClock.onDate(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    ),
  );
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Period Start & Ovulation/Fertility Prediction Guards (SSOT)', () {
    test(
      'Short duplicate/adjacent period logs do not put ovulation before/during active period or fertile on next day',
      () {
        final today = DateTime(2026, 12, 2);
        final prevDay = today.subtract(const Duration(days: 1));
        final nextDay = today.add(const Duration(days: 1));
        final todayCal = CalendarDate.fromDateTime(today);

        final bloom = _createWiredState(referenceDate: todayCal);
        bloom.updateCyclePreferences(5, cycleLength: 28);

        // Simulate user logging a period 4 days ago and then confirming period started today
        bloom.addOrUpdateCycle(
          Cycle(
            id: 'c1',
            startDate: '2026-11-28',
            endDate: '2026-11-28',
            createdAt: '2026-11-28T08:00:00Z',
          ),
        );
        bloom.addOrUpdateCycle(
          Cycle(
            id: 'c2',
            startDate: '2026-12-02',
            endDate: null,
            createdAt: '2026-12-02T08:00:00Z',
          ),
        );

        final resolved = bloom.resolveOvulationAndFertility(asOf: todayCal);
        final ov = resolved.ovulation.value;
        expect(ov, isNotNull);

        // Peak ovulation must be strictly after the 5-day period (around Day 14)
        final ovDate = DateTime(
          ov!.estimatedOvulationDate.year,
          ov.estimatedOvulationDate.month,
          ov.estimatedOvulationDate.day,
        );
        expect(ovDate.isAfter(today.add(const Duration(days: 6))), isTrue);

        // CycleRepository and BloomState.resolveCalendarDate must never place
        // ovulation before/during period or fertile on active period days.
        final repo = CycleRepository(bloom);
        final prevState = repo.getDayState(prevDay);
        final todayState = repo.getDayState(today);
        final nextState = repo.getDayState(nextDay);

        expect(prevState.isOvulation, isFalse);
        expect(todayState.isLoggedPeriod, isTrue);
        expect(todayState.isOvulation, isFalse);
        expect(nextState.isLoggedPeriod, isTrue);
        expect(nextState.isFertile, isFalse);
        expect(nextState.isOvulation, isFalse);

        // Day after period start must have LOW fertility band
        final nextDayResolved = bloom.resolveCalendarDate(
          CalendarDate.fromDateTime(nextDay),
        );
        expect(nextDayResolved.dayState.fertilityBand.value, FertilityBand.low);

        repo.dispose();
        bloom.dispose();
      },
    );
  });
}
