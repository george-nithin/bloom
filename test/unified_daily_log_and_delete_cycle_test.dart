import 'dart:convert';

import 'package:bloom/features/cycle/act_daily_symptom_checkin.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:bloom/services/local_encryption_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

BloomState _wiredBloomState() {
  final bloom = BloomState();
  bloom.attachControllers(
    yoga: YogaState(),
    cycle: CycleState(),
    pregnancy: PregnancyState(),
    partner: PartnerState(),
    journal: JournalState(),
    assessment: AssessmentState(),
  );
  return bloom;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 2.2 — Unified DailyLog Persistence & Safe deleteCycle Sync', () {
    test('1 & 2. saveDailyLog persists to SharedPreferences (bloom_v2) with single notification and survives reload', () async {
      SharedPreferences.setMockInitialValues({});
      final bloom = _wiredBloomState();
      // Let constructor async initialization settle before counting saveDailyLog notifications.
      await Future<void>.delayed(const Duration(milliseconds: 50));

      int notifications = 0;
      bloom.addListener(() => notifications++);

      final log = DailyLog(
        date: '2026-06-12',
        isPeriodDay: false,
        temperature: 36.68,
        mood: 'calm',
        symptoms: const ['Bloating'],
        libido: 'high',
        lhTestResult: 'peak',
        pregnancyTestResult: 'negative',
        sexActivities: const ['Unprotected sex'],
        cervicalMucus: 'egg_white',
        travelStatus: 'short_trip',
        illnessStatus: 'none',
        createdAt: '2026-06-12T07:00:00.000Z',
        updatedAt: '2026-06-12T07:00:00.000Z',
      );

      await bloom.saveDailyLog(log);

      // Single notification (no duplicate notifications from sub-controller mirror)
      expect(notifications, 1);

      // Verify SharedPreferences actually received the persisted log
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString('bloom_v2');
      expect(rawJson, isNotNull);
      final decrypted = await LocalEncryptionService.decrypt(rawJson!, prefs);
      final decoded = json.decode(decrypted!) as Map<String, dynamic>;
      final persistedLogs = decoded['dailyLogs'] as Map<String, dynamic>;
      expect(persistedLogs.containsKey('2026-06-12'), isTrue);

      final reloaded = DailyLog.fromJson(
        Map<String, dynamic>.from(persistedLogs['2026-06-12'] as Map),
      );
      expect(reloaded.temperature, 36.68);
      expect(reloaded.libido, 'high');
      expect(reloaded.lhTestResult, 'peak');
      expect(reloaded.pregnancyTestResult, 'negative');
      expect(reloaded.sexActivities, ['Unprotected sex']);
      expect(reloaded.cervicalMucus, 'egg_white');
      expect(reloaded.travelStatus, 'short_trip');
      expect(reloaded.illnessStatus, 'none');
    });

    test('3 & 4. DailyLog.toSupabaseJson preserves all 7 extended biomarkers while toCoreSupabaseJson provides safe fallback', () {
      final log = DailyLog(
        date: '2026-06-12',
        cycleId: 'c-1',
        isPeriodDay: false,
        temperature: 36.72,
        symptoms: const ['Cramps'],
        libido: 'high',
        lhTestResult: 'positive',
        pregnancyTestResult: 'negative',
        sexActivities: const ['Protected sex'],
        cervicalMucus: 'watery',
        travelStatus: 'timezone_change',
        illnessStatus: 'mild',
        createdAt: '2026-06-12T08:00:00.000Z',
        updatedAt: '2026-06-12T08:05:00.000Z',
      );

      final fullPayload = log.toSupabaseJson('user-1');
      expect(fullPayload['libido'], 'high');
      expect(fullPayload['lh_test_result'], 'positive');
      expect(fullPayload['pregnancy_test_result'], 'negative');
      expect(fullPayload['sex_activities'], ['Protected sex']);
      expect(fullPayload['cervical_mucus'], 'watery');
      expect(fullPayload['travel_status'], 'timezone_change');
      expect(fullPayload['illness_status'], 'mild');
      expect(fullPayload['temperature'], 36.72);

      // Core fallback keeps all core columns and omits extended columns
      final corePayload = log.toCoreSupabaseJson('user-1');
      expect(corePayload['temperature'], 36.72);
      expect(corePayload['symptoms'], ['Cramps']);
      expect(corePayload.containsKey('cervical_mucus'), isFalse);
      expect(corePayload.containsKey('lh_test_result'), isFalse);
      expect(corePayload.containsKey('travel_status'), isFalse);
      expect(corePayload.containsKey('illness_status'), isFalse);
    });

    test('5 & 6. deleteCycle preserves all biomarkers across DST boundary, ignores unrelated logs, and emits 1 notification', () async {
      SharedPreferences.setMockInitialValues({});
      final bloom = _wiredBloomState();

      const c1Id = '550e8400-e29b-41d4-a716-446655440201';
      const c2Id = '550e8400-e29b-41d4-a716-446655440202';

      // Cycle 1 spans US DST spring-forward (2026-03-07..2026-03-09)
      bloom.addOrUpdateCycle(
        Cycle(
          id: c1Id,
          startDate: '2026-03-07',
          endDate: '2026-03-09',
          periodLength: 3,
          createdAt: '2026-03-07T08:00:00.000Z',
        ),
      );
      bloom.addOrUpdateCycle(
        Cycle(
          id: c2Id,
          startDate: '2026-04-04',
          endDate: '2026-04-06',
          periodLength: 3,
          createdAt: '2026-04-04T08:00:00.000Z',
        ),
      );

      // Enrich a day inside Cycle 1 with biomarkers and an unrelated day in Cycle 2
      await bloom.saveDailyLog(
        bloom.getDailyLog('2026-03-08').copyWith(
          temperature: 36.55,
          cervicalMucus: 'sticky',
          lhTestResult: 'negative',
          libido: 'normal',
          travelStatus: 'short_trip',
          illnessStatus: 'mild',
          symptoms: const ['Headache'],
        ),
      );

      int deleteNotifications = 0;
      bloom.addListener(() => deleteNotifications++);

      final removed = bloom.deleteCycle(c1Id);
      expect(removed, isTrue);
      expect(deleteNotifications, 1); // single batched notification!

      // All 3 DST-spanning days cleared of isPeriodDay, biomarkers 100% preserved
      final mar8 = bloom.getDailyLog('2026-03-08');
      expect(mar8.isPeriodDay, isFalse);
      expect(mar8.isPeriodDayAssumed, isFalse);
      expect(mar8.temperature, 36.55);
      expect(mar8.cervicalMucus, 'sticky');
      expect(mar8.lhTestResult, 'negative');
      expect(mar8.libido, 'normal');
      expect(mar8.travelStatus, 'short_trip');
      expect(mar8.illnessStatus, 'mild');
      expect(mar8.symptoms, ['Headache']);

      expect(bloom.getDailyLog('2026-03-09').isPeriodDay, isFalse);

      // Unrelated Cycle 2 log untouched
      expect(bloom.getDailyLog('2026-04-04').isPeriodDay, isTrue);

      // Last-cycle guard remains intact
      expect(bloom.deleteCycle(c2Id), isFalse);
    });

    testWidgets('DailySymptomCheckinScreen persists through unified BloomState.saveDailyLog into SharedPreferences', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final bloom = _wiredBloomState();

      await tester.pumpWidget(
        ChangeNotifierProvider<BloomState>.value(
          value: bloom,
          child: MaterialApp(
            home: DailySymptomCheckinScreen(
              referenceDate: DateTime(2026, 6, 15),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap a symptom tile and Apply
      final tile = find.byKey(const ValueKey('daily_symptom_tile_Cramps'));
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      // Verify saved into BloomState AND SharedPreferences ('bloom_v2')
      expect(bloom.getDailyLog('2026-06-15').symptoms, contains('Cramps'));
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString('bloom_v2');
      expect(rawJson, isNotNull);
      final decrypted = await LocalEncryptionService.decrypt(rawJson!, prefs);
      final persisted =
          (json.decode(decrypted!)['dailyLogs'] as Map<String, dynamic>);
      expect(persisted.containsKey('2026-06-15'), isTrue);
    });
  });
}
