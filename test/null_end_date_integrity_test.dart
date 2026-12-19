import 'package:bloom/features/cycle/cycle_repository.dart';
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

BloomState _createWiredState() {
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

  group('Phase 2.1 — Null endDate Data Integrity', () {
    test('1 & 4. Open-ended cycle does not classify future dates as period days and preserves null endDate', () {
      SharedPreferences.setMockInitialValues({});
      final bloom = _createWiredState();
      const id = '550e8400-e29b-41d4-a716-446655440101';

      bloom.addOrUpdateCycle(
        Cycle(
          id: id,
          startDate: '2026-06-01',
          endDate: null,
          periodLength: 5,
          createdAt: '2026-06-01T08:00:00.000Z',
        ),
      );

      // Future ovulation day (Day 14 = 2026-06-14) must NOT be classified as a period day
      final day14Log = bloom.getDailyLog('2026-06-14');
      expect(day14Log.isPeriodDay, isFalse);
      expect(day14Log.isPeriodDayAssumed, isFalse);

      final repo = CycleRepository(bloom);
      final predDay14 = repo.getDayState(DateTime(2026, 6, 14));
      expect(predDay14.isLoggedPeriod, isFalse);
      expect(predDay14.isPredictedPeriod, isFalse);
      repo.dispose();

      // Original endDate and ID remain completely untouched
      expect(bloom.cycles.first.id, id);
      expect(bloom.cycles.first.endDate, isNull);
    });

    test('2, 3 & 6. Null endDate with recordedPeriodLength bounds accurately and distinguishes observed vs assumed', () {
      SharedPreferences.setMockInitialValues({});
      final bloom = _createWiredState();

      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440102',
          startDate: '2026-06-01',
          endDate: null,
          periodLength: 3, // valid recorded period length (Jun 1..3)
          createdAt: '2026-06-01T08:00:00.000Z',
        ),
      );

      // Day 1 (recorded startDate) is explicitly observed
      final day1 = bloom.getDailyLog('2026-06-01');
      expect(day1.isPeriodDay, isTrue);
      expect(day1.isPeriodDayAssumed, isFalse);
      expect(day1.periodDayNumber, 1);

      // Days 2..3 inside recordedPeriodLength are bounded & marked assumed (NOT persisted as synthetic observed rows)
      expect(bloom.dailyLogs.containsKey('2026-06-02'), isFalse);
      final day3 = bloom.getDailyLog('2026-06-03');
      expect(day3.isPeriodDay, isTrue);
      expect(day3.isPeriodDayAssumed, isTrue);
      expect(day3.periodDayNumber, 3);

      // Day 4 (beyond recordedPeriodLength=3) is NOT a period day
      final day4 = bloom.getDailyLog('2026-06-04');
      expect(day4.isPeriodDay, isFalse);
      expect(day4.isPeriodDayAssumed, isFalse);
      expect(bloom.cycles.first.endDate, isNull);
    });

    test('7. Null endDate without recordedPeriodLength uses documented fallback (pLen / 5 days)', () {
      SharedPreferences.setMockInitialValues({});
      final bloom = _createWiredState();
      bloom.updateCyclePreferences(4); // fallback pLen = 4

      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440103',
          startDate: '2026-06-01',
          endDate: null,
          periodLength: null,
          createdAt: '2026-06-01T08:00:00.000Z',
        ),
      );

      // Inside fallback 4 days (Jun 1..4)
      final day4 = bloom.getDailyLog('2026-06-04');
      expect(day4.isPeriodDay, isTrue);
      expect(day4.isPeriodDayAssumed, isTrue);
      expect(day4.periodDayNumber, 4);

      // Beyond fallback 4 days (Jun 5)
      final day5 = bloom.getDailyLog('2026-06-05');
      expect(day5.isPeriodDay, isFalse);
      expect(bloom.cycles.first.endDate, isNull);
    });

    test('5. User-entered DailyLog observations take precedence over generated defaults', () async {
      SharedPreferences.setMockInitialValues({});
      final bloom = _createWiredState();

      // User records biomarkers on Day 3 before or alongside an open-ended cycle
      await bloom.saveDailyLog(
        DailyLog(
          date: '2026-06-03',
          isPeriodDay: false,
          temperature: 36.65,
          lhTestResult: 'positive',
          cervicalMucus: 'egg_white',
          symptoms: const ['Mild cramps'],
          createdAt: '2026-06-03T07:00:00.000Z',
          updatedAt: '2026-06-03T07:00:00.000Z',
        ),
      );

      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440104',
          startDate: '2026-06-01',
          endDate: null,
          periodLength: 5,
          createdAt: '2026-06-01T08:00:00.000Z',
        ),
      );

      final retrieved = bloom.getDailyLog('2026-06-03');
      expect(retrieved.isPeriodDay, isFalse);
      expect(retrieved.temperature, 36.65);
      expect(retrieved.lhTestResult, 'positive');
      expect(retrieved.cervicalMucus, 'egg_white');
      expect(retrieved.symptoms, ['Mild cramps']);
    });

    test('8. Reopening restored cycle data preserves null endDate and does not fabricate an observed end date', () async {
      SharedPreferences.setMockInitialValues({});
      final bloom = _createWiredState();
      const id = '550e8400-e29b-41d4-a716-446655440105';

      bloom.addOrUpdateCycle(
        Cycle(
          id: id,
          startDate: '2026-06-01',
          endDate: null,
          periodLength: 5,
          createdAt: '2026-06-01T08:00:00.000Z',
        ),
      );

      // Run cloud-restore reconstruction over persisted cycles + daily logs
      final reconstructed = BloomState.reconstructCyclesFromDailyLogs(
        bloom.cycles,
        bloom.dailyLogs,
      );
      expect(reconstructed.length, 1);
      expect(reconstructed.first.id, id);
      expect(reconstructed.first.endDate, isNull);

      // Also verify JSON round-trip preserves null endDate verbatim
      final roundTripped = Cycle.fromJson(reconstructed.first.toJson());
      expect(roundTripped.id, id);
      expect(roundTripped.endDate, isNull);
    });
  });
}
