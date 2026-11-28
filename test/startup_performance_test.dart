import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/main.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Startup Performance Audit & Regression Tests', () {
    test('Cold start (empty cache, offline) reaches initialized in under 500ms', () async {
      SharedPreferences.setMockInitialValues({});
      final sw = Stopwatch()..start();

      final bloomState = BloomState();
      bloomState.attachControllers(
        yoga: YogaState(),
        cycle: CycleState(),
        pregnancy: PregnancyState(),
        partner: PartnerState(),
        journal: JournalState(),
        assessment: AssessmentState(),
      );

      while (!bloomState.initialized && sw.elapsedMilliseconds < 1000) {
        await Future.delayed(const Duration(milliseconds: 5));
      }
      sw.stop();

      // ignore: avoid_print
      print('[Benchmark] Cold start (empty cache) initialized in ${sw.elapsedMilliseconds}ms');
      expect(bloomState.initialized, isTrue);
      expect(sw.elapsedMilliseconds, lessThan(500));
      bloomState.dispose();
    });

    test('Warm start (populated cache with cycles & logs) reaches initialized in under 500ms', () async {
      final cachedData = {
        'userId': 'user-1',
        'name': 'Priya',
        'hasCompletedOnboarding': true,
        'cyLen': 28,
        'pLen': 5,
        'cycles': List.generate(
          12,
          (i) => {
            'id': 'c$i',
            'startDate': '2026-${((i % 12) + 1).toString().padLeft(2, '0')}-01',
            'endDate': '2026-${((i % 12) + 1).toString().padLeft(2, '0')}-05',
            'periodLength': 5,
            'cycleLength': 28,
            'createdAt': '2026-01-01T00:00:00.000Z',
          },
        ),
        'dailyLogs': {
          for (int i = 1; i <= 30; i++)
            '2026-10-${i.toString().padLeft(2, '0')}': {
              'date': '2026-10-${i.toString().padLeft(2, '0')}',
              'isPeriodDay': i <= 5,
              'symptoms': ['Cramps'],
              'createdAt': '2026-10-01T00:00:00.000Z',
              'updatedAt': '2026-10-01T00:00:00.000Z',
            },
        },
      };
      SharedPreferences.setMockInitialValues({
        'bloom_v2': jsonEncode(cachedData),
        'onboarding_completed_device': true,
      });

      final sw = Stopwatch()..start();
      final cycleState = CycleState();
      final bloomState = BloomState();
      bloomState.attachControllers(
        yoga: YogaState(),
        cycle: cycleState,
        pregnancy: PregnancyState(),
        partner: PartnerState(),
        journal: JournalState(),
        assessment: AssessmentState(),
      );

      while (!bloomState.initialized && sw.elapsedMilliseconds < 1000) {
        await Future.delayed(const Duration(milliseconds: 5));
      }
      sw.stop();

      // ignore: avoid_print
      print('[Benchmark] Warm start (12 cycles, 30 logs) initialized in ${sw.elapsedMilliseconds}ms');
      expect(bloomState.initialized, isTrue);
      expect(bloomState.hasCompletedOnboarding, isTrue);
      expect(bloomState.cycles.length, 12);
      expect(sw.elapsedMilliseconds, lessThan(500));
      bloomState.dispose();
    });

    testWidgets('BloomApp transitions off SplashScreen immediately without 2800ms artificial delay', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const BloomApp());

      // Pump briefly (far less than the old 2800ms hardcoded delay)
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 400));

      // Should have transitioned past SplashScreen to LoginScreen (Continue with Google)
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.text('Continue with Google'), findsOneWidget);
    });
  });
}
