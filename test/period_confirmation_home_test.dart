import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/home/frag_home.dart';
import 'package:bloom/features/cycle/dialogs/confirmation_dialog.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/assessment_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BloomState bloomState;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    bloomState = BloomState();
    bloomState.attachControllers(
      yoga: YogaState(),
      cycle: CycleState(),
      pregnancy: PregnancyState(),
      partner: PartnerState(),
      journal: JournalState(),
      assessment: AssessmentState(),
    );
  });

  Widget buildTestableWidget(Widget child) {
    return ChangeNotifierProvider<BloomState>.value(
      value: bloomState,
      child: MaterialApp(
        home: Scaffold(body: child),
      ),
    );
  }

  group('Homepage Integrated Period Confirmation Card Tests', () {
    testWidgets('Shows PeriodConfirmationCard on Home when predicted period is 1 day away', (tester) async {
      // 27 days ago was start of last period, cycle length 28 => predicted period is tomorrow (diff = 1 day)
      final lastPeriod = DateTime.now().subtract(const Duration(days: 27));
      bloomState.addOrUpdateCycle(
        Cycle(
          id: 'test_c1',
          startDate: lastPeriod.toIso8601String().split('T')[0],
          endDate: lastPeriod.add(const Duration(days: 4)).toIso8601String().split('T')[0],
          periodLength: 5,
          cycleLength: 28,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );

      await tester.pumpWidget(buildTestableWidget(HomeTab(onTabSelect: (_) {})));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(PeriodConfirmationCard), findsOneWidget);
      expect(find.text('Did your period start?'), findsOneWidget);
    });

    testWidgets('Does NOT show PeriodConfirmationCard when period is not near (e.g. 14 days away)', (tester) async {
      // 14 days ago was start of last period => predicted period is 14 days away
      final lastPeriod = DateTime.now().subtract(const Duration(days: 14));
      bloomState.addOrUpdateCycle(
        Cycle(
          id: 'test_c2',
          startDate: lastPeriod.toIso8601String().split('T')[0],
          endDate: lastPeriod.add(const Duration(days: 4)).toIso8601String().split('T')[0],
          periodLength: 5,
          cycleLength: 28,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );

      await tester.pumpWidget(buildTestableWidget(HomeTab(onTabSelect: (_) {})));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(PeriodConfirmationCard), findsNothing);
    });

    testWidgets('Does NOT show PeriodConfirmationCard in Pregnancy mode', (tester) async {
      final lastPeriod = DateTime.now().subtract(const Duration(days: 27));
      bloomState.addOrUpdateCycle(
        Cycle(
          id: 'test_c3',
          startDate: lastPeriod.toIso8601String().split('T')[0],
          endDate: lastPeriod.add(const Duration(days: 4)).toIso8601String().split('T')[0],
          periodLength: 5,
          cycleLength: 28,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
      bloomState.updatePregnancyState(true, lastPeriod);

      await tester.pumpWidget(buildTestableWidget(HomeTab(onTabSelect: (_) {})));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(PeriodConfirmationCard), findsNothing);
    });

    testWidgets('Dismissing PeriodConfirmationCard hides it from homepage', (tester) async {
      final lastPeriod = DateTime.now().subtract(const Duration(days: 27));
      bloomState.addOrUpdateCycle(
        Cycle(
          id: 'test_c4',
          startDate: lastPeriod.toIso8601String().split('T')[0],
          endDate: lastPeriod.add(const Duration(days: 4)).toIso8601String().split('T')[0],
          periodLength: 5,
          cycleLength: 28,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );

      await tester.pumpWidget(buildTestableWidget(HomeTab(onTabSelect: (_) {})));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(PeriodConfirmationCard), findsOneWidget);

      // Tap close icon
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(PeriodConfirmationCard), findsNothing);
    });
  });
}
