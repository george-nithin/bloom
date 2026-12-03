import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/cycle/act_phase_welcome.dart';
import 'package:bloom/features/home/act_shell.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'ShellScreen opens PhaseWelcomeScreen for active period on first open and remembers it',
    (tester) async {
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

      final today = DateTime.now();
      final todayStr =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      bloomState.completeOnboarding();
      bloomState.addOrUpdateCycle(
        Cycle(
          id: 'c_period_today',
          startDate: todayStr,
          endDate: null,
          periodLength: 5,
          createdAt: today.toIso8601String(),
        ),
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

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(PhaseWelcomeScreen), findsOneWidget);
      expect(find.text("You're currently on\nyour period"), findsOneWidget);
      expect(find.text('Symptoms'), findsOneWidget);
      expect(find.text('Activity'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('phase_welcome_continue_btn')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(PhaseWelcomeScreen), findsNothing);
      expect(await PhaseWelcomeScreen.shouldShow(bloomState), isFalse);
    },
  );
}
