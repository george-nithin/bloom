import 'dart:convert';
import 'package:bloom/services/local_encryption_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/doctors/services/appointment_service.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';
import 'package:bloom/models/journal_entry.dart';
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

  group('Phase 2 Data Consistency, Integrity & Synchronization', () {
    test('DailyLog serializes to snake_case for Supabase and deserializes both snake_case and camelCase', () {
      final log = DailyLog(
        date: '2026-11-10',
        cycleId: 'cycle-1',
        isPeriodDay: true,
        periodDayNumber: 2,
        flow: 'medium',
        painLevel: 4,
        symptoms: const ['Cramps'],
        waterIntake: 1500,
        weight: 60.5,
        temperature: 36.7,
        sleep: 7.5,
        createdAt: '2026-11-10T08:00:00.000Z',
        updatedAt: '2026-11-10T09:00:00.000Z',
      );

      final supaMap = log.toSupabaseJson('user-abc');
      expect(supaMap['user_id'], 'user-abc');
      expect(supaMap['cycle_id'], 'cycle-1');
      expect(supaMap['is_period_day'], isTrue);
      expect(supaMap['period_day_number'], 2);
      expect(supaMap['pain_level'], 4);
      expect(supaMap['water_intake'], 1500);
      expect(supaMap.containsKey('cycleId'), isFalse);
      expect(supaMap.containsKey('isPeriodDay'), isFalse);

      final roundTripped = DailyLog.fromJson(supaMap);
      expect(roundTripped.date, '2026-11-10');
      expect(roundTripped.cycleId, 'cycle-1');
      expect(roundTripped.isPeriodDay, isTrue);
      expect(roundTripped.periodDayNumber, 2);
      expect(roundTripped.painLevel, 4);
      expect(roundTripped.waterIntake, 1500);
      expect(roundTripped.weight, 60.5);
    });

    test('CycleState.cyLen and pLen safely ignore malformed dates and avoid DST skew', () {
      final cycleState = CycleState();
      cycleState.syncFromBloomState(
        cycles: [
          Cycle(id: 'bad', startDate: 'not-a-date', endDate: 'bad-end', createdAt: ''),
          Cycle(id: 'c1', startDate: '2026-03-01', endDate: '2026-03-05', createdAt: ''),
          Cycle(id: 'c2', startDate: '2026-03-29', endDate: '2026-04-02', createdAt: ''),
        ],
      );

      // Should not throw FormatException and should compute exact 28d cycle / 5d period across DST month
      expect(cycleState.cyLen, 28);
      expect(cycleState.pLen, 5);
    });

    test('PregnancyState.currentPregnancyWeek matches 1-indexed clinical LMP convention', () async {
      final pregnancyState = PregnancyState();
      final fourteenDaysAgo = DateTime.now().subtract(const Duration(days: 14));
      await pregnancyState.updatePregnancyState(true, fourteenDaysAgo);
      // 14 days elapsed => start of Week 3 (1-indexed, matching BloomState)
      expect(pregnancyState.currentPregnancyWeek, 3);
    });

    test('PartnerData.copyWith preserves cravings, symptoms, and health metrics on nudge', () {
      const original = PartnerData(
        name: 'Maya',
        cyclePhase: 'Luteal',
        cycleDay: 22,
        nextPeriodDate: '2026-12-05',
        pregnancyChance: 0.1,
        symptoms: ['Cramps', 'Fatigue'],
        waterIntakeMl: 1800,
        missYouCount: 3,
      );

      final updated = original.copyWith(missYouCount: original.missYouCount + 1);
      expect(updated.missYouCount, 4);
      expect(updated.nextPeriodDate, '2026-12-05');
      expect(updated.symptoms, ['Cramps', 'Fatigue']);
      expect(updated.waterIntakeMl, 1800);
      expect(updated.pregnancyChance, 0.1);
    });

    test('JournalState persists entries to SharedPreferences so they survive restart', () async {
      SharedPreferences.setMockInitialValues({});
      final journalState = JournalState();
      final bloomState = BloomState();
      bloomState.attachControllers(
        yoga: YogaState(),
        cycle: CycleState(),
        pregnancy: PregnancyState(),
        partner: PartnerState(),
        journal: journalState,
        assessment: AssessmentState(),
      );
      journalState.syncFromBloomState(bloomState, [], 'coquette', null);

      await journalState.addJournalEntryV2(JournalEntry(
        id: 'j-1',
        date: '2026-11-28',
        mood: 'calm',
        title: 'Morning Reflection',
        desc: 'Feeling rested today.',
        photo_urls: const [],
        tags: const ['wellness'],
      ));

      final prefs = await SharedPreferences.getInstance();
      final savedRaw = prefs.getString('bloom_v2');
      expect(savedRaw, isNotNull);
      final decrypted = await LocalEncryptionService.decrypt(savedRaw!, prefs);
      final decoded = jsonDecode(decrypted!) as Map<String, dynamic>;
      final savedJournals = decoded['journal'] as List<dynamic>;
      expect(savedJournals.length, 1);
      expect(savedJournals.first['id'], 'j-1');
    });

    test('isolateCacheForUser prevents User A cached cycles from leaking into User B', () async {
      SharedPreferences.setMockInitialValues({});
      final cycleState = CycleState();
      final pregnancyState = PregnancyState();
      final bloomState = BloomState();
      bloomState.attachControllers(
        yoga: YogaState(),
        cycle: cycleState,
        pregnancy: pregnancyState,
        partner: PartnerState(),
        journal: JournalState(),
        assessment: AssessmentState(),
      );

      // Simulate User A logged in and logged a cycle
      bloomState.isolateCacheForUser('user-A');
      bloomState.addOrUpdateCycle(Cycle(
        id: 'c-user-a',
        startDate: '2026-11-01',
        endDate: '2026-11-05',
        periodLength: 5,
        createdAt: DateTime.now().toIso8601String(),
      ));
      expect(bloomState.cycles.length, 1);

      // User B signs in without prior explicit signOut
      bloomState.isolateCacheForUser('user-B');
      expect(bloomState.cycles, isEmpty);
      expect(cycleState.cycles, isEmpty);
      expect(pregnancyState.isPregnant, isFalse);
    });

    test('Corrupted SharedPreferences JSON does not hang initialization or AppointmentService', () async {
      SharedPreferences.setMockInitialValues({
        'assessmentHistory': '{CORRUPTED_JSON',
        'labReports': '[BROKEN',
        'doctor_appointments': 'NOT_VALID_JSON',
      });

      final bloomState = BloomState();
      bloomState.attachControllers(
        yoga: YogaState(),
        cycle: CycleState(),
        pregnancy: PregnancyState(),
        partner: PartnerState(),
        journal: JournalState(),
        assessment: AssessmentState(),
      );
      final apptService = AppointmentService();

      await Future.delayed(const Duration(milliseconds: 200));
      expect(bloomState.initialized, isTrue);
      expect(bloomState.labReports, isEmpty);
      expect(apptService.appointments, isEmpty);
    });
  });
}
