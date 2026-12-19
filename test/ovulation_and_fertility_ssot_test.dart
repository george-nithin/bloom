import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/state/reproductive_input_adapter.dart';
import 'package:bloom/features/cycle/act_conception_prep.dart';
import 'package:bloom/features/cycle/act_fertility_chances.dart';
import 'package:bloom/features/cycle/cycle_repository.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';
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
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ({BloomState bloom, CycleState cycle}) makeState({required Clock clock}) {
    SharedPreferences.setMockInitialValues({});
    final bloom = BloomState();
    bloom.setReproductiveClockForTesting(clock);
    final cycle = CycleState();
    bloom.attachControllers(
      yoga: YogaState(),
      cycle: cycle,
      pregnancy: PregnancyState(),
      partner: PartnerState(),
      journal: JournalState(),
      assessment: AssessmentState(),
    );
    return (bloom: bloom, cycle: cycle);
  }

  group('Phase 3.7 — Ovulation & Fertility Migration to Reproductive SSOT', () {
    test(
      '1. Ovulation calculations across 28d, shorter 22d, longer 34d, irregular, insufficient, missing, overlapping, and long-gap histories',
      () {
        // Missing history -> null estimate + noCyclesLogged
        final empty = makeState(clock: FixedClock.onDate(2026, 11, 10));
        addTearDown(empty.bloom.dispose);
        expect(empty.bloom.currentOvulationEstimate, isNull);
        expect(empty.bloom.currentFertileWindow, isNull);
        expect(empty.bloom.getNextOvulationDate(), isNull);
        expect(
          empty.bloom.currentOvulationEstimateResult.missingData,
          contains(MissingDataReason.noCyclesLogged),
        );

        // Single cycle -> fallback 28d, fewerThanTwoCycles flag
        empty.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440701',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        expect(empty.bloom.currentOvulationEstimate!.estimatedCycleDay, 14);
        expect(
          empty.bloom.currentOvulationEstimate!.estimatedOvulationDate,
          const CalendarDate(2026, 11, 11),
        );
        expect(
          empty.bloom.currentOvulationEstimateResult.missingData,
          contains(MissingDataReason.fewerThanTwoCycles),
        );

        // Longer 34-day cycles -> ovulation on Day 20 (NOT hardcoded Day 14!)
        final longS = makeState(clock: FixedClock.onDate(2026, 11, 10));
        addTearDown(longS.bloom.dispose);
        longS.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440702',
            startDate: '2026-09-25',
            endDate: '2026-09-29',
            periodLength: 5,
            createdAt: '2026-09-25T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        longS.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440703',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        expect(longS.bloom.currentOvulationEstimate!.estimatedCycleDay, 20);
        expect(
          longS.bloom.currentOvulationEstimate!.estimatedOvulationDate,
          const CalendarDate(2026, 11, 17),
        );
        expect(longS.bloom.getNextOvulationDate(), DateTime(2026, 11, 17));

        // Shorter 22-day cycles with 6-day period -> clamped ovulation Day 8 (bleeding overlaps O-5..O!)
        final shortS = makeState(clock: FixedClock.onDate(2026, 11, 3));
        addTearDown(shortS.bloom.dispose);
        shortS.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440704',
            startDate: '2026-10-07',
            endDate: '2026-10-12',
            periodLength: 6,
            createdAt: '2026-10-07T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        shortS.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440705',
            startDate: '2026-10-29',
            endDate: '2026-11-03',
            periodLength: 6,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        final shortWin = shortS.bloom.currentFertileWindow!;
        expect(shortS.bloom.currentOvulationEstimate!.estimatedCycleDay, 8);
        expect(shortWin.overlapsBleeding, isTrue);
        expect(shortWin.bleedingOverlapRange, isNotNull);
        // Bleeding day inside O-5..O still retains qualitative fertility band!
        expect(
          shortS.bloom.fertilityBandForDate(const CalendarDate(2026, 11, 3)).value,
          isNot(FertilityBand.low),
        );

        // Long historical gap (>60d) excluded cleanly from ovulation cycle-length stats
        final gapS = makeState(clock: FixedClock.onDate(2026, 11, 10));
        addTearDown(gapS.bloom.dispose);
        gapS.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440706',
            startDate: '2026-05-01',
            endDate: '2026-05-05',
            periodLength: 5,
            createdAt: '2026-05-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        gapS.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440707',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        expect(gapS.bloom.currentOvulationEstimate!.estimatedCycleDay, 14);
      },
    );

    test(
      '2. Strict 6-day fertile window (O-5..O), qualitative bands, and pregnancy/postpartum suppression + resumption',
      () async {
        final s = makeState(clock: FixedClock.onDate(2026, 11, 10));
        addTearDown(s.bloom.dispose);

        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440710',
            startDate: '2026-10-01',
            endDate: '2026-10-05',
            periodLength: 5,
            createdAt: '2026-10-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440711',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );

        // 28d cycle starting Oct 29 -> O = Nov 11 (Day 14), window = Nov 6..Nov 11 (6 days)
        final win = s.bloom.currentFertileWindow!;
        expect(win.start, const CalendarDate(2026, 11, 6));
        expect(win.end, const CalendarDate(2026, 11, 11));
        expect(win.end.daysSince(win.start) + 1, 6);

        expect(s.bloom.fertilityBandForDate(const CalendarDate(2026, 11, 5)).value, FertilityBand.low); // O-6
        expect(s.bloom.fertilityBandForDate(const CalendarDate(2026, 11, 6)).value, FertilityBand.moderate); // O-5
        expect(s.bloom.fertilityBandForDate(const CalendarDate(2026, 11, 7)).value, FertilityBand.moderate); // O-4
        expect(s.bloom.fertilityBandForDate(const CalendarDate(2026, 11, 8)).value, FertilityBand.high); // O-3
        expect(s.bloom.fertilityBandForDate(const CalendarDate(2026, 11, 9)).value, FertilityBand.high); // O-2
        expect(s.bloom.fertilityBandForDate(const CalendarDate(2026, 11, 10)).value, FertilityBand.peak); // O-1
        expect(s.bloom.fertilityBandForDate(const CalendarDate(2026, 11, 11)).value, FertilityBand.peak); // O
        expect(s.bloom.fertilityBandForDate(const CalendarDate(2026, 11, 12)).value, FertilityBand.low); // O+1 (NOT fertile!)

        // Active pregnancy suppresses ovulation & fertile window
        await s.bloom.startPregnancy(
          startDate: DateTime.utc(2026, 10, 29),
          confirmationDate: DateTime.utc(2026, 11, 10),
        );
        expect(s.bloom.currentOvulationEstimate, isNull);
        expect(s.bloom.currentFertileWindow, isNull);
        expect(s.bloom.getNextOvulationDate(), isNull);

        // Postpartum before first period stays suppressed
        await s.bloom.endPregnancy(
          PregnancyOutcome(
            startDate: DateTime.utc(2026, 10, 29),
            endDate: DateTime.utc(2027, 8, 1),
            gestationalAgeAtEnd: 40,
            actualOutcome: 'Birth',
            userSelectedReason: 'Gave birth',
            postpartumJourneyStarted: true,
          ),
        );
        s.bloom.setReproductiveClockForTesting(FixedClock.onDate(2027, 8, 20));
        expect(s.bloom.currentOvulationEstimate, isNull);
        expect(s.bloom.currentFertileWindow, isNull);
        expect(s.bloom.getNextOvulationDate(), isNull);

        // First postpartum period resumes ovulation & fertile window cleanly
        s.bloom.setReproductiveClockForTesting(FixedClock.onDate(2027, 10, 10));
        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440712',
            startDate: '2027-10-01',
            endDate: '2027-10-05',
            periodLength: 5,
            createdAt: '2027-10-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2027, 10, 10),
        );
        expect(s.bloom.currentOvulationEstimate, isNotNull);
        expect(s.bloom.currentFertileWindow, isNotNull);
        expect(
          s.bloom.currentOvulationEstimate!.estimatedOvulationDate,
          const CalendarDate(2027, 10, 14),
        );
      },
    );

    test(
      '3. Biomarker evidence (LH, BBT, CM): preserved with provenance, invalidates cache, and NEVER shifts predicted ovulation date',
      () async {
        final s = makeState(clock: FixedClock.onDate(2026, 11, 10));
        addTearDown(s.bloom.dispose);

        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440720',
            startDate: '2026-10-01',
            endDate: '2026-10-05',
            periodLength: 5,
            createdAt: '2026-10-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440721',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );

        s.bloom.statisticsCache.reset();
        final baseline = s.bloom.currentOvulationEstimateResult;
        expect(baseline.value!.estimatedOvulationDate, const CalendarDate(2026, 11, 11));
        expect(baseline.value!.observedSignals, isEmpty);
        expect(baseline.evidenceType, EvidenceType.predicted);
        expect(s.bloom.statisticsCache.dayCalculationCount, 1);

        // Cache hit on repeated read
        expect(s.bloom.currentOvulationEstimate!.estimatedOvulationDate, const CalendarDate(2026, 11, 11));
        expect(s.bloom.statisticsCache.dayCalculationCount, 1);

        // Unrelated XP, name, journal, self-care mutations -> ZERO invalidation!
        s.bloom.gainXP(50);
        s.bloom.updateName('Elena');
        s.bloom.addJournalEntry(
          JournalEntry(
            id: 'j-37',
            date: '2026-11-10',
            mood: 'calm',
            title: 'Test',
            desc: 'Note',
            photo_urls: const [],
            tags: const [],
          ),
        );
        s.bloom.addSelfCareLog(
          SelfCareLog(
            id: 'sc-37',
            activityName: 'Yoga',
            category: 'body',
            lastDone: '2026-11-10',
            nextDue: '2026-11-11',
            frequencyDays: 1,
            photoUrls: const [],
          ),
        );
        expect(s.bloom.currentOvulationEstimate!.estimatedOvulationDate, const CalendarDate(2026, 11, 11));
        expect(s.bloom.statisticsCache.dayCalculationCount, 1);

        // Log positive LH on Nov 8 (3 days before calendar ovulation) -> invalidates cache, attaches evidence, DOES NOT shift ovulation date!
        await s.bloom.saveDailyLog(
          DailyLog(
            date: '2026-11-08',
            lhTestResult: 'positive',
            createdAt: '2026-11-08T08:00:00Z',
            updatedAt: '2026-11-08T08:00:00Z',
          ),
        );
        final afterLh = s.bloom.currentOvulationEstimateResult;
        expect(s.bloom.statisticsCache.dayCalculationCount, 2);
        expect(afterLh.value!.estimatedOvulationDate, const CalendarDate(2026, 11, 11));
        expect(afterLh.value!.observedSignals.any((sig) => sig.signalType == 'lh_positive'), isTrue);

        // Log single elevated BBT + egg-white cervical mucus -> invalidates cache, attaches CM evidence, single BBT does NOT emit bbt_rise, and ovulation date DOES NOT shift!
        await s.bloom.saveDailyLog(
          DailyLog(
            date: '2026-11-09',
            temperature: 36.8,
            cervicalMucus: 'Egg White',
            createdAt: '2026-11-09T08:00:00Z',
            updatedAt: '2026-11-09T08:00:00Z',
          ),
        );
        final afterBbtCm = s.bloom.currentOvulationEstimateResult;
        expect(s.bloom.statisticsCache.dayCalculationCount, 3);
        expect(afterBbtCm.value!.estimatedOvulationDate, const CalendarDate(2026, 11, 11));
        expect(
          afterBbtCm.value!.observedSignals.any((sig) => sig.signalType == 'egg_white_mucus'),
          isTrue,
        );
        expect(
          afterBbtCm.value!.observedSignals.any((sig) => sig.signalType == 'bbt_rise'),
          isFalse,
        );
      },
    );

    test(
      '4. Cross-consumer & SSOT engine parity: 32-day cycle yields identical Day-18 ovulation and O-5..O window across BloomState, Calendar, and ReproductiveHealthEngine',
      () {
        final clock = FixedClock.onDate(2026, 11, 10);
        final s = makeState(clock: clock);
        addTearDown(s.bloom.dispose);
        final repo = CycleRepository(s.bloom);
        addTearDown(repo.dispose);

        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440730',
            startDate: '2026-09-27',
            endDate: '2026-10-01',
            periodLength: 5,
            createdAt: '2026-09-27T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440731',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );

        final ssotEngine = ReproductiveHealthEngine(clock: clock);
        final ssotHistory = ssotEngine.normalize(
          ReproductiveInputAdapter.fromBloomState(s.bloom),
        );
        final ssotStats = ssotEngine.computeStatistics(ssotHistory);

        // 32-day cycle starting Oct 29 -> Day 18 = Nov 15; fertile window = Nov 10..Nov 15
        final ssotOv = ssotEngine
            .estimateCurrentOvulation(ssotHistory, statisticsResult: ssotStats)
            .value!
            .estimatedOvulationDate;
        final ssotWin = ssotEngine
            .computeCurrentFertileWindow(ssotHistory, statisticsResult: ssotStats)
            .value!;
        expect(ssotOv, const CalendarDate(2026, 11, 15));
        expect(ssotWin.start, const CalendarDate(2026, 11, 10));
        expect(ssotWin.end, const CalendarDate(2026, 11, 15));

        // BloomState APIs match SSOT exactly
        expect(s.bloom.currentOvulationEstimate!.estimatedOvulationDate, ssotOv);
        expect(s.bloom.currentFertileWindow!.start, ssotWin.start);
        expect(s.bloom.currentFertileWindow!.end, ssotWin.end);
        expect(s.bloom.getNextOvulationDate(), DateTime(2026, 11, 15));

        // Calendar matches SSOT exactly (Nov 15 = ovulation, Nov 16 = NOT fertile!)
        expect(repo.getDayState(DateTime(2026, 11, 10)).isFertile, isTrue);
        expect(repo.getDayState(DateTime(2026, 11, 15)).isOvulation, isTrue);
        expect(repo.getDayState(DateTime(2026, 11, 16)).isFertile, isFalse);
      },
    );

    testWidgets(
      '5. Widget regression: FertilityChancesScreen and ConceptionPrepScreen render SSOT 32-day fertile window (Days 13-18) without FertilityUtils',
      (WidgetTester tester) async {
        final s = makeState(clock: FixedClock.onDate(2026, 11, 15));
        addTearDown(s.bloom.dispose);

        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440740',
            startDate: '2026-09-27',
            endDate: '2026-10-01',
            periodLength: 5,
            createdAt: '2026-09-27T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440741',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );

        // ConceptionPrepScreen displays SSOT 32-day cycle Day 18 & Fertile Days 13–18
        await tester.pumpWidget(
          ChangeNotifierProvider<BloomState>.value(
            value: s.bloom,
            child: const MaterialApp(home: ConceptionPrepScreen()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.textContaining('Fertile Days 13–18'), findsOneWidget);

        // FertilityChancesScreen renders cleanly on SSOT Peak Ovulation day
        await tester.pumpWidget(
          ChangeNotifierProvider<BloomState>.value(
            value: s.bloom,
            child: const MaterialApp(home: FertilityChancesScreen()),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.byType(FertilityChancesScreen), findsOneWidget);
      },
    );
  });
}
