import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/cycle/act_daily_symptom_checkin.dart';
import 'package:bloom/features/home/act_shell.dart';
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
    Widget app,
    BloomState bloomState,
    CycleState cycleState,
  }) buildShellHarness({
    required bool onboarded,
    Widget? home,
  }) {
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
    if (onboarded) {
      bloomState.completeOnboarding();
    }

    final app = MultiProvider(
      providers: [
        ChangeNotifierProvider<BloomState>.value(value: bloomState),
        ChangeNotifierProvider<CycleState>.value(value: cycleState),
        ChangeNotifierProvider<YogaState>.value(value: yogaState),
        ChangeNotifierProvider<PregnancyState>.value(value: pregnancyState),
        ChangeNotifierProvider<PartnerState>.value(value: partnerState),
        ChangeNotifierProvider<JournalState>.value(value: journalState),
        ChangeNotifierProvider<AssessmentState>.value(value: assessmentState),
      ],
      child: MaterialApp(home: home ?? const ShellScreen()),
    );

    return (app: app, bloomState: bloomState, cycleState: cycleState);
  }

  group('Daily First-Open Symptom Check-In', () {
    testWidgets(
      'Opens automatically on first app entry of the day, records symptoms, and does not repeat same day',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final harness = buildShellHarness(onboarded: true);

        await tester.pumpWidget(harness.app);
        await tester.pumpAndSettle();

        // Automatically presented on first open of the day
        expect(find.byType(DailySymptomCheckinScreen), findsOneWidget);
        expect(find.text('How do you feel today?'), findsOneWidget);
        expect(find.text('Select your symptoms'), findsOneWidget);

        // Select Acne & Cramps
        await tester.tap(find.byKey(const ValueKey('daily_symptom_tile_Acne')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('daily_symptom_tile_Cramps')));
        await tester.pump();

        // Tap Apply
        await tester.tap(find.text('Apply'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));

        // Check-in dismissed and symptoms saved into today's DailyLog
        expect(find.byType(DailySymptomCheckinScreen), findsNothing);
        final todayKey = DailySymptomCheckinScreen.formatDateKey(DateTime.now());
        final savedLog = harness.cycleState.dailyLogs[todayKey];
        expect(savedLog, isNotNull);
        expect(savedLog!.symptoms, containsAll(['Acne', 'Cramps']));

        // Should NOT prompt again on the same day
        expect(
          await DailySymptomCheckinScreen.shouldShowToday(harness.bloomState),
          isFalse,
        );

        // Tomorrow it SHOULD prompt again
        final tomorrow = DateTime.now().add(const Duration(days: 1));
        expect(
          await DailySymptomCheckinScreen.shouldShowToday(
            harness.bloomState,
            now: tomorrow,
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      'None of these clears other selections and records no symptoms while marking today done',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final harness = buildShellHarness(
          onboarded: true,
          home: const DailySymptomCheckinScreen(),
        );

        await tester.pumpWidget(harness.app);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('daily_symptom_tile_Headache')));
        await tester.pump();
        await tester.tap(
          find.byKey(const ValueKey('daily_symptom_tile_None of these')),
        );
        await tester.pump();

        await tester.tap(find.text('Apply'));
        await tester.pumpAndSettle();

        final todayKey = DailySymptomCheckinScreen.formatDateKey(DateTime.now());
        final savedLog = harness.cycleState.dailyLogs[todayKey];
        expect(savedLog?.symptoms ?? [], isEmpty);

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getString(DailySymptomCheckinScreen.prefKeyLastCheckinDate),
          todayKey,
        );
      },
    );
  });
}
