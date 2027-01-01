import 'dart:async';

import 'package:bloom/services/ad_consent_gate.dart';
import 'package:bloom/services/ad_service.dart';
import 'package:bloom/widgets/ad_banner_widget.dart';
import 'package:bloom/widgets/ad_video_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  test(
    'concurrent startup waits for consent and initializes SDK once',
    () async {
      final consent = Completer<void>();
      final sdk = Completer<void>();
      var updates = 0;
      var starts = 0;
      final gate = AdConsentGate(
        collect: (_) {
          updates++;
          return consent.future;
        },
        canRequest: () async => true,
        initialize: () {
          starts++;
          return sdk.future;
        },
      );
      final startup = Future.wait([gate.init(), gate.init()]);
      expect(updates, 1);
      expect(starts, 0);
      consent.complete();
      await Future<void>.delayed(Duration.zero);
      expect(gate.ready.value, isFalse);
      sdk.complete();
      await startup;
      expect(gate.ready.value, isTrue);
      await gate.init();
      await gate.showOptions();
      expect(starts, 1);
      expect(updates, 2);
    },
  );

  for (final failure in ['form', 'check', 'denied', 'sdk']) {
    test('fail closed on $failure', () async {
      var starts = 0;
      final gate = AdConsentGate(
        collect: (_) async {
          if (failure == 'form') throw Exception();
        },
        canRequest: () async {
          if (failure == 'check') throw Exception();
          return failure != 'denied';
        },
        initialize: () async {
          starts++;
          throw Exception();
        },
      );
      await gate.init();
      expect(gate.ready.value, isFalse);
      expect(starts, failure == 'sdk' ? 1 : 0);
    });
  }

  test(
    'privacy changes invalidate outstanding ads before showing form',
    () async {
      var allowed = true;
      final gate = AdConsentGate(
        collect: (options) async {
          if (options) allowed = false;
        },
        canRequest: () async => allowed,
        initialize: () async {},
      );
      await gate.init();
      final revision = gate.revision;
      await gate.showOptions();
      expect(gate.ready.value, isFalse);
      expect(gate.revision, greaterThan(revision));
    },
  );

  testWidgets('banner waits for consent and visibility, ignores stale sizing', (
    tester,
  ) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final visibility = VisibilityDetectorController.instance;
    final interval = visibility.updateInterval;
    visibility.updateInterval = Duration.zero;
    final ready = AdService.instance.gate.ready as ValueNotifier<bool>;
    const channel = MethodChannel('plugins.flutter.io/google_mobile_ads');
    final messenger = tester.binding.defaultBinaryMessenger;
    final size = Completer<int>();
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return size.future;
    });
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      visibility.updateInterval = interval;
      ready.value = false;
    });
    final scroll = ScrollController();
    await tester.pumpWidget(
      MaterialApp(
        home: SingleChildScrollView(
          controller: scroll,
          child: const Column(
            children: [
              SizedBox(height: 900),
              AdBannerWidget(),
              SizedBox(height: 500),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    ready.value = true;
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
    ready.value = false;
    scroll.jumpTo(700);
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
    ready.value = true;
    await tester.pump();
    expect(calls, ['AdSize#getAnchoredAdaptiveBannerAdSize']);
    await tester.pumpWidget(const SizedBox());
    size.complete(50);
    await tester.pump();
    expect(calls, hasLength(1));
    scroll.dispose();
  });

  testWidgets(
    'Watch button cannot grant a reward or load without eligibility',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      var unlocked = false;
      final calls = <String>[];
      const channel = MethodChannel('plugins.flutter.io/google_mobile_ads');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AdVideoButtonWidget(
              title: 'Watch',
              onRewardUnlocked: () => unlocked = true,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Watch'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Video unavailable'), findsOneWidget);
      expect(unlocked, isFalse);
      expect(calls, isEmpty);
    },
  );
}
