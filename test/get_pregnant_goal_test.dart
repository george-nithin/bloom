import 'package:bloom/features/profile/act_profile.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrapProfile(BloomState state, PartnerState partnerState) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<BloomState>.value(value: state),
        ChangeNotifierProvider<PartnerState>.value(value: partnerState),
      ],
      child: const MaterialApp(home: ProfileScreen()),
    );
  }

  testWidgets(
      'Choosing Get pregnant from Profile enables it while keeping Track cycle active (both shown)',
      (tester) async {
    final state = BloomState();
    final partnerState = PartnerState();

    await tester.pumpWidget(wrapProfile(state, partnerState));
    await tester.pump(const Duration(milliseconds: 300));

    final gridFinder = find.byKey(const ValueKey('profile_goals_2x2_grid'));
    await tester.scrollUntilVisible(
      gridFinder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Initially in Track cycle phase: only Track cycle is selected (1 checkmark)
    expect(state.tryingToConceive, isFalse);
    expect(
      find.descendant(
        of: gridFinder,
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsOneWidget,
    );

    // Tap "Get pregnant" in Profile
    await tester.tap(find.text('Get pregnant'));
    await tester.pumpAndSettle();

    // Now tryingToConceive is true AND BOTH "Track cycle" and "Get pregnant" are selected!
    expect(state.tryingToConceive, isTrue);
    expect(
      find.descendant(
        of: gridFinder,
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsNWidgets(2),
    );

    // Tapping "Get pregnant" again toggles it off, keeping Track cycle active
    await tester.tap(find.text('Get pregnant'));
    await tester.pumpAndSettle();
    expect(state.tryingToConceive, isFalse);
    expect(
      find.descendant(
        of: gridFinder,
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'When Get pregnant was chosen in Onboarding, Profile shows BOTH Track cycle and Get pregnant selected',
      (tester) async {
    final state = BloomState();
    state.setTryingToConceive(true);
    final partnerState = PartnerState();

    await tester.pumpWidget(wrapProfile(state, partnerState));
    await tester.pump(const Duration(milliseconds: 300));

    final gridFinder = find.byKey(const ValueKey('profile_goals_2x2_grid'));
    await tester.scrollUntilVisible(
      gridFinder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(state.tryingToConceive, isTrue);
    expect(
      find.descendant(
        of: gridFinder,
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsNWidgets(2),
    );
  });
}
