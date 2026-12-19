import 'dart:io';
import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/features/cycle/cycle_repository.dart';
import 'package:bloom/intelligence/health_intelligence_service.dart';
import 'package:bloom/intelligence/models/health_data_snapshot.dart';
import 'package:bloom/intelligence/models/prediction.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';
import 'package:bloom/models/pregnancy_outcome.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:flutter_test/flutter_test.dart';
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

  group('Phase 3.12 — Final SSOT Remediation (C1, H1, H2, H3, M1)', () {
    test(
      'C1: signOut() resets _statisticsCache (including calendar cache) and prevents cross-account data retention',
      () async {
        final bloom = makeState(clock: FixedClock.onDate(2026, 11, 10));
        addTearDown(bloom.dispose);
        final repo = CycleRepository(bloom);
        addTearDown(repo.dispose);

        // User A: 32-day cycles
        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655441201',
            startDate: '2026-09-27',
            endDate: '2026-10-01',
            periodLength: 5,
            createdAt: '2026-09-27T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655441202',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );

        // Populate stats, day, and calendar caches for User A
        expect(bloom.cyLen, 32);
        expect(repo.getDayState(DateTime(2026, 10, 29)).isLoggedPeriod, isTrue);
        expect(bloom.statisticsCache.calculationCount, greaterThan(0));
        expect(bloom.statisticsCache.calendarCalculationCount, greaterThan(0));

        final revBeforeSignOut = bloom.reproductiveDataRevision;
        await bloom.signOut();

        // Calendar & day caches are completely reset, revision bumped, and normalized history is empty
        // (note: attached CycleRepository listener immediately re-indexes empty history -> calculationCount <= 1)
        expect(bloom.statisticsCache.dayCalculationCount, 0);
        expect(bloom.statisticsCache.calendarCalculationCount, 0);
        expect(bloom.statisticsCache.cachedAsOf, isNull);
        expect(bloom.normalizedCycleHistory.isEmpty, isTrue);
        expect(bloom.reproductiveDataRevision, greaterThan(revBeforeSignOut));

        // User A's reproductive data cannot be returned after sign-out
        expect(bloom.cycles, isEmpty);
        expect(bloom.nextPeriodPrediction, isNull);
        expect(repo.getDayState(DateTime(2026, 10, 29)).isLoggedPeriod, isFalse);

        // User B signs in with 26-day cycles -> starts cleanly without User A leakage
        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655441203',
            startDate: '2026-10-05',
            endDate: '2026-10-08',
            periodLength: 4,
            createdAt: '2026-10-05T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655441204',
            startDate: '2026-10-31',
            endDate: '2026-11-03',
            periodLength: 4,
            createdAt: '2026-10-31T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        expect(bloom.cyLen, 26);
        expect(bloom.pLen, 4);
        expect(repo.getDayState(DateTime(2026, 10, 29)).isLoggedPeriod, isFalse);
        expect(repo.getDayState(DateTime(2026, 10, 31)).isLoggedPeriod, isTrue);
      },
    );

    test(
      'H1: HealthContextBuilder, InsightEngine, RecommendationEngine, HealthProfileEngine, NotificationEngine & fertilityForDate prefer SSOT',
      () async {
        // 1. Confirmed-EDD pregnancy (EDD 2027-06-12 -> anchor 2026-09-05 -> on 2026-12-12: 14w0d = Week 15, T2)
        final bloom = makeState(clock: FixedClock.onDate(2026, 12, 12));
        addTearDown(bloom.dispose);
        bloom.setTryingToConceive(true);

        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655441210',
            startDate: '2026-08-29',
            endDate: '2026-09-02',
            periodLength: 5,
            createdAt: '2026-08-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 12),
        );
        await bloom.startPregnancy(
          startDate: DateTime.utc(2026, 8, 29),
          confirmationDate: DateTime.utc(2026, 10, 5),
          estimatedDueDate: DateTime.utc(2027, 6, 12),
          isDueDateConfirmed: true,
          confirmationMethod: 'Ultrasound',
        );

        final pregIntel = HealthIntelligenceService.fromSnapshot(
          HealthDataSnapshot.fromBloomState(bloom),
        );
        final pregCtx = pregIntel.healthContext('Pregnancy');
        expect(pregCtx.pregnancy!.currentWeek, 15);
        expect(pregCtx.pregnancy!.currentTrimester, 2);
        expect(pregCtx.pregnancy!.dueDate, DateTime(2027, 6, 12));
        expect(pregCtx.cyclePrediction, isNull);
        expect(pregCtx.ovulationPrediction, isNull);
        expect(pregIntel.fertilityForDate(DateTime(2026, 12, 12)).level, FertilityLevel.low);

        // 2. Postpartum before first observed period -> zero pre-pregnancy cycle/fertility/BBT leaks!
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
        bloom.setReproductiveClockForTesting(FixedClock.onDate(2027, 7, 1));
        await bloom.saveDailyLog(
          DailyLog(
            date: '2027-07-01',
            mood: 'Calm',
            createdAt: '2027-07-01T08:00:00Z',
            updatedAt: '2027-07-01T08:00:00Z',
          ),
        );

        final ppIntel = HealthIntelligenceService.fromSnapshot(
          HealthDataSnapshot.fromBloomState(bloom),
        );
        final ppCtx = ppIntel.healthContext('Postpartum');
        expect(ppCtx.cyclePrediction, isNull);
        expect(ppCtx.ovulationPrediction, isNull);
        expect(ppCtx.pregnancy, isNull);
        expect(ppIntel.fertilityForDate(DateTime(2027, 7, 1)).level, FertilityLevel.low);
        expect(
          ppIntel.todayNotifications.any((n) => n.title == 'Log Your Temperature'),
          isFalse,
        );
        expect(
          ppIntel.insights('Postpartum').any((i) => i.text.contains('Period expected')),
          isFalse,
        );

        // 3. Single positive LH on 32-day cycle -> healthContext & fertilityForDate follow SSOT O-5..O (Nov 15 peak, Nov 16 low!)
        final bloom2 = makeState(clock: FixedClock.onDate(2026, 11, 15));
        addTearDown(bloom2.dispose);
        bloom2.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655441211',
            startDate: '2026-09-27',
            endDate: '2026-10-01',
            periodLength: 5,
            createdAt: '2026-09-27T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        bloom2.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655441212',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        await bloom2.saveDailyLog(
          DailyLog(
            date: '2026-11-12',
            lhTestResult: 'positive',
            createdAt: '2026-11-12T08:00:00Z',
            updatedAt: '2026-11-12T08:00:00Z',
          ),
        );

        final intel2 = HealthIntelligenceService.fromSnapshot(
          HealthDataSnapshot.fromBloomState(bloom2),
        );
        final ctx2 = intel2.healthContext('Ovulation');
        expect(ctx2.ovulationPrediction!.peakDay, DateTime(2026, 11, 15));
        expect(ctx2.todayFertility!.level, FertilityLevel.peak);
        expect(intel2.fertilityForDate(DateTime(2026, 11, 15)).level, FertilityLevel.peak);
        expect(intel2.fertilityForDate(DateTime(2026, 11, 16)).level, FertilityLevel.low); // O+1 is NOT fertile!
        expect(intel2.healthProfile.averageCycleLength, 32.0);
      },
    );

    test(
      'H2: Cycle header cycleDay uses SSOT (normal cycle, pregnancy/postpartum suppression, resumption, FixedClock)',
      () async {
        final bloom = makeState(clock: FixedClock.onDate(2026, 11, 10));
        addTearDown(bloom.dispose);

        // Empty -> null (badge hidden)
        expect(bloom.currentDayReproductiveState.cycleDay.value, isNull);

        // Normal cycle starting Oct 29 -> Day 13 on Nov 10
        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655441220',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        expect(bloom.currentDayReproductiveState.cycleDay.value, 13);

        // Pregnancy -> null (badge hidden)
        await bloom.startPregnancy(
          startDate: DateTime.utc(2026, 10, 29),
          confirmationDate: DateTime.utc(2026, 11, 10),
        );
        expect(bloom.currentDayReproductiveState.cycleDay.value, isNull);

        // Postpartum before first period -> null (no "Cycle Day 315"!)
        await bloom.endPregnancy(
          PregnancyOutcome(
            startDate: DateTime.utc(2026, 10, 29),
            endDate: DateTime.utc(2027, 8, 1),
            gestationalAgeAtEnd: 39,
            actualOutcome: 'Birth',
            userSelectedReason: 'Gave birth',
            postpartumJourneyStarted: true,
          ),
        );
        bloom.setReproductiveClockForTesting(FixedClock.onDate(2027, 8, 20));
        expect(bloom.currentDayReproductiveState.cycleDay.value, isNull);

        // First postpartum period resumes cycle day cleanly
        bloom.setReproductiveClockForTesting(FixedClock.onDate(2027, 10, 10));
        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655441221',
            startDate: '2027-10-01',
            endDate: '2027-10-05',
            periodLength: 5,
            createdAt: '2027-10-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2027, 10, 10),
        );
        expect(bloom.currentDayReproductiveState.cycleDay.value, 10);
      },
    );

    test(
      'H3: Hydration pregnancy week delegates to SSOT displayWeek (LMP, confirmed EDD +7d, week boundaries, non-pregnant, FixedClock)',
      () async {
        final bloom = makeState(clock: FixedClock.onDate(2026, 12, 11));
        addTearDown(bloom.dispose);

        // Non-pregnant -> 0
        expect(bloom.hydrationPregnancyWeekForTesting, 0);

        // Confirmed EDD 2027-06-12 (anchor 2026-09-05, shifted +7d from LMP 2026-08-29)
        await bloom.startPregnancy(
          startDate: DateTime.utc(2026, 8, 29),
          confirmationDate: DateTime.utc(2026, 10, 5),
          estimatedDueDate: DateTime.utc(2027, 6, 12),
          isDueDateConfirmed: true,
          confirmationMethod: 'Ultrasound',
        );

        // 2026-12-11 = 13w 6d -> displayWeek 14
        expect(bloom.hydrationPregnancyWeekForTesting, 14);
        expect(
          bloom.hydrationPregnancyWeekForTesting,
          bloom.currentGestationalAge!.displayWeek,
        );

        // 2026-12-12 = 14w 0d -> displayWeek 15
        bloom.setReproductiveClockForTesting(FixedClock.onDate(2026, 12, 12));
        expect(bloom.hydrationPregnancyWeekForTesting, 15);
        expect(
          bloom.hydrationPregnancyWeekForTesting,
          bloom.currentGestationalAge!.displayWeek,
        );
      },
    );

    test(
      'M1: frag_home.dart no longer constructs unused HealthDataSnapshot or HealthIntelligenceService',
      () {
        final content = File('lib/features/home/frag_home.dart').readAsStringSync();
        expect(content.contains('HealthDataSnapshot.fromBloomState'), isFalse);
        expect(content.contains('HealthIntelligenceService.fromSnapshot'), isFalse);
      },
    );
  });
}
