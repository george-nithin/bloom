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
import 'package:bloom/utils/cycle_validator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final fixedRefDate = DateTime.utc(2026, 12, 6);

  BloomState makeState() {
    SharedPreferences.setMockInitialValues({});
    final state = BloomState();
    state.attachControllers(
      yoga: YogaState(),
      cycle: CycleState(),
      pregnancy: PregnancyState(),
      partner: PartnerState(),
      journal: JournalState(),
      assessment: AssessmentState(),
    );
    return state;
  }

  group('Phase 2.3 — Cycle Write Validation, Duplicate Prevention & Overlap Protection', () {
    test('1 & 2. One-day period and valid multi-day periods (up to 15 days) are accepted; out-of-range and malformed dates are rejected', () {
      final bloom = makeState();
      addTearDown(bloom.dispose);

      // 1-day period
      final oneDay = bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440201',
          startDate: '2026-08-01',
          endDate: '2026-08-01',
          periodLength: 1,
          createdAt: '2026-08-01T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(oneDay.saved, isTrue);
      expect(oneDay.validation.isValid, isTrue);
      expect(oneDay.savedCycle!.startDate, '2026-08-01');
      expect(oneDay.savedCycle!.endDate, '2026-08-01');
      expect(bloom.getDailyLog('2026-08-01').isPeriodDay, isTrue);

      // Valid multi-day period (5 days)
      final multiDay = bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440202',
          startDate: '2026-09-01',
          endDate: '2026-09-05',
          periodLength: 5,
          createdAt: '2026-09-01T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(multiDay.saved, isTrue);
      expect(multiDay.savedCycle!.endDate, '2026-09-05');
      expect(bloom.cycles.length, 2);

      // Out-of-range duration (> 15 days) rejected
      final tooLong = bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440203',
          startDate: '2026-10-01',
          endDate: '2026-10-20',
          periodLength: 20,
          createdAt: '2026-10-01T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(tooLong.saved, isFalse);
      expect(
        tooLong.validation.errors.any(
          (e) => e.code == CycleValidationIssueCode.periodLengthOutOfRange,
        ),
        isTrue,
      );

      // Missing / impossible calendar start date rejected
      final emptyStart = bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440204',
          startDate: '',
          createdAt: '2026-10-01T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(emptyStart.saved, isFalse);
      expect(
        emptyStart.validation.errors.first.code,
        CycleValidationIssueCode.missingStartDate,
      );

      final impossibleDate = bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440205',
          startDate: '2026-02-30',
          createdAt: '2026-10-01T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(impossibleDate.saved, isFalse);
      expect(
        impossibleDate.validation.errors.first.code,
        CycleValidationIssueCode.invalidStartDate,
      );
      expect(bloom.cycles.length, 2);
    });

    test('3 & 4. End date before start date and future start dates are rejected without mutating state', () {
      final bloom = makeState();
      addTearDown(bloom.dispose);

      int notifications = 0;
      bloom.addListener(() => notifications++);

      // End date before start date
      final inverted = bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440206',
          startDate: '2026-10-10',
          endDate: '2026-10-08',
          createdAt: '2026-10-10T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(inverted.saved, isFalse);
      expect(
        inverted.validation.errors.first.code,
        CycleValidationIssueCode.endBeforeStart,
      );

      // Future start date rejected by default
      final futureRejected = bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440207',
          startDate: '2026-12-20',
          endDate: '2026-12-24',
          periodLength: 5,
          createdAt: '2026-12-06T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(futureRejected.saved, isFalse);
      expect(
        futureRejected.validation.errors.first.code,
        CycleValidationIssueCode.futureStartDate,
      );
      expect(bloom.cycles, isEmpty);
      expect(notifications, 0);

      // Explicitly permitted future use case works when allowFutureStartDate: true
      final futureAllowed = bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440207',
          startDate: '2026-12-20',
          createdAt: '2026-12-06T08:00:00.000Z',
        ),
        allowFutureStartDate: true,
        referenceDate: fixedRefDate,
      );
      expect(futureAllowed.saved, isTrue);
      expect(bloom.cycles.length, 1);
    });

    test('5, 6, 7 & 12. Duplicate start date with different UUID resolves to existing ID, is idempotent, and avoids zero-day intervals in statistics', () {
      final bloom = makeState();
      addTearDown(bloom.dispose);

      const originalId = '550e8400-e29b-41d4-a716-446655440210';
      const secondCycleId = '550e8400-e29b-41d4-a716-446655440211';
      const duplicateUuid = '550e8400-e29b-41d4-a716-446655440299';

      // Cycle 1: Sep 1..5
      final first = bloom.addOrUpdateCycle(
        Cycle(
          id: originalId,
          startDate: '2026-09-01',
          endDate: '2026-09-05',
          periodLength: 5,
          createdAt: '2026-09-01T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(first.saved, isTrue);
      expect(first.savedCycle!.id, originalId);

      // Cycle 2: Sep 29..Oct 3 (28-day cycle interval)
      final second = bloom.addOrUpdateCycle(
        Cycle(
          id: secondCycleId,
          startDate: '2026-09-29',
          endDate: '2026-10-03',
          periodLength: 5,
          createdAt: '2026-09-29T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(second.saved, isTrue);
      expect(bloom.cyLen, 28);

      // Submit duplicate startDate (with timestamp suffix and a brand new UUID)
      final dup = bloom.addOrUpdateCycle(
        Cycle(
          id: duplicateUuid,
          startDate: '2026-09-01T15:30:00.000Z',
          endDate: '2026-09-06',
          periodLength: 6,
          createdAt: '2026-10-10T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(dup.saved, isTrue);
      expect(dup.resolvedDuplicateByStartDate, isTrue);
      expect(dup.savedCycle!.id, originalId);
      expect(dup.savedCycle!.createdAt, '2026-09-01T08:00:00.000Z');
      expect(dup.savedCycle!.startDate, '2026-09-01');
      expect(dup.savedCycle!.endDate, '2026-09-06');

      // Repeated identical submission is idempotent
      final repeat = bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440288',
          startDate: '2026-09-01',
          endDate: '2026-09-06',
          periodLength: 6,
          createdAt: '2026-10-12T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(repeat.saved, isTrue);
      expect(repeat.savedCycle!.id, originalId);

      // Still exactly 2 cycles; no duplicate and no 0-day interval in cyLen
      expect(bloom.cycles.length, 2);
      expect(bloom.cyLen, 28);
    });

    test('8, 9 & 11. Overlapping intervals are detected using Phase 2.1 bounded null-endDate logic without destructively modifying history', () {
      final bloom = makeState();
      addTearDown(bloom.dispose);

      const openId = '550e8400-e29b-41d4-a716-446655440220';

      // Open-ended cycle (endDate == null, periodLength == 4 -> bounded effective Oct 1..4)
      final openRes = bloom.addOrUpdateCycle(
        Cycle(
          id: openId,
          startDate: '2026-10-01',
          endDate: null,
          periodLength: 4,
          createdAt: '2026-10-01T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(openRes.saved, isTrue);
      expect(openRes.savedCycle!.endDate, isNull); // Raw null preserved

      // Cycle starting Oct 3 overlaps bounded effective Oct 1..4 -> blocked by default with warning
      final overlapping = bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440221',
          startDate: '2026-10-03',
          endDate: '2026-10-07',
          periodLength: 5,
          createdAt: '2026-10-03T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(overlapping.saved, isFalse);
      expect(overlapping.validation.isValid, isTrue); // Warning, not hard error
      expect(overlapping.validation.hasOverlap, isTrue);
      expect(overlapping.validation.overlappingCycleIds, contains(openId));
      // Existing record untouched
      expect(bloom.cycles.length, 1);
      expect(bloom.cycles.first.id, openId);
      expect(bloom.cycles.first.endDate, isNull);

      // Cycle starting Oct 29 is AFTER bounded Oct 1..4 -> NOT flagged as overlapping
      // (proves null endDate is NOT treated as an indefinite period)
      final nonOverlapping = bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440222',
          startDate: '2026-10-29',
          endDate: '2026-11-02',
          periodLength: 5,
          createdAt: '2026-10-29T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(nonOverlapping.saved, isTrue);
      expect(nonOverlapping.validation.hasOverlap, isFalse);
      expect(bloom.cycles.length, 2);

      // Explicit user confirmation (allowOverlap: true) keeps BOTH records without merging/overwriting
      final confirmedOverlap = bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440223',
          startDate: '2026-10-03',
          endDate: '2026-10-07',
          periodLength: 5,
          createdAt: '2026-10-03T08:00:00.000Z',
        ),
        allowOverlap: true,
        referenceDate: fixedRefDate,
      );
      expect(confirmedOverlap.saved, isTrue);
      expect(confirmedOverlap.validation.hasOverlap, isTrue);
      expect(bloom.cycles.length, 3);
      expect(bloom.cycles.any((c) => c.id == openId && c.endDate == null), isTrue);
    });

    test('10. Existing DailyLogs and biomarkers are preserved on cycle update and duplicate start-date resolution', () async {
      final bloom = makeState();
      addTearDown(bloom.dispose);

      const cycleId = '550e8400-e29b-41d4-a716-446655440230';
      bloom.addOrUpdateCycle(
        Cycle(
          id: cycleId,
          startDate: '2026-11-01',
          endDate: '2026-11-04',
          periodLength: 4,
          createdAt: '2026-11-01T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );

      // Attach rich biomarkers on 2026-11-02
      await bloom.saveDailyLog(
        DailyLog(
          date: '2026-11-02',
          cycleId: cycleId,
          isPeriodDay: true,
          periodDayNumber: 2,
          flow: 'Heavy',
          painLevel: 4,
          symptoms: const ['Cramps', 'Fatigue'],
          mood: 'Calm',
          temperature: 36.6,
          libido: 'Low',
          lhTestResult: 'Negative',
          pregnancyTestResult: 'Negative',
          sexActivities: const ['Protected'],
          cervicalMucus: 'Dry',
          travelStatus: 'None',
          illnessStatus: 'None',
          notes: [
            NoteEntry(text: 'Keep this biomarker note', timestamp: '2026-11-02T09:00:00.000Z'),
          ],
          createdAt: '2026-11-02T08:00:00.000Z',
          updatedAt: '2026-11-02T09:00:00.000Z',
        ),
      );

      // Re-submit the same start date with a different UUID and extended endDate
      final updated = bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440298',
          startDate: '2026-11-01',
          endDate: '2026-11-05',
          periodLength: 5,
          createdAt: '2026-11-05T08:00:00.000Z',
        ),
        referenceDate: fixedRefDate,
      );
      expect(updated.saved, isTrue);
      expect(updated.savedCycle!.id, cycleId);

      final log = bloom.getDailyLog('2026-11-02');
      expect(log.cycleId, cycleId);
      expect(log.isPeriodDay, isTrue);
      expect(log.periodDayNumber, 2);
      expect(log.flow, 'Heavy');
      expect(log.painLevel, 4);
      expect(log.symptoms, containsAll(['Cramps', 'Fatigue']));
      expect(log.mood, 'Calm');
      expect(log.temperature, 36.6);
      expect(log.libido, 'Low');
      expect(log.lhTestResult, 'Negative');
      expect(log.pregnancyTestResult, 'Negative');
      expect(log.sexActivities, ['Protected']);
      expect(log.cervicalMucus, 'Dry');
      expect(log.travelStatus, 'None');
      expect(log.illnessStatus, 'None');
      expect(log.notes.single.text, 'Keep this biomarker note');
    });
  });
}
