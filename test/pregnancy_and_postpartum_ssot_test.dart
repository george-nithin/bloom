import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/state/reproductive_input_adapter.dart';
import 'package:bloom/features/cycle/act_phase_welcome.dart';
import 'package:bloom/features/cycle/cycle_repository.dart';
import 'package:bloom/features/postpartum/act_postpartum_hub.dart';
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

  group('Phase 3.8 — Pregnancy & Postpartum Migration to Reproductive SSOT', () {
    test(
      '1. Gestational age, completedWeeks vs displayWeek, ACOG trimester transitions, leap year, and FixedClock determinism',
      () async {
        // LMP = 2027-09-01 -> standard EDD = LMP + 280d = 2028-06-07 (spans leap day 2028-02-29!)
        final bloom = makeState(clock: FixedClock.onDate(2027, 9, 1));
        addTearDown(bloom.dispose);

        await bloom.startPregnancy(
          startDate: DateTime.utc(2027, 9, 1),
          confirmationDate: DateTime.utc(2027, 9, 30),
        );

        final lmp = const CalendarDate(2027, 9, 1);
        final cases = <(int, int, int, int, Trimester)>[
          // (elapsedDays, completedWeeks, displayWeek, daysIntoWeek, trimester)
          (0, 0, 1, 0, Trimester.first), // 0w0d
          (6, 0, 1, 6, Trimester.first), // 0w6d
          (7, 1, 2, 0, Trimester.first), // 1w0d
          (97, 13, 14, 6, Trimester.first), // 13w6d
          (98, 14, 15, 0, Trimester.second), // 14w0d
          (195, 27, 28, 6, Trimester.second), // 27w6d
          (196, 28, 29, 0, Trimester.third), // 28w0d
          (279, 39, 40, 6, Trimester.third), // 39w6d
          (280, 40, 41, 0, Trimester.third), // 40w0d
        ];

        for (final (elapsed, cw, dw, diw, tri) in cases) {
          final target = lmp.addDays(elapsed);
          final res = bloom.resolvePregnancyStatus(asOf: target);
          final ga = res.value!.gestationalAge!;
          expect(ga.elapsedDays, elapsed, reason: 'elapsedDays at +${elapsed}d');
          expect(ga.completedWeeks, cw, reason: 'completedWeeks at +${elapsed}d');
          expect(ga.displayWeek, dw, reason: 'displayWeek at +${elapsed}d');
          expect(ga.daysIntoWeek, diw, reason: 'daysIntoWeek at +${elapsed}d');
          expect(ga.trimester, tri, reason: 'trimester at +${elapsed}d');
        }

        // Leap day 2028-02-29 (181 days since 2027-09-01 = 25w 6d, Second Trimester)
        final leapGa = bloom
            .resolvePregnancyStatus(asOf: const CalendarDate(2028, 2, 29))
            .value!
            .gestationalAge!;
        expect(leapGa.elapsedDays, 181);
        expect(leapGa.completedWeeks, 25);
        expect(leapGa.displayWeek, 26);
        expect(leapGa.daysIntoWeek, 6);
        expect(leapGa.trimester, Trimester.second);
      },
    );

    test(
      '2. EDD precedence, confirmation metadata preservation, original LMP preservation, and missing-date safety',
      () async {
        final bloom = makeState(clock: FixedClock.onDate(2026, 11, 10));
        addTearDown(bloom.dispose);

        // Missing LMP & EDD while pregnant -> no fabricated dates, explicit MissingDataReason
        final missingRes = const GestationalAgeCalculator().resolve(
          const PregnancyInput(isPregnant: true),
          asOf: const CalendarDate(2026, 11, 10),
        );
        expect(missingRes.value!.isPregnant, isTrue);
        expect(missingRes.value!.gestationalAge, isNull);
        expect(missingRes.missingData, contains(MissingDataReason.missingLmpDate));
        expect(missingRes.missingData, contains(MissingDataReason.missingClinicianEdd));

        // Start pregnancy with original LMP + confirmed ultrasound EDD (shifted +7d)
        final originalLmp = DateTime.utc(2026, 8, 29);
        final confirmedEdd = DateTime.utc(2027, 6, 12);
        final confirmDate = DateTime.utc(2026, 10, 5);
        await bloom.startPregnancy(
          startDate: originalLmp,
          confirmationDate: confirmDate,
          estimatedDueDate: confirmedEdd,
          isDueDateConfirmed: true,
          confirmationMethod: 'Ultrasound',
        );

        final status = bloom.currentPregnancyStatus!;
        expect(status.originalLmpDate, const CalendarDate(2026, 8, 29));
        expect(status.estimatedDueDate!.value, const CalendarDate(2027, 6, 12));
        expect(status.estimatedDueDate!.evidenceType, EvidenceType.confirmed);
        expect(status.eddSource, EddPrecedenceSource.clinicianConfirmed);
        expect(bloom.effectiveEstimatedDueDate, const CalendarDate(2027, 6, 12));
        expect(bloom.pregnancyConfirmationMethod, 'Ultrasound');
        expect(bloom.pregnancyConfirmationDate, confirmDate);

        // Effective anchor is 2027-06-12 - 280d = 2026-09-05 -> on 2026-11-10: 66d = 9w 3d (displayWeek 10)
        expect(status.gestationalAge!.elapsedDays, 66);
        expect(status.gestationalAge!.completedWeeks, 9);
        expect(status.gestationalAge!.displayWeek, 10);
        expect(status.gestationalAge!.daysIntoWeek, 3);

        // Static calculateGestationalAgeWeeks delegates to SSOT GestationalAgeCalculator
        expect(
          BloomState.calculateGestationalAgeWeeks(
            startDate: originalLmp,
            endDate: DateTime.utc(2026, 11, 10),
            confirmedDueDate: confirmedEdd,
          ),
          9,
        );
      },
    );

    test(
      '3. Postpartum timeline (Day 0, Day 1, Day 14), PregnancyOutcome integrity, cycle preservation, and postpartum resumption',
      () async {
        final bloom = makeState(clock: FixedClock.onDate(2026, 11, 10));
        addTearDown(bloom.dispose);

        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440801',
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

        // Original LMP cycle preserved!
        expect(bloom.cycles.length, 1);

        // End pregnancy with gestationalAgeAtEnd = 0 -> BloomState derives exact SSOT completed weeks (39w)
        await bloom.endPregnancy(
          PregnancyOutcome(
            startDate: DateTime.utc(2026, 8, 29),
            endDate: DateTime.utc(2027, 6, 10),
            gestationalAgeAtEnd: 0,
            actualOutcome: 'Birth',
            userSelectedReason: 'Gave birth',
            postpartumJourneyStarted: true,
          ),
        );

        expect(bloom.pregnancyOutcomes.length, 1);
        expect(bloom.pregnancyOutcomes.first.gestationalAgeAtEnd, 39);
        expect(bloom.isPregnant, isFalse);
        expect(bloom.isPostpartum, isTrue);

        // Postpartum Day 0, Day 1, Day 14
        expect(
          bloom.resolvePregnancyStatus(asOf: const CalendarDate(2027, 6, 10)).value!.postpartumDays,
          0,
        );
        expect(
          bloom.resolvePregnancyStatus(asOf: const CalendarDate(2027, 6, 11)).value!.postpartumDays,
          1,
        );
        final day14 = bloom.resolvePregnancyStatus(asOf: const CalendarDate(2027, 6, 24)).value!;
        expect(day14.postpartumDays, 14);
        expect(day14.postpartumWeeks, 2);

        // Pre-first-period postpartum suppresses cycle/ovulation predictions
        bloom.setReproductiveClockForTesting(FixedClock.onDate(2027, 6, 24));
        expect(bloom.nextPeriodPrediction, isNull);
        expect(bloom.currentOvulationEstimate, isNull);

        // First observed postpartum period resumes cycle tracking cleanly
        bloom.setReproductiveClockForTesting(FixedClock.onDate(2027, 9, 10));
        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440802',
            startDate: '2027-09-01',
            endDate: '2027-09-05',
            periodLength: 5,
            createdAt: '2027-09-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2027, 9, 10),
        );
        expect(bloom.nextPeriodPrediction, isNotNull);
        expect(bloom.currentOvulationEstimate, isNotNull);
        expect(bloom.cycles.length, 2);
      },
    );

    test(
      '4. Cache & invalidation: pregnancy/EDD/postpartum mutations invalidate cleanly; unrelated XP/name/journal/self-care do not',
      () async {
        final bloom = makeState(clock: FixedClock.onDate(2026, 11, 10));
        addTearDown(bloom.dispose);

        await bloom.startPregnancy(
          startDate: DateTime.utc(2026, 8, 29),
          confirmationDate: DateTime.utc(2026, 10, 5),
        );
        bloom.statisticsCache.reset();

        expect(bloom.currentGestationalAge!.displayWeek, 11);
        expect(bloom.statisticsCache.dayCalculationCount, 1);

        // Repeated read -> O(1) cache hit
        expect(bloom.currentGestationalAge!.displayWeek, 11);
        expect(bloom.statisticsCache.dayCalculationCount, 1);

        // Unrelated updates -> ZERO recalculation
        bloom.gainXP(120);
        bloom.updateName('Sophia');
        bloom.addJournalEntry(
          JournalEntry(
            id: 'j-38',
            date: '2026-11-10',
            mood: 'joyful',
            title: 'Kick',
            desc: 'Felt good',
            photo_urls: const [],
            tags: const [],
          ),
        );
        bloom.addSelfCareLog(
          SelfCareLog(
            id: 'sc-38',
            activityName: 'Rest',
            category: 'mind',
            lastDone: '2026-11-10',
            nextDue: '2026-11-11',
            frequencyDays: 1,
            photoUrls: const [],
          ),
        );
        expect(bloom.currentGestationalAge!.displayWeek, 11);
        expect(bloom.statisticsCache.dayCalculationCount, 1);

        // Confirmed EDD update -> invalidates and recalculates immediately
        await bloom.updatePregnancyDates(
          estimatedDueDate: DateTime.utc(2027, 6, 12),
          isDueDateConfirmed: true,
        );
        expect(bloom.currentGestationalAge!.displayWeek, 10);
        expect(bloom.statisticsCache.dayCalculationCount, 2);
      },
    );

    testWidgets(
      '5. Consumer consistency & SSOT parity: PhaseWelcomeContent, CycleRepository, PostpartumHubScreen, and ReproductiveHealthEngine match SSOT',
      (WidgetTester tester) async {
        final clock = FixedClock.onDate(2026, 12, 12); // 14w 0d from 2026-09-05 (confirmed EDD 2027-06-12)
        final bloom = makeState(clock: clock);
        addTearDown(bloom.dispose);
        final repo = CycleRepository(bloom);
        addTearDown(repo.dispose);

        await bloom.startPregnancy(
          startDate: DateTime.utc(2026, 8, 29),
          confirmationDate: DateTime.utc(2026, 10, 5),
          estimatedDueDate: DateTime.utc(2027, 6, 12),
          isDueDateConfirmed: true,
          confirmationMethod: 'Ultrasound',
        );

        final ssotEngine = ReproductiveHealthEngine(clock: clock);
        final ssotInput = ReproductiveInputAdapter.fromBloomState(bloom);
        final ssotPreg = ssotEngine.resolvePregnancy(
          ssotInput.pregnancy,
          asOf: const CalendarDate(2026, 12, 12),
        );
        final ssotGa = ssotPreg.value!.gestationalAge!;
        expect(ssotGa.completedWeeks, 14);
        expect(ssotGa.displayWeek, 15);
        expect(ssotGa.trimester, Trimester.second);

        // BloomState, PhaseWelcomeContent, and CycleRepository all agree with SSOT!
        expect(bloom.currentGestationalAge!.displayWeek, 15);
        expect(bloom.currentGestationalAge!.trimester, Trimester.second);

        final welcome = PhaseWelcomeContent.fromState(bloom);
        expect(welcome.headline, contains('Week 15'));
        expect(welcome.phaseKey, 'pregnancy_t2');

        final calDay = repo.getDayState(DateTime(2026, 12, 12));
        expect(calDay.isPregnancy, isTrue);
        expect(calDay.isPregnancyWeekStart, isTrue); // 14w 0d -> week start!

        // Transition to postpartum and verify PostpartumHubScreen renders SSOT week count
        await bloom.endPregnancy(
          PregnancyOutcome(
            startDate: DateTime.utc(2026, 8, 29),
            endDate: DateTime.utc(2027, 6, 10),
            gestationalAgeAtEnd: 39,
            actualOutcome: 'Birth',
            userSelectedReason: 'Gave birth',
            postpartumJourneyStarted: true,
          ),
        );
        bloom.setReproductiveClockForTesting(FixedClock.onDate(2027, 7, 1)); // 21d -> Week 3 Postpartum

        await tester.pumpWidget(
          ChangeNotifierProvider<BloomState>.value(
            value: bloom,
            child: MaterialApp(
              home: PostpartumHubScreen(onTabSelect: (_) {}),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Week 3 Postpartum'), findsOneWidget);
      },
    );
  });
}
