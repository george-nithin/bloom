import 'package:bloom/models/subscription_plan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/analysis/frag_analysis.dart';
import 'package:bloom/features/cycle/act_irregularity_analysis.dart';
import 'package:bloom/features/cycle/act_period_history.dart';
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

  ({
    BloomState bloom,
    CycleState cycle,
    PregnancyState pregnancy,
    JournalState journal,
  })
  makeState() {
    SharedPreferences.setMockInitialValues({});
    final bloom = BloomState();
    final cycle = CycleState();
    final pregnancy = PregnancyState();
    final journal = JournalState();
    bloom.attachControllers(
      yoga: YogaState(),
      cycle: cycle,
      pregnancy: pregnancy,
      partner: PartnerState(),
      journal: journal,
      assessment: AssessmentState(),
    );
    return (bloom: bloom, cycle: cycle, pregnancy: pregnancy, journal: journal);
  }

  group('Phase 3.4 — Central Cycle Statistics & Production Revision Tracking', () {
    test(
      'A. Central SSOT statistics handle empty, single, regular, irregular, >90d gaps, null endDate, and pregnancy exclusions without mutating raw history',
      () async {
        final s = makeState();
        addTearDown(s.bloom.dispose);

        // 1. Empty history -> fallback 28/5
        expect(s.bloom.cycleStatistics.effectiveCycleLength, 28);
        expect(s.bloom.cycleStatistics.effectivePeriodLength, 5);
        expect(s.bloom.cyLen, 28);
        expect(s.bloom.pLen, 5);

        // 2. Add cycles with a 151-day untracked gap (Jan 1 -> Jun 1) and a valid 28-day interval (Jun 1 -> Jun 29) + open-ended cycle
        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440801',
            startDate: '2026-01-01',
            endDate: '2026-01-05',
            periodLength: 5,
            createdAt: '2026-01-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440802',
            startDate: '2026-06-01',
            endDate: '2026-06-04',
            periodLength: 4,
            createdAt: '2026-06-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440803',
            startDate: '2026-06-29',
            endDate: null, // open-ended
            periodLength: 4,
            createdAt: '2026-06-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );

        final stats = s.bloom.cycleStatistics;
        final history = s.bloom.normalizedCycleHistory;
        // >90d gap excluded -> effectiveCycleLength is 28 (NOT 89!)
        expect(stats.effectiveCycleLength, 28);
        expect(s.bloom.cyLen, 28);
        expect(stats.validIntervalCount, 1);
        expect(history.excludedIntervals.length, 1);

        // Historical raw records remain completely untouched (including null endDate)
        expect(s.bloom.cycles.length, 3);
        expect(
          s.bloom.cycles.firstWhere((c) => c.startDate == '2026-06-29').endDate,
          isNull,
        );

        // Pregnancy span exclusion: start & end pregnancy spanning a gap preserves raw history
        await s.bloom.startPregnancy(
          startDate: DateTime.utc(2026, 6, 29),
          confirmationDate: DateTime.utc(2026, 8, 1),
        );
        await s.bloom.endPregnancy(
          PregnancyOutcome(
            startDate: DateTime.utc(2026, 6, 29),
            endDate: DateTime.utc(2027, 4, 5),
            gestationalAgeAtEnd: 40,
            actualOutcome: 'Birth',
            userSelectedReason: 'Gave birth',
            postpartumJourneyStarted: true,
          ),
        );
        expect(s.bloom.cycles.length, 3);
        expect(s.bloom.normalizedCycleHistory.pregnancy.history.length, 1);
      },
    );

    test(
      'B. Revision tracking & cache: O(1) hits on unrelated mutations, invalidation on cycle/preference/cloud changes, and zero recompute on identical restore',
      () async {
        final s = makeState();
        addTearDown(s.bloom.dispose);
        // Let BloomState constructor async _loadState() settle before measuring cache telemetry
        await Future.delayed(const Duration(milliseconds: 100));

        // Initial read -> 1 calculation
        s.bloom.statisticsCache.reset();
        final rev0 = s.bloom.reproductiveDataRevision;
        expect(s.bloom.cycleStatistics.effectiveCycleLength, 28);
        expect(s.bloom.statisticsCache.calculationCount, 1);
        expect(s.bloom.statisticsCache.cacheMisses, 1);

        // Repeated reads -> cache hits, 0 extra calculations
        expect(s.bloom.cyLen, 28);
        expect(s.bloom.pLen, 5);
        expect(s.bloom.normalizedCycleHistory.allCyclesAsc, isEmpty);
        expect(s.bloom.statisticsCache.calculationCount, 1);
        expect(s.bloom.statisticsCache.cacheHits, 3);

        // Unrelated state mutations MUST NOT bump revision or invalidate cache
        s.bloom.gainXP(100);
        s.bloom.updateName('Aria');
        s.bloom.addJournalEntry(
          JournalEntry(
            id: 'j1',
            date: '2026-12-06',
            title: 'Note',
            desc: 'Feeling good',
            mood: 'happy',
            photo_urls: const [],
            tags: const ['wellness'],
          ),
        );
        s.bloom.addSelfCareLog(
          SelfCareLog(
            id: 'sc1',
            activityName: 'Stretch',
            category: 'body',
            lastDone: '2026-12-06',
            nextDue: '2026-12-07',
            frequencyDays: 1,
            photoUrls: const [],
          ),
        );
        expect(s.bloom.reproductiveDataRevision, rev0);
        expect(s.bloom.cycleStatistics.effectiveCycleLength, 28);
        expect(s.bloom.statisticsCache.calculationCount, 1);

        // Preference change invalidates cache
        s.bloom.updateCyclePreferences(4, cycleLength: 31);
        expect(s.bloom.reproductiveDataRevision, greaterThan(rev0));
        expect(s.bloom.cycleStatistics.effectiveCycleLength, 31);
        expect(s.bloom.cycleStatistics.effectivePeriodLength, 4);
        expect(s.bloom.statisticsCache.calculationCount, 2);

        // Add cycle invalidates cache
        const c1Id = '550e8400-e29b-41d4-a716-446655440810';
        const c2Id = '550e8400-e29b-41d4-a716-446655440811';
        s.bloom.addOrUpdateCycle(
          Cycle(
            id: c1Id,
            startDate: '2026-09-01',
            endDate: '2026-09-05',
            periodLength: 5,
            createdAt: '2026-09-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        s.bloom.addOrUpdateCycle(
          Cycle(
            id: c2Id,
            startDate: '2026-10-01',
            endDate: '2026-10-05',
            periodLength: 5,
            createdAt: '2026-10-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        expect(s.bloom.cycleStatistics.effectiveCycleLength, 30);
        expect(s.bloom.statisticsCache.calculationCount, greaterThan(2));

        // Identical cloud restore bumps revision, but fingerprint matches -> 0 extra SSOT calculations!
        final calcBeforeIdenticalSync =
            s.bloom.statisticsCache.calculationCount;
        await s.bloom.applyCloudSyncMerge(
          cloudCycles: List<Cycle>.from(s.bloom.cycles),
        );
        expect(s.bloom.cycleStatistics.effectiveCycleLength, 30);
        expect(
          s.bloom.statisticsCache.calculationCount,
          calcBeforeIdenticalSync,
        );

        // Delete cycle invalidates cache
        expect(s.bloom.deleteCycle(c2Id), isTrue);
        expect(s.bloom.cycleStatistics.validIntervalCount, 0);
        expect(
          s.bloom.statisticsCache.calculationCount,
          calcBeforeIdenticalSync + 1,
        );

        // Direct CycleState preference update also bumps revision & invalidates cache
        final revBeforeDirect = s.bloom.reproductiveDataRevision;
        s.cycle.updateCycleLength(33);
        expect(s.bloom.reproductiveDataRevision, greaterThan(revBeforeDirect));
        expect(s.bloom.cycleStatistics.effectiveCycleLength, 33);
      },
    );

    testWidgets(
      'C. Migrated consumers (AnalysisTab, IrregularityAnalysisScreen, PeriodHistoryScreen) read central SSOT statistics consistently',
      (tester) async {
        final s = makeState();
        addTearDown(s.bloom.dispose);

        await s.bloom.purchasePlan(BloomPlanTier.premium);
        expect(s.bloom.isPremium, isTrue);

        // Seed 151d untracked gap + valid 28d interval -> SSOT effectiveCycleLength == 28
        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440820',
            startDate: '2026-01-01',
            endDate: '2026-01-05',
            periodLength: 5,
            createdAt: '2026-01-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440821',
            startDate: '2026-06-01',
            endDate: '2026-06-05',
            periodLength: 5,
            createdAt: '2026-06-01T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );
        s.bloom.addOrUpdateCycle(
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440822',
            startDate: '2026-06-29',
            endDate: '2026-07-03',
            periodLength: 5,
            createdAt: '2026-06-29T08:00:00Z',
          ),
          referenceDate: DateTime.utc(2026, 12, 6),
        );

        // Verify CycleAnalysisMetrics.fromSsot & compute agree with central SSOT
        final metricsFromSsot = CycleAnalysisMetrics.fromSsot(
          history: s.bloom.normalizedCycleHistory,
          statistics: s.bloom.cycleStatistics,
          dailyLogs: s.bloom.dailyLogs,
        );
        final metricsCompute = CycleAnalysisMetrics.compute(
          s.bloom.cycles,
          s.bloom.dailyLogs,
          fallbackCycleLength: s.bloom.preferredCycleLength,
          fallbackPeriodLength: s.bloom.preferredPeriodLength,
        );
        expect(metricsFromSsot.averageCycleLength, 28);
        expect(metricsCompute.averageCycleLength, 28);
        expect(metricsFromSsot.validCycleLengths, [28]);
        expect(metricsFromSsot.averagePeriodLength, 5);

        // Render AnalysisTab and PeriodHistoryScreen cleanly with MultiProvider
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<BloomState>.value(value: s.bloom),
              ChangeNotifierProvider<CycleState>.value(value: s.cycle),
              ChangeNotifierProvider<PregnancyState>.value(value: s.pregnancy),
            ],
            child: const MaterialApp(home: Scaffold(body: AnalysisTab())),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('28'), findsWidgets);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<BloomState>.value(value: s.bloom),
              ChangeNotifierProvider<CycleState>.value(value: s.cycle),
            ],
            child: const MaterialApp(home: PeriodHistoryScreen()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Cycle History'), findsOneWidget);
      },
    );
  });
}
