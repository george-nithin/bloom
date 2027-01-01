import 'package:bloom/features/self_care/widgets/cycle_wellness_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/home/act_shell.dart';
import 'package:bloom/features/profile/act_profile.dart';
import 'package:bloom/features/self_care/frag_self_care.dart';
import 'package:bloom/services/ad_service.dart';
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
        expect(find.text('Wellness hub'), findsOneWidget);
        expect(find.text('Daily habits'), findsOneWidget);
        expect(find.text('Reminders'), findsOneWidget);
        expect(find.text('Hydration'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('self_care_toolkit_4_icons')),
          findsOneWidget,
        );
        expect(find.text('Breathing'), findsOneWidget);
        expect(find.text('Alerts'), findsOneWidget);
        expect(find.text('My diary'), findsOneWidget);
        expect(find.text('Assessments'), findsOneWidget);

        // Irregular Cycle, Event Analysis, and Health Assessments moved into Self Care
        final mainScrollable = find
            .descendant(
              of: find.byType(SelfCareTab),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Scrollable &&
                    widget.axisDirection == AxisDirection.down,
              ),
            )
            .first;
        await tester.scrollUntilVisible(
          find.byType(IrregularCycleCard),
          300,
          scrollable: mainScrollable,
        );
        expect(find.byType(IrregularCycleCard), findsOneWidget);
        await tester.scrollUntilVisible(
          find.byType(EventAnalysisCard),
          300,
          scrollable: mainScrollable,
        );
        expect(find.byType(EventAnalysisCard), findsOneWidget);
        await tester.scrollUntilVisible(
          find.byType(HealthAssessmentsSection),
          300,
          scrollable: mainScrollable,
        );
        expect(find.byType(HealthAssessmentsSection), findsOneWidget);

        await tester.tap(find.text('Daily habits'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(find.text('Daily trackers'), findsOneWidget);
        expect(find.text('My routines'), findsOneWidget);
        expect(find.text('Add routine'), findsOneWidget);

        await tester.tap(find.text('Reminders'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(find.text("Today's agenda"), findsOneWidget);
        expect(find.text('Add new'), findsOneWidget);

        await tester.tap(find.text('Wellness hub'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(
          find.byKey(const ValueKey('self_care_toolkit_4_icons')),
          findsOneWidget,
        );
      },
    );

    testWidgets('Profile shows ad privacy options only when UMP requires them', (
      tester,
    ) async {
      final required = AdService.instance.privacyRequired;
      addTearDown(() => required.value = false);
      await tester.pumpWidget(
        wrapWithProviders(const ProfileScreen(isTab: true)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.scrollUntilVisible(
        find.text('Privacy Policy'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      final options = find.text('Ad privacy options');
      expect(options, findsNothing);
      required.value = true;
      await tester.pumpAndSettle();
      expect(options, findsOneWidget);
      required.value = false;
      await tester.pumpAndSettle();
      expect(options, findsNothing);
    });

    testWidgets('ProfileScreen exposes Woma Shop and Log Out entry', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWithProviders(const ProfileScreen(isTab: true)),
      );
      await tester.pump(const Duration(milliseconds: 200));

      final profileScrollable = find
          .descendant(
            of: find.byType(ProfileScreen),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Scrollable &&
                  widget.axisDirection == AxisDirection.down,
            ),
          )
          .first;

      expect(profileScrollable, findsOneWidget);

      final shopFinder = find.text('Woma Shop');
      await tester.scrollUntilVisible(
        shopFinder,
        300,
        scrollable: profileScrollable,
      );
      expect(shopFinder, findsOneWidget);

      final logoutFinder = find.text('Log Out');
      await tester.scrollUntilVisible(
        logoutFinder,
        300,
        scrollable: profileScrollable,
      );
      expect(logoutFinder, findsOneWidget);

      await tester.tap(logoutFinder);
      await tester.pumpAndSettle();
      expect(find.text('Log Out?'), findsOneWidget);
    });
  });
}
