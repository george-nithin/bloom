import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalendarDate & UTC/DST boundaries', () {
    test('parses valid ISO dates and rejects invalid calendar dates', () {
      expect(CalendarDate.tryParse('2026-03-08'), const CalendarDate(2026, 3, 8));
      expect(
        CalendarDate.tryParse('2026-03-08T23:59:59Z'),
        const CalendarDate(2026, 3, 8),
      );
      expect(CalendarDate.tryParse('2026-02-29'), isNull); // 2026 not leap year
      expect(CalendarDate.tryParse('2024-02-29'), const CalendarDate(2024, 2, 29));
      expect(CalendarDate.tryParse(''), isNull);
    });

    test('DST spring-forward and fall-back transitions have exact day deltas', () {
      // US DST spring-forward: 2026-03-08 (23-hour local day)
      const beforeSpring = CalendarDate(2026, 3, 7);
      const afterSpring = CalendarDate(2026, 3, 9);
      expect(afterSpring.daysSince(beforeSpring), 2);
      expect(beforeSpring.addDays(2), afterSpring);

      // US DST fall-back: 2026-11-01 (25-hour local day)
      const beforeFall = CalendarDate(2026, 10, 31);
      const afterFall = CalendarDate(2026, 11, 2);
      expect(afterFall.daysSince(beforeFall), 2);
      expect(beforeFall.addDays(2), afterFall);

      // 280-day gestation spanning both DST transitions
      const lmp = CalendarDate(2026, 1, 1);
      final edd = lmp.addDays(280);
      expect(edd.daysSince(lmp), 280);
    });
  });

  group('Empty & single cycle history', () {
    test('empty cycle history returns baseline stats and insufficientData', () {
      final clock = FixedClock.onDate(2026, 5, 15);
      final engine = ReproductiveHealthEngine(clock: clock);

      final history = engine.normalize(const ReproductiveInput(cycles: []));
      expect(history.isEmpty, isTrue);

      final statsRes = engine.computeStatistics(history);
      expect(statsRes.evidenceType, EvidenceType.predicted);
      expect(statsRes.source, EvidenceSource.onboardingBaseline);
      expect(statsRes.confidence, ConfidenceLevel.insufficientData);
      expect(statsRes.value!.effectiveCycleLength, 28);
      expect(statsRes.value!.usedFallbackCycleLength, isTrue);
      expect(statsRes.missingData, contains(MissingDataReason.noCyclesLogged));

      final predRes = engine.predictNextPeriod(history);
      expect(predRes.value, isNull);
      expect(predRes.confidence, ConfidenceLevel.insufficientData);

      final dayState = engine.resolveDay(history, const CalendarDate(2026, 5, 15));
      expect(dayState.phase.value, CyclePhase.unknown);
      expect(dayState.cycleDay.value, isNull);
      expect(dayState.fertilityBand.value, isNull);
    });

    test('one recorded cycle uses baseline cycle length with low/insufficient confidence', () {
      final clock = FixedClock.onDate(2026, 5, 10);
      final engine = ReproductiveHealthEngine(clock: clock);

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(
            id: 'c1',
            startDateRaw: '2026-05-01',
            endDateRaw: '2026-05-05',
          ),
        ],
        fallbackCycleLength: 28,
      ));

      final statsRes = engine.computeStatistics(history);
      expect(statsRes.value!.effectiveCycleLength, 28);
      expect(statsRes.value!.effectivePeriodLength, 5);
      expect(statsRes.value!.usedFallbackPeriodLength, isFalse);
      expect(statsRes.missingData, contains(MissingDataReason.fewerThanTwoCycles));

      final predRes = engine.predictNextPeriod(history);
      expect(predRes.value!.predictedStartDate, const CalendarDate(2026, 5, 29));
      expect(predRes.confidence, ConfidenceLevel.insufficientData);
      expect(predRes.evidenceType, EvidenceType.predicted);

      final day10 = engine.resolveDay(history, const CalendarDate(2026, 5, 10));
      expect(day10.cycleDay.value, 10);
      expect(day10.phase.value, CyclePhase.fertileWindow);
      expect(day10.isFertileWindowDay, isTrue);
    });
  });

  group('Regular 28-day & Irregular 26/26/34-day cycles', () {
    test('regular 28-day cycles produce high confidence and exact ovulation/fertile window', () {
      final clock = FixedClock.onDate(2026, 6, 14);
      final engine = ReproductiveHealthEngine(clock: clock);

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'c1', startDateRaw: '2026-03-09', endDateRaw: '2026-03-13'),
          RawCycleRecord(id: 'c2', startDateRaw: '2026-04-06', endDateRaw: '2026-04-10'),
          RawCycleRecord(id: 'c3', startDateRaw: '2026-05-04', endDateRaw: '2026-05-08'),
          RawCycleRecord(id: 'c4', startDateRaw: '2026-06-01', endDateRaw: '2026-06-05'),
        ],
      ));

      final statsRes = engine.computeStatistics(history);
      expect(statsRes.evidenceType, EvidenceType.calculated);
      expect(statsRes.confidence, isNull); // calculated, not predicted
      expect(statsRes.value!.effectiveCycleLength, 28);
      expect(statsRes.value!.standardDeviationDays, 0.0);
      expect(statsRes.value!.variationSpreadDays, 0);

      final predRes = engine.predictNextPeriod(history);
      expect(predRes.value!.predictedStartDate, const CalendarDate(2026, 6, 29));
      expect(predRes.confidence, ConfidenceLevel.high);

      // Day 14 of a 28-day cycle starting 2026-06-01 is 2026-06-14
      final ovRes = engine.estimateCurrentOvulation(history);
      expect(ovRes.value!.estimatedCycleDay, 14);
      expect(ovRes.value!.estimatedOvulationDate, const CalendarDate(2026, 6, 14));

      // Clinical 6-day fertile window: O-5 (Jun 9) through O (Jun 14)
      final winRes = engine.computeCurrentFertileWindow(history);
      expect(winRes.value!.start, const CalendarDate(2026, 6, 9));
      expect(winRes.value!.end, const CalendarDate(2026, 6, 14));
      expect(winRes.value!.lengthInDays, 6);

      // Check day-by-day fertility bands: O-1 & O Peak, O-3..O-2 High, O-5..O-4 Moderate, O+1 Low
      expect(
        engine.resolveDay(history, const CalendarDate(2026, 6, 8)).fertilityBand.value,
        FertilityBand.low,
      );
      expect(
        engine.resolveDay(history, const CalendarDate(2026, 6, 9)).fertilityBand.value,
        FertilityBand.moderate,
      );
      expect(
        engine.resolveDay(history, const CalendarDate(2026, 6, 11)).fertilityBand.value,
        FertilityBand.high,
      );
      expect(
        engine.resolveDay(history, const CalendarDate(2026, 6, 13)).fertilityBand.value,
        FertilityBand.peak,
      );
      expect(
        engine.resolveDay(history, const CalendarDate(2026, 6, 14)).fertilityBand.value,
        FertilityBand.peak,
      );
      expect(
        engine.resolveDay(history, const CalendarDate(2026, 6, 15)).fertilityBand.value,
        FertilityBand.low, // O+1 is strictly Low
      );
      expect(
        engine.resolveDay(history, const CalendarDate(2026, 6, 15)).phase.value,
        CyclePhase.luteal,
      );
    });

    test('irregular 26/26/34-day cycles use single consistent weighted average (30d)', () {
      final clock = FixedClock.onDate(2026, 6, 10);
      final engine = ReproductiveHealthEngine(clock: clock);

      // Starts spaced by 26, 26, 34 days:
      // 2026-03-01 -> +26 -> 2026-03-27 -> +26 -> 2026-04-22 -> +34 -> 2026-05-26
      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'c1', startDateRaw: '2026-03-01', endDateRaw: '2026-03-05'),
          RawCycleRecord(id: 'c2', startDateRaw: '2026-03-27', endDateRaw: '2026-03-31'),
          RawCycleRecord(id: 'c3', startDateRaw: '2026-04-22', endDateRaw: '2026-04-26'),
          RawCycleRecord(id: 'c4', startDateRaw: '2026-05-26', endDateRaw: '2026-05-30'),
        ],
      ));

      final statsRes = engine.computeStatistics(history);
      final stats = statsRes.value!;
      // Weighted: (26*1 + 26*1.5 + 34*2.25) / (1 + 1.5 + 2.25) = 141.5 / 4.75 = 29.789 -> 30
      expect(stats.effectiveCycleLength, 30);
      expect(stats.shortestCycleDays, 26);
      expect(stats.longestCycleDays, 34);
      expect(stats.variationSpreadDays, 8);

      final predRes = engine.predictNextPeriod(history);
      // 2026-05-26 + 30 = 2026-06-25
      expect(predRes.value!.predictedStartDate, const CalendarDate(2026, 6, 25));
      expect(predRes.confidence, anyOf(ConfidenceLevel.low, ConfidenceLevel.moderate));

      // Ovulation anchored consistently to 30 - 14 = Day 16 (2026-06-10)
      final ovRes = engine.estimateCurrentOvulation(history);
      expect(ovRes.value!.estimatedCycleDay, 16);
      expect(ovRes.value!.estimatedOvulationDate, const CalendarDate(2026, 6, 10));

      final day16 = engine.resolveDay(history, const CalendarDate(2026, 6, 10));
      expect(day16.cycleDay.value, 16);
      expect(day16.isOvulationDay, isTrue);
      expect(day16.phase.value, CyclePhase.ovulation);
    });
  });

  group('Data preservation & anomaly handling', () {
    test('missing period end date is safely bounded and never poisons future fertile days', () {
      final clock = FixedClock.onDate(2026, 6, 14);
      final engine = ReproductiveHealthEngine(clock: clock);

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'open1', startDateRaw: '2026-06-01', endDateRaw: null),
        ],
        fallbackPeriodLength: 5,
      ));

      expect(
        history.issues.any((i) => i.type == CycleDataIssueType.missingEndDate),
        isTrue,
      );
      expect(history.latestCycle!.observedEndDate, isNull);
      expect(history.latestCycle!.effectiveEndDate, const CalendarDate(2026, 6, 5));
      expect(history.latestCycle!.isEndDateAssumed, isTrue);

      // Day 3 is assumed bleeding (not observed), Day 14 is ovulation (not poisoned!)
      final day3 = engine.resolveDay(history, const CalendarDate(2026, 6, 3));
      expect(day3.isAssumedPeriodDay, isTrue);
      expect(day3.isObservedPeriodDay, isFalse);

      final day14 = engine.resolveDay(history, const CalendarDate(2026, 6, 14));
      expect(day14.isObservedPeriodDay, isFalse);
      expect(day14.isAssumedPeriodDay, isFalse);
      expect(day14.isOvulationDay, isTrue);
      expect(day14.fertilityBand.value, FertilityBand.peak);
    });

    test('duplicate cycle starts are flagged, preserved, and do not halve cycle length', () {
      final clock = FixedClock.onDate(2026, 6, 10);
      final engine = ReproductiveHealthEngine(clock: clock);

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'c1', startDateRaw: '2026-05-01', endDateRaw: '2026-05-05'),
          RawCycleRecord(id: 'c2a', startDateRaw: '2026-05-29', endDateRaw: '2026-06-02'),
          RawCycleRecord(id: 'c2b', startDateRaw: '2026-05-29', endDateRaw: null),
        ],
      ));

      // All 3 original records preserved in allCyclesAsc
      expect(history.allCyclesAsc.length, 3);
      expect(history.hasDuplicates, isTrue);
      expect(
        history.issues.any((i) => i.type == CycleDataIssueType.duplicateStartDate),
        isTrue,
      );

      // Statistics unaffected by the duplicate 0-day gap
      final stats = engine.computeStatistics(history).value!;
      expect(stats.effectiveCycleLength, 28);
      expect(stats.validIntervalCount, 1);
    });

    test('overlapping cycles are flagged and sub-minimum interval excluded', () {
      final clock = FixedClock.onDate(2026, 6, 10);
      final engine = ReproductiveHealthEngine(clock: clock);

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'c1', startDateRaw: '2026-05-01', endDateRaw: '2026-05-06'),
          RawCycleRecord(id: 'c2', startDateRaw: '2026-05-04', endDateRaw: '2026-05-08'),
        ],
      ));

      expect(history.allCyclesAsc.length, 2);
      expect(history.hasOverlaps, isTrue);
      expect(
        history.issues.any((i) => i.type == CycleDataIssueType.subMinimumIntervalExcluded),
        isTrue,
      );
      expect(history.validIntervals, isEmpty);
    });

    test('long untracked gaps (>90d) and pregnancy gaps are excluded from averages', () {
      final clock = FixedClock.onDate(2026, 12, 1);
      final engine = ReproductiveHealthEngine(clock: clock);

      final history = engine.normalize(ReproductiveInput(
        cycles: const [
          RawCycleRecord(id: 'c1', startDateRaw: '2025-01-01', endDateRaw: '2025-01-05'),
          RawCycleRecord(id: 'c2', startDateRaw: '2025-01-29', endDateRaw: '2025-02-02'), // 28d
          RawCycleRecord(id: 'c3', startDateRaw: '2025-12-15', endDateRaw: '2025-12-19'), // pregnancy gap
          RawCycleRecord(id: 'c4', startDateRaw: '2026-06-01', endDateRaw: '2026-06-05'), // >90d gap
          RawCycleRecord(id: 'c5', startDateRaw: '2026-06-30', endDateRaw: '2026-07-04'), // 29d
        ],
        pregnancy: PregnancyInput(
          isPregnant: false,
          history: const [
            PregnancySpan(
              id: 'p1',
              lmpDate: CalendarDate(2025, 1, 29),
              endDate: CalendarDate(2025, 11, 5),
            ),
          ],
        ),
      ));

      expect(
        history.issues.any((i) => i.type == CycleDataIssueType.pregnancyGapExcluded),
        isTrue,
      );
      expect(
        history.issues.any((i) => i.type == CycleDataIssueType.longUntrackedGapExcluded),
        isTrue,
      );
      expect(history.validIntervals.map((e) => e.lengthDays).toList(), [28, 29]);
    });
  });

  group('Late periods (2, 10, and 45 days late) — no phantom cycles', () {
    final baseInput = const ReproductiveInput(
      cycles: [
        RawCycleRecord(id: 'c1', startDateRaw: '2026-04-03', endDateRaw: '2026-04-07'),
        RawCycleRecord(id: 'c2', startDateRaw: '2026-05-01', endDateRaw: '2026-05-05'),
      ],
      tryingToConceive: true,
    );

    test('2 days late: explicit latePeriod, Cycle Day 31, TTC test prompt', () {
      // Expected next period: 2026-05-29. 2 days late = 2026-05-31.
      final engine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 5, 31),
      );
      final history = engine.normalize(baseInput);
      final pred = engine.predictNextPeriod(history).value!;

      expect(pred.predictedStartDate, const CalendarDate(2026, 5, 29));
      expect(pred.lateStatus.isLate, isTrue);
      expect(pred.lateStatus.daysLate, 2);
      expect(pred.lateStatus.isLongAbsence, isFalse);
      expect(pred.lateStatus.suggestPregnancyTestCheck, isTrue);

      final todayState = engine.resolveDay(history, const CalendarDate(2026, 5, 31));
      expect(todayState.phase.value, CyclePhase.latePeriod);
      expect(todayState.cycleDay.value, 31); // NOT phantom Day 3!
      expect(todayState.isFertileWindowDay, isFalse);
    });

    test('10 days late: stays latePeriod without phantom roll', () {
      // 2026-05-29 + 10 = 2026-06-08
      final engine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 6, 8),
      );
      final history = engine.normalize(baseInput);
      final pred = engine.predictNextPeriod(history).value!;

      expect(pred.lateStatus.isLate, isTrue);
      expect(pred.lateStatus.daysLate, 10);
      expect(pred.lateStatus.isLongAbsence, isFalse);

      final todayState = engine.resolveDay(history, const CalendarDate(2026, 6, 8));
      expect(todayState.phase.value, CyclePhase.latePeriod);
      expect(todayState.cycleDay.value, 39);
    });

    test('45 days late: flags isLongAbsence and drops confidence to low', () {
      // 2026-05-29 + 45 = 2026-07-13
      final engine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 7, 13),
      );
      final history = engine.normalize(baseInput);
      final predRes = engine.predictNextPeriod(history);

      expect(predRes.value!.lateStatus.isLate, isTrue);
      expect(predRes.value!.lateStatus.daysLate, 45);
      expect(predRes.value!.lateStatus.isLongAbsence, isTrue);
      expect(predRes.confidence, ConfidenceLevel.low);

      final todayState = engine.resolveDay(history, const CalendarDate(2026, 7, 13));
      expect(todayState.phase.value, CyclePhase.latePeriod);
      expect(todayState.cycleDay.value, 74);
    });
  });

  group('Ovulation, biomarkers & historical/future fertility windows', () {
    test('short cycle clamps ovulation strictly after bleeding and trims fertile window', () {
      final engine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 6, 8),
      );
      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'c1', startDateRaw: '2026-05-11', endDateRaw: '2026-05-18'),
          RawCycleRecord(id: 'c2', startDateRaw: '2026-06-01', endDateRaw: '2026-06-08'), // 21d cycle, 8d period
        ],
      ));

      final ovRes = engine.estimateCurrentOvulation(history);
      // minOvDay = max(8 + 2, 8) = 10 -> 2026-06-10
      expect(ovRes.value!.estimatedCycleDay, 10);
      expect(ovRes.value!.estimatedOvulationDate, const CalendarDate(2026, 6, 10));

      final winRes = engine.computeCurrentFertileWindow(history);
      // Raw start would be Jun 5 (inside bleeding Jun 1..8), so trimmed to Jun 9
      expect(winRes.value!.wasTrimmedAfterBleeding, isTrue);
      expect(winRes.value!.start, const CalendarDate(2026, 6, 9));
      expect(winRes.value!.end, const CalendarDate(2026, 6, 10));
    });

    test('biomarker observations attach as ObservedBiomarkerSignal with review flags', () {
      final engine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 6, 15),
      );
      final history = engine.normalize(ReproductiveInput(
        cycles: const [
          RawCycleRecord(id: 'c1', startDateRaw: '2026-05-04', endDateRaw: '2026-05-08'),
          RawCycleRecord(id: 'c2', startDateRaw: '2026-06-01', endDateRaw: '2026-06-05'),
        ],
        biomarkerLogs: {
          const CalendarDate(2026, 6, 13): const RawBiomarkerLog(
            recordId: 'log_13',
            date: CalendarDate(2026, 6, 13),
            lhTestResult: 'peak',
            cervicalMucus: 'egg_white',
            basalBodyTemperatureC: 36.4,
          ),
          const CalendarDate(2026, 6, 14): const RawBiomarkerLog(
            recordId: 'log_14',
            date: CalendarDate(2026, 6, 14),
            basalBodyTemperatureC: 36.7,
          ),
        },
      ));

      final ovRes = engine.estimateCurrentOvulation(history);
      final types = ovRes.value!.observedSignals.map((s) => s.signalType).toSet();
      expect(types, containsAll(['lh_peak', 'egg_white_mucus', 'bbt_rise']));
      expect(ovRes.clinicalReviewFlags, isNotEmpty);
    });

    test('resolves fertility across historical and future projected cycles', () {
      final engine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 6, 10),
      );
      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'c1', startDateRaw: '2026-05-04', endDateRaw: '2026-05-08'),
          RawCycleRecord(id: 'c2', startDateRaw: '2026-06-01', endDateRaw: '2026-06-05'),
        ],
      ));

      // Historical cycle c1 (28d): Day 14 = 2026-05-17
      final histOv = engine.resolveDay(history, const CalendarDate(2026, 5, 17));
      expect(histOv.isOvulationDay, isTrue);
      expect(histOv.fertilityBand.value, FertilityBand.peak);

      // Future projected cycle starting 2026-06-29: Day 14 = 2026-07-12
      final futureOv = engine.resolveDay(history, const CalendarDate(2026, 7, 12));
      expect(futureOv.isOvulationDay, isTrue);
      expect(futureOv.fertilityBand.value, FertilityBand.peak);
      expect(futureOv.cycleDay.evidenceType, EvidenceType.predicted);
    });
  });

  group('Pregnancy week boundaries, ACOG trimesters & EDD precedence', () {
    test('ACOG trimester transitions on exact completed-week boundaries', () {
      const lmp = CalendarDate(2026, 1, 1);

      // 13w 6d = 97 days -> First trimester, displayWeek 14
      final d13w6d = lmp.addDays(97);
      final r1 = ReproductiveHealthEngine(
        clock: FixedClock.onDate(d13w6d.year, d13w6d.month, d13w6d.day),
      ).resolvePregnancy(const PregnancyInput(isPregnant: true, lmpDate: lmp));
      expect(r1.value!.gestationalAge!.completedWeeks, 13);
      expect(r1.value!.gestationalAge!.daysIntoWeek, 6);
      expect(r1.value!.gestationalAge!.displayWeek, 14);
      expect(r1.value!.gestationalAge!.trimester, Trimester.first);

      // 14w 0d = 98 days -> Second trimester, displayWeek 15
      final d14w0d = lmp.addDays(98);
      final r2 = ReproductiveHealthEngine(
        clock: FixedClock.onDate(d14w0d.year, d14w0d.month, d14w0d.day),
      ).resolvePregnancy(const PregnancyInput(isPregnant: true, lmpDate: lmp));
      expect(r2.value!.gestationalAge!.completedWeeks, 14);
      expect(r2.value!.gestationalAge!.daysIntoWeek, 0);
      expect(r2.value!.gestationalAge!.trimester, Trimester.second);

      // 27w 6d = 195 days -> Second trimester
      final d27w6d = lmp.addDays(195);
      final r3 = ReproductiveHealthEngine(
        clock: FixedClock.onDate(d27w6d.year, d27w6d.month, d27w6d.day),
      ).resolvePregnancy(const PregnancyInput(isPregnant: true, lmpDate: lmp));
      expect(r3.value!.gestationalAge!.trimester, Trimester.second);

      // 28w 0d = 196 days -> Third trimester
      final d28w0d = lmp.addDays(196);
      final r4 = ReproductiveHealthEngine(
        clock: FixedClock.onDate(d28w0d.year, d28w0d.month, d28w0d.day),
      ).resolvePregnancy(const PregnancyInput(isPregnant: true, lmpDate: lmp));
      expect(r4.value!.gestationalAge!.trimester, Trimester.third);
    });

    test('clinician-confirmed EDD takes strict precedence and preserves original LMP', () {
      const lmp = CalendarDate(2026, 1, 1);
      const clinicianEdd = CalendarDate(2026, 10, 15); // 7 days later than standard Oct 8
      final engine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 4, 16),
      );

      final res = engine.resolvePregnancy(const PregnancyInput(
        isPregnant: true,
        lmpDate: lmp,
        lmpRecordId: 'lmp_1',
        clinicianConfirmedEdd: clinicianEdd,
        clinicianEddRecordId: 'us_edd_1',
        usualCycleLength: 32,
      ));

      final status = res.value!;
      expect(status.originalLmpDate, lmp); // original LMP preserved!
      expect(status.eddSource, EddPrecedenceSource.clinicianConfirmed);
      expect(status.estimatedDueDate!.value, clinicianEdd);
      expect(status.estimatedDueDate!.evidenceType, EvidenceType.confirmed);
      expect(status.estimatedDueDate!.confidence, isNull);
      expect(status.effectiveDatingAnchor, const CalendarDate(2026, 1, 8));
      // 2026-04-16 - 2026-01-08 = 98 days = 14w 0d
      expect(status.gestationalAge!.completedWeeks, 14);
      expect(status.gestationalAge!.daysIntoWeek, 0);
    });

    test('cycle-adjusted LMP EDD applies (usualCycleLength - 28) shift when no clinician EDD', () {
      const lmp = CalendarDate(2026, 1, 1);
      final engine = ReproductiveHealthEngine(
        clock: FixedClock.onDate(2026, 4, 15),
      );

      final res = engine.resolvePregnancy(const PregnancyInput(
        isPregnant: true,
        lmpDate: lmp,
        usualCycleLength: 35, // +7 days
      ));

      expect(res.value!.eddSource, EddPrecedenceSource.cycleAdjustedLmp);
      expect(res.value!.estimatedDueDate!.evidenceType, EvidenceType.calculated);
      expect(res.value!.estimatedDueDate!.value, lmp.addDays(287));
      expect(res.value!.originalLmpDate, lmp);
    });
  });
}
