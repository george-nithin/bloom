import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';
import 'package:bloom/utils/sync_merge_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ({BloomState bloom, CycleState cycle, PregnancyState pregnancy}) makeState() {
    SharedPreferences.setMockInitialValues({});
    final bloom = BloomState();
    final cycle = CycleState();
    final pregnancy = PregnancyState();
    bloom.attachControllers(
      yoga: YogaState(),
      cycle: cycle,
      pregnancy: pregnancy,
      partner: PartnerState(),
      journal: JournalState(),
      assessment: AssessmentState(),
    );
    return (bloom: bloom, cycle: cycle, pregnancy: pregnancy);
  }

  group('Phase 2.5 — Cloud Sync Completeness, Timestamp Conflict Resolution & Data Preservation', () {
    test('1 & 2. Newer local DailyLog beats older cloud (with UTC normalization), and newer cloud updates older local', () {
      // Local edited at 16:00+05:30 (= 10:30 UTC) vs Cloud at 09:00 UTC -> local is newer!
      final localNewer = DailyLog(
        date: '2026-11-10',
        mood: 'Happy',
        painLevel: 2,
        symptoms: const ['Bloating'],
        libido: 'high',
        cervicalMucus: 'egg_white',
        createdAt: '2026-11-10T08:00:00Z',
        updatedAt: '2026-11-10T16:00:00+05:30',
      );
      final cloudOlder = DailyLog(
        date: '2026-11-10',
        mood: 'Tired',
        painLevel: 4,
        symptoms: const ['Cramps'],
        libido: 'low',
        createdAt: '2026-11-10T08:00:00Z',
        updatedAt: '2026-11-10T09:00:00Z',
      );

      final resLocalWins = SyncMergeHelper.mergeDailyLog(localNewer, cloudOlder);
      expect(resLocalWins.mood, 'Happy');
      expect(resLocalWins.painLevel, 2);
      expect(resLocalWins.libido, 'high');
      expect(resLocalWins.cervicalMucus, 'egg_white');

      // Cloud edited at 12:00 UTC > local 10:30 UTC -> cloud wins, preserving unmigrated local-only fields when cloud is null
      final cloudNewer = DailyLog(
        date: '2026-11-10',
        mood: 'Energetic',
        painLevel: 1,
        symptoms: const ['Clear skin'],
        libido: 'normal',
        lhTestResult: 'peak',
        createdAt: '2026-11-10T08:00:00Z',
        updatedAt: '2026-11-10T12:00:00Z',
      );

      final resCloudWins = SyncMergeHelper.mergeDailyLog(localNewer, cloudNewer);
      expect(resCloudWins.mood, 'Energetic');
      expect(resCloudWins.painLevel, 1);
      expect(resCloudWins.libido, 'normal');
      expect(resCloudWins.lhTestResult, 'peak');
      expect(resCloudWins.cervicalMucus, 'egg_white');
    });

    test('3 & 4. Equal timestamps merge deterministically and missing/invalid timestamps follow explicit safe policy', () {
      // Equal timestamps: preserve non-nulls from both & union lists without duplicates
      final localEq = DailyLog(
        date: '2026-11-11',
        mood: 'Calm',
        symptoms: const ['Cramps', 'Headache'],
        sexActivities: const ['Protected sex'],
        notes: [NoteEntry(text: 'Local note', timestamp: '2026-11-11T10:00:00Z')],
        createdAt: '2026-11-11T10:00:00Z',
        updatedAt: '2026-11-11T10:00:00Z',
      );
      final cloudEq = DailyLog(
        date: '2026-11-11',
        flow: 'Medium',
        symptoms: const ['Headache', 'Fatigue'],
        sexActivities: const ['Protected sex', 'High sex drive'],
        lhTestResult: 'positive',
        notes: [
          NoteEntry(text: 'Local note', timestamp: '2026-11-11T10:00:00Z'),
          NoteEntry(text: 'Cloud note', timestamp: '2026-11-11T10:00:00Z'),
        ],
        createdAt: '2026-11-11T10:00:00Z',
        updatedAt: '2026-11-11T10:00:00Z',
      );

      final mergedEq = SyncMergeHelper.mergeDailyLog(localEq, cloudEq);
      expect(mergedEq.mood, 'Calm');
      expect(mergedEq.flow, 'Medium');
      expect(mergedEq.lhTestResult, 'positive');
      expect(mergedEq.symptoms, ['Cramps', 'Headache', 'Fatigue']);
      expect(mergedEq.sexActivities, ['Protected sex', 'High sex drive']);
      expect(mergedEq.notes.length, 2);

      // Missing/invalid timestamp policy:
      // 1) Valid local vs missing cloud -> local wins
      final undatedCloud = DailyLog(
        date: '2026-11-11',
        mood: 'StaleCloud',
        createdAt: '',
        updatedAt: 'not-a-timestamp',
      );
      expect(SyncMergeHelper.mergeDailyLog(localEq, undatedCloud).mood, 'Calm');

      // 2) Missing local vs valid cloud -> cloud wins
      final undatedLocal = DailyLog(
        date: '2026-11-11',
        mood: 'OldLocal',
        createdAt: '',
        updatedAt: '',
      );
      expect(SyncMergeHelper.mergeDailyLog(undatedLocal, cloudEq).flow, 'Medium');
    });

    test('5 & 6. Timestamp-aware cycle merge preserves newer local, accepts newer cloud, and never merges distinct overlapping cycles', () {
      const c1Id = '550e8400-e29b-41d4-a716-446655440401';
      const c2Id = '550e8400-e29b-41d4-a716-446655440402';
      const overlapCloudId = '550e8400-e29b-41d4-a716-446655440403';

      final localCycles = [
        // Local newer than cloud for c1
        Cycle(
          id: c1Id,
          startDate: '2026-09-01',
          endDate: '2026-09-06',
          periodLength: 6,
          createdAt: '2026-09-01T08:00:00Z',
          updatedAt: '2026-09-06T12:00:00Z',
        ),
        // Local older than cloud for c2
        Cycle(
          id: c2Id,
          startDate: '2026-10-01',
          endDate: '2026-10-04',
          periodLength: 4,
          createdAt: '2026-10-01T08:00:00Z',
          updatedAt: '2026-10-04T08:00:00Z',
        ),
      ];

      final cloudCycles = [
        // Older cloud for c1
        Cycle(
          id: c1Id,
          startDate: '2026-09-01',
          endDate: '2026-09-05',
          periodLength: 5,
          createdAt: '2026-09-01T08:00:00Z',
          updatedAt: '2026-09-05T08:00:00Z',
        ),
        // Newer cloud for c2
        Cycle(
          id: c2Id,
          startDate: '2026-10-01',
          endDate: '2026-10-05',
          periodLength: 5,
          createdAt: '2026-10-01T08:00:00Z',
          updatedAt: '2026-10-05T15:00:00Z',
        ),
        // Distinct overlapping cycle (Oct 3..7) must NOT be merged into c2
        Cycle(
          id: overlapCloudId,
          startDate: '2026-10-03',
          endDate: '2026-10-07',
          periodLength: 5,
          createdAt: '2026-10-03T08:00:00Z',
          updatedAt: '2026-10-03T08:00:00Z',
        ),
      ];

      final merged = SyncMergeHelper.mergeCycles(localCycles, cloudCycles);
      expect(merged.length, 3);
      final m1 = merged.firstWhere((c) => c.id == c1Id);
      final m2 = merged.firstWhere((c) => c.id == c2Id);
      expect(m1.endDate, '2026-09-06'); // Newer local won
      expect(m2.endDate, '2026-10-05'); // Newer cloud won
      expect(merged.any((c) => c.id == overlapCloudId), isTrue); // Distinct overlap preserved
    });

    test('7, 8 & 11. Local-only records survive cloud refresh, duplicate user/date logs are deduplicated, and null endDate survives round-trip', () async {
      final s = makeState();
      addTearDown(s.bloom.dispose);

      const localOnlyCycleId = '550e8400-e29b-41d4-a716-446655440410';
      const openCloudCycleId = '550e8400-e29b-41d4-a716-446655440411';

      // Save local-only cycle & local-only DailyLog
      s.bloom.addOrUpdateCycle(
        Cycle(
          id: localOnlyCycleId,
          startDate: '2026-08-01',
          endDate: '2026-08-05',
          periodLength: 5,
          createdAt: '2026-08-01T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 6),
      );
      await s.bloom.saveDailyLog(
        DailyLog(
          date: '2026-08-15',
          mood: 'OfflineLocalOnly',
          createdAt: '2026-08-15T10:00:00Z',
          updatedAt: '2026-08-15T10:00:00Z',
        ),
      );

      // Cloud round-trip with null endDate + duplicate date representations for 2026-11-01
      final openCloudCycle = Cycle.fromJson(
        Cycle(
          id: openCloudCycleId,
          startDate: '2026-11-01',
          endDate: null,
          periodLength: 5,
          createdAt: '2026-11-01T08:00:00Z',
          updatedAt: '2026-11-01T08:00:00Z',
        ).toSupabaseJson('user-1'),
      );
      expect(openCloudCycle.endDate, isNull);

      await s.bloom.applyCloudSyncMerge(
        cloudCycles: [openCloudCycle],
        cloudDailyLogs: [
          DailyLog(
            date: '2026-11-01',
            cycleId: openCloudCycleId,
            isPeriodDay: true,
            periodDayNumber: 1,
            mood: 'OlderRow',
            createdAt: '2026-11-01T08:00:00Z',
            updatedAt: '2026-11-01T08:00:00Z',
          ),
          DailyLog(
            date: '2026-11-01T00:00:00Z',
            cycleId: openCloudCycleId,
            isPeriodDay: true,
            periodDayNumber: 1,
            mood: 'NewerRow',
            createdAt: '2026-11-01T08:00:00Z',
            updatedAt: '2026-11-01T14:00:00Z',
          ),
        ],
      );

      // Local-only cycle and DailyLog survived cloud refresh
      expect(s.bloom.cycles.any((c) => c.id == localOnlyCycleId), isTrue);
      expect(s.bloom.dailyLogs['2026-08-15']?.mood, 'OfflineLocalOnly');

      // Null endDate preserved & no synthetic observed DailyLogs created for Nov 2..5
      final restoredOpen = s.bloom.cycles.firstWhere((c) => c.id == openCloudCycleId);
      expect(restoredOpen.endDate, isNull);
      expect(s.bloom.dailyLogs.containsKey('2026-11-02'), isFalse);

      // Duplicate user/date DailyLog collapsed into 1 canonical key with newer row winning
      expect(s.bloom.dailyLogs.containsKey('2026-11-01T00:00:00Z'), isFalse);
      expect(s.bloom.dailyLogs['2026-11-01']?.mood, 'NewerRow');
    });

    test('9 & 10. Extended biomarkers round-trip consistently and 3-tier schema fallback preserves supported columns', () {
      final fullLog = DailyLog(
        date: '2026-11-15',
        flow: 'Light',
        libido: 'high',
        lhTestResult: 'peak',
        pregnancyTestResult: 'negative',
        sexActivities: const ['Unprotected sex', 'Orgasm'],
        cervicalMucus: 'egg_white',
        travelStatus: 'short_trip',
        illnessStatus: 'none',
        createdAt: '2026-11-15T08:00:00Z',
        updatedAt: '2026-11-15T09:00:00Z',
      );

      // Tier 1: Full payload contains all 7 extended fields
      final fullJson = fullLog.toSupabaseJson('user-9');
      expect(fullJson['libido'], 'high');
      expect(fullJson['lh_test_result'], 'peak');
      expect(fullJson['pregnancy_test_result'], 'negative');
      expect(fullJson['sex_activities'], ['Unprotected sex', 'Orgasm']);
      expect(fullJson['cervical_mucus'], 'egg_white');
      expect(fullJson['travel_status'], 'short_trip');
      expect(fullJson['illness_status'], 'none');

      // Deserialization round-trip matches all 7 fields
      final roundTrip = DailyLog.fromJson(fullJson);
      expect(roundTrip.libido, 'high');
      expect(roundTrip.lhTestResult, 'peak');
      expect(roundTrip.pregnancyTestResult, 'negative');
      expect(roundTrip.sexActivities, ['Unprotected sex', 'Orgasm']);
      expect(roundTrip.cervicalMucus, 'egg_white');
      expect(roundTrip.travelStatus, 'short_trip');
      expect(roundTrip.illnessStatus, 'none');

      // Tier 2: Migrated fallback preserves the 4 migrated columns while omitting the 3 unmigrated columns
      final migratedJson = fullLog.toMigratedSupabaseJson('user-9');
      expect(migratedJson['libido'], 'high');
      expect(migratedJson['lh_test_result'], 'peak');
      expect(migratedJson['pregnancy_test_result'], 'negative');
      expect(migratedJson['sex_activities'], ['Unprotected sex', 'Orgasm']);
      expect(migratedJson.containsKey('cervical_mucus'), isFalse);
      expect(migratedJson.containsKey('travel_status'), isFalse);
      expect(migratedJson.containsKey('illness_status'), isFalse);

      // Tier 3: Core fallback omits all 7 extended columns while keeping core fields
      final coreJson = fullLog.toCoreSupabaseJson('user-9');
      expect(coreJson['flow'], 'Light');
      expect(coreJson.containsKey('libido'), isFalse);
      expect(coreJson.containsKey('cervical_mucus'), isFalse);
    });

    test('12. Pregnancy and LMP history (including confirmed EDD and provenance) survive cloud sync merge', () async {
      final s = makeState();
      addTearDown(s.bloom.dispose);

      const lmpCycleId = '550e8400-e29b-41d4-a716-446655440420';
      s.bloom.addOrUpdateCycle(
        Cycle(
          id: lmpCycleId,
          startDate: '2026-09-01',
          endDate: '2026-09-05',
          periodLength: 5,
          createdAt: '2026-09-01T08:00:00Z',
          updatedAt: '2026-09-05T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 6),
      );

      final lmp = DateTime.utc(2026, 9, 1);
      final confirmedEdd = DateTime.utc(2027, 6, 10);
      final confirmDate = DateTime.utc(2026, 10, 5);
      await s.bloom.startPregnancy(
        startDate: lmp,
        confirmationDate: confirmDate,
        estimatedDueDate: confirmedEdd,
        isDueDateConfirmed: true,
        confirmationMethod: 'Ultrasound',
      );

      // Cloud refresh arrives with an older cycle snapshot
      await s.bloom.applyCloudSyncMerge(
        cloudCycles: [
          Cycle(
            id: lmpCycleId,
            startDate: '2026-09-01',
            endDate: '2026-09-04',
            periodLength: 4,
            createdAt: '2026-09-01T08:00:00Z',
            updatedAt: '2026-09-04T08:00:00Z',
          ),
        ],
      );

      // Pregnancy state, local-only confirmed EDD/provenance, and newer LMP cycle all remain intact
      expect(s.bloom.isPregnant, isTrue);
      expect(s.bloom.pregnancyStartDate, lmp);
      expect(s.bloom.estimatedDueDate, confirmedEdd);
      expect(s.bloom.isDueDateConfirmed, isTrue);
      expect(s.bloom.pregnancyConfirmationDate, confirmDate);
      expect(s.bloom.pregnancyConfirmationMethod, 'Ultrasound');
      expect(s.bloom.cycles.firstWhere((c) => c.id == lmpCycleId).endDate, '2026-09-05');
    });
  });
}
