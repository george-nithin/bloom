import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/profile/act_profile.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:bloom/widgets/bloom_avatar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ProfileScreen opens Bloom avatar picker and persists selected avatar', (tester) async {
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
        child: const MaterialApp(
          home: ProfileScreen(isTab: true),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(kBloomAvatars.length, 12);
    expect(find.byKey(const ValueKey('profile_avatar_picker_trigger')), findsOneWidget);

    // Open avatar picker sheet
    await tester.tap(find.byKey(const ValueKey('profile_avatar_picker_trigger')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('bloom_avatar_picker_sheet')), findsOneWidget);
    expect(find.text('Choose your avatar'), findsOneWidget);

    // Select Petal avatar and confirm
    await tester.tap(find.byKey(const ValueKey('bloom_avatar_option_bloom_petal')));
    await tester.pump();
    await tester.tap(find.text('Select avatar'));
    await tester.pumpAndSettle();

    expect(bloomState.avatarId, 'bloom_petal');
  });
}
