import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/home/act_shell.dart';
import 'package:bloom/features/profile/act_profile.dart';
import 'package:bloom/features/self_care/frag_self_care.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget wrapWithProviders(Widget child) {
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

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<BloomState>.value(value: bloomState),
        ChangeNotifierProvider<CycleState>.value(value: cycleState),
        ChangeNotifierProvider<YogaState>.value(value: yogaState),
        ChangeNotifierProvider<PregnancyState>.value(value: pregnancyState),
        ChangeNotifierProvider<PartnerState>.value(value: partnerState),
        ChangeNotifierProvider<JournalState>.value(value: journalState),
        ChangeNotifierProvider<AssessmentState>.value(value: assessmentState),
      ],
      child: MaterialApp(home: child),
    );
  }

  group('Bottom Navigation & Self-Care / Shop Restructure', () {
    testWidgets(
      'Bottom nav replaces Shop with Self Care and displays consolidated Self Care Hub',
      (tester) async {
        await tester.pumpWidget(wrapWithProviders(const ShellScreen()));
        await tester.pump(const Duration(milliseconds: 200));

        // Shop should no longer be in the bottom nav bar
        expect(find.text('Shop'), findsNothing);
        // Self Care tab button should be in the bottom nav bar
        final selfCareTab = find.byKey(const ValueKey('bloom_nav_self_care'));
        expect(selfCareTab, findsOneWidget);

        // Tap Self Care tab and verify active pill expands with label
        await tester.tap(selfCareTab);
        await tester.pump(const Duration(milliseconds: 250));
        expect(find.text('Self Care'), findsWidgets);

        expect(find.byType(SelfCareTab), findsOneWidget);
        expect(find.text('Wellness Hub'), findsOneWidget);
        expect(find.text('Daily Habits'), findsOneWidget);
        expect(find.text('Reminders'), findsOneWidget);
        expect(find.text('Hydration Tracker'), findsOneWidget);
        expect(find.text('Yoga & Flow'), findsOneWidget);
        expect(find.text('Guided Breathing'), findsOneWidget);
        expect(find.text('Mood Check-In'), findsOneWidget);
        expect(find.text('My Diary'), findsOneWidget);
        expect(find.text('Self-Assessments'), findsOneWidget);

        // Irregular Cycle, Event Analysis, and Health Assessments moved into Self Care
        final mainScrollable = find.byType(Scrollable).first;
        await tester.scrollUntilVisible(
          find.text('Irregular cycle?'),
          300,
          scrollable: mainScrollable,
        );
        expect(find.text('Irregular cycle?'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Event Analysis'),
          300,
          scrollable: mainScrollable,
        );
        expect(find.text('Event Analysis'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Health Assessments'),
          300,
          scrollable: mainScrollable,
        );
        expect(find.text('Health Assessments'), findsOneWidget);
      },
    );

    testWidgets('ProfileScreen exposes Bloom Shop and Log Out entry', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWithProviders(const ProfileScreen(isTab: true)),
      );
      await tester.pump(const Duration(milliseconds: 200));

      final shopFinder = find.text('Bloom Shop');
      await tester.scrollUntilVisible(shopFinder, 300);
      expect(shopFinder, findsOneWidget);

      final logoutFinder = find.text('Log Out');
      await tester.scrollUntilVisible(logoutFinder, 300);
      expect(logoutFinder, findsOneWidget);

      await tester.tap(logoutFinder);
      await tester.pumpAndSettle();
      expect(find.text('Log Out?'), findsOneWidget);
    });
  });
}
