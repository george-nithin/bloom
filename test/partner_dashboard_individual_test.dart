import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/partner/act_partner_dashboard.dart';
import 'package:bloom/models/partner_model.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Individual PartnerDashboardScreen shows partner info, Miss You & Hug, wishlist sharing, privacy controls, and disconnect (without Cycle Today or Tips)', (tester) async {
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
      const PartnerConnection(
        status: PartnerStatus.connected,
        partnerName: 'Arjun',
        partnerCode: 'ABC123',
        partnerData: PartnerData(
          name: 'Arjun',
          email: 'arjun@example.com',
          cyclePhase: 'Luteal',
          cycleDay: 20,
        ),
      ),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<BloomState>.value(value: bloom),
          ChangeNotifierProvider<PartnerState>.value(value: partnerState),
        ],
        child: const MaterialApp(
          home: PartnerDashboardScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    // 1. Connected partner identity & status
    expect(find.text('Partner Space'), findsOneWidget);
    expect(find.text('Connected & Synced'), findsOneWidget);
    expect(find.text('Arjun'), findsOneWidget);

    // 2. Quick Care Gestures (Miss You & Send a Hug)
    expect(find.text('Miss You'), findsOneWidget);
    expect(find.text('Send a Hug'), findsOneWidget);

    // 3. Cycle Today & Tips for the Day are removed
    expect(find.textContaining('Cycle Today'), findsNothing);
    expect(find.textContaining('Tips for'), findsNothing);

    // 4. Shared Wishlist & Saved Products section
    expect(find.text('Wishlist & Saved Products'), findsOneWidget);

    // 5. Inline sharing & sync controls
    final scroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('What You Share'), 300, scrollable: scroll);
    expect(find.text('What You Share'), findsOneWidget);
    expect(find.text('Cycle Phase & Predictions'), findsOneWidget);
    expect(find.text('Saved Products & Wishlist'), findsOneWidget);

    // 6. Disconnect option at bottom
    await tester.scrollUntilVisible(find.text('Disconnect from Arjun'), 300, scrollable: scroll);
    expect(find.text('Disconnect from Arjun'), findsOneWidget);
  });
}
