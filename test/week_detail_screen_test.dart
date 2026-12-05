import 'package:bloom/features/pregnancy/act_week_detail.dart';
import 'package:bloom/models/pregnancy_week_detail.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeWeekBloomState extends BloomState {
  final PregnancyWeekDetail mockDetail;
  _FakeWeekBloomState(this.mockDetail);

  @override
  bool get isAdult => true;

  @override
  Future<PregnancyWeekDetail?> fetchWeekDetail(int week) async {
    return PregnancyWeekDetail(
      id: 'week_$week',
      weekNumber: week,
      overview: mockDetail.overview,
      fruitSizeName: mockDetail.fruitSizeName,
      babyLengthCm: mockDetail.babyLengthCm,
      babyWeightG: mockDetail.babyWeightG,
      babyDevelopment: mockDetail.babyDevelopment,
      mothersBody: mockDetail.mothersBody,
      symptoms: mockDetail.symptoms,
      mentalHealth: mockDetail.mentalHealth,
      partnerTips: mockDetail.partnerTips,
      specialConditions: mockDetail.specialConditions,
      sexAndIntimacy: mockDetail.sexAndIntimacy,
      nutrition: mockDetail.nutrition,
      exercise: mockDetail.exercise,
      sleep: mockDetail.sleep,
      lifestyle: mockDetail.lifestyle,
      checklist: mockDetail.checklist,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final sampleDetail = PregnancyWeekDetail(
    id: 'week_16',
    weekNumber: 16,
    overview: 'Your baby can now make facial expressions and hear your voice.',
    fruitSizeName: 'Avocado',
    babyLengthCm: 11.6,
    babyWeightG: 100,
    babyDevelopment:
        'Tiny muscles in the face are flexing.\nBones are hardening steadily.',
    mothersBody:
        'Your bump may start showing more clearly as your uterus rises.',
    symptoms: ['Glowing skin', 'Mild backache', 'Fatigue', 'Cravings'],
    mentalHealth: 'Practice slow breathing.\nShare how you feel each evening.',
    partnerTips: '• Offer a gentle foot massage.\n• Plan a relaxing evening walk.',
    specialConditions: 'Anemia: Ask your provider about iron levels.',
    sexAndIntimacy: 'Intimacy is generally safe during a healthy pregnancy.',
    nutrition: 'Focus on iron-rich leafy greens and hydration.',
    exercise: 'Gentle prenatal yoga and brisk daily walks.',
    sleep: 'Try sleeping on your left side with a pillow between your knees.',
    lifestyle: 'Take short breaks during work.\nWear breathable cotton layers.',
    checklist: ['Schedule mid-pregnancy anatomy scan', 'Hydrate 2.5L daily'],
  );

  testWidgets('WeekDetailScreen renders modern Bento hero, tabs, and stepper',
      (tester) async {
    final state = _FakeWeekBloomState(sampleDetail);

    await tester.pumpWidget(
      ChangeNotifierProvider<BloomState>.value(
        value: state,
        child: const MaterialApp(
          home: WeekDetailScreen(week: 16),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Week 16'), findsWidgets);
    expect(
      find.byKey(const ValueKey('week_development_curve_card')),
      findsOneWidget,
    );
    expect(find.text('Week 16 of 40'), findsOneWidget);
    expect(find.text('Size of a Avocado'), findsNothing);

    // Scroll to Baby Overview below Week Development
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('bento_tile_growth')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const ValueKey('baby_hero_overview')), findsOneWidget);
    expect(find.byKey(const ValueKey('bento_tile_size')), findsOneWidget);
    expect(find.byKey(const ValueKey('bento_tile_growth')), findsOneWidget);
    expect(find.byKey(const ValueKey('bento_tile_insight')), findsOneWidget);

    // Open Growth Bento bottom sheet
    await tester.ensureVisible(find.byKey(const ValueKey('bento_tile_growth')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bento_tile_growth')));
    await tester.pumpAndSettle();
    expect(find.text('Estimated Length & Weight'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    // Switch to Mom tab and verify all upgraded sections
    await tester.tap(find.byKey(const ValueKey('week_detail_tab_mom')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('mothers_body_bump_hero')), findsOneWidget);
    expect(find.text('How your body is adapting'), findsOneWidget);
    expect(find.byKey(const ValueKey('mom_bump_week_16')), findsOneWidget);
    expect(find.text('Common Symptoms'), findsOneWidget);

    final momScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Mood Analysis'),
      250,
      scrollable: momScroll,
    );
    expect(find.text('Mood Analysis'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('mom_guides_2x2_grid')),
      250,
      scrollable: momScroll,
    );
    expect(find.byKey(const ValueKey('mom_guides_2x2_grid')), findsOneWidget);
    expect(find.byKey(const ValueKey('mental_health_chat_card')), findsOneWidget);
    expect(find.byKey(const ValueKey('partner_tips_chat_card')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('special_conditions_chat_card')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('lifestyle_chat_card')), findsOneWidget);

    // Open Partner Tips chat-reveal screen and verify sequential chat bubbles
    await tester.ensureVisible(
      find.byKey(const ValueKey('partner_tips_chat_card')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('partner_tips_chat_card')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byKey(const ValueKey('bloom_guidance_chat_screen')), findsOneWidget);
    expect(find.byKey(const ValueKey('chat_bubble_0')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byKey(const ValueKey('chat_bubble_1')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('guidance_chat_close')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('sex_intimacy_summary_card')),
      250,
      scrollable: momScroll,
    );
    expect(find.text('Sex & Intimacy'), findsOneWidget);
    expect(find.text('Most Comfortable'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('intimacy_stage_3')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('intimacy_stage_3')));
    await tester.pumpAndSettle();
    expect(find.text('Avoid If Advised'), findsOneWidget);

    // Switch to Wellness tab and verify Daily Target Nutrition Guide + Tips
    await tester.tap(find.byKey(const ValueKey('week_detail_tab_wellness')));
    await tester.pumpAndSettle();
    expect(find.text('Daily Target kcal'), findsOneWidget);
    expect(find.text('Water Goal'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Nutrition Tips'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Nutrition Tips'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('sleep_timings_card')),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const ValueKey('sleep_timings_card')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('sleep_toggle_24h')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sleep_toggle_24h')));
    await tester.pumpAndSettle();
    expect(find.text('Switch to 12h'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('sleep_update_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('sleep_update_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Saved for today'), findsOneWidget);
    expect(find.byKey(const ValueKey('lifestyle_chat_card')), findsNothing);

    // Verify Plan tab is hidden
    expect(find.byKey(const ValueKey('week_detail_tab_plan')), findsNothing);

    // Step to Week 17
    await tester.tap(find.byKey(const ValueKey('next_week_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Week 17'), findsWidgets);
  });
}
