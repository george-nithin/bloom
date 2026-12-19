import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/state/reproductive_input_adapter.dart';
import 'package:bloom/features/cycle/act_day_details.dart';
import 'package:bloom/features/cycle/calendar_widget.dart';
import 'package:bloom/features/cycle/cycle_repository.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';
import 'package:bloom/models/journal_entry.dart';
import 'package:bloom/models/pregnancy_outcome.dart';
import 'package:bloom/models/self_care_log.dart';
import 'package:bloom/models/shared_event.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  BloomState makeState({required Clock clock}) {
    SharedPreferences.setMockInitialValues({});
    final bloom = BloomState();
    bloom.setReproductiveClockForTesting(clock);
    bloom.attachControllers(
      yoga: YogaState(),
      cycle: CycleState(),
      pregnancy: PregnancyState(),
      partner: PartnerState(),
      journal: JournalState(),
      assessment: AssessmentState(),
    );
    return bloom;
  }

  group('Phase 3.6 — Calendar Migration to Reproductive SSOT', () {
    test(
      '1. Calendar date resolution: observed period, predicted period, due-today, overdue, phases, irregular, overlapping, and missing history',
      () {
        final clock = FixedClock.onDate(2026, 11, 10);
        final bloom = makeState(clock: clock);
        addTearDown(bloom.dispose);
        final repo = CycleRepository(bloom);
        addTearDown(repo.dispose);

        final emptyDay = repo.getDayState(DateTime(2026, 11, 10));
        expect(emptyDay.isToday, isTrue);
        expect(emptyDay.isLoggedPeriod, isFalse);
        expect(emptyDay.isPredictedPeriod, isFalse);
        expect(emptyDay.cycleDay, isNull);

        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440601',
            startDate: '2026-10-01',
            endDate: '2026-10-05',
            periodLength: 5,
            isIrregular: true,
            createdAt: '2026-10-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440602',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );

        final firstDay = repo.getDayState(DateTime(2026, 10, 29));
        final midDay = repo.getDayState(DateTime(2026, 10, 31));
        final lastDay = repo.getDayState(DateTime(2026, 11, 2));
        expect(firstDay.isLoggedPeriod, isTrue);
        expect(firstDay.isPredictedPeriod, isFalse);
        expect(firstDay.cycleDay, 1);
        expect(midDay.isLoggedPeriod, isTrue);
        expect(midDay.cycleDay, 3);
        expect(lastDay.isLoggedPeriod, isTrue);
        expect(lastDay.cycleDay, 5);

        expect(repo.getDayState(DateTime(2026, 10, 2)).isIrregular, isTrue);
        expect(firstDay.isIrregular, isFalse);

        final follicular = repo.getDayState(DateTime(2026, 11, 4));
        expect(follicular.cyclePhase, CyclePhase.follicular);
        expect(follicular.cycleDay, 7);

        final ovDay = repo.getDayState(DateTime(2026, 11, 11));
        expect(ovDay.isOvulation, isTrue);
        expect(ovDay.cycleDay, 14);

        final pmsDay = repo.getDayState(DateTime(2026, 11, 23));
        expect(pmsDay.cyclePhase, CyclePhase.luteal);
        expect(pmsDay.isPMS, isTrue);

        final predStart = repo.getDayState(DateTime(2026, 11, 26));
        expect(predStart.isPredictedPeriod, isTrue);
        expect(predStart.isLoggedPeriod, isFalse);
        expect(predStart.isDueToday, isFalse);

        final dueToday = repo.getDayState(
          DateTime(2026, 11, 26),
          referenceDate: DateTime(2026, 11, 26),
        );
        expect(dueToday.isDueToday, isTrue);
        expect(dueToday.isPredictedPeriod, isTrue);
        expect(dueToday.isLoggedPeriod, isFalse);
        expect(dueToday.isLatePeriod, isFalse);

        final overdue = repo.getDayState(
          DateTime(2026, 11, 30),
          referenceDate: DateTime(2026, 11, 30),
        );
        expect(overdue.isLatePeriod, isTrue);
        expect(overdue.isLoggedPeriod, isFalse);
        expect(overdue.isPredictedPeriod, isFalse);

        final futureWhileOverdue = repo.getDayState(
          DateTime(2026, 12, 24),
          referenceDate: DateTime(2026, 11, 30),
        );
        expect(futureWhileOverdue.isPredictedPeriod, isFalse);
        expect(futureWhileOverdue.cyclePhase, CyclePhase.unknown);
      },
    );

    test(
      '2. Overlapping cycle records normalize cleanly without shifting calendar period predictions',
      () {
        final bloom = BloomState();
        bloom.setReproductiveClockForTesting(FixedClock.onDate(2026, 11, 10));
        final cycleState = CycleState();
        SharedPreferences.setMockInitialValues({});
        bloom.attachControllers(
          yoga: YogaState(),
          cycle: cycleState,
          pregnancy: PregnancyState(),
          partner: PartnerState(),
          journal: JournalState(),
          assessment: AssessmentState(),
        );
        addTearDown(bloom.dispose);
        final repo = CycleRepository(bloom);
        addTearDown(repo.dispose);

        final c1 = Cycle(
          id: '550e8400-e29b-41d4-a716-446655440610',
          startDate: '2026-10-01',
          endDate: '2026-10-05',
          periodLength: 5,
          createdAt: '2026-10-01T08:00:00Z',
        );
        final cOverlap = Cycle(
          id: '550e8400-e29b-41d4-a716-446655440611',
          startDate: '2026-10-04',
          endDate: '2026-10-06',
          periodLength: 3,
          createdAt: '2026-10-04T08:00:00Z',
        );
        final c2 = Cycle(
          id: '550e8400-e29b-41d4-a716-446655440612',
          startDate: '2026-10-29',
          endDate: '2026-11-02',
          periodLength: 5,
          createdAt: '2026-10-29T08:00:00Z',
        );
        cycleState.syncFromBloomState(cycles: [c2, cOverlap, c1]);

        expect(repo.getDayState(DateTime(2026, 10, 1)).isLoggedPeriod, isTrue);
        expect(
          repo.getDayState(DateTime(2026, 11, 26)).isPredictedPeriod,
          isTrue,
        );
      },
    );

    test(
      '3. Pregnancy & postpartum: active pregnancy (confirmed EDD), historical pregnancy, pre-first-period postpartum suppression, and resumption',
      () async {
        final bloom = makeState(clock: FixedClock.onDate(2026, 11, 10));
        addTearDown(bloom.dispose);
        final repo = CycleRepository(bloom);
        addTearDown(repo.dispose);

        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440620',
            startDate: '2026-08-01',
            endDate: '2026-08-05',
            periodLength: 5,
            createdAt: '2026-08-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440621',
            startDate: '2026-08-29',
            endDate: '2026-09-02',
            periodLength: 5,
            createdAt: '2026-08-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );

        await bloom.startPregnancy(
          startDate: DateTime.utc(2026, 8, 29),
          confirmationDate: DateTime.utc(2026, 10, 5),
          estimatedDueDate: DateTime.utc(2027, 6, 12),
          isDueDateConfirmed: true,
          confirmationMethod: 'Ultrasound',
        );

        final pregDay = repo.getDayState(DateTime(2026, 11, 10));
        expect(pregDay.isPregnancy, isTrue);
        expect(pregDay.isPredictedPeriod, isFalse);
        expect(pregDay.isLoggedPeriod, isFalse);

        expect(
          repo.getDayState(DateTime(2026, 11, 14)).isPregnancyWeekStart,
          isTrue,
        );
        expect(
          repo.getDayState(DateTime(2026, 11, 13)).isPregnancyWeekStart,
          isFalse,
        );

        await bloom.endPregnancy(
          PregnancyOutcome(
            startDate: DateTime.utc(2026, 8, 29),
            endDate: DateTime.utc(2027, 6, 10),
            gestationalAgeAtEnd: 40,
            actualOutcome: 'Birth',
            userSelectedReason: 'Gave birth',
            postpartumJourneyStarted: true,
          ),
        );

        bloom.setReproductiveClockForTesting(FixedClock.onDate(2027, 7, 1));

        final ppDay = repo.getDayState(DateTime(2027, 7, 1));
        expect(ppDay.isPostpartum, isTrue);
        expect(ppDay.isPredictedPeriod, isFalse);
        expect(ppDay.isLatePeriod, isFalse);

        final histPregDay = repo.getDayState(DateTime(2027, 1, 15));
        expect(histPregDay.isPregnancy, isTrue);
        expect(histPregDay.isLatePeriod, isFalse);

        bloom.setReproductiveClockForTesting(FixedClock.onDate(2027, 9, 10));
        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440622',
            startDate: '2027-09-01',
            endDate: '2027-09-05',
            periodLength: 5,
            createdAt: '2027-09-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2027, 9, 10),
        );

        final resumedDay = repo.getDayState(DateTime(2027, 9, 10));
        expect(resumedDay.isPostpartum, isFalse);
        expect(resumedDay.cycleDay, 10);
        expect(
          repo.getDayState(DateTime(2027, 9, 29)).isPredictedPeriod,
          isTrue,
        );
      },
    );

    test(
      '4. Date handling: month boundary, year boundary, leap day, UTC/local near midnight, and FixedClock determinism',
      () {
        final bloom = makeState(clock: FixedClock.onDate(2028, 2, 29));
        addTearDown(bloom.dispose);
        final repo = CycleRepository(bloom);
        addTearDown(repo.dispose);

        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440630',
            startDate: '2027-12-29',
            endDate: '2028-01-02',
            periodLength: 5,
            createdAt: '2027-12-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2028, 2, 29),
        );
        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440631',
            startDate: '2028-01-26',
            endDate: '2028-01-30',
            periodLength: 5,
            createdAt: '2028-01-26T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2028, 2, 29),
        );
        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440632',
            startDate: '2028-02-23',
            endDate: '2028-02-27',
            periodLength: 5,
            createdAt: '2028-02-23T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2028, 2, 29),
        );

        expect(repo.getDayState(DateTime(2027, 12, 31)).isLoggedPeriod, isTrue);
        expect(repo.getDayState(DateTime(2028, 1, 1)).isLoggedPeriod, isTrue);

        final leapDay = repo.getDayState(DateTime(2028, 2, 29));
        expect(leapDay.isToday, isTrue);
        expect(leapDay.cycleDay, 7);

        expect(
          repo.getDayState(DateTime(2028, 3, 22)).isPredictedPeriod,
          isTrue,
        );

        final nearMidnightLocal = DateTime(2028, 2, 27, 23, 59, 59);
        final earlyMorningUtc = DateTime.utc(2028, 2, 27, 0, 0, 1);
        expect(repo.getDayState(nearMidnightLocal).isLoggedPeriod, isTrue);
        expect(repo.getDayState(earlyMorningUtc).isLoggedPeriod, isTrue);
        expect(
          repo.getDayState(DateTime.utc(2028, 2, 28, 0, 0, 1)).isLoggedPeriod,
          isFalse,
        );
      },
    );

    test(
      '5. Cache & performance: full month resolves stats once, repeated reads hit O(1) cache, unrelated updates do not invalidate, reproductive edits invalidate',
      () {
        final bloom = makeState(clock: FixedClock.onDate(2026, 11, 10));
        addTearDown(bloom.dispose);
        final repo = CycleRepository(bloom);
        addTearDown(repo.dispose);

        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440640',
            startDate: '2026-10-01',
            endDate: '2026-10-05',
            periodLength: 5,
            createdAt: '2026-10-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440641',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );

        bloom.statisticsCache.reset();

        for (int d = 1; d <= 30; d++) {
          repo.getDayState(DateTime(2026, 11, d));
        }
        expect(bloom.statisticsCache.calculationCount, 1);
        expect(bloom.statisticsCache.dayCalculationCount, 1);
        expect(bloom.statisticsCache.calendarCalculationCount, 29);

        for (int d = 1; d <= 30; d++) {
          repo.getDayState(DateTime(2026, 11, d));
        }
        expect(bloom.statisticsCache.calculationCount, 1);
        expect(bloom.statisticsCache.dayCalculationCount, 1);
        expect(bloom.statisticsCache.calendarCalculationCount, 29);
        expect(
          bloom.statisticsCache.calendarCacheHits,
          greaterThanOrEqualTo(30),
        );

        bloom.gainXP(100);
        bloom.updateName('Aria');
        bloom.addJournalEntry(
          JournalEntry(
            id: 'j-36',
            date: '2026-11-10',
            mood: 'happy',
            title: 'Calm',
            desc: 'Feeling good',
            photo_urls: const [],
            tags: const [],
          ),
        );
        bloom.addSelfCareLog(
          SelfCareLog(
            id: 'sc-36',
            activityName: 'Stretch',
            category: 'body',
            lastDone: '2026-11-10',
            nextDue: '2026-11-11',
            frequencyDays: 1,
            photoUrls: const [],
          ),
        );

        for (int d = 1; d <= 30; d++) {
          repo.getDayState(DateTime(2026, 11, d));
        }
        expect(bloom.statisticsCache.calculationCount, 1);
        expect(bloom.statisticsCache.dayCalculationCount, 1);
        expect(bloom.statisticsCache.calendarCalculationCount, 29);

        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440642',
            startDate: '2026-11-27',
            endDate: '2026-12-01',
            periodLength: 5,
            createdAt: '2026-11-27T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        expect(repo.getDayState(DateTime(2026, 11, 27)).isLoggedPeriod, isTrue);
        expect(bloom.statisticsCache.calculationCount, 2);
      },
    );

    test(
      '6. Direct SSOT engine parity: migrated CycleRepository matches ReproductiveHealthEngine across regular cycle and active pregnancy',
      () {
        final clock = FixedClock.onDate(2026, 11, 10);
        final bloom = makeState(clock: clock);
        addTearDown(bloom.dispose);
        final repo = CycleRepository(bloom);
        addTearDown(repo.dispose);

        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440650',
            startDate: '2026-10-01',
            endDate: '2026-10-05',
            periodLength: 5,
            createdAt: '2026-10-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440651',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );

        final ssotEngine = ReproductiveHealthEngine(clock: clock);
        final ssotHistory = ssotEngine.normalize(
          ReproductiveInputAdapter.fromBloomState(bloom),
        );
        final ssotStats = ssotEngine.computeStatistics(ssotHistory);
        final ssotPred = ssotEngine.predictNextPeriod(
          ssotHistory,
          statisticsResult: ssotStats,
          asOf: const CalendarDate(2026, 11, 10),
        );
        final ssotDayState = ssotEngine.resolveDay(
          ssotHistory,
          const CalendarDate(2026, 11, 10),
          statisticsResult: ssotStats,
          periodPrediction: ssotPred,
          asOf: const CalendarDate(2026, 11, 10),
        );

        final calToday = repo.getDayState(DateTime(2026, 11, 10));
        expect(calToday.cycleDay, ssotDayState.cycleDay.value);
        expect(calToday.cyclePhase, ssotDayState.phase.value);

        final ssotPredStart = ssotPred.value!.predictedStartDate;
        final calPredStart = repo.getDayState(
          DateTime(ssotPredStart.year, ssotPredStart.month, ssotPredStart.day),
        );
        expect(calPredStart.isPredictedPeriod, isTrue);
      },
    );

    testWidgets(
      '7. Widget regression: CalendarWidget month switching, event/log indicators, and tapping a date opens SSOT DayDetailsScreen',
      (WidgetTester tester) async {
        final bloom = makeState(clock: FixedClock.onDate(2026, 11, 10));
        addTearDown(bloom.dispose);
        final repo = CycleRepository(bloom);
        addTearDown(repo.dispose);

        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440660',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );

        await bloom.addSharedEvent(
          SharedEvent(
            id: 'ev-36',
            group_id: 'group-1',
            creator_id: 'user',
            title: 'Doctor Visit',
            event_date: '2026-11-15',
            event_time: '10:00:00',
            location: 'Clinic',
            category: 'doctor',
            attachment_urls: const [],
            created_at: '2026-11-01T08:00:00Z',
            responses: const {},
          ),
        );

        bloom.saveDailyLog(
          DailyLog(
            date: '2026-11-10',
            mood: 'Calm',
            waterIntake: 1500,
            createdAt: '2026-11-10T08:00:00Z',
            updatedAt: '2026-11-10T08:00:00Z',
          ),
        );

        await tester.pumpWidget(
          ChangeNotifierProvider<BloomState>.value(
            value: bloom,
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: CalendarWidget(
                    repository: repo,
                    onStateChanged: () {},
                    isPregnancyMode: false,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('November'), findsOneWidget);
        expect(find.text('2026'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.chevron_right_rounded));
        await tester.pumpAndSettle();

        expect(find.text('December'), findsOneWidget);
        expect(find.text('Today'), findsNWidgets(2));

        await tester.tap(find.text('Today').first);
        await tester.pumpAndSettle();

        expect(find.text('November'), findsOneWidget);

        await tester.tap(find.text('15'));
        await tester.pumpAndSettle();

        expect(find.byType(DayDetailsScreen), findsOneWidget);
        expect(find.textContaining('Cycle Day 18 • Fertility:'), findsWidgets);
        expect(find.text('Luteal Phase'), findsOneWidget);
      },
    );
  });
}
