import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('BloomApp splash screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BloomApp());

    // Verify that the splash screen renders with the tagline.
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Your Cycle Bestie'), findsOneWidget);

    // Unmount the widget tree to dispose the AnimationController
    await tester.pumpWidget(const SizedBox());
    // Pump frames to complete any remaining microtasks/futures
    await tester.pump(const Duration(milliseconds: 2000));
  });
}
