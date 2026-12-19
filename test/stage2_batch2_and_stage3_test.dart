import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';
import 'package:bloom/models/partner_model.dart';
import 'package:bloom/models/pregnancy_outcome.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/partner_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Stage 2 Part A/D: Schema & model mapping', () {
    test('Cycle.toSupabaseJson includes updated_at and falls back to created_at', () {
      final withUpdated = Cycle(
        id: 'cyc-1',
        startDate: '2026-11-01',
        endDate: '2026-11-05',
        periodLength: 5,
        cycleLength: 28,
        createdAt: '2026-11-01T08:00:00Z',
        updatedAt: '2026-11-06T12:30:00Z',
      );
      final payload1 = withUpdated.toSupabaseJson('user-1');
      expect(payload1['updated_at'], '2026-11-06T12:30:00Z');
      expect(payload1['start_date'], '2026-11-01');
      expect(payload1['end_date'], '2026-11-05');

      final withoutUpdated = Cycle(
        id: 'cyc-2',
        startDate: '2026-12-01',
        createdAt: '2026-12-01T08:00:00Z',
      );
      final payload2 = withoutUpdated.toSupabaseJson('user-1');
      expect(payload2['updated_at'], '2026-12-01T08:00:00Z');
    });

    test('DailyLog preserves cervical_mucus, travel_status, and illness_status', () {
      final log = DailyLog(
        date: '2026-12-08',
        cervicalMucus: 'Egg white',
        travelStatus: 'Long flight',
        illnessStatus: 'Mild cold',
        createdAt: '2026-12-08T08:00:00Z',
        updatedAt: '2026-12-08T08:00:00Z',
      );
      final supabaseJson = log.toSupabaseJson('user-1');
      expect(supabaseJson['cervical_mucus'], 'Egg white');
      expect(supabaseJson['travel_status'], 'Long flight');
      expect(supabaseJson['illness_status'], 'Mild cold');

      final roundTrip = DailyLog.fromJson(supabaseJson);
      expect(roundTrip.cervicalMucus, 'Egg white');
      expect(roundTrip.travelStatus, 'Long flight');
      expect(roundTrip.illnessStatus, 'Mild cold');
    });
  });

  group('Stage 2/3: PregnancyOutcome CRUD & cloud merge', () {
    test('PregnancyOutcome toSupabaseJson & fromJson round-trip preserves all fields', () {
      final outcome = PregnancyOutcome(
        id: 'out-uuid-1',
        startDate: DateTime.utc(2026, 3, 1),
        endDate: DateTime.utc(2026, 12, 1),
        gestationalAgeAtEnd: 39,
        expectedDueDate: DateTime.utc(2026, 12, 6),
        actualOutcome: 'Birth',
        userSelectedReason: 'Full term delivery',
        additionalNotes: 'Healthy baby',
        recoveryJourneyStarted: false,
        postpartumJourneyStarted: true,
        timestamp: DateTime.utc(2026, 12, 1, 10, 0),
      );

      final row = outcome.toSupabaseJson('user-1');
      expect(row['id'], 'out-uuid-1');
      expect(row['user_id'], 'user-1');
      expect(row['gestational_age_at_end'], 39);
      expect(row['actual_outcome'], 'Birth');
      expect(row['postpartum_journey_started'], true);

      final restored = PregnancyOutcome.fromJson(row);
      expect(restored.id, 'out-uuid-1');
      expect(restored.gestationalAgeAtEnd, 39);
      expect(restored.actualOutcome, 'Birth');
      expect(restored.additionalNotes, 'Healthy baby');
      expect(restored.postpartumJourneyStarted, true);
    });

    test('mergePregnancyOutcomes deduplicates local id-less record against cloud id record', () {
      final local = [
        PregnancyOutcome(
          startDate: DateTime.utc(2026, 3, 1),
          endDate: DateTime.utc(2026, 12, 1),
          gestationalAgeAtEnd: 39,
          actualOutcome: 'Birth',
          userSelectedReason: 'Delivery',
          timestamp: DateTime.utc(2026, 12, 1, 10, 0),
        ),
      ];
      final cloud = [
        PregnancyOutcome(
          id: 'cloud-uuid-1',
          startDate: DateTime.utc(2026, 3, 1),
          endDate: DateTime.utc(2026, 12, 1),
          gestationalAgeAtEnd: 39,
          actualOutcome: 'Birth',
          userSelectedReason: 'Delivery',
          timestamp: DateTime.utc(2026, 12, 1, 10, 0),
        ),
      ];

      final merged = BloomState.mergePregnancyOutcomes(local: local, cloud: cloud);
      expect(merged.length, 1);
      expect(merged.first.id, 'cloud-uuid-1');
    });

    test('BloomState supports endPregnancy, updatePregnancyOutcome, and deletePregnancyOutcome', () async {
      final state = BloomState();
      await state.startPregnancy(
        startDate: DateTime.utc(2026, 3, 1),
        confirmationDate: DateTime.utc(2026, 4, 1),
        estimatedDueDate: DateTime.utc(2026, 12, 6),
        isDueDateConfirmed: true,
        confirmationMethod: 'ultrasound',
      );

      expect(state.isPregnant, true);
      expect(state.isDueDateConfirmed, true);
      expect(state.pregnancyConfirmationMethod, 'ultrasound');
      expect(state.estimatedDueDate, DateTime.utc(2026, 12, 6));

      final initialOutcome = PregnancyOutcome(
        id: 'outcome-1',
        startDate: DateTime.utc(2026, 3, 1),
        endDate: DateTime.utc(2026, 12, 1),
        gestationalAgeAtEnd: 39,
        actualOutcome: 'Birth',
        userSelectedReason: 'Delivery',
        postpartumJourneyStarted: true,
      );
      await state.endPregnancy(initialOutcome);

      expect(state.isPregnant, false);
      expect(state.isPostpartum, true);
      expect(state.isDueDateConfirmed, false);
      expect(state.pregnancyOutcomes.length, 1);
      expect(state.pregnancyOutcomes.first.id, 'outcome-1');

      await state.updatePregnancyOutcome(
        state.pregnancyOutcomes.first.copyWith(additionalNotes: 'Updated note'),
      );
      expect(state.pregnancyOutcomes.first.additionalNotes, 'Updated note');

      await state.deletePregnancyOutcome('outcome-1');
      expect(state.pregnancyOutcomes, isEmpty);
    });
  });

  group('Stage 2 Part B/D: Partner snapshot RPC parsing & privacy enforcement', () {
    test('disconnected RPC response fails closed', () {
      final parsed = PartnerState.parsePartnerSnapshotRpc({'connected': false});
      expect(parsed.connected, false);
      expect(parsed.loadState, PartnerPrivacyLoadState.unavailable);
      expect(parsed.privacy.showPregnancy, false);
      expect(parsed.privacy.showCyclePhase, false);
      expect(parsed.cycles, isEmpty);
      expect(parsed.appointments, isEmpty);
    });

    test('connected RPC with unloaded privacy fails closed', () {
      final parsed = PartnerState.parsePartnerSnapshotRpc({
        'connected': true,
        'privacy_loaded': false,
        'privacy': null,
      });
      expect(parsed.connected, true);
      expect(parsed.loadState, PartnerPrivacyLoadState.unavailable);
      expect(parsed.privacy.showPregnancy, false);
      expect(parsed.privacy.showMoment, false);
    });

    test('connected RPC enforces per-category privacy flags and parses canonical fields', () {
      final parsed = PartnerState.parsePartnerSnapshotRpc({
        'connected': true,
        'privacy_loaded': true,
        'privacy': {
          'show_cycle_phase': true,
          'show_pregnancy_chance': false,
          'show_moment': true,
          'show_sex_drive': false,
          'show_symptoms': false,
          'show_water_intake': false,
          'show_medications': false,
          'show_journal': false,
          'show_cravings': false,
          'show_pregnancy': false,
          'show_appointments': true,
          'show_notifications': false,
          'show_saved_products': false,
        },
        'profile': {
          'name': 'Maya',
          'cy_len': 29,
          'p_len': 5,
          'is_pregnant': false,
        },
        'period_logs': [
          {
            'id': 'p-1',
            'start_date': '2026-11-25',
            'end_date': '2026-11-29',
            'period_length': 5,
            'cycle_length': 29,
          }
        ],
        'daily_logs': [
          {'date': '2026-12-08', 'mood': 'Calm'}
        ],
        'mood_logs': [
          {'log_date': '2026-12-07', 'mood': 'Happy'}
        ],
        'doctor_appointments': [
          {
            'id': 'appt-1',
            'title': 'Checkup',
            'date': '2026-12-20T09:00:00Z',
            'hospital_name': 'City Clinic',
          }
        ],
      });

      expect(parsed.connected, true);
      expect(parsed.loadState, PartnerPrivacyLoadState.loaded);
      expect(parsed.privacy.showCyclePhase, true);
      expect(parsed.privacy.showPregnancy, false);
      expect(parsed.cycles.length, 1);
      expect(parsed.recentMoods['2026-12-08'], 'Calm');
      expect(parsed.recentMoods['2026-12-07'], 'Happy');
      expect(parsed.appointments.length, 1);
      expect(parsed.appointments.first.title, 'Checkup');
    });
  });
}
