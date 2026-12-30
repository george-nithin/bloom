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

    // Verify that the splash screen renders cleanly.
    expect(find.byType(SplashScreen), findsOneWidget);

    // Advance past kMinSplashDuration (2600ms) so no pending timers remain.
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pumpWidget(const SizedBox());
  });
}
