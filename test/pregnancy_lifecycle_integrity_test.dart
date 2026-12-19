import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/features/cycle/cycle_repository.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';
import 'package:bloom/models/pregnancy_outcome.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ({BloomState bloom, CycleState cycle, PregnancyState pregnancy}) makeState({
    Map<String, Object> initialPrefs = const {},
  }) {
    SharedPreferences.setMockInitialValues(initialPrefs);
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

  group('Phase 2.4 — Pregnancy Lifecycle & LMP Data Integrity', () {
    test('1, 2, 3 & 4. Starting pregnancy preserves LMP cycle, DailyLogs/biomarkers, syncs PregnancyState with 1 notification, and suppresses cycle predictions', () async {
      final s = makeState();
      addTearDown(s.bloom.dispose);

      const prevCycleId = '550e8400-e29b-41d4-a716-446655440301';
      const lmpCycleId = '550e8400-e29b-41d4-a716-446655440302';

      s.bloom.addOrUpdateCycle(
        Cycle(
          id: prevCycleId,
          startDate: '2026-08-01',
          endDate: '2026-08-05',
          periodLength: 5,
          createdAt: '2026-08-01T08:00:00.000Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 6),
      );
      s.bloom.addOrUpdateCycle(
        Cycle(
          id: lmpCycleId,
          startDate: '2026-09-01',
          endDate: '2026-09-05',
          periodLength: 5,
          createdAt: '2026-09-01T08:00:00.000Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 6),
      );

      // Attach rich biomarkers on LMP start date
      await s.bloom.saveDailyLog(
        DailyLog(
          date: '2026-09-01',
          cycleId: lmpCycleId,
          isPeriodDay: true,
          periodDayNumber: 1,
          flow: 'Medium',
          painLevel: 3,
          symptoms: const ['Cramps'],
          mood: 'Calm',
          temperature: 36.5,
          lhTestResult: 'Negative',
          pregnancyTestResult: 'Positive',
          cervicalMucus: 'Creamy',
          notes: [
            NoteEntry(text: 'Original LMP log', timestamp: '2026-09-01T09:00:00.000Z'),
          ],
          createdAt: '2026-09-01T08:00:00.000Z',
          updatedAt: '2026-09-01T09:00:00.000Z',
        ),
      );

      // Allow constructor async initialization to settle before counting notifications
      await Future.delayed(const Duration(milliseconds: 100));

      int bloomNotifications = 0;
      s.bloom.addListener(() => bloomNotifications++);

      final lmpDate = DateTime.utc(2026, 9, 1);
      final confirmDate = DateTime.utc(2026, 10, 5);
      final confirmedEdd = DateTime.utc(2027, 6, 10);

      await s.bloom.startPregnancy(
        startDate: lmpDate,
        confirmationDate: confirmDate,
        estimatedDueDate: confirmedEdd,
        isDueDateConfirmed: true,
        confirmationMethod: 'Ultrasound',
      );

      // Single BloomState notification (no duplicate mirror cascade)
      expect(bloomNotifications, 1);

      // 1. Original LMP cycle and historical cycles preserved with stable IDs
      expect(s.bloom.cycles.length, 2);
      expect(s.bloom.cycles.any((c) => c.id == lmpCycleId && c.startDate == '2026-09-01'), isTrue);
      expect(s.bloom.cycles.any((c) => c.id == prevCycleId && c.startDate == '2026-08-01'), isTrue);

      // 2. LMP DailyLogs and biomarkers preserved (even if removePeriodLogsDuringPregnancy is called)
      s.bloom.removePeriodLogsDuringPregnancy();
      final lmpLog = s.bloom.getDailyLog('2026-09-01');
      expect(lmpLog.isPeriodDay, isTrue);
      expect(lmpLog.cycleId, lmpCycleId);
      expect(lmpLog.flow, 'Medium');
      expect(lmpLog.symptoms, contains('Cramps'));
      expect(lmpLog.pregnancyTestResult, 'Positive');
      expect(lmpLog.cervicalMucus, 'Creamy');
      expect(lmpLog.notes.single.text, 'Original LMP log');

      // 3. PregnancyState and BloomState remain consistent
      expect(s.bloom.isPregnant, isTrue);
      expect(s.pregnancy.isPregnant, isTrue);
      expect(s.pregnancy.pregnancyStartDate, lmpDate);
      expect(s.pregnancy.estimatedDueDate, confirmedEdd);
      expect(s.pregnancy.isDueDateConfirmed, isTrue);
      expect(s.pregnancy.pregnancyConfirmationDate, confirmDate);
      expect(s.pregnancy.pregnancyConfirmationMethod, 'Ultrasound');

      // 4. Pre-pregnancy cycle predictions do not leak into current pregnancy calculations
      final cycInfo = s.bloom.cycInfo(referenceDate: DateTime.utc(2026, 11, 10));
      expect(cycInfo.phase, 'PREGNANCY');

      final repo = CycleRepository(s.bloom);
      addTearDown(repo.dispose);
      expect(repo.intelligenceService.cyclePrediction, isNull);
      expect(repo.intelligenceService.ovulationPrediction, isNull);
      expect(repo.intelligenceService.fertileWindow, isNull);
      expect(repo.getDayState(DateTime.utc(2026, 10, 1)).isPredictedPeriod, isFalse);
      expect(repo.getDayState(DateTime.utc(2026, 10, 1)).isPregnancy, isTrue);
    });

    test('5, 6 & 7. Confirmed EDD, confirmation date, and confirmation method are preserved across state updates and LMP edits unless explicitly changed', () async {
      final s = makeState();
      addTearDown(s.bloom.dispose);

      final initialLmp = DateTime.utc(2026, 9, 1);
      final confirmDate = DateTime.utc(2026, 10, 4);
      final confirmedEdd = DateTime.utc(2027, 6, 12);

      await s.bloom.startPregnancy(
        startDate: initialLmp,
        confirmationDate: confirmDate,
        estimatedDueDate: confirmedEdd,
        isDueDateConfirmed: true,
        confirmationMethod: 'Ultrasound',
      );

      // Calling legacy updatePregnancyState(true, ...) while already pregnant must NOT wipe confirmed EDD or metadata
      final adjustedLmp = DateTime.utc(2026, 9, 3);
      await s.bloom.updatePregnancyState(true, adjustedLmp);
      expect(s.bloom.pregnancyStartDate, adjustedLmp);
      expect(s.bloom.estimatedDueDate, confirmedEdd);
      expect(s.bloom.isDueDateConfirmed, isTrue);
      expect(s.bloom.pregnancyConfirmationDate, confirmDate);
      expect(s.bloom.pregnancyConfirmationMethod, 'Ultrasound');

      // Explicitly editing only LMP via updatePregnancyDates still protects confirmed EDD
      final editedLmp = DateTime.utc(2026, 9, 5);
      await s.bloom.updatePregnancyDates(startDate: editedLmp);
      expect(s.bloom.pregnancyStartDate, editedLmp);
      expect(s.bloom.estimatedDueDate, confirmedEdd);
      expect(s.bloom.isDueDateConfirmed, isTrue);
      expect(s.bloom.pregnancyConfirmationDate, confirmDate);
      expect(s.bloom.pregnancyConfirmationMethod, 'Ultrasound');

      // Explicitly editing confirmed EDD updates only EDD while preserving confirmation date & method
      final newConfirmedEdd = DateTime.utc(2027, 6, 15);
      await s.bloom.updatePregnancyDates(
        estimatedDueDate: newConfirmedEdd,
        isDueDateConfirmed: true,
      );
      expect(s.bloom.estimatedDueDate, newConfirmedEdd);
      expect(s.bloom.isDueDateConfirmed, isTrue);
      expect(s.bloom.pregnancyConfirmationDate, confirmDate);
      expect(s.bloom.pregnancyConfirmationMethod, 'Ultrasound');

      // Unconfirmed (estimated) EDD DOES recalculate when LMP changes
      await s.bloom.updatePregnancyDates(isDueDateConfirmed: false);
      final newLmpForEstimated = DateTime.utc(2026, 9, 10);
      await s.bloom.updatePregnancyDates(startDate: newLmpForEstimated);
      expect(
        s.bloom.estimatedDueDate,
        DateTime.utc(2026, 9, 10 + 280),
      );
      expect(s.bloom.isDueDateConfirmed, isFalse);
    });

    test('8 & 10. Pregnancy offboarding calculates actual gestational age at end and preserves cycle and outcome history', () async {
      final s = makeState();
      addTearDown(s.bloom.dispose);

      const lmpCycleId = '550e8400-e29b-41d4-a716-446655440310';
      s.bloom.addOrUpdateCycle(
        Cycle(
          id: lmpCycleId,
          startDate: '2026-03-01',
          endDate: '2026-03-05',
          periodLength: 5,
          createdAt: '2026-03-01T08:00:00.000Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 6),
      );

      final lmp = DateTime.utc(2026, 3, 1);
      final birthDate = DateTime.utc(2026, 12, 6); // 280 days -> 40 completed weeks

      await s.bloom.startPregnancy(
        startDate: lmp,
        confirmationDate: DateTime.utc(2026, 4, 5),
        estimatedDueDate: DateTime.utc(2026, 12, 6),
        isDueDateConfirmed: true,
        confirmationMethod: 'Home Test',
      );

      // Even if a caller passes gestationalAgeAtEnd: 0, endPregnancy resolves actual weeks
      await s.bloom.endPregnancy(
        PregnancyOutcome(
          startDate: lmp,
          endDate: birthDate,
          gestationalAgeAtEnd: 0,
          expectedDueDate: s.bloom.estimatedDueDate,
          actualOutcome: 'Birth',
          userSelectedReason: 'Gave birth',
          postpartumJourneyStarted: true,
        ),
      );

      expect(s.bloom.isPregnant, isFalse);
      expect(s.pregnancy.isPregnant, isFalse);
      expect(s.bloom.isPostpartum, isTrue);
      expect(s.pregnancy.isPostpartum, isTrue);
      expect(s.bloom.pregnancyOutcomes.length, 1);
      expect(s.pregnancy.pregnancyOutcomes.length, 1);
      expect(s.bloom.pregnancyOutcomes.first.gestationalAgeAtEnd, 40);
      expect(s.bloom.pregnancyOutcomes.first.actualOutcome, 'Birth');
      // Cycle history remains completely intact
      expect(s.bloom.cycles.length, 1);
      expect(s.bloom.cycles.first.id, lmpCycleId);
    });

    test('9. Pregnancy state (including confirmed EDD flag, provenance, and outcomes) survives SharedPreferences reload', () async {
      final s1 = makeState();

      final lmp = DateTime.utc(2026, 9, 1);
      final confirmDate = DateTime.utc(2026, 10, 4);
      final confirmedEdd = DateTime.utc(2027, 6, 11);

      await s1.bloom.startPregnancy(
        startDate: lmp,
        confirmationDate: confirmDate,
        estimatedDueDate: confirmedEdd,
        isDueDateConfirmed: true,
        confirmationMethod: 'Clinical Blood Test',
      );
      s1.bloom.dispose();

      // Reload into a fresh BloomState + PregnancyState from persisted SharedPreferences
      final bloom2 = BloomState();
      final preg2 = PregnancyState();
      bloom2.attachControllers(
        yoga: YogaState(),
        cycle: CycleState(),
        pregnancy: preg2,
        partner: PartnerState(),
        journal: JournalState(),
        assessment: AssessmentState(),
      );
      addTearDown(bloom2.dispose);
      // BloomState constructor invokes _loadState() asynchronously
      await Future.delayed(const Duration(milliseconds: 150));

      expect(bloom2.isPregnant, isTrue);
      expect(bloom2.pregnancyStartDate, lmp);
      expect(bloom2.estimatedDueDate, confirmedEdd);
      expect(bloom2.isDueDateConfirmed, isTrue);
      expect(bloom2.pregnancyConfirmationDate, confirmDate);
      expect(bloom2.pregnancyConfirmationMethod, 'Clinical Blood Test');

      expect(preg2.isPregnant, isTrue);
      expect(preg2.pregnancyStartDate, lmp);
      expect(preg2.estimatedDueDate, confirmedEdd);
      expect(preg2.isDueDateConfirmed, isTrue);
      expect(preg2.pregnancyConfirmationDate, confirmDate);
      expect(preg2.pregnancyConfirmationMethod, 'Clinical Blood Test');
    });
  });
}
