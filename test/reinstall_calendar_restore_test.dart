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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  group('Reinstall & Cloud Calendar Data Restore', () {
    test('ensureValidCycleUuid converts timestamp IDs to valid UUIDs and keeps valid UUIDs', () {
      const legacyId = '1733018400000';
      final converted = BloomState.ensureValidCycleUuid(legacyId);
      expect(uuidPattern.hasMatch(converted), isTrue);

      const validUuid = '550e8400-e29b-41d4-a716-446655440000';
      expect(BloomState.ensureValidCycleUuid(validUuid), equals(validUuid));
    });

    test('addOrUpdateCycle normalizes non-UUID cycle id and tags daily logs with that UUID', () {
      SharedPreferences.setMockInitialValues({});
      final bloom = BloomState();
      final cycleState = CycleState();
      bloom.attachControllers(
        yoga: YogaState(),
        cycle: cycleState,
        pregnancy: PregnancyState(),
        partner: PartnerState(),
        journal: JournalState(),
        assessment: AssessmentState(),
      );

      bloom.addOrUpdateCycle(
        Cycle(
          id: '1733018400000',
          startDate: '2026-11-10',
          endDate: '2026-11-12',
          periodLength: 3,
          createdAt: '2026-11-10T08:00:00.000Z',
        ),
      );

      expect(bloom.cycles.length, 1);
      final savedCycle = bloom.cycles.first;
      expect(uuidPattern.hasMatch(savedCycle.id), isTrue);
      expect(bloom.dailyLogs['2026-11-10']?.isPeriodDay, isTrue);
      expect(bloom.dailyLogs['2026-11-10']?.cycleId, equals(savedCycle.id));
      expect(bloom.dailyLogs['2026-11-12']?.periodDayNumber, 3);
    });

    test('reconstructCyclesFromDailyLogs recovers period spans when period_logs is empty', () {
      final dailyLogs = <String, DailyLog>{
        '2026-10-05': DailyLog(
          date: '2026-10-05',
          isPeriodDay: true,
          periodDayNumber: 1,
          createdAt: '2026-10-05T08:00:00Z',
          updatedAt: '2026-10-05T08:00:00Z',
        ),
        '2026-10-06': DailyLog(
          date: '2026-10-06',
          isPeriodDay: true,
          periodDayNumber: 2,
          createdAt: '2026-10-06T08:00:00Z',
          updatedAt: '2026-10-06T08:00:00Z',
        ),
        '2026-10-07': DailyLog(
          date: '2026-10-07',
          isPeriodDay: true,
          periodDayNumber: 3,
          createdAt: '2026-10-07T08:00:00Z',
          updatedAt: '2026-10-07T08:00:00Z',
        ),
        '2026-11-03': DailyLog(
          date: '2026-11-03',
          isPeriodDay: true,
          periodDayNumber: 1,
          createdAt: '2026-11-03T08:00:00Z',
          updatedAt: '2026-11-03T08:00:00Z',
        ),
      };

      final restored = BloomState.reconstructCyclesFromDailyLogs([], dailyLogs);
      expect(restored.length, 2);
      // Sorted descending by startDate
      expect(restored[0].startDate, '2026-11-03');
      expect(restored[0].endDate, '2026-11-03');
      expect(restored[0].periodLength, 1);

      expect(restored[1].startDate, '2026-10-05');
      expect(restored[1].endDate, '2026-10-07');
      expect(restored[1].periodLength, 3);
      expect(uuidPattern.hasMatch(restored[1].id), isTrue);
    });

    test('Cycle.fromJson normalizes ISO timestamp dates to YYYY-MM-DD', () {
      final cycle = Cycle.fromJson({
        'id': '550e8400-e29b-41d4-a716-446655440000',
        'start_date': '2026-11-10T00:00:00.000Z',
        'end_date': '2026-11-14T00:00:00.000Z',
        'period_length': 5,
        'cycle_length': 28,
      });

      expect(cycle.startDate, '2026-11-10');
      expect(cycle.endDate, '2026-11-14');
      expect(cycle.periodLength, 5);
      expect(cycle.cycleLength, 28);
    });

    test('DailyLog.toSupabaseJson includes primary key id and normalized YYYY-MM-DD date', () {
      final log = DailyLog(
        date: '2026-12-02T10:30:00.000Z',
        isPeriodDay: true,
        periodDayNumber: 1,
        flow: 'Medium',
        symptoms: const ['Cramps'],
        createdAt: '2026-12-02T10:30:00.000Z',
        updatedAt: '2026-12-02T10:30:00.000Z',
      );

      final payload = log.toSupabaseJson('user-123');
      expect(payload['id'], 'user-123_2026-12-02');
      expect(payload['user_id'], 'user-123');
      expect(payload['date'], '2026-12-02');
      expect(payload['is_period_day'], isTrue);
    });
  });
}
