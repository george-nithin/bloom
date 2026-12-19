import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/models/partner_model.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Phase 3.16 A1 & A2 — Partner Privacy Enforcement & Fail-Closed Persistence', () {
    const asOf = CalendarDate(2026, 11, 15);
    final pregnantProfile = <String, dynamic>{
      'name': 'Maya',
      'email': 'maya@example.com',
      'is_pregnant': true,
      'pregnancy_start_date': '2026-08-29',
      'due_date': '2027-06-05',
      'pregnancy_week': 12,
      'cy_len': 28,
      'p_len': 5,
    };
    final cyclingProfile = <String, dynamic>{
      'name': 'Maya',
      'email': 'maya@example.com',
      'is_pregnant': false,
      'cy_len': 28,
      'p_len': 5,
    };
    final latestPeriod = <String, dynamic>{
      'start_date': '2026-11-02', // Day 14 on Nov 15 -> peak ovulation!
    };

    test('A1.1 Pregnancy permission enabled exposes pregnancy week and due date', () {
      final data = PartnerState.buildPartnerDataFromSources(
        privacy: const PartnerPrivacySettings(showPregnancy: true),
        loadState: PartnerPrivacyLoadState.loaded,
        profileRow: pregnantProfile,
        asOf: asOf,
      );
      expect(data.isPregnant, isTrue);
      expect(data.cyclePhase, 'Pregnancy');
      expect(data.pregnancyWeek, isNotNull);
      expect(data.pregnancyDueDate, isNotNull);
    });

    test('A1.2 Pregnancy permission disabled hides pregnancy status, week, EDD, and does not fabricate cycle data', () {
      final data = PartnerState.buildPartnerDataFromSources(
        privacy: const PartnerPrivacySettings(
          showPregnancy: false,
          showCyclePhase: true,
          showPregnancyChance: true,
        ),
        loadState: PartnerPrivacyLoadState.loaded,
        profileRow: pregnantProfile,
        latestPeriodRow: latestPeriod,
        asOf: asOf,
      );
      expect(data.isPregnant, isFalse);
      expect(data.pregnancyWeek, isNull);
      expect(data.pregnancyDueDate, isNull);
      expect(data.cyclePhase, 'Unknown');
      expect(data.cycleDay, 0);
      expect(data.nextPeriodDate, isNull);
      expect(data.pregnancyChance, 0.0);
      expect(data.ovulationDaysLeft, isNull);
    });

    test('A1.3 Pregnancy-chance permission enabled exposes fertility chance and ovulation countdown', () {
      final data = PartnerState.buildPartnerDataFromSources(
        privacy: const PartnerPrivacySettings(
          showCyclePhase: true,
          showPregnancyChance: true,
        ),
        loadState: PartnerPrivacyLoadState.loaded,
        profileRow: cyclingProfile,
        latestPeriodRow: latestPeriod,
        asOf: asOf,
      );
      expect(data.isPregnant, isFalse);
      expect(data.cycleDay, 14);
      expect(data.pregnancyChance, greaterThan(0.0));
      expect(data.ovulationDaysLeft, isNotNull);
      expect(data.nextPeriodDate, isNotNull);
    });

    test('A1.4 Pregnancy-chance permission disabled hides fertility chance and ovulation while preserving cycle phase', () {
      final data = PartnerState.buildPartnerDataFromSources(
        privacy: const PartnerPrivacySettings(
          showCyclePhase: true,
          showPregnancyChance: false,
        ),
        loadState: PartnerPrivacyLoadState.loaded,
        profileRow: cyclingProfile,
        latestPeriodRow: latestPeriod,
        asOf: asOf,
      );
      expect(data.cycleDay, 14);
      expect(data.cyclePhase, isNot('Unknown'));
      expect(data.nextPeriodDate, isNotNull);
      expect(data.pregnancyChance, 0.0);
      expect(data.ovulationDaysLeft, isNull);
    });

    test('A1.5 Both pregnancy and pregnancy-chance disabled hide all restricted reproductive data', () {
      final pregData = PartnerState.buildPartnerDataFromSources(
        privacy: const PartnerPrivacySettings(
          showPregnancy: false,
          showPregnancyChance: false,
          showCyclePhase: false,
        ),
        loadState: PartnerPrivacyLoadState.loaded,
        profileRow: pregnantProfile,
        latestPeriodRow: latestPeriod,
        asOf: asOf,
      );
      expect(pregData.isPregnant, isFalse);
      expect(pregData.pregnancyWeek, isNull);
      expect(pregData.pregnancyDueDate, isNull);
      expect(pregData.pregnancyChance, 0.0);
      expect(pregData.ovulationDaysLeft, isNull);
      expect(pregData.cyclePhase, 'Unknown');
    });

    test('A1.6 Permission changed while partner data is already loaded immediately strips restricted cached fields', () async {
      final state = PartnerState();
      addTearDown(state.dispose);

      // Load partner data with full permissions
      await state.simulatePartnerConnected('Maya');
      final loadedPreg = PartnerState.buildPartnerDataFromSources(
        privacy: const PartnerPrivacySettings(showPregnancy: true),
        loadState: PartnerPrivacyLoadState.loaded,
        profileRow: pregnantProfile,
        asOf: asOf,
      );
      final sanitized = PartnerState.applyPrivacyFilter(
        loadedPreg,
        const PartnerPrivacySettings(showPregnancy: false),
      );
      expect(sanitized.isPregnant, isFalse);
      expect(sanitized.pregnancyWeek, isNull);
      expect(sanitized.pregnancyDueDate, isNull);
      expect(sanitized.cyclePhase, 'Unknown');

      // Also verify cycling cached data has fertility stripped when showPregnancyChance turns false
      final loadedCycle = PartnerState.buildPartnerDataFromSources(
        privacy: const PartnerPrivacySettings(
          showCyclePhase: true,
          showPregnancyChance: true,
        ),
        loadState: PartnerPrivacyLoadState.loaded,
        profileRow: cyclingProfile,
        latestPeriodRow: latestPeriod,
        asOf: asOf,
      );
      final strippedFertility = PartnerState.applyPrivacyFilter(
        loadedCycle,
        const PartnerPrivacySettings(
          showCyclePhase: true,
          showPregnancyChance: false,
        ),
      );
      expect(strippedFertility.pregnancyChance, 0.0);
      expect(strippedFertility.ovulationDaysLeft, isNull);
      expect(strippedFertility.cycleDay, 14);
    });

    test('A1.7 Unloaded or unavailable privacy state never exposes restricted data (fail-closed)', () {
      for (final loadState in [
        PartnerPrivacyLoadState.notLoaded,
        PartnerPrivacyLoadState.unavailable,
      ]) {
        final data = PartnerState.buildPartnerDataFromSources(
          privacy: const PartnerPrivacySettings(), // even if caller passed default-true
          loadState: loadState,
          profileRow: pregnantProfile,
          latestPeriodRow: latestPeriod,
          dailyLogRow: {
            'mood': 'Happy',
            'symptoms': ['Cramps'],
            'notes': 'Private note',
          },
          asOf: asOf,
        );
        expect(data.isPregnant, isFalse);
        expect(data.pregnancyWeek, isNull);
        expect(data.pregnancyDueDate, isNull);
        expect(data.cyclePhase, 'Unknown');
        expect(data.pregnancyChance, 0.0);
        expect(data.ovulationDaysLeft, isNull);
        expect(data.moment, isNull);
        expect(data.symptoms, isEmpty);
        expect(data.journalSnippet, isNull);
      }
    });

    test('A2.1 Serialization round-trip preserves camelCase local JSON and snake_case Supabase JSON', () {
      const settings = PartnerPrivacySettings(
        showCyclePhase: true,
        showPregnancyChance: false,
        showMoment: true,
        showSexDrive: false,
        showSymptoms: true,
        showWaterIntake: false,
        showMedications: false,
        showJournal: false,
        showCravings: true,
        showPregnancy: false,
        showAppointments: true,
        showNotifications: false,
        showSavedProducts: true,
      );

      final dbMap = settings.toSupabaseJson();
      expect(dbMap.containsKey('show_pregnancy'), isTrue);
      expect(dbMap.containsKey('show_pregnancy_chance'), isTrue);
      expect(dbMap.containsKey('showPregnancy'), isFalse);
      expect(dbMap['show_pregnancy'], isFalse);
      expect(dbMap['show_cycle_phase'], isTrue);

      final fromDb = PartnerPrivacySettings.fromSupabaseJson(dbMap);
      expect(fromDb.showCyclePhase, isTrue);
      expect(fromDb.showPregnancyChance, isFalse);
      expect(fromDb.showPregnancy, isFalse);
      expect(fromDb.showAppointments, isTrue);
      expect(fromDb.showJournal, isFalse);

      final fromLocal = PartnerPrivacySettings.fromJson(settings.toJson());
      expect(fromLocal.showPregnancy, isFalse);
      expect(fromLocal.showPregnancyChance, isFalse);
      expect(fromLocal.showCyclePhase, isTrue);
    });

    test('A2.2 Missing columns in Supabase row fail closed (false) instead of defaulting true', () {
      final partialRow = <String, dynamic>{
        'show_cycle_phase': true,
        // show_pregnancy, show_pregnancy_chance, show_journal omitted!
      };
      final parsed = PartnerPrivacySettings.fromSupabaseJson(partialRow);
      expect(parsed.showCyclePhase, isTrue);
      expect(parsed.showPregnancy, isFalse);
      expect(parsed.showPregnancyChance, isFalse);
      expect(parsed.showJournal, isFalse);
      expect(parsed.showAppointments, isFalse);
    });

    test('A2.3 resolvePrivacyFromFetch fails closed on RLS error, network failure, null row, or empty row', () {
      final onRlsError = PartnerState.resolvePrivacyFromFetch(
        error: Exception('permission denied for table partner_privacy_settings'),
      );
      expect(onRlsError.loadState, PartnerPrivacyLoadState.unavailable);
      expect(onRlsError.settings.showPregnancy, isFalse);
      expect(onRlsError.settings.showCyclePhase, isFalse);

      final onNullRow = PartnerState.resolvePrivacyFromFetch(row: null);
      expect(onNullRow.loadState, PartnerPrivacyLoadState.unavailable);
      expect(onNullRow.settings.showPregnancy, isFalse);

      final onEmptyRow = PartnerState.resolvePrivacyFromFetch(row: const {});
      expect(onEmptyRow.loadState, PartnerPrivacyLoadState.unavailable);
      expect(onEmptyRow.settings.showPregnancyChance, isFalse);

      final onValidRow = PartnerState.resolvePrivacyFromFetch(
        row: const {'show_pregnancy': true, 'show_pregnancy_chance': false},
      );
      expect(onValidRow.loadState, PartnerPrivacyLoadState.loaded);
      expect(onValidRow.settings.showPregnancy, isTrue);
      expect(onValidRow.settings.showPregnancyChance, isFalse);
    });
  });
}
