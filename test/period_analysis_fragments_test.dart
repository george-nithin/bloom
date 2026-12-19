import 'package:bloom/models/subscription_plan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/features/cycle/act_period_analytics.dart';
import 'package:bloom/features/cycle/act_period_history.dart';
import 'package:bloom/features/analysis/frag_analysis.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BloomState bloomState;
  late CycleState cycleState;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    cycleState = CycleState();
    bloomState = BloomState();
    bloomState.attachControllers(
      yoga: YogaState(),
      cycle: cycleState,
      pregnancy: PregnancyState(),
      partner: PartnerState(),
      journal: JournalState(),
      assessment: AssessmentState(),
    );
  });

  Widget buildTestableWidget(Widget child) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<BloomState>.value(value: bloomState),
        ChangeNotifierProvider<CycleState>.value(value: cycleState),
      ],
      child: MaterialApp(home: Scaffold(body: child)),
    );
  }

  group('Period Analysis Fragments - Empty & Error States', () {
    testWidgets(
      'PeriodAnalyticsScreen displays empty states when user has no period logs',
      (tester) async {
        await bloomState.purchasePlan(BloomPlanTier.premium);
        expect(bloomState.isPremium, isTrue);

        await tester.pumpWidget(
          buildTestableWidget(const PeriodAnalyticsScreen()),
        );
        await tester.pumpAndSettle();

        // Screen title present
        expect(find.text('Period Analytics'), findsOneWidget);

        // Header stats show empty/placeholder indicators instead of hardcoded numbers
        expect(find.text('No cycles logged yet'), findsOneWidget);
        expect(find.text('No periods logged yet'), findsOneWidget);

        // History card displays clear empty state
        expect(
          find.textContaining('No cycle history recorded yet'),
          findsOneWidget,
        );

        // Cycle graph card displays empty state instead of fake mock numbers
        expect(find.textContaining('Not enough cycle data'), findsOneWidget);
      },
    );

    testWidgets(
      'PeriodAnalyticsScreen displays empty states across Pain, Flow, and Symptoms tabs',
      (tester) async {
        await bloomState.purchasePlan(BloomPlanTier.premium);
        expect(bloomState.isPremium, isTrue);

        await tester.pumpWidget(
          buildTestableWidget(const PeriodAnalyticsScreen()),
        );
        await tester.pumpAndSettle();

        // Switch to Pain tab
        await tester.tap(find.widgetWithText(Tab, 'Pain'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('No pain levels logged yet'),
          findsOneWidget,
        );

        // Switch to Flow tab
        await tester.tap(find.widgetWithText(Tab, 'Flow'));
        await tester.pumpAndSettle();
        expect(find.textContaining('No flow data logged yet'), findsOneWidget);

        // Switch to Symptoms tab
        await tester.tap(find.widgetWithText(Tab, 'Symptoms'));
        await tester.pumpAndSettle();
        expect(find.textContaining('No symptoms logged yet'), findsOneWidget);
      },
    );

    testWidgets(
      'PeriodHistoryScreen displays empty state when user has no cycle logs',
      (tester) async {
        await tester.pumpWidget(
          buildTestableWidget(const PeriodHistoryScreen()),
        );
        await tester.pumpAndSettle();

        expect(find.text('No Cycle History Yet'), findsOneWidget);
        expect(find.text('Log Period'), findsOneWidget);
      },
    );

    testWidgets(
      'AnalysisTab displays empty state banner when no period data is logged',
      (tester) async {
        await bloomState.purchasePlan(BloomPlanTier.premium);
        expect(bloomState.isPremium, isTrue);

        await tester.pumpWidget(buildTestableWidget(const AnalysisTab()));
        await tester.pumpAndSettle();

        expect(find.text('No Period Logs Yet'), findsOneWidget);
        expect(find.text('No period logs yet'), findsOneWidget);
        expect(find.text('No cycles logged yet'), findsOneWidget);
      },
    );
  });

  group('Period Analysis Fragments - Populated with User Period Logs', () {
    testWidgets(
      'PeriodAnalyticsScreen populates with actual user period logs',
      (tester) async {
        await bloomState.purchasePlan(BloomPlanTier.premium);
        expect(bloomState.isPremium, isTrue);

        // Add real user period logs
        bloomState.addOrUpdateCycle(
          Cycle(
            id: 'c1',
            startDate: '2026-09-01',
            endDate: '2026-09-06',
            periodLength: 5,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
        bloomState.addOrUpdateCycle(
          Cycle(
            id: 'c2',
            startDate: '2026-09-30',
            endDate: '2026-10-04',
            periodLength: 5,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
        bloomState.addOrUpdateCycle(
          Cycle(
            id: 'c3',
            startDate: '2026-10-28',
            endDate: '2026-11-02',
            periodLength: 5,
            createdAt: DateTime.now().toIso8601String(),
          ),
        );

        // Add a daily log with flow, pain, and symptoms
        await cycleState.addOrUpdateDailyLog(
          DailyLog(
            date: '2026-10-28',
            isPeriodDay: true,
            flow: 'heavy',
            painLevel: 6,
            symptoms: ['Cramps', 'Headache'],
            createdAt: DateTime.now().toIso8601String(),
            updatedAt: DateTime.now().toIso8601String(),
          ),
          'user-1',
        );

        await tester.pumpWidget(
          buildTestableWidget(const PeriodAnalyticsScreen()),
        );
        await tester.pumpAndSettle();

        // Should now show calculated averages from user logs
        expect(find.textContaining('days'), findsWidgets);
        expect(find.text('No cycles logged yet'), findsNothing);

        // Cycle history card displays actual cycles
        expect(find.text('Cycle History'), findsOneWidget);

        // Check Pain tab has data
        await tester.tap(find.widgetWithText(Tab, 'Pain'));
        await tester.pumpAndSettle();
        expect(find.text('Pain Level'), findsOneWidget);

        // Check Flow tab has data
        await tester.tap(find.widgetWithText(Tab, 'Flow'));
        await tester.pumpAndSettle();
        expect(find.text('Flow Distribution'), findsOneWidget);

        // Check Symptoms tab has data
        await tester.tap(find.widgetWithText(Tab, 'Symptoms'));
        await tester.pumpAndSettle();
        expect(find.text('Common Symptoms'), findsOneWidget);
      },
    );

    testWidgets('PeriodHistoryScreen renders logged cycle history rows', (
      tester,
    ) async {
      bloomState.addOrUpdateCycle(
        Cycle(
          id: 'c1',
          startDate: '2026-10-01',
          endDate: '2026-10-05',
          periodLength: 5,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );

      await tester.pumpWidget(buildTestableWidget(const PeriodHistoryScreen()));
      await tester.pumpAndSettle();

      expect(find.text('2026'), findsOneWidget);
      expect(find.text('No Cycle History Yet'), findsNothing);
    });
  });
}
