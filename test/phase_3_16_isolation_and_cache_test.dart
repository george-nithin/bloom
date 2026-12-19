import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';
import 'package:bloom/models/pregnancy_outcome.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/reproductive_input_adapter.dart';
import 'package:bloom/state/reproductive_statistics_cache.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

({BloomState bloom, PregnancyState pregnancy, CycleState cycle}) _makeState({
  required Clock clock,
}) {
  SharedPreferences.setMockInitialValues({});
  final bloom = BloomState();
  bloom.setReproductiveClockForTesting(clock);
  final pregnancy = PregnancyState();
  final cycle = CycleState();
  bloom.attachControllers(
    yoga: YogaState(),
    cycle: cycle,
    pregnancy: pregnancy,
    partner: PartnerState(),
    journal: JournalState(),
    assessment: AssessmentState(),
  );
  return (bloom: bloom, pregnancy: pregnancy, cycle: cycle);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 3.16 B1 & B2 — User Data Isolation & Cache Fingerprint Safety', () {
    test('B1.1 isolateCacheForUser wipes confirmed EDD, pregnancy outcomes, cycle preferences, and SSOT cache across account switch', () async {
      final s = _makeState(clock: FixedClock.onDate(2026, 12, 12));
      addTearDown(s.bloom.dispose);

      // User A logs reproductive data, custom preferences, confirmed EDD, and a historical outcome
      s.bloom.isolateCacheForUser('user-a');
      s.bloom.updateCyclePreferences(7, cycleLength: 33);
      s.bloom.setTryingToConceive(true);
      s.bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655442101',
          startDate: '2026-08-29',
          endDate: '2026-09-04',
          periodLength: 7,
          createdAt: '2026-08-29T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 12),
      );
      await s.bloom.startPregnancy(
        startDate: DateTime.utc(2026, 8, 29),
        confirmationDate: DateTime.utc(2026, 10, 5),
        estimatedDueDate: DateTime.utc(2027, 6, 12),
        isDueDateConfirmed: true,
        confirmationMethod: 'Ultrasound',
      );
      await s.bloom.endPregnancy(
        PregnancyOutcome(
          startDate: DateTime.utc(2026, 8, 29),
          endDate: DateTime.utc(2026, 11, 15),
          gestationalAgeAtEnd: 11,
          actualOutcome: 'Loss',
          userSelectedReason: 'Miscarriage',
          postpartumJourneyStarted: false,
        ),
      );
      // Re-start a new pregnancy with confirmed EDD so both confirmed EDD and outcomes are populated
      await s.bloom.startPregnancy(
        startDate: DateTime.utc(2026, 10, 1),
        confirmationDate: DateTime.utc(2026, 11, 10),
        estimatedDueDate: DateTime.utc(2027, 7, 15),
        isDueDateConfirmed: true,
        confirmationMethod: 'Ultrasound',
      );

      // Populate cache for User A
      expect(s.bloom.currentGestationalAge, isNotNull);
      expect(s.bloom.isDueDateConfirmed, isTrue);
      expect(s.bloom.pregnancyOutcomes, isNotEmpty);
      expect(s.pregnancy.pregnancyOutcomes, isNotEmpty);
      expect(s.bloom.preferredCycleLength, 33);
      expect(s.bloom.preferredPeriodLength, 7);
      final revBeforeSwitch = s.bloom.reproductiveDataRevision;

      // Switch directly to User B (without signOut)
      s.bloom.isolateCacheForUser('user-b');

      expect(s.bloom.isPregnant, isFalse);
      expect(s.bloom.pregnancyStartDate, isNull);
      expect(s.bloom.estimatedDueDate, isNull);
      expect(s.bloom.isDueDateConfirmed, isFalse);
      expect(s.bloom.pregnancyConfirmationDate, isNull);
      expect(s.bloom.pregnancyConfirmationMethod, isNull);
      expect(s.bloom.pregnancyOutcomes, isEmpty);
      expect(s.pregnancy.pregnancyOutcomes, isEmpty);
      expect(s.bloom.cycles, isEmpty);
      expect(s.bloom.dailyLogs, isEmpty);
      expect(s.bloom.preferredCycleLength, 28);
      expect(s.bloom.preferredPeriodLength, 5);
      expect(s.bloom.tryingToConceive, isFalse);
      expect(s.bloom.currentGestationalAge, isNull);
      expect(s.bloom.reproductiveDataRevision, greaterThan(revBeforeSwitch));

      // User B logs their own 26-day cycle -> calculations reflect ONLY User B
      s.bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655442102',
          startDate: '2026-11-10',
          endDate: '2026-11-14',
          periodLength: 5,
          createdAt: '2026-11-10T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 12),
      );
      s.bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655442103',
          startDate: '2026-12-06',
          endDate: '2026-12-10',
          periodLength: 5,
          createdAt: '2026-12-06T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 12),
      );
      expect(s.bloom.cycleStatistics.effectiveCycleLength, 26);

      // Switching back to User A clears User B's data cleanly
      s.bloom.isolateCacheForUser('user-a');
      expect(s.bloom.cycles, isEmpty);
      expect(s.bloom.cycleStatistics.effectiveCycleLength, 28);
    });

    test('B2.1 Statistics fingerprint includes pregnancyTestResult and confirmed pregnancy metadata', () async {
      final s = _makeState(clock: FixedClock.onDate(2026, 11, 15));
      addTearDown(s.bloom.dispose);

      s.bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655442201',
          startDate: '2026-10-29',
          endDate: '2026-11-02',
          periodLength: 5,
          createdAt: '2026-10-29T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 11, 15),
      );

      final fpBefore = ReproductiveStatisticsCache.computeStatisticsFingerprint(
        ReproductiveInputAdapter.fromBloomState(s.bloom),
      );
      final calcBefore = s.bloom.statisticsCache.calculationCount;
      expect(
        s.bloom.normalizedCycleHistory.biomarkerLogs[const CalendarDate(2026, 11, 15)],
        isNull,
      );

      // Logging pregnancyTestResult must change fingerprint and refresh cached history
      await s.bloom.saveDailyLog(
        DailyLog(
          date: '2026-11-15',
          pregnancyTestResult: 'positive',
          createdAt: '2026-11-15T08:00:00Z',
          updatedAt: '2026-11-15T08:00:00Z',
        ),
      );
      final fpAfter = ReproductiveStatisticsCache.computeStatisticsFingerprint(
        ReproductiveInputAdapter.fromBloomState(s.bloom),
      );
      expect(fpAfter, isNot(fpBefore));
      expect(
        s.bloom.normalizedCycleHistory.biomarkerLogs[const CalendarDate(2026, 11, 15)]
            ?.pregnancyTestResult,
        'positive',
      );
      expect(s.bloom.statisticsCache.calculationCount, greaterThan(calcBefore));

      // Unrelated mutation (XP) must NOT cause extra SSOT recalculation
      final calcBeforeXp = s.bloom.statisticsCache.calculationCount;
      s.bloom.gainXP(50);
      final _ = s.bloom.cycleStatistics;
      expect(s.bloom.statisticsCache.calculationCount, calcBeforeXp);
    });
  });
}
