import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/cycle/act_irregularity_analysis.dart';
import 'package:bloom/features/home/act_shell.dart';
import 'package:bloom/features/notifications/act_notifications.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CycleAnalysisMetrics Accuracy', () {
    test('Filters sub-15-day duplicates and calculates exact averages, spread, and symptoms', () {
      final cycles = [
        Cycle(
          id: 'c1',
          startDate: '2026-09-01',
          endDate: '2026-09-05',
          createdAt: '2026-09-01T00:00:00Z',
        ),
        // Duplicate/spotting entry 4 days later -> must be ignored
        Cycle(
          id: 'c_dup',
          startDate: '2026-09-05',
          endDate: '2026-09-05',
          createdAt: '2026-09-05T00:00:00Z',
        ),
        Cycle(
          id: 'c2',
          startDate: '2026-09-29', // 24 days after 09-05
          endDate: '2026-10-03',
          createdAt: '2026-09-29T00:00:00Z',
        ),
        Cycle(
          id: 'c3',
          startDate: '2026-10-27', // 28 days after 09-29
          endDate: '2026-10-31',
          createdAt: '2026-10-27T00:00:00Z',
        ),
      ];

      final logs = {
        '2026-10-27': DailyLog(
          date: '2026-10-27',
          isPeriodDay: true,
          symptoms: ['Cramps', 'Fatigue'],
          createdAt: '2026-10-27T00:00:00Z',
          updatedAt: '2026-10-27T00:00:00Z',
        ),
        '2026-10-28': DailyLog(
          date: '2026-10-28',
          isPeriodDay: true,
          symptoms: ['Cramps'],
          createdAt: '2026-10-28T00:00:00Z',
          updatedAt: '2026-10-28T00:00:00Z',
        ),
      };

      final m = CycleAnalysisMetrics.compute(
        cycles,
        logs,
        fallbackCycleLength: 28,
        fallbackPeriodLength: 5,
      );

      // Phase 3.4 SSOT overlap-cluster anchor policy: `c_dup` (09-05) overlaps
      // `c1` (09-01..09-05), so the cluster anchors to 09-01 -> true intervals
      // are [28, 28] (09-01 -> 09-29 -> 10-27) rather than legacy's shifted 24d.
      expect(m.validCycleLengths, [28, 28]);
      expect(m.shortestCycle, 28);
      expect(m.longestCycle, 28);
      expect(m.averageCycleLength, 28);
      expect(m.variationDays, 0);
      expect(m.statusLabel, 'Regular');
      expect(m.topSymptoms.first.key, 'Cramps');
      expect(m.topSymptoms.first.value, 2);
    });
  });

  group('Notifications & Cycle Analysis UI', () {
    testWidgets('Tapping bell icon in ShellScreen opens NotificationsScreen with live list', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final cycleState = CycleState();
      final yogaState = YogaState();
      final pregnancyState = PregnancyState();
      final partnerState = PartnerState();
      final journalState = JournalState();
      final assessmentState = AssessmentState();
      final bloomState = BloomState();
      bloomState.attachControllers(
        yoga: yogaState,
        cycle: cycleState,
        pregnancy: pregnancyState,
        partner: partnerState,
        journal: journalState,
        assessment: assessmentState,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<BloomState>.value(value: bloomState),
            ChangeNotifierProvider<CycleState>.value(value: cycleState),
            ChangeNotifierProvider<YogaState>.value(value: yogaState),
            ChangeNotifierProvider<PregnancyState>.value(value: pregnancyState),
            ChangeNotifierProvider<PartnerState>.value(value: partnerState),
            ChangeNotifierProvider<JournalState>.value(value: journalState),
            ChangeNotifierProvider<AssessmentState>.value(value: assessmentState),
          ],
          child: const MaterialApp(home: ShellScreen()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 250));

      await tester.tap(find.byKey(const ValueKey('shell_notifications_btn')));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(NotificationsScreen), findsOneWidget);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('Daily check-in'), findsOneWidget);
    });
  });
}
