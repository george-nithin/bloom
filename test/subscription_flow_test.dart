import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/subscription/act_subscription_plans.dart';
import 'package:bloom/models/subscription_plan.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/assessment_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BloomState bloomState;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    bloomState = BloomState();
    bloomState.attachControllers(
      yoga: YogaState(),
      cycle: CycleState(),
      pregnancy: PregnancyState(),
      partner: PartnerState(),
      journal: JournalState(),
      assessment: AssessmentState(),
    );
  });

  Widget buildTestableWidget(Widget child) {
    return ChangeNotifierProvider<BloomState>.value(
      value: bloomState,
      child: MaterialApp(
        home: Scaffold(body: child),
      ),
    );
  }

  group('Simplified Subscription Screen & Manage Flow', () {
    testWidgets('Displays single screen with Unlock Your Bloom Experience header', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const SubscriptionPlansScreen()));
      await tester.pumpAndSettle();

      // Verify Header
      expect(find.text('Unlock Your Bloom Experience'), findsOneWidget);
      expect(find.text('Discover more ways to understand and support your health.'), findsOneWidget);
      expect(find.text('BLOOM MEMBERSHIP'), findsOneWidget);

      // Verify Free and Premium Sections
      expect(find.text('FREE'), findsOneWidget);
      expect(find.text('PREMIUM'), findsOneWidget);

      // Verify features
      expect(find.text('Advanced cycle predictions and insights'), findsOneWidget);
      expect(find.text('Period tracking and calendar'), findsOneWidget);

      // Verify pricing selector
      final monthlyPrice = BloomPlans.premium.monthlyPriceINR;
      final yearlyPrice = BloomPlans.premium.yearlyPriceINR;
      expect(find.text('₹$monthlyPrice'), findsWidgets);
      expect(find.text('₹$yearlyPrice/yr billed yearly'), findsOneWidget);
      expect(find.text('Save 25%'), findsWidgets);
    });

    testWidgets('Tapping a locked premium feature opens reusable PremiumFeatureBottomSheet without page navigation', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const SubscriptionPlansScreen()));
      await tester.pumpAndSettle();

      // Tap on 'Advanced cycle predictions and insights'
      final featureFinder = find.text('Advanced cycle predictions and insights');
      expect(featureFinder, findsOneWidget);
      await tester.tap(featureFinder);
      await tester.pumpAndSettle();

      // Verify BottomSheet popped up over the screen
      expect(find.byType(PremiumFeatureBottomSheet), findsOneWidget);

      // Verify feature details inside pop-up
      expect(find.text('PREMIUM FEATURE'), findsOneWidget);
      expect(find.text('Premium benefits:'), findsOneWidget);
      expect(find.text('Multi-factor weighted cycle predictions with recency bias'), findsOneWidget);

      // Verify upgrade CTA inside pop-up
      expect(find.textContaining('Upgrade Now'), findsOneWidget);
    });

    testWidgets('Tapping Upgrade Now in bottom sheet opens RazorpayCheckoutSheet', (tester) async {
      expect(bloomState.isPremium, isFalse);

      await tester.pumpWidget(buildTestableWidget(
        const PremiumFeatureBottomSheet(feature: null),
      ));
      await tester.pumpAndSettle();

      final yearlyPrice = BloomPlans.premium.yearlyPriceINR;
      final upgradeBtn = find.text('Upgrade Now — ₹$yearlyPrice/yr');
      expect(upgradeBtn, findsOneWidget);

      await tester.tap(upgradeBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Checkout Summary'), findsOneWidget);
      expect(find.text('Pay ₹$yearlyPrice with Razorpay'), findsOneWidget);
    });

    testWidgets('Subscribed user sees active subscription on the same page with Cancel option', (tester) async {
      // Set user as premium
      await bloomState.purchasePlan(BloomPlanTier.premium, isYearly: true);
      expect(bloomState.isPremium, isTrue);

      await tester.pumpWidget(buildTestableWidget(const SubscriptionPlansScreen()));
      await tester.pumpAndSettle();

      // Verifies active card shown right on the page
      expect(find.text('Bloom Premium Active ✨'), findsOneWidget);
      expect(find.text('Yearly Plan • Billed annually'), findsOneWidget);
      expect(find.text('Cancel Subscription'), findsOneWidget);

      // Tap Cancel Subscription
      await tester.tap(find.text('Cancel Subscription'));
      await tester.pumpAndSettle();

      // Confirmation dialog pops up
      expect(find.text('Cancel Subscription?'), findsOneWidget);
      expect(find.text('Keep Subscription'), findsOneWidget);

      // Tap confirm cancel
      final confirmBtn = find.widgetWithText(ElevatedButton, 'Cancel Subscription');
      expect(confirmBtn, findsOneWidget);
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      // State is now cancelled but retains Premium access until end of billing period
      expect(bloomState.isPremium, isTrue);
      expect(bloomState.activeSubscription?.isCancelled, isTrue);
      expect(find.text('Bloom Premium (Cancelled)'), findsOneWidget);
      expect(find.text('Cancel Subscription'), findsNothing);
    });

    testWidgets('ManageSubscriptionBottomSheet allows cancellation via pop-up without extra page', (tester) async {
      await bloomState.purchasePlan(BloomPlanTier.premium, isYearly: false);
      expect(bloomState.isPremium, isTrue);

      await tester.pumpWidget(buildTestableWidget(const ManageSubscriptionBottomSheet()));
      await tester.pumpAndSettle();

      expect(find.text('Manage Subscription'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Monthly Membership'), findsOneWidget);

      // Tap cancel
      await tester.tap(find.text('Cancel Subscription'));
      await tester.pumpAndSettle();

      // Confirm dialog
      final confirmBtn = find.widgetWithText(ElevatedButton, 'Cancel Subscription');
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      expect(bloomState.isPremium, isTrue);
      expect(bloomState.activeSubscription?.isCancelled, isTrue);
    });
  });
}
