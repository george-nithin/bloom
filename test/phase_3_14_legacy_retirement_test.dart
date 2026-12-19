import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/intelligence/data/pregnancy_data.dart';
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

BloomState _makeState({required CalendarDate asOf}) {
  SharedPreferences.setMockInitialValues({});
  final state = BloomState();
  state.setReproductiveClockForTesting(
    FixedClock.onDate(asOf.year, asOf.month, asOf.day),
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

  group('Phase 3.14 — Controlled Legacy Reproductive Engine Retirement', () {
    test('Step 1: Production notification snapshot carries SSOT outputs, revision, and suppresses during pregnancy/postpartum', () async {
      // 32-day cycle starting Oct 29 -> ovulation Day 18 (Nov 15), next period Nov 30
      final bloom = _makeState(asOf: const CalendarDate(2026, 11, 15));
      addTearDown(bloom.dispose);
      bloom.setTryingToConceive(true);

      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655441401',
          startDate: '2026-09-27',
          endDate: '2026-10-01',
          periodLength: 5,
          createdAt: '2026-09-27T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 11, 15),
      );
      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655441402',
          startDate: '2026-10-29',
          endDate: '2026-11-02',
          periodLength: 5,
          createdAt: '2026-10-29T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 11, 15),
      );

      // Single LH positive on Day 10 (Nov 7) must NOT shift SSOT ovulation from Nov 15
      await bloom.saveDailyLog(
        DailyLog(
          date: '2026-11-07',
          lhTestResult: 'positive',
          createdAt: '2026-11-07T08:00:00Z',
          updatedAt: '2026-11-07T08:00:00Z',
        ),
      );

      final snap = HealthDataSnapshot.fromBloomState(bloom);
      expect(snap.referenceDate, const CalendarDate(2026, 11, 15));
      expect(snap.reproductiveRevision, bloom.reproductiveDataRevision);
      expect(snap.ssotOvulation?.value?.estimatedOvulationDate, const CalendarDate(2026, 11, 15));

      final intel = HealthIntelligenceService.fromSnapshot(snap);
      final notifs = intel.notificationEngine.generateForToday();
      expect(
        notifs.any((n) => n.title.contains('Estimated Ovulation Day')),
        isTrue,
      );
      expect(
        notifs.any((n) => n.title.contains('Peak Fertility Today')),
        isTrue,
      );

      // Enter pregnancy with confirmed EDD -> reproductive notifications suppressed, logging reminder preserved
      await bloom.startPregnancy(
        startDate: DateTime.utc(2026, 8, 29),
        confirmationDate: DateTime.utc(2026, 10, 5),
        estimatedDueDate: DateTime.utc(2027, 6, 12),
        isDueDateConfirmed: true,
        confirmationMethod: 'Ultrasound',
      );
      final pregSnap = HealthDataSnapshot.fromBloomState(bloom);
      final pregNotifs =
          HealthIntelligenceService.fromSnapshot(pregSnap).notificationEngine.generateForToday();
      expect(
        pregNotifs.any((n) =>
            n.title.contains('Ovulation') ||
            n.title.contains('Fertility') ||
            n.title.contains('Period')),
        isFalse,
      );
      expect(
        pregNotifs.any((n) => n.title.contains('Daily Log Reminder')),
        isTrue,
      );

      // Transition to postpartum pre-first-period -> reproductive notifications remain suppressed
      await bloom.endPregnancy(
        PregnancyOutcome(
          startDate: DateTime.utc(2026, 8, 29),
          endDate: DateTime.utc(2026, 11, 10),
          gestationalAgeAtEnd: 39,
          actualOutcome: 'Birth',
          userSelectedReason: 'Gave birth',
          postpartumJourneyStarted: true,
        ),
      );
      final ppSnap = HealthDataSnapshot.fromBloomState(bloom);
      final ppNotifs =
          HealthIntelligenceService.fromSnapshot(ppSnap).notificationEngine.generateForToday();
      expect(
        ppNotifs.any((n) =>
            n.title.contains('Ovulation') ||
            n.title.contains('Fertility') ||
            n.title.contains('Period')),
        isFalse,
      );
      expect(
        ppNotifs.any((n) => n.title.contains('Daily Log Reminder')),
        isTrue,
      );
    });

    test('Step 2: PregnancyData static educational lookup works across boundary weeks and matches SSOT in Intelligence & ContextBuilder', () async {
      // Boundary weeks: 1, 14, 28, 40, 42
      for (final week in [1, 14, 28, 40, 42]) {
        final trimester = week <= 13 ? 1 : (week <= 27 ? 2 : 3);
        final insight = PregnancyData.buildInsight(
          week: week,
          trimester: trimester,
          dueDate: DateTime(2027, 6, 12),
          daysUntilDue: ((40 - week) * 7).clamp(0, 280),
        );
        expect(insight.currentWeek, week);
        expect(insight.currentTrimester, trimester);
        expect(insight.babySize, isNotEmpty);
        expect(insight.babyWeight, isNotEmpty);
        expect(insight.babyLength, isNotEmpty);
        expect(insight.warningSignsForWeek, isNotEmpty);
        expect(insight.nutritionTips, isNotEmpty);
        expect(insight.exerciseTips, isNotEmpty);
        expect(insight.dailyInsight, isNotEmpty);
      }

      // Confirmed EDD 2027-06-12 -> anchor 2026-09-05 -> on 2026-12-12: 14w 0d -> displayWeek 15, Trimester 2
      final bloom = _makeState(asOf: const CalendarDate(2026, 12, 12));
      addTearDown(bloom.dispose);

      await bloom.startPregnancy(
        startDate: DateTime.utc(2026, 8, 29),
        confirmationDate: DateTime.utc(2026, 10, 5),
        estimatedDueDate: DateTime.utc(2027, 6, 12),
        isDueDateConfirmed: true,
        confirmationMethod: 'Ultrasound',
      );

      final snap = HealthDataSnapshot.fromBloomState(bloom);
      final intel = HealthIntelligenceService.fromSnapshot(snap);
      final pregInsight = intel.pregnancyInsight;
      final ctxPreg = intel.healthContext('Pregnancy').pregnancy;

      expect(pregInsight, isNotNull);
      expect(ctxPreg, isNotNull);
      expect(pregInsight!.currentWeek, 15);
      expect(pregInsight.currentTrimester, 2);
      expect(pregInsight.dueDate, DateTime(2027, 6, 12));
      expect(pregInsight.babySize, PregnancyData.babySizeForWeek(15));
      expect(ctxPreg!.currentWeek, pregInsight.currentWeek);
      expect(ctxPreg.currentTrimester, pregInsight.currentTrimester);
      expect(ctxPreg.dueDate, pregInsight.dueDate);
      expect(ctxPreg.babySize, pregInsight.babySize);
    });

    test('Step 4: Null SSOT fields degrade gracefully without legacy fallback while non-reproductive engines remain functional', () {
      final rawSnap = HealthDataSnapshot(
        cycles: [
          Cycle(
            id: 'c1',
            startDate: '2026-10-01',
            endDate: '2026-10-05',
            createdAt: '2026-10-01T08:00:00Z',
          ),
          Cycle(
            id: 'c2',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            createdAt: '2026-10-29T08:00:00Z',
          ),
        ],
        averageCycleLength: 28,
        averagePeriodLength: 5,
        dailyLogs: const {},
        moodLogs: const [],
        events: const [],
        isPregnant: true,
        pregnancyStartDate: DateTime(2026, 9, 1),
        createdAt: DateTime(2026, 11, 15),
      );

      final intel = HealthIntelligenceService.fromSnapshot(rawSnap);

      // Reproductive outputs return null / empty / low safely when SSOT is absent
      expect(intel.cyclePrediction, isNull);
      expect(intel.ovulationPrediction, isNull);
      expect(intel.fertileWindow, isNull);
      expect(intel.pregnancyInsight, isNull);
      expect(intel.todayFertility.level, FertilityLevel.low);
      expect(intel.fertilityForDate(DateTime(2026, 11, 15)).level, FertilityLevel.low);
      expect(intel.forecast(3), isEmpty);

      // Non-reproductive engines continue working cleanly
      expect(intel.stability, isNotNull);
      expect(intel.lifestyle, isNotNull);
      expect(intel.analytics.cycleLengthTrend, isNotEmpty);
      expect(intel.healthContext('Luteal').pregnancy, isNull);
    });
  });
}
