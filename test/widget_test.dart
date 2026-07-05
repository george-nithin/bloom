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

    // Verify that the splash screen shows the title "Bloom".
    expect(find.text('Bloom'), findsOneWidget);
    expect(find.text('YOUR CYCLE BESTIE'), findsOneWidget);

    // Unmount the widget tree to dispose the AnimationController
    await tester.pumpWidget(const SizedBox());
    // Pump frames to complete any remaining microtasks/futures
    await tester.pump(const Duration(milliseconds: 2000));
  });
}
