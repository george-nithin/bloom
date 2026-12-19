import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:bloom/models/cycle.dart';
import 'package:bloom/models/daily_log.dart';
import 'package:bloom/models/pregnancy_outcome.dart';
import 'package:bloom/state/assessment_state.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/state/cycle_state.dart';
import 'package:bloom/state/journal_state.dart';
import 'package:bloom/state/partner_state.dart';
import 'package:bloom/state/pregnancy_state.dart';
import 'package:bloom/state/reproductive_input_adapter.dart';
import 'package:bloom/state/yoga_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  BloomState makeState() {
    SharedPreferences.setMockInitialValues({});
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

  group('Phase 3.2 — ReproductiveInputAdapter Mapping & SSOT Compatibility', () {
    test('1. Empty input maps safely and yields insufficientData in ReproductiveHealthEngine', () {
      final bloom = makeState();
      addTearDown(bloom.dispose);

      final input = ReproductiveInputAdapter.fromBloomState(bloom);
      expect(input.cycles, isEmpty);
      expect(input.biomarkerLogs, isEmpty);
      expect(input.fallbackCycleLength, 28);
      expect(input.fallbackPeriodLength, 5);
      expect(input.pregnancy.isPregnant, isFalse);
      expect(input.pregnancy.isPostpartum, isFalse);
      expect(input.pregnancy.history, isEmpty);

      final engine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 12, 6),
      );
      final history = engine.normalize(input);
      final pred = engine.predictNextPeriod(history);
      expect(pred.value, isNull);
      expect(pred.missingData, contains(MissingDataReason.noCyclesLogged));
    });

    test('2, 3 & 18. Single cycle and realistic multi-cycle history map cleanly and execute end-to-end in SSOT engine', () {
      // Single cycle
      final singleInput = ReproductiveInputAdapter.fromRawData(
        cycles: [
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440601',
            startDate: '2026-11-10',
            endDate: '2026-11-14',
            periodLength: 5,
            cycleLength: 29,
            createdAt: '2026-11-10T08:00:00Z',
          ),
        ],
        dailyLogs: const {},
        fallbackCycleLength: 29,
        fallbackPeriodLength: 5,
      );
      expect(singleInput.cycles.length, 1);
      expect(singleInput.cycles.single.recordedCycleLength, 29);

      final engine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 11, 20),
      );
      final singleHistory = engine.normalize(singleInput);
      final singleStats = engine.computeStatistics(singleHistory);
      expect(singleStats.value!.usedFallbackCycleLength, isTrue);
      expect(singleStats.value!.effectiveCycleLength, 29);

      // Realistic 4-cycle history (28, 28, 28)
      final multiInput = ReproductiveInputAdapter.fromRawData(
        cycles: [
          Cycle(id: 'c1', startDate: '2026-08-01', endDate: '2026-08-05', periodLength: 5, createdAt: '2026-08-01T08:00:00Z'),
          Cycle(id: 'c2', startDate: '2026-08-29', endDate: '2026-09-02', periodLength: 5, createdAt: '2026-08-29T08:00:00Z'),
          Cycle(id: 'c3', startDate: '2026-09-26', endDate: '2026-09-30', periodLength: 5, createdAt: '2026-09-26T08:00:00Z'),
          Cycle(id: 'c4', startDate: '2026-10-24', endDate: '2026-10-28', periodLength: 5, createdAt: '2026-10-24T08:00:00Z'),
        ],
        dailyLogs: const {},
      );
      final multiEngine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 11, 5),
      );
      final multiHistory = multiEngine.normalize(multiInput);
      final multiStats = multiEngine.computeStatistics(multiHistory);
      expect(multiStats.value!.effectiveCycleLength, 28);
      expect(multiStats.value!.usedFallbackCycleLength, isFalse);

      final nextPred = multiEngine.predictNextPeriod(multiHistory, statisticsResult: multiStats);
      expect(nextPred.value!.predictedStartDate, const CalendarDate(2026, 11, 21));
      final fertile = multiEngine.computeCurrentFertileWindow(multiHistory, statisticsResult: multiStats);
      expect(fertile.value!.lengthInDays, 6);
      final dayState = multiEngine.resolveDay(multiHistory, const CalendarDate(2026, 11, 5));
      expect(dayState.cycleDay.value, 13);
    });

    test('4 & 15. Irregular cycle history and invalid dates are preserved verbatim without silent repair', () {
      final input = ReproductiveInputAdapter.fromRawData(
        cycles: [
          Cycle(id: 'irr-1', startDate: '2026-06-01', endDate: '2026-06-05', periodLength: 5, createdAt: '2026-06-01T08:00:00Z'),
          Cycle(id: 'irr-2', startDate: '2026-07-12', endDate: '2026-07-17', periodLength: 6, createdAt: '2026-07-12T08:00:00Z'), // 41d
          Cycle(id: 'irr-3', startDate: '2026-08-03', endDate: '2026-08-06', periodLength: 4, createdAt: '2026-08-03T08:00:00Z'), // 22d
          Cycle(id: 'bad-start', startDate: '2026-02-30', endDate: '2026-03-04', createdAt: ''),
          Cycle(id: 'bad-end', startDate: '2026-09-01', endDate: 'INVALID', createdAt: ''),
        ],
        dailyLogs: {
          'not-a-date': DailyLog(
            date: 'not-a-date',
            temperature: 36.6,
            createdAt: '',
            updatedAt: '',
          ),
        },
      );

      // Raw cycle strings preserved untouched (adapter never rewrites invalid dates)
      expect(input.cycles.length, 5);
      expect(input.cycles.firstWhere((c) => c.id == 'bad-start').startDateRaw, '2026-02-30');
      expect(input.cycles.firstWhere((c) => c.id == 'bad-end').endDateRaw, 'INVALID');
      expect(input.biomarkerLogs, isEmpty);

      final engine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 9, 10),
      );
      final history = engine.normalize(input);
      expect(history.issues.any((i) => i.type == CycleDataIssueType.invalidStartDate), isTrue);
      expect(history.issues.any((i) => i.type == CycleDataIssueType.invalidEndDate), isTrue);
      final stats = engine.computeStatistics(history);
      expect(stats.value!.variationSpreadDays, greaterThan(10));
    });

    test('5, 6, 7, 8, 9 & 10. Null endDate preserved; assumed bleeding excluded; observed bleeding, BBT, LH & cervical mucus mapped accurately', () {
      final input = ReproductiveInputAdapter.fromRawData(
        cycles: [
          Cycle(
            id: '550e8400-e29b-41d4-a716-446655440501',
            startDate: '2026-11-01',
            endDate: null,
            periodLength: 4,
            createdAt: '2026-11-01T08:00:00Z',
          ),
        ],
        dailyLogs: {
          // 7. Observed bleeding day
          '2026-11-01': DailyLog(
            date: '2026-11-01',
            isPeriodDay: true,
            isPeriodDayAssumed: false,
            createdAt: '2026-11-01T08:00:00Z',
            updatedAt: '2026-11-01T08:00:00Z',
          ),
          // 6. Assumed bleeding only -> excluded
          '2026-11-02': DailyLog(
            date: '2026-11-02',
            isPeriodDay: true,
            isPeriodDayAssumed: true,
            createdAt: '2026-11-02T08:00:00Z',
            updatedAt: '2026-11-02T08:00:00Z',
          ),
          // 8. BBT baseline
          '2026-11-13': DailyLog(
            date: '2026-11-13',
            temperature: 36.4,
            lhTestResult: 'didnt_take',
            createdAt: '2026-11-13T08:00:00Z',
            updatedAt: '2026-11-13T08:00:00Z',
          ),
          // 8, 9, 10. BBT rise + LH Peak + Egg-white mucus (even if assumed flag set)
          '2026-11-14': DailyLog(
            date: '2026-11-14',
            isPeriodDay: true,
            isPeriodDayAssumed: true,
            temperature: 36.8,
            lhTestResult: 'Peak',
            cervicalMucus: 'Egg_White',
            pregnancyTestResult: 'Negative',
            createdAt: '2026-11-14T08:00:00Z',
            updatedAt: '2026-11-14T08:00:00Z',
          ),
        },
      );

      expect(input.cycles.single.endDateRaw, isNull);
      expect(input.biomarkerLogs[const CalendarDate(2026, 11, 1)]!.isPeriodDay, isTrue);
      expect(input.biomarkerLogs.containsKey(const CalendarDate(2026, 11, 2)), isFalse);

      final nov13 = input.biomarkerLogs[const CalendarDate(2026, 11, 13)]!;
      expect(nov13.basalBodyTemperatureC, 36.4);
      expect(nov13.lhTestResult, isNull); // 'didnt_take' normalized to null

      final nov14 = input.biomarkerLogs[const CalendarDate(2026, 11, 14)]!;
      expect(nov14.isPeriodDay, isFalse);
      expect(nov14.basalBodyTemperatureC, 36.8);
      expect(nov14.lhTestResult, 'peak');
      expect(nov14.cervicalMucus, 'egg_white');
      expect(nov14.pregnancyTestResult, 'negative');

      final engine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 11, 15),
      );
      final history = engine.normalize(input);
      expect(history.latestCycle!.observedEndDate, isNull);
      expect(history.latestCycle!.effectiveEndDate, const CalendarDate(2026, 11, 4));
      final ov = engine.estimateCurrentOvulation(history);
      expect(
        ov.value!.observedSignals.map((s) => s.signalType),
        containsAll(['lh_peak', 'egg_white_mucus', 'bbt_rise']),
      );
    });

    test('11, 12 & 16. Estimated vs confirmed EDD, confirmation date/method, and stable IDs/provenance', () async {
      final bloom = makeState();
      addTearDown(bloom.dispose);

      const lmpCycleId = '550e8400-e29b-41d4-a716-446655440510';
      bloom.addOrUpdateCycle(
        Cycle(
          id: lmpCycleId,
          startDate: '2026-09-01',
          endDate: '2026-09-05',
          periodLength: 5,
          createdAt: '2026-09-01T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 6),
      );

      // Unconfirmed auto-estimated EDD -> clinicianConfirmedEdd is null, history stays empty (active pregnancy != historical)
      await bloom.startPregnancy(
        startDate: DateTime.utc(2026, 9, 1),
        confirmationDate: DateTime.utc(2026, 10, 5),
        isDueDateConfirmed: false,
        confirmationMethod: 'Home Test',
      );
      final unconfirmedInput = ReproductiveInputAdapter.fromBloomState(bloom);
      expect(unconfirmedInput.pregnancy.isPregnant, isTrue);
      expect(unconfirmedInput.pregnancy.lmpDate, const CalendarDate(2026, 9, 1));
      expect(unconfirmedInput.pregnancy.lmpRecordId, lmpCycleId);
      expect(unconfirmedInput.pregnancy.clinicianConfirmedEdd, isNull);
      expect(unconfirmedInput.pregnancy.confirmationDate, const CalendarDate(2026, 10, 5));
      expect(unconfirmedInput.pregnancy.confirmationMethod, 'Home Test');
      expect(unconfirmedInput.pregnancy.history, isEmpty);

      final engine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 12, 6),
      );
      final unconfirmedStatus = engine.resolvePregnancy(unconfirmedInput.pregnancy);
      expect(unconfirmedStatus.value!.eddSource, EddPrecedenceSource.standardLmp);
      expect(unconfirmedStatus.value!.estimatedDueDate!.evidenceType, EvidenceType.calculated);

      // Confirmed EDD -> clinicianConfirmedEdd populated with provenance and takes precedence
      await bloom.updatePregnancyDates(
        estimatedDueDate: DateTime.utc(2027, 6, 12),
        isDueDateConfirmed: true,
        confirmationMethod: 'Ultrasound',
      );
      final confirmedInput = ReproductiveInputAdapter.fromBloomState(bloom);
      expect(confirmedInput.pregnancy.clinicianConfirmedEdd, const CalendarDate(2027, 6, 12));
      expect(confirmedInput.pregnancy.clinicianEddRecordId, 'confirmed_edd_2027-06-12');
      expect(confirmedInput.pregnancy.confirmationMethod, 'Ultrasound');

      final confirmedStatus = engine.resolvePregnancy(confirmedInput.pregnancy);
      expect(confirmedStatus.value!.eddSource, EddPrecedenceSource.clinicianConfirmed);
      expect(confirmedStatus.value!.estimatedDueDate!.evidenceType, EvidenceType.confirmed);
      expect(confirmedStatus.value!.estimatedDueDate!.value, const CalendarDate(2027, 6, 12));
    });

    test('13 & 14. PregnancyOutcome maps to historical PregnancySpan and postpartum-before-first-period suspends predictions', () async {
      final bloom = makeState();
      addTearDown(bloom.dispose);

      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440520',
          startDate: '2025-11-01',
          endDate: '2025-11-05',
          periodLength: 5,
          createdAt: '2025-11-01T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 6),
      );
      bloom.addOrUpdateCycle(
        Cycle(
          id: '550e8400-e29b-41d4-a716-446655440521',
          startDate: '2025-11-29',
          endDate: '2025-12-03',
          periodLength: 5,
          createdAt: '2025-11-29T08:00:00Z',
        ),
        referenceDate: DateTime.utc(2026, 12, 6),
      );

      await bloom.startPregnancy(
        startDate: DateTime.utc(2025, 11, 29),
        confirmationDate: DateTime.utc(2026, 1, 5),
      );
      await bloom.endPregnancy(
        PregnancyOutcome(
          startDate: DateTime.utc(2025, 11, 29),
          endDate: DateTime.utc(2026, 9, 5),
          gestationalAgeAtEnd: 40,
          actualOutcome: 'Birth',
          userSelectedReason: 'Gave birth',
          postpartumJourneyStarted: true,
        ),
      );

      final input = ReproductiveInputAdapter.fromBloomState(bloom);
      expect(input.pregnancy.isPregnant, isFalse);
      expect(input.pregnancy.isPostpartum, isTrue);
      expect(input.pregnancy.postpartumStartDate, const CalendarDate(2026, 9, 5));
      expect(input.pregnancy.history.length, 1);
      expect(input.pregnancy.history.single.lmpDate, const CalendarDate(2025, 11, 29));
      expect(input.pregnancy.history.single.endDate, const CalendarDate(2026, 9, 5));

      final engine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 10, 1),
      );
      final history = engine.normalize(input);
      expect(engine.predictNextPeriod(history).value, isNull);
      expect(engine.resolveDay(history, const CalendarDate(2026, 10, 1)).phase.value, CyclePhase.postpartum);
      // Historical date during completed pregnancy span resolves as pregnant (not latePeriod)
      expect(engine.resolveDay(history, const CalendarDate(2026, 5, 1)).phase.value, CyclePhase.pregnant);

      // 'Error' outcomes are excluded
      final errorFiltered = ReproductiveInputAdapter.fromRawData(
        cycles: const [],
        dailyLogs: const {},
        pregnancyOutcomes: [
          PregnancyOutcome(
            startDate: DateTime.utc(2026, 1, 1),
            endDate: DateTime.utc(2026, 1, 10),
            gestationalAgeAtEnd: 1,
            actualOutcome: 'Error',
            userSelectedReason: 'Accidental toggle',
          ),
        ],
      );
      expect(errorFiltered.pregnancy.history, isEmpty);
    });

    test('17. Adapter does not mutate source Cycle, DailyLog, or PregnancyOutcome collections or objects', () {
      final sourceCycle = Cycle(
        id: 'c-immutable',
        startDate: '2026-10-01',
        endDate: null,
        periodLength: 5,
        createdAt: '2026-10-01T08:00:00Z',
      );
      final sourceLog = DailyLog(
        date: '2026-10-14',
        isPeriodDay: true,
        isPeriodDayAssumed: true,
        temperature: 36.7,
        lhTestResult: 'Peak',
        cervicalMucus: 'Egg_White',
        createdAt: '2026-10-14T08:00:00Z',
        updatedAt: '2026-10-14T08:00:00Z',
      );
      final sourceCycles = <Cycle>[sourceCycle];
      final sourceLogs = <String, DailyLog>{'2026-10-14': sourceLog};
      final sourceOutcomes = <PregnancyOutcome>[
        PregnancyOutcome(
          startDate: DateTime.utc(2025, 1, 1),
          endDate: DateTime.utc(2025, 10, 8),
          gestationalAgeAtEnd: 40,
          actualOutcome: 'Birth',
          userSelectedReason: 'Gave birth',
        ),
      ];

      final input = ReproductiveInputAdapter.fromRawData(
        cycles: sourceCycles,
        dailyLogs: sourceLogs,
        pregnancyOutcomes: sourceOutcomes,
      );

      // Source collections & object fields remain completely untouched
      expect(sourceCycles.length, 1);
      expect(sourceCycle.endDate, isNull);
      expect(sourceLog.lhTestResult, 'Peak');
      expect(sourceLog.cervicalMucus, 'Egg_White');
      expect(sourceLog.isPeriodDay, isTrue);
      expect(sourceLog.isPeriodDayAssumed, isTrue);

      // Returned collections are unmodifiable
      expect(() => input.cycles.add(input.cycles.first), throwsUnsupportedError);
      expect(
        () => input.biomarkerLogs[const CalendarDate(2026, 10, 15)] =
            input.biomarkerLogs.values.first,
        throwsUnsupportedError,
      );
      expect(
        () => input.pregnancy.history.add(input.pregnancy.history.first),
        throwsUnsupportedError,
      );
    });
  });
}
