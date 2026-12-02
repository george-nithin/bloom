import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/auth/act_onboarding.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Onboarding goal selection shows cycle, get pregnant, and pregnancy cards and gates tryingToConceive', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final bloom = BloomState();
    final cycle = CycleState();
    bloom.attachControllers(
      yoga: YogaState(),
      cycle: cycle,
      pregnancy: PregnancyState(),
      partner: PartnerState(),
      journal: JournalState(),
      assessment: AssessmentState(),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<BloomState>.value(value: bloom),
          ChangeNotifierProvider<CycleState>.value(value: cycle),
        ],
        child: const MaterialApp(home: OnboardingScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // 1. Pre-onboarding Data Privacy gate appears first ("Your body. Your data")
    expect(find.text('Your body. Your data'), findsOneWidget);
    final nextBtn = tester.widget<ElevatedButton>(find.byType(ElevatedButton).first);
    expect(nextBtn.onPressed, isNull); // Disabled until consent checkboxes are ticked

    // Tap "Accept All" -> Next becomes enabled
    await tester.tap(find.text('Accept All'));
    await tester.pump();
    final enabledNextBtn = tester.widget<ElevatedButton>(find.byType(ElevatedButton).first);
    expect(enabledNextBtn.onPressed, isNotNull);

    // Tap Next -> enters Role Select gate
    await tester.tap(find.text('Next'));
    await tester.pump(const Duration(milliseconds: 300));

    // 2. Pass Role Select gate (default role 0 = Individual) by tapping Continue button
    await tester.tap(find.byType(ElevatedButton).first);
    await tester.pump(const Duration(milliseconds: 300));

    // Verify "What can we help you do?" goal screen appears with all 3 core options
    expect(find.text('What can we help you do?'), findsOneWidget);
    expect(find.text('Track my menstrual cycle'), findsOneWidget);
    expect(find.text('Get pregnant'), findsOneWidget);
    expect(find.text('Track my pregnancy'), findsOneWidget);

    // By default, tryingToConceive is false until user explicitly selects "Get pregnant"
    expect(bloom.tryingToConceive, isFalse);

    // Select "Get pregnant" and verify checkmark appears
    await tester.tap(find.text('Get pregnant'));
    await tester.pump();
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
  });
}
