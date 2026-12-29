import 'dart:convert';
import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/services/local_encryption_service.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

BloomState _makeState({required Clock clock, bool resetPrefs = true}) {
  if (resetPrefs) {
    SharedPreferences.setMockInitialValues({});
  }
  final bloom = BloomState();
  bloom.setReproductiveClockForTesting(clock);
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

  group('Phase 3.16 D1, D2 & D3 — Preferences, DailyLog Null Clearing & Offline Sync Safety', () {
    test('D1.1 Raw preferredCycleLength and preferredPeriodLength are preserved independently from computed SSOT averages on save', () async {
      final bloom = _makeState(clock: FixedClock.onDate(2026, 12, 1));
      addTearDown(bloom.dispose);

      // User configures raw preferences: 32d cycle, 6d period
      bloom.updateCyclePreferences(6, cycleLength: 32);
      expect(bloom.preferredCycleLength, 32);
      expect(bloom.preferredPeriodLength, 6);

      // Log two 26-day cycles with 4-day periods -> computed cyLen=26, pLen=4
      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655444101',
          startDate: '2026-10-01',
          endDate: '2026-10-04',
          periodLength: 4,
          createdAt: '2026-10-01T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 1),
      );
      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655444102',
          startDate: '2026-10-27',
          endDate: '2026-10-30',
          periodLength: 4,
          createdAt: '2026-10-27T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 1),
      );

      // Computed averages reflect observed history
      expect(bloom.cyLen, 26);
      expect(bloom.pLen, 4);

      // Wait briefly for async _saveState()
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final prefs = await SharedPreferences.getInstance();
      final decrypted = await LocalEncryptionService.decrypt(
        prefs.getString('bloom_v2')!,
        prefs,
      );
      final saved = json.decode(decrypted!) as Map<String, dynamic>;

      // Persisted raw preferences must remain 32 / 6 (NOT overwritten by 26 / 4)
      expect(saved['preferredCycleLength'], 32);
      expect(saved['preferredPeriodLength'], 6);
      expect(saved['cyLen'], 32);
      expect(saved['pLen'], 6);
    });

    test('D2.1 DailyLog.copyWith explicitly clears periodDayNumber and cycleId, and deleteCycle clears both on affected logs', () async {
      final original = DailyLog(
        date: '2026-11-01',
        cycleId: 'cycle-123',
        isPeriodDay: true,
        periodDayNumber: 2,
        temperature: 36.6,
        lhTestResult: 'negative',
        createdAt: '2026-11-01T08:00:00Z',
        updatedAt: '2026-11-01T08:00:00Z',
      );

      // Omitted -> retains existing
      final retained = original.copyWith(mood: 'Calm');
      expect(retained.cycleId, 'cycle-123');
      expect(retained.periodDayNumber, 2);

      // Explicit clear flags -> clears to null while keeping biomarkers
      final cleared = original.copyWith(
        isPeriodDay: false,
        clearPeriodDayNumber: true,
        clearCycleId: true,
      );
      expect(cleared.cycleId, isNull);
      expect(cleared.periodDayNumber, isNull);
      expect(cleared.temperature, 36.6);
      expect(cleared.lhTestResult, 'negative');

      // Explicit new values -> updates
      final updated = original.copyWith(cycleId: 'cycle-456', periodDayNumber: 3);
      expect(updated.cycleId, 'cycle-456');
      expect(updated.periodDayNumber, 3);

      // End-to-end deleteCycle verification (requires >=2 cycles due to last-cycle anchor guard)
      final bloom = _makeState(clock: FixedClock.onDate(2026, 11, 10));
      addTearDown(bloom.dispose);
      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655444200',
          startDate: '2026-10-01',
          endDate: '2026-10-05',
          periodLength: 5,
          createdAt: '2026-10-01T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 11, 10),
      );
      const cid = '550e8400-e29b-41d4-a716-446655444201';
      bloom.addOrUpdateCycle(
        Cycle(
          id: cid,
          startDate: '2026-11-01',
          endDate: '2026-11-03',
          periodLength: 3,
          createdAt: '2026-11-01T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 11, 10),
      );
      await bloom.saveDailyLog(
        bloom.getDailyLog('2026-11-02').copyWith(
          cycleId: cid,
          isPeriodDay: true,
          periodDayNumber: 2,
          temperature: 36.5,
        ),
      );

      expect(bloom.deleteCycle(cid), isTrue);
      final afterDelete = bloom.dailyLogs['2026-11-02']!;
      expect(afterDelete.isPeriodDay, isFalse);
      expect(afterDelete.periodDayNumber, isNull);
      expect(afterDelete.cycleId, isNull);
      expect(afterDelete.temperature, 36.5);
    });

    test('D3.1 Offline cycle delete tombstones prevent cloud sync resurrection, and profile timestamp guard protects newer offline edits', () async {
      final bloom = _makeState(clock: FixedClock.onDate(2026, 11, 20));
      addTearDown(bloom.dispose);

      const deletedId = '550e8400-e29b-41d4-a716-446655444301';
      final c1 = Cycle(
        id: deletedId,
        startDate: '2026-10-01',
        endDate: '2026-10-05',
        periodLength: 5,
        createdAt: '2026-10-01T08:00:00Z',
      );
      final c2 = Cycle(
        id: '550e8400-e29b-41d4-a716-446655444302',
        startDate: '2026-10-29',
        endDate: '2026-11-02',
        periodLength: 5,
        createdAt: '2026-10-29T08:00:00Z',
      );

      bloom.addOrUpdateCycle(c1, referenceDate: DateTime.utc(2026, 11, 20));
      bloom.addOrUpdateCycle(c2, referenceDate: DateTime.utc(2026, 11, 20));
      bloom.deleteCycle(deletedId);

      expect(bloom.pendingDeletedCycleIds, contains(deletedId));
      expect(bloom.cycles.any((c) => c.id == deletedId), isFalse);

      // Cloud pull still contains the deleted cycle -> tombstone must prevent resurrection
      await bloom.applyCloudSyncMerge(
        cloudCycles: [c1, c2],
        cloudDailyLogs: const {},
      );
      expect(bloom.cycles.any((c) => c.id == deletedId), isFalse);
      expect(bloom.cycles.any((c) => c.id == c2.id), isTrue);

      // Profile timestamp guard
      expect(
        BloomState.shouldApplyCloudProfile(
          localUpdatedAt: '2026-11-20T12:00:00Z',
          cloudUpdatedAt: '2026-11-20T11:00:00Z',
        ),
        isFalse,
      );
      expect(
        BloomState.shouldApplyCloudProfile(
          localUpdatedAt: '2026-11-20T12:00:00Z',
          cloudUpdatedAt: '2026-11-20T13:00:00Z',
        ),
        isTrue,
      );
      expect(
        BloomState.shouldApplyCloudProfile(
          localUpdatedAt: null,
          cloudUpdatedAt: '2026-11-20T11:00:00Z',
        ),
        isTrue,
      );
    });
  });
}
