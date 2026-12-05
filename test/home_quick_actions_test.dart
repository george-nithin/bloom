import 'package:bloom/features/home/components/home_quick_actions_row.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget buildHarness(BloomState state) {
    return ChangeNotifierProvider<BloomState>.value(
      value: state,
      child: const MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(top: 24),
              child: HomeQuickActionsRow(),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('HomeQuickActionsRow renders all 4 quick actions and saves Test log',
      (tester) async {
    final state = BloomState();
    final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());

    await tester.pumpWidget(buildHarness(state));
    await tester.pumpAndSettle();

    expect(find.text('Log period'), findsOneWidget);
    expect(find.text('Symptoms'), findsOneWidget);
    expect(find.text('Sex'), findsOneWidget);
    expect(find.text('Test'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('quick_action_test')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('test_log_bottom_sheet')), findsOneWidget);
    expect(find.text('Ovulation test'), findsOneWidget);
    expect(find.text('Pregnancy test'), findsOneWidget);

    await tester.tap(find.text('Test: positive'));
    await tester.ensureVisible(find.text('Faint line'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Faint line'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = state.getDailyLog(todayKey);
    expect(saved.lhTestResult, 'positive');
    expect(saved.pregnancyTestResult, 'faint_line');
  });

  testWidgets('Sex bottom sheet saves selected tags and syncs libido',
      (tester) async {
    final state = BloomState();
    final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());

    await tester.pumpWidget(buildHarness(state));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quick_action_sex')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('sex_log_bottom_sheet')), findsOneWidget);
    expect(find.text('Sex and sex drive'), findsOneWidget);

    await tester.tap(find.text('Protected sex'));
    await tester.tap(find.text('High sex drive'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = state.getDailyLog(todayKey);
    expect(saved.sexActivities, containsAll(['Protected sex', 'High sex drive']));
    expect(saved.libido, 'high');
  });

  testWidgets('Symptoms bottom sheet saves quick feelings and mood',
      (tester) async {
    final state = BloomState();
    final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());

    await tester.pumpWidget(buildHarness(state));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('quick_action_symptoms')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('symptoms_log_bottom_sheet')),
      findsOneWidget,
    );
    expect(find.text('What are you feeling today?'), findsOneWidget);

    await tester.tap(find.text('Cramps').first);
    await tester.tap(find.text('Calm').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Apply & Save'));
    await tester.pumpAndSettle();

    final saved = state.getDailyLog(todayKey);
    expect(saved.symptoms, contains('Cramps'));
    expect(saved.mood, 'Calm');
  });

  testWidgets('HomeQuickActionsRow is hidden during pregnancy mode',
      (tester) async {
    final state = BloomState();
    await state.startPregnancy(
      startDate: DateTime.now().subtract(const Duration(days: 70)),
      confirmationDate: DateTime.now(),
    );

    await tester.pumpWidget(buildHarness(state));
    await tester.pumpAndSettle();

    expect(find.text('Log period'), findsNothing);
    expect(find.text('Symptoms'), findsNothing);
    expect(find.text('Sex'), findsNothing);
    expect(find.text('Test'), findsNothing);
  });
}
