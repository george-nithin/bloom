import 'package:bloom/features/cycle/act_day_details.dart';
import 'package:bloom/features/cycle/act_fertility_chances.dart';
import 'package:bloom/features/cycle/act_phase_intro.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/models/subscription_plan.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Tapping AI Insights shows animated multi-stage loading screen then navigates to FertilityChancesScreen',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final bloomState = BloomState();
      await bloomState.purchasePlan(BloomPlanTier.premium);
      expect(bloomState.isPremium, isTrue);
      final cycleState = CycleState();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<BloomState>.value(value: bloomState),
            ChangeNotifierProvider<CycleState>.value(value: cycleState),
          ],
          child: const MaterialApp(
            home: DayDetailsScreen(dateStr: '2026-12-04'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final aiBtn = find.byKey(const ValueKey('tap_for_ai_insights_btn'));
      expect(aiBtn, findsOneWidget);
      await tester.ensureVisible(aiBtn);
      await tester.pump(const Duration(milliseconds: 200));

      await tester.tap(aiBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // Loading experience is active
      expect(find.text('Bloom Intelligence'), findsOneWidget);
      expect(find.text('Analyzing your cycle rhythm & phase'), findsWidgets);

      // Advance through all 3 stages + transition into FertilityChancesScreen
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(FertilityChancesScreen), findsOneWidget);
    },
  );

  testWidgets(
    'PhaseIntroScreen renders with background image and zero overflows',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: PhaseIntroScreen(
            nextScreen: Scaffold(body: Text('Next Destination')),
            phaseName: 'Follicular',
            daysLeftText: '12 Days Left',
            symptomsText: 'High Energy',
            moodText: 'Radiant',
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Every Phase\nMakes You\nPowerful'), findsOneWidget);
      expect(find.text('Tap anywhere to continue'), findsOneWidget);

      await tester.tap(find.text('Tap anywhere to continue'));
      await tester.pumpAndSettle();
      expect(find.text('Next Destination'), findsOneWidget);
    },
  );
}
