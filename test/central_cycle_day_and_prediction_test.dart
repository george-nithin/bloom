import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/journal_entry.dart';
import 'package:bloom/models/pregnancy_outcome.dart';
import 'package:bloom/models/self_care_log.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  BloomState makeState({Clock? clock}) {
    SharedPreferences.setMockInitialValues({});
    final bloom = BloomState();
    bloom.attachControllers(
      yoga: YogaState(),
      cycle: CycleState(),
      pregnancy: PregnancyState(),
      partner: PartnerState(),
      journal: JournalState(),
      assessment: AssessmentState(),
    );
    if (clock != null) {
      bloom.setReproductiveClockForTesting(clock);
    }
    return bloom;
  }

  group('Phase 3.5 — Central Cycle Day, Menstrual Phase & Period Predictions', () {
    test('A & B. Cycle day, phases, and exact due-today vs late boundaries with full provenance', () {
      final bloom = makeState(clock: FixedClock.onDate(2026, 11, 10));
      addTearDown(bloom.dispose);

      // Empty history -> unknown / null prediction
      expect(bloom.nextPeriodPrediction, isNull);
      expect(bloom.getNextPredictedPeriodDate(), isNull);
      expect(
        bloom.nextPeriodPredictionResult.missingData,
        contains(MissingDataReason.noCyclesLogged),
      );
      expect(bloom.cycInfo(referenceDate: DateTime(2026, 11, 10)).phase, 'NO DATA YET');

      // Seed 2 regular 28-day cycles (Oct 1..5, Oct 29..Nov 2) -> next predicted Nov 26
      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440901',
          startDate: '2026-10-01',
          endDate: '2026-10-05',
          periodLength: 5,
          createdAt: '2026-10-01T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 6),
      );
      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440902',
          startDate: '2026-10-29',
          endDate: '2026-11-02',
          periodLength: 5,
          createdAt: '2026-10-29T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 6),
      );

      // Menstrual (Day 3: Oct 31)
      final menstrual = bloom.resolveReproductiveDay(asOf: const CalendarDate(2026, 10, 31));
      expect(menstrual.dayState.phase.value, CyclePhase.menstrual);
      expect(menstrual.dayState.cycleDay.value, 3);

      // Follicular (Day 7: Nov 4)
      final follicular = bloom.resolveReproductiveDay(asOf: const CalendarDate(2026, 11, 4));
      expect(follicular.dayState.phase.value, CyclePhase.follicular);
      expect(follicular.dayState.cycleDay.value, 7);

      // Ovulation (Day 14: Nov 11 on a 28-day cycle; Day 15 is Luteal under SSOT O-5..O)
      final ovDay = bloom.resolveReproductiveDay(asOf: const CalendarDate(2026, 11, 11));
      expect(ovDay.dayState.phase.value, CyclePhase.ovulation);
      expect(ovDay.dayState.cycleDay.value, 14);

      final earlyLuteal = bloom.resolveReproductiveDay(asOf: const CalendarDate(2026, 11, 12));
      expect(earlyLuteal.dayState.phase.value, CyclePhase.luteal);
      expect(earlyLuteal.dayState.cycleDay.value, 15);

      // 1 day before predicted period (Nov 25) -> Luteal, daysUntil == 1, not late, not due today
      final beforeDue = bloom.resolveReproductiveDay(asOf: const CalendarDate(2026, 11, 25));
      expect(beforeDue.dayState.phase.value, CyclePhase.luteal);
      expect(beforeDue.periodPrediction.value!.predictedStartDate, const CalendarDate(2026, 11, 26));
      expect(beforeDue.periodPrediction.value!.daysUntilPredictedStart, 1);
      expect(beforeDue.periodPrediction.value!.isDueToday, isFalse);
      expect(beforeDue.periodPrediction.value!.lateStatus.isLate, isFalse);

      // Exact due date (Nov 26) -> isDueToday == true, lateStatus.isLate == false!
      final onDue = bloom.resolveReproductiveDay(asOf: const CalendarDate(2026, 11, 26));
      expect(onDue.periodPrediction.value!.isDueToday, isTrue);
      expect(onDue.periodPrediction.value!.daysUntilPredictedStart, 0);
      expect(onDue.periodPrediction.value!.lateStatus.isLate, isFalse);
      expect(onDue.periodPrediction.value!.lateStatus.daysLate, 0);

      // 1 day overdue (Nov 27) -> latePeriod, daysLate == 1, NO phantom rollover!
      final oneDayLate = bloom.resolveReproductiveDay(asOf: const CalendarDate(2026, 11, 27));
      expect(oneDayLate.dayState.phase.value, CyclePhase.latePeriod);
      expect(oneDayLate.periodPrediction.value!.lateStatus.isLate, isTrue);
      expect(oneDayLate.periodPrediction.value!.lateStatus.daysLate, 1);
      expect(oneDayLate.periodPrediction.value!.predictedStartDate, const CalendarDate(2026, 11, 26));

      // 5 days overdue (Dec 1) -> getNextPredictedPeriodDate does NOT roll forward into phantom cycle
      expect(
        bloom.getNextPredictedPeriodDate(referenceDate: DateTime(2026, 12, 1)),
        DateTime(2026, 11, 26),
      );
    });

    test('C. Active pregnancy and pre-first-period postpartum suppress predictions; first postpartum period resumes cleanly', () async {
      final bloom = makeState(clock: FixedClock.onDate(2026, 11, 15));
      addTearDown(bloom.dispose);

      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440910',
          startDate: '2026-08-01',
          endDate: '2026-08-05',
          periodLength: 5,
          createdAt: '2026-08-01T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 6),
      );
      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440911',
          startDate: '2026-08-29',
          endDate: '2026-09-02',
          periodLength: 5,
          createdAt: '2026-08-29T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 6),
      );

      // 1. Active pregnancy -> predictions suppressed, no late-period leak
      await bloom.startPregnancy(
        startDate: DateTime.utc(2026, 8, 29),
        confirmationDate: DateTime.utc(2026, 10, 1),
      );
      expect(bloom.nextPeriodPrediction, isNull);
      expect(bloom.getNextPredictedPeriodDate(), isNull);
      expect(bloom.currentDayReproductiveState.phase.value, CyclePhase.pregnant);
      expect(bloom.cycInfo(referenceDate: DateTime(2026, 11, 15)).phase, 'PREGNANCY');

      // 2. Postpartum before first period -> predictions remain suppressed
      await bloom.endPregnancy(
        PregnancyOutcome(
          startDate: DateTime.utc(2026, 8, 29),
          endDate: DateTime.utc(2027, 6, 5),
          gestationalAgeAtEnd: 40,
          actualOutcome: 'Birth',
          userSelectedReason: 'Gave birth',
          postpartumJourneyStarted: true,
        ),
      );
      final ppRes = bloom.resolveReproductiveDay(asOf: const CalendarDate(2027, 7, 1));
      expect(ppRes.periodPrediction.value, isNull);
      expect(ppRes.dayState.phase.value, CyclePhase.postpartum);
      expect(bloom.getNextPredictedPeriodDate(referenceDate: DateTime(2027, 7, 1)), isNull);
      expect(bloom.cycInfo(referenceDate: DateTime(2027, 7, 1)).phase, 'POSTPARTUM');

      // 3. First observed postpartum period -> resumes cleanly under SSOT rules
      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440912',
          startDate: '2027-07-10',
          endDate: '2027-07-14',
          periodLength: 5,
          createdAt: '2027-07-10T08:00:00Z',
        ),
        allowFutureStartDate: true,
        referenceDate: DateTime.utc(2027, 7, 20),
      );
      final resumed = bloom.resolveReproductiveDay(asOf: const CalendarDate(2027, 7, 20));
      expect(resumed.periodPrediction.value, isNotNull);
      expect(resumed.dayState.cycleDay.value, 11);
      // Original pre-pregnancy cycles remain preserved untouched
      expect(bloom.cycles.length, 3);
    });

    test('D. Date-aware cache hits on same revision/date, invalidates on new date or reproductive mutation, and ignores unrelated updates', () async {
      final bloom = makeState(clock: FixedClock.onDate(2026, 11, 10));
      addTearDown(bloom.dispose);
      await Future.delayed(const Duration(milliseconds: 100));

      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440920',
          startDate: '2026-10-01',
          endDate: '2026-10-05',
          periodLength: 5,
          createdAt: '2026-10-01T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 6),
      );
      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440921',
          startDate: '2026-10-29',
          endDate: '2026-11-02',
          periodLength: 5,
          createdAt: '2026-10-29T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 6),
      );

      bloom.statisticsCache.reset();

      // 1. Cold read for Nov 10 -> 1 day calc, 1 stats calc
      final day1 = bloom.resolveReproductiveDay(asOf: const CalendarDate(2026, 11, 10));
      expect(day1.dayState.cycleDay.value, 13);
      expect(bloom.statisticsCache.dayCalculationCount, 1);
      expect(bloom.statisticsCache.calculationCount, 1);

      // 2. Repeated reads for same revision & date -> cache hits!
      expect(
        bloom.resolveReproductiveDay(asOf: const CalendarDate(2026, 11, 10)).dayState.cycleDay.value,
        13,
      );
      expect(
        bloom.getNextPredictedPeriodDate(referenceDate: DateTime(2026, 11, 10)),
        DateTime(2026, 11, 26),
      );
      expect(bloom.statisticsCache.dayCalculationCount, 1);
      expect(bloom.statisticsCache.dayCacheHits, 2);

      // 3. Unrelated XP, journal, self-care, name updates -> ZERO extra day calculations!
      bloom.gainXP(75);
      bloom.updateName('Maya');
      bloom.addJournalEntry(
        JournalEntry(
          id: 'j-35',
          date: '2026-11-10',
          mood: 'calm',
          title: 'Day 13',
          desc: 'All good',
          photo_urls: const [],
          tags: const [],
        ),
      );
      bloom.addSelfCareLog(
        SelfCareLog(
          id: 'sc-35',
          activityName: 'Walk',
          category: 'body',
          lastDone: '2026-11-10',
          nextDue: '2026-11-11',
          frequencyDays: 1,
          photoUrls: const [],
        ),
      );
      final afterUnrelated = bloom.resolveReproductiveDay(asOf: const CalendarDate(2026, 11, 10));
      expect(afterUnrelated.dayState.cycleDay.value, 13);
      expect(bloom.statisticsCache.dayCalculationCount, 1);

      // 4. New calendar date (Nov 11) -> forces day/prediction recalculation, REUSES stats cache!
      final nextDay = bloom.resolveReproductiveDay(asOf: const CalendarDate(2026, 11, 11));
      expect(nextDay.dayState.cycleDay.value, 14);
      expect(bloom.statisticsCache.dayCalculationCount, 2);
      expect(bloom.statisticsCache.calculationCount, 1); // stats reused!

      // 5. Reproductive mutation (preference / pregnancy) -> invalidates both
      await bloom.startPregnancy(
        startDate: DateTime.utc(2026, 10, 29),
        confirmationDate: DateTime.utc(2026, 11, 11),
      );
      final pregDay = bloom.resolveReproductiveDay(asOf: const CalendarDate(2026, 11, 11));
      expect(pregDay.dayState.phase.value, CyclePhase.pregnant);
      expect(bloom.statisticsCache.dayCalculationCount, 3);
      expect(bloom.statisticsCache.calculationCount, 2);
    });
  });
}
