import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/partner/screens/partner_cycle_timeline.dart';
import 'package:bloom/features/partner/screens/partner_home_dashboard.dart';
import 'package:bloom/models/partner_model.dart';
import 'package:bloom/models/partner_quiz_model.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget wrapHome(PartnerData data) {
    SharedPreferences.setMockInitialValues({});
    final bloom = BloomState();
    final partnerState = PartnerState();
    bloom.attachControllers(
      yoga: YogaState(),
      cycle: CycleState(),
      pregnancy: PregnancyState(),
      partner: partnerState,
      journal: JournalState(),
      assessment: AssessmentState(),
    );
    partnerState.setPartnerConnection(
      PartnerConnection(
        status: PartnerStatus.connected,
        partnerName: 'Maya',
        partnerCode: 'XYZ789',
        partnerData: data,
      ),
    );
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<BloomState>.value(value: bloom),
        ChangeNotifierProvider<PartnerState>.value(value: partnerState),
      ],
      child: const MaterialApp(home: PartnerHomeDashboard()),
    );
  }

  group('Partner Home Redesign & Daily Quiz Rotation', () {
    test('dailyQuizForDate returns same question for same day and rotates across days', () {
      final d1 = DateTime(2026, 12, 2);
      final d1Later = DateTime(2026, 12, 2, 22, 30);
      final d2 = DateTime(2026, 12, 3);
      final d3 = DateTime(2026, 12, 4);

      expect(dailyQuizForDate(d1).id, equals(dailyQuizForDate(d1Later).id));
      final ids = {
        dailyQuizForDate(d1).id,
        dailyQuizForDate(d2).id,
        dailyQuizForDate(d3).id,
      };
      expect(ids.length, greaterThanOrEqualTo(2));
    });

    testWidgets('PartnerHomeDashboard shows menstrual cycle data without Day section', (tester) async {
      await tester.pumpWidget(
        wrapHome(
          const PartnerData(
            name: 'Maya',
            cyclePhase: 'Luteal',
            cycleDay: 21,
            nextPeriodDate: 'Dec 10',
            pregnancyChance: 0.15,
            isPregnant: false,
            moment: 'Calm',
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Luteal Phase'), findsWidgets);
      expect(find.text('Day 21'), findsNothing);
      expect(find.byKey(const ValueKey('partner_sub_hero_tracker_card')), findsOneWidget);
      expect(find.byKey(const ValueKey('partner_mood_streak_widget')), findsOneWidget);
      expect(find.text("Maya's mood today"), findsOneWidget);
      expect(find.text('DAILY COUPLE QUIZ'), findsOneWidget);
      expect(find.text('Miss You'), findsOneWidget);
      expect(find.text('Send a Hug'), findsOneWidget);
    });

    testWidgets('PartnerMoodStreakWidget shows today mood and switches to yesterday when tapped', (tester) async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      String fmt(DateTime d) =>
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

      await tester.pumpWidget(
        wrapHome(
          PartnerData(
            name: 'Maya',
            cyclePhase: 'Follicular',
            cycleDay: 9,
            isPregnant: false,
            moment: 'Happy',
            recentMoods: {
              fmt(today): 'Happy',
              fmt(yesterday): 'Calm',
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Happy'), findsWidgets);
      expect(find.text("Maya's mood today"), findsOneWidget);

      // If today is not Monday (weekday > 1), yesterday is in the same M..S strip
      if (today.weekday > 1) {
        final yesterdayIndex = today.weekday - 2;
        final yesterdayBtn = find.byKey(ValueKey('partner_mood_day_$yesterdayIndex'));
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -450));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(yesterdayBtn);
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.text('Calm'), findsWidgets);
        expect(find.text("Maya's mood yesterday"), findsOneWidget);
      }
    });

    testWidgets('PartnerHomeDashboard shows pregnancy data when partner is pregnant', (tester) async {
      await tester.pumpWidget(
        wrapHome(
          const PartnerData(
            name: 'Maya',
            cyclePhase: 'Pregnancy',
            cycleDay: 1,
            isPregnant: true,
            pregnancyWeek: 18,
            pregnancyDueDate: 'May 12',
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Week 18 of Pregnancy'), findsOneWidget);
      expect(find.textContaining('2nd Trimester'), findsOneWidget);
      expect(find.text('Partner Pregnancy Care Tip'), findsOneWidget);
    });

    test('computePregnancyMetrics derives accurate week and due date from pregnancy_start_date', () {
      final lmp = DateTime(2026, 8, 1);
      final now = DateTime(2026, 12, 2); // 123 days elapsed => week 18
      final res = PartnerState.computePregnancyMetrics(lmp, now: now);
      expect(res.week, 18);
      expect(res.dueDateLabel, 'May 8, 2027');
    });

    test('computeMenstrualMetrics derives accurate phase and next period date from cycle prefs', () {
      final now = DateTime(2026, 12, 2);
      final lastPeriod = DateTime(2026, 11, 20); // Day 13 of 28-day cycle => Ovulation
      final res = PartnerState.computeMenstrualMetrics(
        lastPeriodStart: lastPeriod,
        cycleLength: 28,
        periodLength: 5,
        now: now,
      );
      expect(res.cycleDay, 13);
      expect(res.phase, 'Ovulation');
      expect(res.pregnancyChance, greaterThan(0.7));
      expect(res.nextPeriodDate, '2026-12-18');
    });

    testWidgets('PartnerCycleTimeline displays clean phase calendar and selected-day insight without gifting', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final bloom = BloomState();
      final partnerState = PartnerState();
      bloom.attachControllers(
        yoga: YogaState(),
        cycle: CycleState(),
        pregnancy: PregnancyState(),
        partner: partnerState,
        journal: JournalState(),
        assessment: AssessmentState(),
      );
      partnerState.setPartnerConnection(
        PartnerConnection(
          status: PartnerStatus.connected,
          partnerName: 'Maya',
          partnerCode: 'XYZ789',
          partnerData: const PartnerData(
            name: 'Maya',
            cyclePhase: 'Period',
            cycleDay: 2,
            cycleLength: 28,
            isPregnant: false,
          ),
        ),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<BloomState>.value(value: bloom),
            ChangeNotifierProvider<PartnerState>.value(value: partnerState),
          ],
          child: const MaterialApp(home: PartnerCycleTimeline()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byKey(const ValueKey('partner_monthly_calendar_card')), findsOneWidget);
      expect(find.byKey(const ValueKey('partner_selected_day_detail_card')), findsOneWidget);
      expect(find.text("Maya's Calendar"), findsOneWidget);
      expect(find.text('Period'), findsOneWidget);
      expect(find.text('Follicular'), findsOneWidget);
      expect(find.text('Ovulation'), findsOneWidget);
      expect(find.text('Luteal'), findsOneWidget);
      expect(find.text('Menstrual Phase'), findsOneWidget);
      // Confirm gifting is NOT shown inside the calendar section
      expect(find.byIcon(Icons.card_giftcard_rounded), findsNothing);
      expect(find.textContaining('chocolate'), findsNothing);
    });
  });
}
