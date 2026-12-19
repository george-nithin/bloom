import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/state/reproductive_input_adapter.dart';
import 'package:bloom/features/notifications/act_notifications.dart';
import 'package:bloom/intelligence/health_intelligence_service.dart';
import 'package:bloom/intelligence/models/health_data_snapshot.dart';
import 'package:bloom/intelligence/models/prediction.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';
import 'package:bloom/models/journal_entry.dart';
import 'package:bloom/models/partner_model.dart';
import 'package:bloom/models/pregnancy_outcome.dart';
import 'package:bloom/models/self_care_log.dart';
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

  group('Phase 3.9 — Downstream Intelligence, Partner & Notifications SSOT Migration', () {
    test(
      '1. HealthIntelligenceService & ForecastEngine consume atomic SSOT snapshot (32d cycle, LH no-shift, O-5..O window, lifestyle preserved)',
      () async {
        final clock = FixedClock.onDate(2026, 11, 15); // Day 18 = SSOT ovulation on 32d cycle!
        final bloom = makeState(clock: clock);
        addTearDown(bloom.dispose);

        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440901',
            startDate: '2026-09-27',
            endDate: '2026-10-01',
            periodLength: 5,
            createdAt: '2026-09-27T08:00:00Z',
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
        // Log early positive LH on Nov 12 -> must NOT shift SSOT ovulation from Nov 15!
        await bloom.saveDailyLog(
          DailyLog(
            date: '2026-11-12',
            lhTestResult: 'positive',
            waterIntake: 2000,
            createdAt: '2026-11-12T08:00:00Z',
            updatedAt: '2026-11-12T08:00:00Z',
          ),
        );

        final snapshot = HealthDataSnapshot.fromBloomState(bloom);
        expect(snapshot.reproductiveRevision, bloom.reproductiveDataRevision);
        expect(snapshot.referenceDate, const CalendarDate(2026, 11, 15));

        final intel = HealthIntelligenceService.fromSnapshot(snapshot);
        // Period prediction: Oct 29 + 32d = Nov 30
        expect(intel.cyclePrediction!.predictedStartDate, DateTime(2026, 11, 30));
        // Ovulation: Day 18 = Nov 15 (not shifted by Nov 12 LH; SSOT retains lh_positive signal!)
        expect(intel.ovulationPrediction!.peakDay, DateTime(2026, 11, 15));
        expect(
          snapshot.ssotOvulation!.value!.observedSignals
              .any((s) => s.signalType == 'lh_positive'),
          isTrue,
        );
        // Fertile window: strict 6-day O-5..O (Nov 10..Nov 15)
        expect(intel.fertileWindow!.start, DateTime(2026, 11, 10));
        expect(intel.fertileWindow!.end, DateTime(2026, 11, 15));
        expect(intel.todayFertility.level, FertilityLevel.peak);
        // ForecastEngine anchored to SSOT Nov 30
        final forecast = intel.forecast(3);
        expect(forecast.length, 3);
        expect(forecast.first.predictedStart, DateTime(2026, 11, 30));
        // Non-reproductive lifestyle assessment preserved
        expect(intel.lifestyle, isNotNull);

        // Direct ReproductiveHealthEngine parity check
        final ssotEngine = ReproductiveHealthEngine(clock: clock);
        final ssotHistory = ssotEngine.normalize(
          ReproductiveInputAdapter.fromBloomState(bloom),
        );
        final ssotStats = ssotEngine.computeStatistics(ssotHistory);
        final ssotPred = ssotEngine.predictNextPeriod(
          ssotHistory,
          statisticsResult: ssotStats,
          asOf: const CalendarDate(2026, 11, 15),
        );
        final ssotOv = ssotEngine.estimateCurrentOvulation(
          ssotHistory,
          statisticsResult: ssotStats,
        );
        expect(
          CalendarDate.fromDateTime(intel.cyclePrediction!.predictedStartDate),
          ssotPred.value!.predictedStartDate,
        );
        expect(
          CalendarDate.fromDateTime(intel.ovulationPrediction!.peakDay),
          ssotOv.value!.estimatedOvulationDate,
        );
      },
    );

    test(
      '2. Pregnancy (confirmed EDD) & Postpartum suppression across HealthIntelligenceService, ForecastEngine, and Notifications',
      () async {
        // Confirmed EDD 2027-06-12 -> anchor 2026-09-05 -> on 2026-12-12: 14w 0d -> displayWeek 15, Trimester 2!
        final clock = FixedClock.onDate(2026, 12, 12);
        final bloom = makeState(clock: clock);
        addTearDown(bloom.dispose);

        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440910',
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
        expect(pregIntel.cyclePrediction, isNull);
        expect(pregIntel.ovulationPrediction, isNull);
        expect(pregIntel.fertileWindow, isNull);
        expect(pregIntel.forecast(6), isEmpty);
        expect(pregIntel.pregnancyInsight!.currentWeek, 15);
        expect(pregIntel.pregnancyInsight!.currentTrimester, 2);
        expect(pregIntel.pregnancyInsight!.dueDate, DateTime(2027, 6, 12));

        // NotificationFeedBuilder emits SSOT Week 15 Pregnancy Update and ZERO period/ovulation reminders
        final pregFeed = NotificationFeedBuilder.buildAll(bloom);
        expect(pregFeed.any((n) => n.title == 'Week 15 Pregnancy Update'), isTrue);
        expect(pregFeed.any((n) => n.title.contains('Period Expected')), isFalse);
        expect(pregFeed.any((n) => n.title.contains('Ovulation')), isFalse);

        // Transition to Postpartum -> suppresses ALL cycle/ovulation/forecast/notifications!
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
        bloom.setReproductiveClockForTesting(FixedClock.onDate(2027, 7, 1)); // Week 3 Postpartum

        final ppIntel = HealthIntelligenceService.fromSnapshot(
          HealthDataSnapshot.fromBloomState(bloom),
        );
        expect(ppIntel.cyclePrediction, isNull);
        expect(ppIntel.ovulationPrediction, isNull);
        expect(ppIntel.fertileWindow, isNull);
        expect(ppIntel.forecast(6), isEmpty);
        expect(ppIntel.pregnancyInsight, isNull);

        final ppFeed = NotificationFeedBuilder.buildAll(bloom);
        expect(ppFeed.any((n) => n.title == 'Week 3 Postpartum Check-In'), isTrue);
        expect(ppFeed.any((n) => n.title.contains('Period Expected')), isFalse);
        expect(ppFeed.any((n) => n.title.contains('Ovulation')), isFalse);
      },
    );

    test(
      '3. NotificationIntelligenceEngine emits SSOT due-today, late-period, ovulation-day, and TTC peak-fertility notifications',
      () {
        final bloom = makeState(clock: FixedClock.onDate(2026, 11, 26)); // Exact predicted start!
        addTearDown(bloom.dispose);
        bloom.setTryingToConceive(true);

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

        // Exact due date (Nov 26) -> Period Expected Today
        final dueNotifs = HealthIntelligenceService.fromSnapshot(
          HealthDataSnapshot.fromBloomState(bloom),
        ).todayNotifications;
        expect(dueNotifs.any((n) => n.title == 'Period Expected Today'), isTrue);

        // 2 days late (Nov 28) -> Period May Have Started (2 days ago)
        bloom.setReproductiveClockForTesting(FixedClock.onDate(2026, 11, 28));
        final lateNotifs = HealthIntelligenceService.fromSnapshot(
          HealthDataSnapshot.fromBloomState(bloom),
        ).todayNotifications;
        expect(
          lateNotifs.any(
            (n) => n.title == 'Period May Have Started' && n.body.contains('2 days ago'),
          ),
          isTrue,
        );

        // Ovulation day (Nov 11) -> Estimated Ovulation Day + Peak Fertility Today
        bloom.setReproductiveClockForTesting(FixedClock.onDate(2026, 11, 11));
        final ovNotifs = HealthIntelligenceService.fromSnapshot(
          HealthDataSnapshot.fromBloomState(bloom),
        ).todayNotifications;
        expect(ovNotifs.any((n) => n.title == 'Estimated Ovulation Day'), isTrue);
        expect(ovNotifs.any((n) => n.title.contains('Peak Fertility Today')), isTrue);
      },
    );

    test(
      '4. Partner calculations match SSOT (confirmed EDD, O-5..O fertile window, no phantom rollover) and preserve privacy settings',
      () {
        // Partner pregnancy metrics honor confirmed EDD (2027-06-12 -> anchor 2026-09-05 -> on 2026-12-12 = Week 15!)
        final pregMetrics = PartnerState.computePregnancyMetrics(
          DateTime.utc(2026, 8, 29),
          confirmedDueDate: DateTime.utc(2027, 6, 12),
          now: DateTime.utc(2026, 12, 12),
        );
        expect(pregMetrics.week, 15);
        expect(pregMetrics.dueDateLabel, 'Jun 12, 2027');

        // Partner menstrual metrics use SSOT O-5..O: on 28d cycle starting Oct 29,
        // Day 14 (Nov 11) = Ovulation (0 days left), Day 15 (Nov 12 = O+1) = Luteal!
        final ovDay = PartnerState.computeMenstrualMetrics(
          lastPeriodStart: DateTime.utc(2026, 10, 29),
          cycleLength: 28,
          periodLength: 5,
          now: DateTime.utc(2026, 11, 11),
        );
        expect(ovDay.cycleDay, 14);
        expect(ovDay.phase, 'Ovulation');
        expect(ovDay.ovulationDaysLeft, 0);
        expect(ovDay.nextPeriodDate, '2026-11-26');

        final oPlusOne = PartnerState.computeMenstrualMetrics(
          lastPeriodStart: DateTime.utc(2026, 10, 29),
          cycleLength: 28,
          periodLength: 5,
          now: DateTime.utc(2026, 11, 12),
        );
        expect(oPlusOne.cycleDay, 15);
        expect(oPlusOne.phase, 'Luteal');

        // Overdue (Nov 29): does NOT phantom-roll into Dec 24!
        final overdue = PartnerState.computeMenstrualMetrics(
          lastPeriodStart: DateTime.utc(2026, 10, 29),
          cycleLength: 28,
          periodLength: 5,
          now: DateTime.utc(2026, 11, 29),
        );
        expect(overdue.nextPeriodDate, '2026-11-26');

        // Privacy settings remain opt-in/view-only
        const privateSettings = PartnerPrivacySettings(
          showCyclePhase: false,
          showSymptoms: false,
          showJournal: false,
          showMedications: false,
        );
        expect(privateSettings.showCyclePhase, isFalse);
        expect(privateSettings.showSymptoms, isFalse);
      },
    );

    test(
      '5. Cache & performance: repeated HealthDataSnapshot.fromBloomState & unrelated XP/name/journal/self-care updates trigger ZERO extra SSOT calculations',
      () {
        final bloom = makeState(clock: FixedClock.onDate(2026, 11, 10));
        addTearDown(bloom.dispose);

        bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440930',
            startDate: '2026-10-29',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: '2026-10-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );

        bloom.statisticsCache.reset();
        HealthDataSnapshot.fromBloomState(bloom);
        expect(bloom.statisticsCache.calculationCount, 1);
        expect(bloom.statisticsCache.dayCalculationCount, 1);

        // Repeated snapshot + unrelated XP, name, journal, self-care updates -> ZERO extra calculations!
        bloom.gainXP(80);
        bloom.updateName('Clara');
        bloom.addJournalEntry(
          JournalEntry(
            id: 'j-39',
            date: '2026-11-10',
            mood: 'calm',
            title: 'Note',
            desc: 'All good',
            photo_urls: const [],
            tags: const [],
          ),
        );
        bloom.addSelfCareLog(
          SelfCareLog(
            id: 'sc-39',
            activityName: 'Walk',
            category: 'body',
            lastDone: '2026-11-10',
            nextDue: '2026-11-11',
            frequencyDays: 1,
            photoUrls: const [],
          ),
        );
        HealthDataSnapshot.fromBloomState(bloom);
        expect(bloom.statisticsCache.calculationCount, 1);
        expect(bloom.statisticsCache.dayCalculationCount, 1);
      },
    );
  });
}
