import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:bloom/features/auth/act_onboarding.dart';
import 'package:bloom/state/bloom_state.dart';

void main() {
  testWidgets('OnboardingScreen test', (WidgetTester tester) async {
    final state = BloomState();
    await tester.pumpWidget(MaterialApp(home: OnboardingScreen(state: state)));
    await tester.pumpAndSettle();
    
    // Tap continue
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    
    // Tap continue again
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    
    // Tap continue again
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
  });
}
