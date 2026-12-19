import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/self_care/frag_self_care.dart';
import 'package:bloom/models/wellness_profile.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  BloomState createBoundState() {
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
    return bloomState;
  }

  Widget wrapSelfCare(BloomState bloomState) {
    final cycleState = CycleState();
    final yogaState = YogaState();
    final pregnancyState = PregnancyState();
    final partnerState = PartnerState();
    final journalState = JournalState();
    final assessmentState = AssessmentState();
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
      child: const MaterialApp(home: Scaffold(body: SelfCareTab())),
    );
  }

  group('WellnessProfile & Insight Engine', () {
    test('JSON round-trip preserves all fields accurately', () {
      const original = WellnessProfile(
        relevantPredictions: ['Most fertile days', 'Food tips for your cycle'],
        breastExams: ['Breast self-examination'],
        medications: ['Antihistamines'],
        ttcDuration: '6–12 months',
        idealConceiveMonth: 'January 2027 (Delivery: October 2027)',
        sleepQuality: 'Worse before my period',
        periodSymptomProfile: ['Strong cramps or backache'],
        activityPreference: 'Yoga & gentle stretching',
        nutritionFocus: ['Iron & energy foods'],
        skippedTopics: [WellnessTopicId.nutritionFocus],
        updatedAt: '2026-12-02T10:00:00.000Z',
      );

      final restored = WellnessProfile.fromJson(original.toJson());
      expect(restored.relevantPredictions, original.relevantPredictions);
      expect(restored.breastExams, original.breastExams);
      expect(restored.medications, original.medications);
      expect(restored.ttcDuration, original.ttcDuration);
      expect(restored.idealConceiveMonth, original.idealConceiveMonth);
      expect(restored.sleepQuality, original.sleepQuality);
      expect(restored.periodSymptomProfile, original.periodSymptomProfile);
      expect(restored.activityPreference, original.activityPreference);
      expect(restored.nutritionFocus, original.nutritionFocus);
      expect(restored.skippedTopics, original.skippedTopics);
    });

    test('TTC topics and insights are strictly gated to tryingToConceive', () {
      final standardTopics = WellnessInsightEngine.visibleTopics(
        isPregnant: false,
        tryingToConceive: false,
      );
      expect(
        standardTopics.any((t) => t.id == WellnessTopicId.ttcDuration),
        isFalse,
      );
      expect(
        standardTopics.any((t) => t.id == WellnessTopicId.idealConceiveMonth),
        isFalse,
      );

      final ttcTopics = WellnessInsightEngine.visibleTopics(
        isPregnant: false,
        tryingToConceive: true,
      );
      expect(ttcTopics.any((t) => t.id == WellnessTopicId.ttcDuration), isTrue);
      expect(
        ttcTopics.any((t) => t.id == WellnessTopicId.idealConceiveMonth),
        isTrue,
      );

      // Verify dynamic ideal conceive month computes +9 month delivery dates
      final monthTopic = ttcTopics.firstWhere(
        (t) => t.id == WellnessTopicId.idealConceiveMonth,
      );
      final options = monthTopic.buildOptions(now: DateTime(2026, 11, 15));
      expect(options.length, 6);
      expect(options.first.label, 'December 2026');
      expect(options.first.subtitle, 'Delivery: September 2027');

      // TTC insights are omitted when tryingToConceive is false
      const profileWithTtc = WellnessProfile(
        ttcDuration: '6–12 months',
        idealConceiveMonth: 'December 2026 (Delivery: September 2027)',
      );
      final hiddenInsights = WellnessInsightEngine.generateInsights(
        profileWithTtc,
        isPregnant: false,
        tryingToConceive: false,
      );
      expect(hiddenInsights, isEmpty);

      final shownInsights = WellnessInsightEngine.generateInsights(
        profileWithTtc,
        isPregnant: false,
        tryingToConceive: true,
      );
      expect(shownInsights.length, 2);
    });

    test(
      'BloomState persists WellnessProfile in SharedPreferences and clears on signOut',
      () async {
        SharedPreferences.setMockInitialValues({});
        final state1 = createBoundState();
        await Future<void>.delayed(const Duration(milliseconds: 50));

        await state1.saveWellnessTopicAnswer(WellnessTopicId.breastExams, [
          'Breast self-examination',
        ]);
        await state1.saveWellnessTopicAnswer(WellnessTopicId.medications, [
          'Antihistamines',
        ]);

        // Reload fresh BloomState from persisted SharedPreferences
        final state2 = createBoundState();
        await Future<void>.delayed(const Duration(milliseconds: 100));

        expect(state2.wellnessProfile.breastExams, ['Breast self-examination']);
        expect(state2.wellnessProfile.medications, ['Antihistamines']);

        await state2.signOut();
        expect(state2.wellnessProfile.isEmpty, isTrue);
      },
    );
  });

  group('SelfCareTab Progressive Check-In UI', () {
    testWidgets(
      'Shows only 1 non-overwhelming prompt at a time, plays analyzing loader, saves & shows personalized insights',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final bloomState = BloomState();

        await tester.pumpWidget(wrapSelfCare(bloomState));
        await tester.pump(const Duration(milliseconds: 200));

        // Only the first topic prompt is surfaced — NOT all questions at once
        expect(
          find.text('Choose the predictions that are most relevant to you'),
          findsOneWidget,
        );
        expect(
          find.text('What breast examinations have you had?'),
          findsNothing,
        );

        // Tap Answer to open the single-question sheet
        await tester.tap(find.text('Answer in 10 sec'));
        await tester.pumpAndSettle();

        // Select options in the sheet
        await tester.tap(find.text('Most fertile days'));
        await tester.pump();
        await tester.tap(find.text('Less fertile days'));
        await tester.pump();

        // Save & Personalize
        await tester.tap(find.text('Save & personalize'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Embedded analyzing card is displayed before revealing insights
        expect(
          find.byKey(const ValueKey('wellness_analyzing_card')),
          findsOneWidget,
        );
        expect(
          find.text('Personalizing insights for predictions...'),
          findsOneWidget,
        );

        // Finish analyzing transition & route pop
        await tester.pump(const Duration(milliseconds: 800));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));

        // Personalized insight + Saved profile strip now appear inside Self Care
        expect(find.text('Personalized for you'), findsOneWidget);
        expect(find.text('Your wellness profile'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('wellness_analyzing_card')),
          findsNothing,
        );
        expect(find.text('Self Care tuned to your priorities'), findsOneWidget);

        // Next single progressive topic is surfaced cleanly
        expect(
          find.text('What breast examinations have you had?'),
          findsOneWidget,
        );

        // Skipping advances to the next topic without nagging
        await tester.tap(find.text('Skip for now'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.text('What medications are you currently taking?'),
          findsOneWidget,
        );
      },
    );
  });
}
