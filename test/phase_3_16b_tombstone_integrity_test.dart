import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/models/cycle.dart';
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

  const deletedId = '550e8400-e29b-41d4-a716-446655446101';
  const keptId = '550e8400-e29b-41d4-a716-446655446102';
  const newCloudId = '550e8400-e29b-41d4-a716-446655446103';

  final cDeleted = Cycle(
    id: deletedId,
    startDate: '2026-09-01',
    endDate: '2026-09-05',
    periodLength: 5,
    createdAt: '2026-09-01T08:00:00Z',
  );
  final cKept = Cycle(
    id: keptId,
    startDate: '2026-10-01',
    endDate: '2026-10-05',
    periodLength: 5,
    createdAt: '2026-10-01T08:00:00Z',
  );
  final cNewCloud = Cycle(
    id: newCloudId,
    startDate: '2026-10-29',
    endDate: '2026-11-02',
    periodLength: 5,
    createdAt: '2026-10-29T08:00:00Z',
  );

  group('Phase 3.16B — Final Cloud Restore & Tombstone Integrity', () {
    test('1. Offline deletion followed by startup cloud restoration does not resurrect deleted cycle', () {
      final bloom = _makeState(clock: FixedClock.onDate(2026, 11, 15));
      addTearDown(bloom.dispose);

      bloom.isolateCacheForUser('user-a');
      final gen = bloom.accountSessionGeneration;
      bloom.addOrUpdateCycle(cDeleted, referenceDate: DateTime.utc(2026, 11, 15));
      bloom.addOrUpdateCycle(cKept, referenceDate: DateTime.utc(2026, 11, 15));
      expect(bloom.deleteCycle(deletedId), isTrue);
      expect(bloom.pendingDeletedCycleIds, contains(deletedId));

      final applied = bloom.applyStartupProfileSnapshot(
        userId: 'user-a',
        expectedGeneration: gen,
        periodRes: [
          cDeleted.toJson(),
          cKept.toJson(),
          cNewCloud.toJson(),
        ],
      );
      expect(applied, isTrue);
      expect(bloom.cycles.any((c) => c.id == deletedId), isFalse);
      expect(bloom.cycles.any((c) => c.id == keptId), isTrue);
      expect(bloom.cycles.any((c) => c.id == newCloudId), isTrue);
      // Tombstone preserved because cloud delete has not been confirmed yet
      expect(bloom.pendingDeletedCycleIds, contains(deletedId));
    });

    test('2 & 6. Full cloud fetch pathway and repeated synchronization are idempotent and never resurrect deleted cycles', () async {
      final bloom = _makeState(clock: FixedClock.onDate(2026, 11, 15));
      addTearDown(bloom.dispose);

      bloom.addOrUpdateCycle(cDeleted, referenceDate: DateTime.utc(2026, 11, 15));
      bloom.addOrUpdateCycle(cKept, referenceDate: DateTime.utc(2026, 11, 15));
      expect(bloom.deleteCycle(deletedId), isTrue);

      // Simulate full cloud fetch merge repeatedly (as _performFetchUserDataFromSupabase does)
      for (int i = 0; i < 3; i++) {
        final merged = bloom.filterAndMergeCloudCycles([cDeleted, cKept, cNewCloud]);
        expect(merged.any((c) => c.id == deletedId), isFalse);
        expect(merged.any((c) => c.id == keptId), isTrue);
        expect(merged.any((c) => c.id == newCloudId), isTrue);

        await bloom.applyCloudSyncMerge(
          cloudCycles: [cDeleted, cKept, cNewCloud],
          cloudDailyLogs: const {},
        );
        expect(bloom.cycles.any((c) => c.id == deletedId), isFalse);
      }
      expect(bloom.pendingDeletedCycleIds, contains(deletedId));
    });

    test('3, 4 & 5. Failed cloud deletion and failed fetch retain tombstone; confirmed successful deletion clears tombstone', () async {
      final bloom = _makeState(clock: FixedClock.onDate(2026, 11, 15));
      addTearDown(bloom.dispose);

      bloom.addOrUpdateCycle(cDeleted, referenceDate: DateTime.utc(2026, 11, 15));
      bloom.addOrUpdateCycle(cKept, referenceDate: DateTime.utc(2026, 11, 15));
      expect(bloom.deleteCycle(deletedId), isTrue);

      // Failed cloud deletion -> returns false and retains tombstone
      final failedDelete = await bloom.flushPendingCycleDeletion(
        deletedId,
        deleteExecutor: (_) async => throw Exception('offline / network timeout'),
      );
      expect(failedDelete, isFalse);
      expect(bloom.pendingDeletedCycleIds, contains(deletedId));

      // Failed/empty cloud fetch -> tombstone remains intact
      await bloom.applyCloudSyncMerge(
        cloudCycles: const [],
        cloudDailyLogs: const {},
      );
      expect(bloom.pendingDeletedCycleIds, contains(deletedId));

      // Confirmed successful cloud deletion -> returns true and clears tombstone
      final deletedOnServer = <String>[];
      final succeededDelete = await bloom.flushPendingCycleDeletion(
        deletedId,
        deleteExecutor: (id) async {
          deletedOnServer.add(id);
        },
      );
      expect(succeededDelete, isTrue);
      expect(deletedOnServer, [deletedId]);
      expect(bloom.pendingDeletedCycleIds, isNot(contains(deletedId)));
    });

    test('7. App restart preserves pending deletion tombstones from SharedPreferences and prevents resurrection', () async {
      final bloom1 = _makeState(clock: FixedClock.onDate(2026, 11, 15));
      bloom1.isolateCacheForUser('user-a');
      bloom1.addOrUpdateCycle(cDeleted, referenceDate: DateTime.utc(2026, 11, 15));
      bloom1.addOrUpdateCycle(cKept, referenceDate: DateTime.utc(2026, 11, 15));
      expect(bloom1.deleteCycle(deletedId), isTrue);
      // Allow async _saveState() to flush to SharedPreferences
      await Future<void>.delayed(const Duration(milliseconds: 80));
      bloom1.dispose();

      // Rehydrate fresh BloomState after app restart (without resetting SharedPreferences)
      final bloom2 = _makeState(
        clock: FixedClock.onDate(2026, 11, 15),
        resetPrefs: false,
      );
      addTearDown(bloom2.dispose);
      await Future<void>.delayed(const Duration(milliseconds: 120));

      expect(bloom2.pendingDeletedCycleIds, contains(deletedId));
      final mergedAfterRestart = bloom2.filterAndMergeCloudCycles([cDeleted, cKept]);
      expect(mergedAfterRestart.any((c) => c.id == deletedId), isFalse);
      expect(mergedAfterRestart.any((c) => c.id == keptId), isTrue);
    });

    test('8 & 9. Account switching isolates tombstones and normal cycle creation/update remains unchanged', () async {
      final bloom = _makeState(clock: FixedClock.onDate(2026, 11, 15));
      addTearDown(bloom.dispose);

      bloom.isolateCacheForUser('user-a');
      bloom.addOrUpdateCycle(cDeleted, referenceDate: DateTime.utc(2026, 11, 15));
      bloom.addOrUpdateCycle(cKept, referenceDate: DateTime.utc(2026, 11, 15));
      expect(bloom.deleteCycle(deletedId), isTrue);
      expect(bloom.pendingDeletedCycleIds, contains(deletedId));

      // Switch to User B -> User A's tombstones MUST be cleared
      bloom.isolateCacheForUser('user-b');
      expect(bloom.pendingDeletedCycleIds, isEmpty);

      // User B can create & update cycles normally without interference
      final writeRes = bloom.addOrUpdateCycle(
        cKept,
        referenceDate: DateTime.utc(2026, 11, 15),
      );
      expect(writeRes.saved, isTrue);
      final updated = Cycle(
        id: keptId,
        startDate: '2026-10-01',
        endDate: '2026-10-06',
        periodLength: 6,
        createdAt: '2026-10-01T08:00:00Z',
      );
      final updateRes = bloom.addOrUpdateCycle(
        updated,
        referenceDate: DateTime.utc(2026, 11, 15),
      );
      expect(updateRes.saved, isTrue);
      expect(bloom.cycles.firstWhere((c) => c.id == keptId).endDate, '2026-10-06');
    });
  });
}
