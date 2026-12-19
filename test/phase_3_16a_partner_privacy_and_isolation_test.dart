import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/models/partner_model.dart';
import 'package:bloom/models/yoga_models.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

({
  BloomState bloom,
  PartnerState partner,
  YogaState yoga,
  CycleState cycle,
  PregnancyState pregnancy,
}) _makeWiredState({required Clock clock}) {
  SharedPreferences.setMockInitialValues({});
  final bloom = BloomState();
  bloom.setReproductiveClockForTesting(clock);
  final partner = PartnerState();
  final yoga = YogaState();
  final cycle = CycleState();
  final pregnancy = PregnancyState();
  bloom.attachControllers(
    yoga: yoga,
    cycle: cycle,
    pregnancy: pregnancy,
    partner: partner,
    journal: JournalState(),
    assessment: AssessmentState(),
  );
  return (
    bloom: bloom,
    partner: partner,
    yoga: yoga,
    cycle: cycle,
    pregnancy: pregnancy,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 3.16A — Partner Privacy Minimization, Error State & Complete Account Isolation', () {
    test('PR1.1 buildDailyLogSelectColumns projects only permitted columns and never fetches raw biomarkers', () {
      // All disabled -> empty string (query skipped)
      expect(
        PartnerState.buildDailyLogSelectColumns(
          const PartnerPrivacySettings.failClosed(),
        ),
        isEmpty,
      );

      // Only water intake enabled
      final waterOnly = PartnerState.buildDailyLogSelectColumns(
        const PartnerPrivacySettings.failClosed().copyWith(
          showWaterIntake: true,
        ),
      );
      expect(waterOnly, 'date, water_intake');
      expect(waterOnly.contains('notes'), isFalse);
      expect(waterOnly.contains('symptoms'), isFalse);

      // All permissions enabled -> still NEVER selects raw biomarkers
      final allEnabled = PartnerState.buildDailyLogSelectColumns(
        const PartnerPrivacySettings(),
      );
      expect(allEnabled, 'date, mood, libido, symptoms, water_intake, notes, medicines');
      for (final forbidden in [
        'temperature',
        'cervical_mucus',
        'lh_test_result',
        'pregnancy_test_result',
        '*',
      ]) {
        expect(
          allEnabled.contains(forbidden),
          isFalse,
          reason: 'Partner daily_logs projection must never include $forbidden',
        );
      }
    });

    test('PR1.2 buildProfileSelectColumns minimizes fields by privacy and fails closed when not loaded', () {
      expect(
        PartnerState.buildProfileSelectColumns(
          const PartnerPrivacySettings(),
          PartnerPrivacyLoadState.unavailable,
        ),
        'id, name',
      );
      expect(
        PartnerState.buildProfileSelectColumns(
          const PartnerPrivacySettings.failClosed(),
          PartnerPrivacyLoadState.loaded,
        ),
        'id, name',
      );
      expect(
        PartnerState.buildProfileSelectColumns(
          const PartnerPrivacySettings.failClosed().copyWith(showCyclePhase: true),
          PartnerPrivacyLoadState.loaded,
        ),
        'id, name, is_pregnant, cy_len, p_len',
      );
      expect(
        PartnerState.buildProfileSelectColumns(
          const PartnerPrivacySettings.failClosed().copyWith(showPregnancy: true),
          PartnerPrivacyLoadState.loaded,
        ),
        'id, name, is_pregnant, pregnancy_start_date',
      );
    });

    test('PR1.3 syncFromBloomState sanitizes cached partnerData and fails closed for partner users with unloaded privacy', () {
      final s = _makeWiredState(clock: FixedClock.onDate(2026, 11, 15));
      addTearDown(s.bloom.dispose);

      const cachedWithRestricted = PartnerConnection(
        status: PartnerStatus.connected,
        partnerName: 'Maya',
        privacy: PartnerPrivacySettings(
          showPregnancy: false,
          showPregnancyChance: false,
          showCyclePhase: true,
        ),
        partnerData: PartnerData(
          name: 'Maya',
          cyclePhase: 'Pregnancy',
          cycleDay: 14,
          isPregnant: true,
          pregnancyWeek: 16,
          pregnancyDueDate: 'May 1, 2027',
          pregnancyChance: 0.85,
          ovulationDaysLeft: 1,
        ),
      );

      // Partner user with privacyLoadState == notLoaded -> fails closed completely
      s.partner.syncFromBloomState(
        s.bloom,
        cachedWithRestricted,
        true,
        'Maya',
        const {},
      );
      final restored = s.partner.partner.partnerData!;
      expect(restored.isPregnant, isFalse);
      expect(restored.pregnancyWeek, isNull);
      expect(restored.pregnancyDueDate, isNull);
      expect(restored.pregnancyChance, 0.0);
      expect(restored.ovulationDaysLeft, isNull);
      expect(restored.cyclePhase, 'Unknown');
    });

    test('PR2.1 updatePartnerPrivacy returns false and exposes lastPrivacySyncError on upsert failure while preserving local preference, then clears on retry', () async {
      bool shouldFail = true;
      final partner = PartnerState(
        privacyUpsertOverride: (_) async {
          if (shouldFail) {
            throw Exception('RLS policy violation on partner_privacy_settings');
          }
        },
      );
      addTearDown(partner.dispose);

      const updated = PartnerPrivacySettings(
        showPregnancy: false,
        showPregnancyChance: false,
      );

      // Failing cloud upsert -> returns false, exposes error, preserves local preference
      final firstResult = await partner.updatePartnerPrivacy(updated);
      expect(firstResult, isFalse);
      expect(partner.lastPrivacySyncError, contains('RLS policy violation'));
      expect(partner.partner.privacy.showPregnancy, isFalse);
      expect(partner.partner.privacy.showPregnancyChance, isFalse);

      // Retry succeeds -> returns true and clears error
      shouldFail = false;
      final retryResult = await partner.updatePartnerPrivacy(updated);
      expect(retryResult, isTrue);
      expect(partner.lastPrivacySyncError, isNull);
    });

    test('PR2.2 reset() and remote disconnect both reset privacyLoadState, lastPrivacySyncError, and advance sessionGeneration', () async {
      final partner = PartnerState(
        privacyUpsertOverride: (_) async => throw Exception('network offline'),
      );
      addTearDown(partner.dispose);

      await partner.updatePartnerPrivacy(
        const PartnerPrivacySettings(showPregnancy: false),
      );
      expect(partner.privacyLoadState, PartnerPrivacyLoadState.loaded);
      expect(partner.lastPrivacySyncError, isNotNull);

      final genBeforeReset = partner.sessionGeneration;
      partner.reset();
      expect(partner.privacyLoadState, PartnerPrivacyLoadState.notLoaded);
      expect(partner.lastPrivacySyncError, isNull);
      expect(partner.sessionGeneration, greaterThan(genBeforeReset));

      // Re-populate and trigger remote disconnect
      await partner.updatePartnerPrivacy(
        const PartnerPrivacySettings(showCyclePhase: true),
      );
      final genBeforeDisconnect = partner.sessionGeneration;
      partner.handleRemoteDisconnectForTesting();
      expect(partner.privacyLoadState, PartnerPrivacyLoadState.notLoaded);
      expect(partner.lastPrivacySyncError, isNull);
      expect(partner.partner.status, PartnerStatus.notConnected);
      expect(partner.partner.partnerData, isNull);
      expect(partner.sessionGeneration, greaterThan(genBeforeDisconnect));
    });

    test('S1.1 isolateCacheForUser wipes partner reproductive data, PartnerState, and YogaState on account switch', () async {
      final s = _makeWiredState(clock: FixedClock.onDate(2026, 11, 15));
      addTearDown(s.bloom.dispose);

      s.bloom.isolateCacheForUser('user-a');
      await s.partner.simulatePartnerConnected('Maya');
      await s.partner.updatePartnerPrivacy(
        const PartnerPrivacySettings(showPregnancy: true),
      );
      s.yoga.syncFromBloomState(
        history: [
          YogaHistoryRecord(
            id: 'yh1',
            userId: 'user-a',
            sessionId: 'w1',
            completedAt: DateTime.utc(2026, 11, 15),
            durationMinutes: 15,
            caloriesBurned: 45,
            xpEarned: 25,
          ),
        ],
        savedSessions: [
          YogaSavedSession(
            userId: 'user-a',
            sessionId: 'w1',
            savedAt: DateTime.utc(2026, 11, 15),
          ),
        ],
      );
      expect(s.partner.hasPartner, isTrue);
      expect(s.partner.partner.partnerData, isNotNull);
      expect(s.partner.privacyLoadState, PartnerPrivacyLoadState.loaded);
      expect(s.yoga.yogaHistory, isNotEmpty);

      final genA = s.bloom.accountSessionGeneration;

      // Switch to User B without signOut
      s.bloom.isolateCacheForUser('user-b');

      expect(s.bloom.accountSessionGeneration, greaterThan(genA));
      expect(s.bloom.partner.status, PartnerStatus.notConnected);
      expect(s.bloom.partner.partnerData, isNull);
      expect(s.bloom.isPartnerUser, isFalse);
      expect(s.partner.hasPartner, isFalse);
      expect(s.partner.partner.partnerData, isNull);
      expect(s.partner.privacyLoadState, PartnerPrivacyLoadState.notLoaded);
      expect(s.yoga.yogaHistory, isEmpty);
      expect(s.yoga.yogaSavedSessions, isEmpty);
    });

    test('S1.2 Stale async startup response from User A cannot repopulate User B after account switch', () {
      final s = _makeWiredState(clock: FixedClock.onDate(2026, 11, 15));
      addTearDown(s.bloom.dispose);

      s.bloom.isolateCacheForUser('user-a');
      final staleGenA = s.bloom.accountSessionGeneration;

      // Switch to User B before User A's in-flight request finishes
      s.bloom.isolateCacheForUser('user-b');

      // User A's stale startup payload arrives late -> MUST be rejected!
      final applied = s.bloom.applyStartupProfileSnapshot(
        userId: 'user-a',
        expectedGeneration: staleGenA,
        profileRes: {
          'name': 'User A',
          'is_pregnant': true,
          'pregnancy_start_date': '2026-08-29',
          'cy_len': 34,
          'p_len': 7,
          'updated_at': '2026-11-15T12:00:00Z',
        },
      );
      expect(applied, isFalse);
      expect(s.bloom.isPregnant, isFalse);
      expect(s.bloom.pregnancyStartDate, isNull);
      expect(s.bloom.preferredCycleLength, 28);
      expect(s.bloom.preferredPeriodLength, 5);
    });

    test('S1.3 Startup profile sync respects newer local edits and syncs raw preferences when cloud is newer', () async {
      final s = _makeWiredState(clock: FixedClock.onDate(2026, 11, 15));
      addTearDown(s.bloom.dispose);

      s.bloom.isolateCacheForUser('user-a');
      final gen = s.bloom.accountSessionGeneration;

      // User makes a newer local offline edit (sets 31d / 6d & starts pregnancy)
      s.bloom.updateCyclePreferences(6, cycleLength: 31);
      await s.bloom.startPregnancy(
        startDate: DateTime.utc(2026, 9, 1),
        confirmationDate: DateTime.utc(2026, 10, 1),
        estimatedDueDate: DateTime.utc(2027, 6, 8),
        isDueDateConfirmed: true,
        confirmationMethod: 'Ultrasound',
      );

      // Older cloud startup profile arrives -> MUST NOT overwrite newer local state!
      final appliedOlder = s.bloom.applyStartupProfileSnapshot(
        userId: 'user-a',
        expectedGeneration: gen,
        profileRes: {
          'name': 'Maya',
          'is_pregnant': false,
          'cy_len': 28,
          'p_len': 5,
          'trying_to_conceive': false,
          'updated_at': '2020-01-01T00:00:00Z',
        },
      );
      expect(appliedOlder, isTrue);
      expect(s.bloom.isPregnant, isTrue);
      expect(s.bloom.preferredCycleLength, 31);
      expect(s.bloom.preferredPeriodLength, 6);

      // Newer cloud startup profile arrives -> updates _cachedCyLen, _cachedPLen, _cachedTryingToConceive cleanly
      final appliedNewer = s.bloom.applyStartupProfileSnapshot(
        userId: 'user-a',
        expectedGeneration: gen,
        profileRes: {
          'name': 'Maya',
          'is_pregnant': false,
          'cy_len': 30,
          'p_len': 4,
          'trying_to_conceive': true,
          'updated_at': '2099-01-01T00:00:00Z',
        },
      );
      expect(appliedNewer, isTrue);
      expect(s.bloom.isPregnant, isFalse);
      expect(s.bloom.preferredCycleLength, 30);
      expect(s.bloom.preferredPeriodLength, 4);
      expect(s.bloom.tryingToConceive, isTrue);
    });
  });
}
