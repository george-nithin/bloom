import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalendarDate, Clock semantics & UTC/DST boundaries (M4)', () {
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
      const beforeSpring = CalendarDate(2026, 3, 7);
      const afterSpring = CalendarDate(2026, 3, 9);
      expect(afterSpring.daysSince(beforeSpring), 2);
      expect(beforeSpring.addDays(2), afterSpring);

      const beforeFall = CalendarDate(2026, 10, 31);
      const afterFall = CalendarDate(2026, 11, 2);
      expect(afterFall.daysSince(beforeFall), 2);
      expect(beforeFall.addDays(2), afterFall);

      const lmp = CalendarDate(2026, 1, 1);
      final edd = lmp.addDays(280);
      expect(edd.daysSince(lmp), 280);
    });

    test('Clock explicitly distinguishes localDevice vs utc calendar-day semantics', () {
      expect(const SystemClock().daySemantics, CalendarDaySemantics.localDevice);
      expect(const SystemUtcClock().daySemantics, CalendarDaySemantics.utc);

      // 2026-03-08 21:00 UTC is 2026-03-09 02:30 in UTC+05:30 (IST)
      final utcInstant = DateTime.utc(2026, 3, 8, 21, 0);
      final utcClock = FixedClock(utcInstant);
      final istClock = FixedClock.atTimezoneOffset(
        utcInstant: utcInstant,
        localOffset: const Duration(hours: 5, minutes: 30),
      );
      final estClock = FixedClock.atTimezoneOffset(
        utcInstant: DateTime.utc(2026, 3, 9, 2, 0),
        localOffset: const Duration(hours: -5),
      );

      expect(utcClock.daySemantics, CalendarDaySemantics.utc);
      expect(utcClock.today(), const CalendarDate(2026, 3, 8));

      expect(istClock.daySemantics, CalendarDaySemantics.localDevice);
      expect(istClock.today(), const CalendarDate(2026, 3, 9));
      expect(istClock.nowUtc(), utcInstant);

      expect(estClock.daySemantics, CalendarDaySemantics.localDevice);
      expect(estClock.today(), const CalendarDate(2026, 3, 8));
    });
  });

  group('Empty & single cycle history (L2)', () {
    test('empty cycle history classifies onboarding baseline as observed (not predicted)', () {
      final clock = FixedClock.onDate(2026, 5, 15);
      final engine = ReproductiveHealthEngine(clock: clock);

      final history = engine.normalize(const ReproductiveInput(cycles: []));
      expect(history.isEmpty, isTrue);

      final statsRes = engine.computeStatistics(history);
      expect(statsRes.evidenceType, EvidenceType.observed);
      expect(statsRes.source, EvidenceSource.onboardingBaseline);
      expect(statsRes.confidence, isNull); // observed baseline has no invented confidence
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
      expect(dayState.phase.missingData, contains(MissingDataReason.noCyclesLogged));
    });

    test('one recorded cycle uses baseline cycle length and propagates missingData/flags (H5)', () {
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
      // H5: Upstream missingData and clinicalReviewFlags are propagated without duplicates
      expect(day10.phase.missingData, contains(MissingDataReason.fewerThanTwoCycles));
      expect(day10.phase.missingData, contains(MissingDataReason.noBiomarkersLogged));
      expect(day10.phase.missingData.length, day10.phase.missingData.toSet().length);
      expect(day10.phase.clinicalReviewFlags, isNotEmpty);
      expect(
        day10.phase.clinicalReviewFlags.length,
        day10.phase.clinicalReviewFlags.toSet().length,
      );
      expect(day10.phase.inputRecordIds, contains('c1'));
    });
  });

  group('Regular 28d, short 21d, long 45d & irregular 26/26/34d cycles', () {
    test('regular 28-day cycles produce high confidence and exact 6-day fertile window', () {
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
      expect(statsRes.confidence, isNull);
      expect(statsRes.value!.effectiveCycleLength, 28);
      expect(statsRes.value!.standardDeviationDays, 0.0);
      expect(statsRes.value!.variationSpreadDays, 0);

      final predRes = engine.predictNextPeriod(history);
      expect(predRes.value!.predictedStartDate, const CalendarDate(2026, 6, 29));
      expect(predRes.confidence, ConfidenceLevel.high);

      final ovRes = engine.estimateCurrentOvulation(history);
      expect(ovRes.value!.estimatedCycleDay, 14);
      expect(ovRes.value!.estimatedOvulationDate, const CalendarDate(2026, 6, 14));

      final winRes = engine.computeCurrentFertileWindow(history);
      expect(winRes.value!.start, const CalendarDate(2026, 6, 9));
      expect(winRes.value!.end, const CalendarDate(2026, 6, 14));
      expect(winRes.value!.lengthInDays, 6);
      expect(winRes.value!.overlapsBleeding, isFalse);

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
        FertilityBand.low,
      );
      expect(
        engine.resolveDay(history, const CalendarDate(2026, 6, 15)).phase.value,
        CyclePhase.luteal,
      );
    });

    test('21-day short cycle and 45-day long cycle compute cycle-length-anchored ovulation', () {
      final engine21 = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 6, 8));
      final hist21 = engine21.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 's1', startDateRaw: '2026-05-11', endDateRaw: '2026-05-15'),
          RawCycleRecord(id: 's2', startDateRaw: '2026-06-01', endDateRaw: '2026-06-05'),
        ],
      ));
      // 21-day cycle, 5-day period: rawOv = 7, minOvDay = max(5+2, 8) = 8 -> Jun 8
      final ov21 = engine21.estimateCurrentOvulation(hist21).value!;
      expect(ov21.estimatedCycleDay, 8);
      expect(ov21.estimatedOvulationDate, const CalendarDate(2026, 6, 8));

      final engine45 = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 7, 1));
      final hist45 = engine45.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'l1', startDateRaw: '2026-04-17', endDateRaw: '2026-04-21'),
          RawCycleRecord(id: 'l2', startDateRaw: '2026-06-01', endDateRaw: '2026-06-05'),
        ],
      ));
      // 45-day cycle: 45 - 14 = Day 31 (2026-07-01), NOT Day 14!
      final ov45 = engine45.estimateCurrentOvulation(hist45).value!;
      expect(ov45.estimatedCycleDay, 31);
      expect(ov45.estimatedOvulationDate, const CalendarDate(2026, 7, 1));
    });

    test('irregular 26/26/34-day cycles use single consistent weighted average (30d)', () {
      final clock = FixedClock.onDate(2026, 6, 10);
      final engine = ReproductiveHealthEngine(clock: clock);

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'c1', startDateRaw: '2026-03-01', endDateRaw: '2026-03-05'),
          RawCycleRecord(id: 'c2', startDateRaw: '2026-03-27', endDateRaw: '2026-03-31'),
          RawCycleRecord(id: 'c3', startDateRaw: '2026-04-22', endDateRaw: '2026-04-26'),
          RawCycleRecord(id: 'c4', startDateRaw: '2026-05-26', endDateRaw: '2026-05-30'),
        ],
      ));

      final stats = engine.computeStatistics(history).value!;
      expect(stats.effectiveCycleLength, 30);
      expect(stats.shortestCycleDays, 26);
      expect(stats.longestCycleDays, 34);
      expect(stats.variationSpreadDays, 8);

      final predRes = engine.predictNextPeriod(history);
      expect(predRes.value!.predictedStartDate, const CalendarDate(2026, 6, 25));

      final ovRes = engine.estimateCurrentOvulation(history);
      expect(ovRes.value!.estimatedCycleDay, 16);
      expect(ovRes.value!.estimatedOvulationDate, const CalendarDate(2026, 6, 10));

      final day16 = engine.resolveDay(history, const CalendarDate(2026, 6, 10));
      expect(day16.cycleDay.value, 16);
      expect(day16.isOvulationDay, isTrue);
      expect(day16.phase.value, CyclePhase.ovulation);
    });
  });

  group('Data preservation, M2 overlaps, M3 prolonged bleeding, H4/M5 excluded gaps', () {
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

      final day3 = engine.resolveDay(history, const CalendarDate(2026, 6, 3));
      expect(day3.isAssumedPeriodDay, isTrue);
      expect(day3.isObservedPeriodDay, isFalse);
      expect(day3.phase.missingData, contains(MissingDataReason.openEndedPeriodAssumed));

      final day14 = engine.resolveDay(history, const CalendarDate(2026, 6, 14));
      expect(day14.isObservedPeriodDay, isFalse);
      expect(day14.isAssumedPeriodDay, isFalse);
      expect(day14.isOvulationDay, isTrue);
      expect(day14.fertilityBand.value, FertilityBand.peak);
    });

    test('duplicate cycle starts are flagged, preserved, and do not halve cycle length', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 6, 10));

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'c1', startDateRaw: '2026-05-01', endDateRaw: '2026-05-05'),
          RawCycleRecord(id: 'c2a', startDateRaw: '2026-05-29', endDateRaw: '2026-06-02'),
          RawCycleRecord(id: 'c2b', startDateRaw: '2026-05-29', endDateRaw: null),
        ],
      ));

      expect(history.allCyclesAsc.length, 3);
      expect(history.hasDuplicates, isTrue);
      expect(engine.computeStatistics(history).value!.effectiveCycleLength, 28);
    });

    test('M2: overlapping cycles May 1-5, May 3-7, and May 29 keep all records and measure 28d interval', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 6, 10));

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'm1', startDateRaw: '2026-05-01', endDateRaw: '2026-05-05'),
          RawCycleRecord(id: 'm2', startDateRaw: '2026-05-03', endDateRaw: '2026-05-07'),
          RawCycleRecord(id: 'm3', startDateRaw: '2026-05-29', endDateRaw: '2026-06-02'),
        ],
      ));

      // All 3 original records preserved verbatim
      expect(history.allCyclesAsc.map((c) => c.id).toList(), ['m1', 'm2', 'm3']);
      expect(history.hasOverlaps, isTrue);
      expect(
        history.issues.any((i) => i.type == CycleDataIssueType.overlappingCycle),
        isTrue,
      );

      // Deterministic earliest-start anchor policy prevents May 3 from shifting May 29 to 26d
      expect(history.statisticalCyclesAsc.map((c) => c.id).toList(), ['m1', 'm3']);
      expect(history.validIntervals.length, 1);
      expect(history.validIntervals.first.fromCycleId, 'm1');
      expect(history.validIntervals.first.toCycleId, 'm3');
      expect(history.validIntervals.first.lengthDays, 28);
      expect(engine.computeStatistics(history).value!.effectiveCycleLength, 28);
    });

    test('M3: observed bleeding >15 days preserves raw duration and flags prolongedBleedingFlagged', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 6, 25));

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          // 18 days of observed bleeding: Jun 1..18
          RawCycleRecord(id: 'p18', startDateRaw: '2026-06-01', endDateRaw: '2026-06-18'),
        ],
      ));

      final c = history.allCyclesAsc.first;
      expect(c.rawObservedBleedingDays, 18); // original duration preserved!
      expect(c.isProlongedBleeding, isTrue);
      expect(c.observedEndDate, const CalendarDate(2026, 6, 18));
      expect(c.effectiveEndDate, const CalendarDate(2026, 6, 15)); // separate 15d calculation bound
      expect(c.observedPeriodLength, isNull); // excluded from normal period-length mean
      expect(history.hasProlongedBleeding, isTrue);

      final statsRes = engine.computeStatistics(history);
      expect(statsRes.missingData, contains(MissingDataReason.prolongedBleedingFlagged));
    });

    test('15-day valid boundary vs 91-day, 120-day & pregnancy excluded intervals (H4, M5)', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2027, 2, 1));

      final history = engine.normalize(ReproductiveInput(
        cycles: const [
          RawCycleRecord(id: 'c1', startDateRaw: '2025-01-01', endDateRaw: '2025-01-05'),
          RawCycleRecord(id: 'c2', startDateRaw: '2025-01-16', endDateRaw: '2025-01-20'), // exact 15d (valid)
          RawCycleRecord(id: 'c3', startDateRaw: '2025-04-17', endDateRaw: '2025-04-21'), // 91d (excluded)
          RawCycleRecord(id: 'c4', startDateRaw: '2025-08-15', endDateRaw: '2025-08-19'), // 120d (excluded)
          RawCycleRecord(id: 'c5', startDateRaw: '2026-07-01', endDateRaw: '2026-07-05'), // pregnancy gap
        ],
        pregnancy: const PregnancyInput(
          isPregnant: false,
          history: [
            PregnancySpan(
              id: 'preg1',
              lmpDate: CalendarDate(2025, 8, 15),
              endDate: CalendarDate(2026, 5, 22),
            ),
          ],
        ),
      ));

      // 15d is valid; 91d, 120d, and pregnancy gap are structured in excludedIntervals
      expect(history.validIntervals.map((e) => e.lengthDays).toList(), [15]);
      expect(history.excludedIntervals.length, 3);

      final ex91 = history.excludedIntervals[0];
      expect(ex91.lengthDays, 91);
      expect(ex91.reason, IntervalExclusionReason.longUntrackedGap);
      expect(ex91.recordIds, ['c2', 'c3']);
      expect(ex91.involvesPregnancy, isFalse);

      final ex120 = history.excludedIntervals[1];
      expect(ex120.lengthDays, 120);
      expect(ex120.reason, IntervalExclusionReason.longUntrackedGap);

      final exPreg = history.excludedIntervals[2];
      expect(exPreg.reason, IntervalExclusionReason.pregnancySpan);
      expect(exPreg.involvesPregnancy, isTrue);

      // M5: Post-bleeding date inside 91d/120d/pregnancy gap is UNKNOWN (not fabricated ovulation/luteal!)
      final in91Gap = engine.resolveDay(history, const CalendarDate(2025, 3, 15));
      expect(in91Gap.phase.value, CyclePhase.unknown);
      expect(in91Gap.isOvulationDay, isFalse);
      expect(in91Gap.isFertileWindowDay, isFalse);
      expect(in91Gap.phase.missingData, contains(MissingDataReason.untrackedLongGapExcluded));

      final in120Gap = engine.resolveDay(history, const CalendarDate(2025, 7, 10));
      expect(in120Gap.phase.value, CyclePhase.unknown);
      expect(in120Gap.phase.missingData, contains(MissingDataReason.untrackedLongGapExcluded));

      // Completed pregnancy date inside PregnancySpan (2026-01-15) -> recognized as historical pregnancy
      final duringHistPreg = engine.resolveDay(history, const CalendarDate(2026, 1, 15));
      expect(duringHistPreg.phase.value, CyclePhase.pregnant);
      expect(duringHistPreg.pregnancyStatus!.value!.isPregnant, isFalse);

      // Post-delivery gap before next period c5 (2026-06-15) -> unknown with pregnancyGapExcluded
      final inPregGap = engine.resolveDay(history, const CalendarDate(2026, 6, 15));
      expect(inPregGap.phase.value, CyclePhase.unknown);
      expect(inPregGap.phase.missingData, contains(MissingDataReason.pregnancyGapExcluded));
    });
  });

  group('Due-date consistency (H3) & Late-period future projections (H1)', () {
    const baseInput = ReproductiveInput(
      cycles: [
        RawCycleRecord(id: 'c1', startDateRaw: '2026-04-03', endDateRaw: '2026-04-07'),
        RawCycleRecord(id: 'c2', startDateRaw: '2026-05-01', endDateRaw: '2026-05-05'),
      ],
      tryingToConceive: true,
    );

    test('H3: one day before, exact predicted date, and one day after stay consistent', () {
      // Predicted next start = 2026-05-29
      // 1 day before (May 28): luteal, not late
      final eBefore = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 5, 28));
      final hBefore = eBefore.normalize(baseInput);
      final pBefore = eBefore.predictNextPeriod(hBefore).value!;
      expect(pBefore.daysUntilPredictedStart, 1);
      expect(pBefore.lateStatus.isLate, isFalse);
      expect(eBefore.resolveDay(hBefore, const CalendarDate(2026, 5, 28)).phase.value, CyclePhase.luteal);

      // Exact predicted start (May 29): due today, NOT latePeriod!
      final eDue = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 5, 29));
      final hDue = eDue.normalize(baseInput);
      final pDue = eDue.predictNextPeriod(hDue).value!;
      expect(pDue.daysUntilPredictedStart, 0);
      expect(pDue.isDueToday, isTrue);
      expect(pDue.lateStatus.isLate, isFalse);
      expect(pDue.lateStatus.daysLate, 0);

      final dDue = eDue.resolveDay(hDue, const CalendarDate(2026, 5, 29));
      expect(dDue.phase.value, CyclePhase.menstrual);
      expect(dDue.phase.evidenceType, EvidenceType.predicted);
      expect(dDue.isPredictedPeriodDay, isTrue);
      expect(dDue.cycleDay.value, 29);

      // 1 day after (May 30): 1 day late -> CyclePhase.latePeriod
      final eAfter = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 5, 30));
      final hAfter = eAfter.normalize(baseInput);
      final pAfter = eAfter.predictNextPeriod(hAfter).value!;
      expect(pAfter.lateStatus.isLate, isTrue);
      expect(pAfter.lateStatus.daysLate, 1);
      expect(eAfter.resolveDay(hAfter, const CalendarDate(2026, 5, 30)).phase.value, CyclePhase.latePeriod);
    });

    test('H1: 2, 10, and 45 days late never fabricate phantom cycles on today, tomorrow, or future dates', () {
      for (final daysLate in [2, 10, 45]) {
        final today = const CalendarDate(2026, 5, 29).addDays(daysLate);
        final engine = ReproductiveHealthEngine(
          clock: FixedClock.onDate(today.year, today.month, today.day),
        );
        final history = engine.normalize(baseInput);
        final predRes = engine.predictNextPeriod(history);

        expect(predRes.value!.lateStatus.isLate, isTrue);
        expect(predRes.value!.lateStatus.daysLate, daysLate);
        expect(predRes.value!.lateStatus.isLongAbsence, daysLate == 45);
        expect(predRes.value!.lateStatus.suggestPregnancyTestCheck, isTrue);

        // Today while late -> explicit latePeriod, continuous cycleDay
        final todayState = engine.resolveDay(history, today);
        expect(todayState.phase.value, CyclePhase.latePeriod);
        expect(todayState.cycleDay.value, 29 + daysLate);
        expect(todayState.isFertileWindowDay, isFalse);

        // Tomorrow while late -> unknown/uncertain, NEVER phantom fertile/ovulation/menstrual!
        final tomorrowState = engine.resolveDay(history, today.addDays(1));
        expect(tomorrowState.phase.value, CyclePhase.unknown);
        expect(tomorrowState.cycleDay.value, isNull);
        expect(tomorrowState.fertilityBand.value, isNull);
        expect(tomorrowState.isPredictedPeriodDay, isFalse);
        expect(tomorrowState.isOvulationDay, isFalse);
        expect(tomorrowState.isFertileWindowDay, isFalse);
        expect(
          tomorrowState.phase.missingData,
          contains(MissingDataReason.latePeriodFutureUncertain),
        );

        // 14 days in the future while still late -> still uncertain, no phantom cycle
        final futureState = engine.resolveDay(history, today.addDays(14));
        expect(futureState.phase.value, CyclePhase.unknown);
        expect(futureState.isOvulationDay, isFalse);
        expect(futureState.isFertileWindowDay, isFalse);
      }
    });
  });

  group('Postpartum handling (H2)', () {
    test('postpartum days are classified as postpartum before/after boundary and resume on new period', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 6, 15));

      final historyNoPeriodYet = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'pre1', startDateRaw: '2025-07-01', endDateRaw: '2025-07-05'),
        ],
        pregnancy: PregnancyInput(
          isPregnant: false,
          isPostpartum: true,
          postpartumStartDate: CalendarDate(2026, 5, 1),
          lmpDate: CalendarDate(2025, 7, 1),
          history: [
            PregnancySpan(
              id: 'p1',
              lmpDate: CalendarDate(2025, 7, 1),
              endDate: CalendarDate(2026, 5, 1),
            ),
          ],
        ),
      ));

      // On and after postpartumStartDate -> CyclePhase.postpartum (NEVER latePeriod!)
      final dayOnStart = engine.resolveDay(historyNoPeriodYet, const CalendarDate(2026, 5, 1));
      expect(dayOnStart.phase.value, CyclePhase.postpartum);
      expect(dayOnStart.pregnancyStatus!.value!.postpartumDays, 0);

      final dayAfter = engine.resolveDay(historyNoPeriodYet, const CalendarDate(2026, 5, 15));
      expect(dayAfter.phase.value, CyclePhase.postpartum);
      expect(dayAfter.pregnancyStatus!.value!.postpartumDays, 14);
      expect(dayAfter.pregnancyStatus!.value!.postpartumWeeks, 2);

      // Once a new postpartum period is recorded on 2026-06-10, dates on/after resume normal tracking
      final historyWithNewPeriod = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'pre1', startDateRaw: '2025-07-01', endDateRaw: '2025-07-05'),
          RawCycleRecord(id: 'pp1', startDateRaw: '2026-06-10', endDateRaw: '2026-06-14'),
        ],
        pregnancy: PregnancyInput(
          isPregnant: false,
          isPostpartum: true,
          postpartumStartDate: CalendarDate(2026, 5, 1),
          lmpDate: CalendarDate(2025, 7, 1),
          history: [
            PregnancySpan(
              id: 'p1',
              lmpDate: CalendarDate(2025, 7, 1),
              endDate: CalendarDate(2026, 5, 1),
            ),
          ],
        ),
      ));

      // Before new postpartum period (May 20) -> still postpartum
      expect(
        engine.resolveDay(historyWithNewPeriod, const CalendarDate(2026, 5, 20)).phase.value,
        CyclePhase.postpartum,
      );
      // On new postpartum period (Jun 12) -> menstrual Day 3!
      final ppMenstrual = engine.resolveDay(historyWithNewPeriod, const CalendarDate(2026, 6, 12));
      expect(ppMenstrual.phase.value, CyclePhase.menstrual);
      expect(ppMenstrual.isObservedPeriodDay, isTrue);
      expect(ppMenstrual.cycleDay.value, 3);
    });
  });

  group('Fertility window bleeding overlap (M1), biomarkers & historical provenance (L3)', () {
    test('M1: short cycle preserves full 6-day O-5..O window and flags bleeding overlap explicitly', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 6, 8));
      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'c1', startDateRaw: '2026-05-11', endDateRaw: '2026-05-18'),
          RawCycleRecord(id: 'c2', startDateRaw: '2026-06-01', endDateRaw: '2026-06-08'), // 21d cycle, 8d period
        ],
      ));

      // minOvDay = max(8 + 2, 8) = 10 -> 2026-06-10
      final winRes = engine.computeCurrentFertileWindow(history);
      final win = winRes.value!;
      expect(win.start, const CalendarDate(2026, 6, 5)); // Full O-5..O preserved!
      expect(win.end, const CalendarDate(2026, 6, 10));
      expect(win.lengthInDays, 6);
      expect(win.overlapsBleeding, isTrue);
      expect(
        win.bleedingOverlapRange,
        const DateRange(start: CalendarDate(2026, 6, 5), end: CalendarDate(2026, 6, 8)),
      );
      expect(win.overlappingBleedingIsAssumed, isFalse);

      // Day 7 (Jun 7, O-3) overlaps observed bleeding: menstrual phase, yet fertile overlap preserved!
      final day7 = engine.resolveDay(history, const CalendarDate(2026, 6, 7));
      expect(day7.isObservedPeriodDay, isTrue);
      expect(day7.isFertileWindowDay, isTrue);
      expect(day7.fertileOverlapsBleeding, isTrue);
      expect(day7.fertilityBand.value, FertilityBand.high);
    });

    test('biomarker observations attach with review flags; sub-threshold BBT (+0.1C) is ignored', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 6, 15));
      final history = engine.normalize(ReproductiveInput(
        cycles: const [
          RawCycleRecord(id: 'c1', startDateRaw: '2026-05-04', endDateRaw: '2026-05-08'),
          RawCycleRecord(id: 'c2', startDateRaw: '2026-06-01', endDateRaw: '2026-06-05'),
        ],
        biomarkerLogs: {
          const CalendarDate(2026, 6, 12): const RawBiomarkerLog(
            recordId: 'log_12',
            date: CalendarDate(2026, 6, 12),
            basalBodyTemperatureC: 36.3,
          ),
          const CalendarDate(2026, 6, 13): const RawBiomarkerLog(
            recordId: 'log_13',
            date: CalendarDate(2026, 6, 13),
            lhTestResult: 'peak',
            cervicalMucus: 'egg_white',
            basalBodyTemperatureC: 36.4, // +0.1C -> below 0.2C threshold
          ),
          const CalendarDate(2026, 6, 14): const RawBiomarkerLog(
            recordId: 'log_14',
            date: CalendarDate(2026, 6, 14),
            basalBodyTemperatureC: 36.7, // +0.3C -> triggers bbt_rise
          ),
        },
      ));

      final ovRes = engine.estimateCurrentOvulation(history);
      final bbtSignals = ovRes.value!.observedSignals.where((s) => s.signalType == 'bbt_rise').toList();
      expect(bbtSignals.length, 1);
      expect(bbtSignals.first.date, const CalendarDate(2026, 6, 14));
      expect(ovRes.clinicalReviewFlags, isNotEmpty);
    });

    test('L3: historical cycle resolution references only relevant cycle IDs', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 7, 10));
      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'c1', startDateRaw: '2026-04-06', endDateRaw: '2026-04-10'),
          RawCycleRecord(id: 'c2', startDateRaw: '2026-05-04', endDateRaw: '2026-05-08'),
          RawCycleRecord(id: 'c3', startDateRaw: '2026-06-01', endDateRaw: '2026-06-05'),
          RawCycleRecord(id: 'c4', startDateRaw: '2026-06-29', endDateRaw: '2026-07-03'),
        ],
      ));

      // Query ovulation day of historical cycle c1 (2026-04-19)
      final histOv = engine.resolveDay(history, const CalendarDate(2026, 4, 19));
      expect(histOv.isOvulationDay, isTrue);
      expect(histOv.phase.inputRecordIds, unorderedEquals(['c1', 'c2']));
      expect(histOv.phase.inputRecordIds, isNot(contains('c4')));
    });
  });

  group('Pregnancy week boundaries, ACOG trimesters, EDD precedence & L1 edge cases', () {
    test('ACOG trimester transitions on exact completed-week boundaries', () {
      const lmp = CalendarDate(2026, 1, 1);

      final d13w6d = lmp.addDays(97);
      final r1 = ReproductiveHealthEngine(
        clock: FixedClock.onDate(d13w6d.year, d13w6d.month, d13w6d.day),
      ).resolvePregnancy(const PregnancyInput(isPregnant: true, lmpDate: lmp));
      expect(r1.value!.gestationalAge!.completedWeeks, 13);
      expect(r1.value!.gestationalAge!.daysIntoWeek, 6);
      expect(r1.value!.gestationalAge!.displayWeek, 14);
      expect(r1.value!.gestationalAge!.trimester, Trimester.first);

      final d14w0d = lmp.addDays(98);
      final r2 = ReproductiveHealthEngine(
        clock: FixedClock.onDate(d14w0d.year, d14w0d.month, d14w0d.day),
      ).resolvePregnancy(const PregnancyInput(isPregnant: true, lmpDate: lmp));
      expect(r2.value!.gestationalAge!.completedWeeks, 14);
      expect(r2.value!.gestationalAge!.trimester, Trimester.second);

      final d27w6d = lmp.addDays(195);
      final r3 = ReproductiveHealthEngine(
        clock: FixedClock.onDate(d27w6d.year, d27w6d.month, d27w6d.day),
      ).resolvePregnancy(const PregnancyInput(isPregnant: true, lmpDate: lmp));
      expect(r3.value!.gestationalAge!.trimester, Trimester.second);

      final d28w0d = lmp.addDays(196);
      final r4 = ReproductiveHealthEngine(
        clock: FixedClock.onDate(d28w0d.year, d28w0d.month, d28w0d.day),
      ).resolvePregnancy(const PregnancyInput(isPregnant: true, lmpDate: lmp));
      expect(r4.value!.gestationalAge!.trimester, Trimester.third);
    });

    test('clinician-confirmed EDD takes strict precedence and preserves both LMP & EDD provenance (L1)', () {
      const lmp = CalendarDate(2026, 1, 1);
      const clinicianEdd = CalendarDate(2026, 10, 15);
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 4, 16));

      final res = engine.resolvePregnancy(const PregnancyInput(
        isPregnant: true,
        lmpDate: lmp,
        lmpRecordId: 'lmp_1',
        clinicianConfirmedEdd: clinicianEdd,
        clinicianEddRecordId: 'us_edd_1',
        usualCycleLength: 32,
      ));

      final status = res.value!;
      expect(status.originalLmpDate, lmp);
      expect(status.eddSource, EddPrecedenceSource.clinicianConfirmed);
      expect(status.estimatedDueDate!.value, clinicianEdd);
      expect(status.estimatedDueDate!.evidenceType, EvidenceType.confirmed);
      expect(status.estimatedDueDate!.confidence, isNull);
      expect(res.inputRecordIds, containsAll(['us_edd_1', 'lmp_1']));
      expect(status.gestationalAge!.completedWeeks, 14);
      expect(status.gestationalAge!.daysIntoWeek, 0);
    });

    test('cycle-adjusted LMP EDD, missing LMP+EDD, and stale >43w pregnancy limitation (L1)', () {
      const lmp = CalendarDate(2026, 1, 1);
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 4, 15));

      final adj = engine.resolvePregnancy(const PregnancyInput(
        isPregnant: true,
        lmpDate: lmp,
        usualCycleLength: 35,
      ));
      expect(adj.value!.eddSource, EddPrecedenceSource.cycleAdjustedLmp);
      expect(adj.value!.estimatedDueDate!.value, lmp.addDays(287));

      // Missing both LMP and clinician EDD
      final missingBoth = engine.resolvePregnancy(const PregnancyInput(isPregnant: true));
      expect(missingBoth.value!.gestationalAge, isNull);
      expect(
        missingBoth.missingData,
        containsAll([MissingDataReason.missingLmpDate, MissingDataReason.missingClinicianEdd]),
      );

      // Stale / unusually advanced pregnancy (44w = 308 days after LMP)
      final staleDate = lmp.addDays(308);
      final staleRes = ReproductiveHealthEngine(
        clock: FixedClock.onDate(staleDate.year, staleDate.month, staleDate.day),
      ).resolvePregnancy(const PregnancyInput(isPregnant: true, lmpDate: lmp));
      expect(staleRes.value!.gestationalAge!.completedWeeks, 44);
      expect(staleRes.value!.gestationalAge!.daysUntilDue, -28);
      expect(staleRes.limitations, isNotEmpty);
      expect(staleRes.clinicalReviewFlags, isNotEmpty);
    });
  });

  group('Final Micro-Hardening Scenarios (Defects 1–4 & 8 Coverage Gaps)', () {
    test('1. Three chained overlapping cycles (May 1-5, May 3-7, May 6-10, May 29) anchor to May 1 (28d)', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 6, 10));

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'o1', startDateRaw: '2026-05-01', endDateRaw: '2026-05-05'),
          RawCycleRecord(id: 'o2', startDateRaw: '2026-05-03', endDateRaw: '2026-05-07'),
          RawCycleRecord(id: 'o3', startDateRaw: '2026-05-06', endDateRaw: '2026-05-10'),
          RawCycleRecord(id: 'o4', startDateRaw: '2026-05-29', endDateRaw: '2026-06-02'),
        ],
      ));

      // All 4 original records preserved verbatim
      expect(history.allCyclesAsc.map((c) => c.id).toList(), ['o1', 'o2', 'o3', 'o4']);
      expect(history.hasOverlaps, isTrue);

      // Chained cluster expands clusterMaxEnd (May 5 -> May 7 -> May 10), keeping May 1 as anchor
      expect(history.statisticalCyclesAsc.map((c) => c.id).toList(), ['o1', 'o4']);
      expect(history.validIntervals.length, 1);
      expect(history.validIntervals.first.lengthDays, 28);
      expect(history.validIntervals.first.fromCycleId, 'o1');
      expect(history.validIntervals.first.toCycleId, 'o4');

      // Defect 4: overlappingCycleFlagged propagates from statistics into period prediction
      final predRes = engine.predictNextPeriod(history);
      expect(predRes.value!.predictedStartDate, const CalendarDate(2026, 6, 26));
      expect(predRes.evidenceType, EvidenceType.predicted);
      expect(predRes.missingData, contains(MissingDataReason.overlappingCycleFlagged));
    });

    test('2. Duplicate starts with two different non-null end dates flag conflict and select deterministically', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 6, 10));

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'd_short', startDateRaw: '2026-05-01', endDateRaw: '2026-05-04'),
          RawCycleRecord(id: 'd_long', startDateRaw: '2026-05-01', endDateRaw: '2026-05-06'),
          RawCycleRecord(id: 'next1', startDateRaw: '2026-05-29', endDateRaw: '2026-06-02'),
        ],
      ));

      expect(history.allCyclesAsc.length, 3);
      expect(history.hasDuplicates, isTrue);
      expect(
        history.issues.any((i) => i.type == CycleDataIssueType.conflictingDuplicateEndDates),
        isTrue,
      );
      // Deterministic policy selects latest observed endDate (May 6 -> d_long)
      expect(history.statisticalCyclesAsc.first.id, 'd_long');
      expect(history.statisticalCyclesAsc.first.observedEndDate, const CalendarDate(2026, 5, 6));

      // Defect 4: duplicateCycleStartFlagged propagates into PeriodPrediction
      final predRes = engine.predictNextPeriod(history);
      expect(predRes.missingData, contains(MissingDataReason.duplicateCycleStartFlagged));
    });

    test('3. Direct predictNextPeriod and estimateCurrentOvulation suspend during active pregnancy', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 4, 15));

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'pre1', startDateRaw: '2025-12-04', endDateRaw: '2025-12-08'),
          RawCycleRecord(id: 'pre2', startDateRaw: '2026-01-01', endDateRaw: '2026-01-05'),
        ],
        pregnancy: PregnancyInput(
          isPregnant: true,
          lmpDate: CalendarDate(2026, 1, 1),
          lmpRecordId: 'pre2',
        ),
      ));

      final predRes = engine.predictNextPeriod(history);
      expect(predRes.value, isNull);
      expect(predRes.confidence, ConfidenceLevel.insufficientData);
      expect(predRes.limitations.first.toLowerCase(), contains('active pregnancy'));

      final ovRes = engine.estimateCurrentOvulation(history);
      expect(ovRes.value, isNull);
      expect(ovRes.confidence, ConfidenceLevel.insufficientData);
      expect(ovRes.limitations.first.toLowerCase(), contains('active pregnancy'));

      final winRes = engine.computeCurrentFertileWindow(history);
      expect(winRes.value, isNull);
    });

    test('4. Direct predictNextPeriod and estimateCurrentOvulation suspend during postpartum pre-first-period', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 6, 1));

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'pre1', startDateRaw: '2025-07-01', endDateRaw: '2025-07-05'),
        ],
        pregnancy: PregnancyInput(
          isPregnant: false,
          isPostpartum: true,
          postpartumStartDate: CalendarDate(2026, 5, 1),
          lmpDate: CalendarDate(2025, 7, 1),
          lmpRecordId: 'pre1',
          history: [
            PregnancySpan(
              id: 'span1',
              lmpDate: CalendarDate(2025, 7, 1),
              endDate: CalendarDate(2026, 5, 1),
            ),
          ],
        ),
      ));

      final predRes = engine.predictNextPeriod(history);
      expect(predRes.value, isNull);
      expect(predRes.confidence, ConfidenceLevel.insufficientData);
      expect(predRes.limitations.first.toLowerCase(), contains('postpartum'));

      final ovRes = engine.estimateCurrentOvulation(history);
      expect(ovRes.value, isNull);
      expect(ovRes.confidence, ConfidenceLevel.insufficientData);
      expect(ovRes.limitations.first.toLowerCase(), contains('postpartum'));
    });

    test('5. Historical pregnancy date lookup during postpartum (LMP Jul 1 2025, PP May 1 2026, query Jan 15 2026)', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 6, 1));

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'pre1', startDateRaw: '2025-07-01', endDateRaw: '2025-07-05'),
        ],
        pregnancy: PregnancyInput(
          isPregnant: false,
          isPostpartum: true,
          postpartumStartDate: CalendarDate(2026, 5, 1),
          lmpDate: CalendarDate(2025, 7, 1),
          history: [
            PregnancySpan(
              id: 'hist_preg_1',
              lmpDate: CalendarDate(2025, 7, 1),
              endDate: CalendarDate(2026, 5, 1),
            ),
          ],
        ),
      ));

      final jan15 = engine.resolveDay(history, const CalendarDate(2026, 1, 15));
      expect(jan15.phase.value, CyclePhase.pregnant);
      expect(jan15.phase.evidenceType, EvidenceType.observed);
      expect(jan15.phase.inputRecordIds, contains('hist_preg_1'));
      // Distinct from active pregnancy (`isPregnant: false` on completed historical span)
      expect(jan15.pregnancyStatus!.value!.isPregnant, isFalse);
      expect(jan15.pregnancyStatus!.value!.isPostpartum, isFalse);
    });

    test('6. Subsequent second and later postpartum cycles resume cleanly without pre-pregnancy leakage', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 8, 20));

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'pre1', startDateRaw: '2025-07-01', endDateRaw: '2025-07-05'),
          RawCycleRecord(id: 'pp1', startDateRaw: '2026-07-01', endDateRaw: '2026-07-05'),
          RawCycleRecord(id: 'pp2', startDateRaw: '2026-07-31', endDateRaw: '2026-08-04'), // 30d postpartum cycle
        ],
        pregnancy: PregnancyInput(
          isPregnant: false,
          isPostpartum: true,
          postpartumStartDate: CalendarDate(2026, 5, 1),
          lmpDate: CalendarDate(2025, 7, 1),
          history: [
            PregnancySpan(
              id: 'span1',
              lmpDate: CalendarDate(2025, 7, 1),
              endDate: CalendarDate(2026, 5, 1),
            ),
          ],
        ),
      ));

      // Pre-pregnancy gap excluded; only postpartum interval (30d) drives stats
      expect(history.validIntervals.map((e) => e.lengthDays).toList(), [30]);
      final predRes = engine.predictNextPeriod(history);
      expect(predRes.value, isNotNull);
      expect(predRes.value!.anchorCycleStart, const CalendarDate(2026, 7, 31));
      expect(predRes.value!.predictedStartDate, const CalendarDate(2026, 8, 30));
      expect(predRes.value!.lateStatus.isLate, isFalse);

      final ovRes = engine.estimateCurrentOvulation(history);
      expect(ovRes.value, isNotNull);
      // 30 - 14 = Day 16 -> 2026-08-15
      expect(ovRes.value!.estimatedOvulationDate, const CalendarDate(2026, 8, 15));
    });

    test('7. Fertility window overlapping assumed bleeding (endDate: null) flags overlappingBleedingIsAssumed', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 6, 6));

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 's1', startDateRaw: '2026-05-11', endDateRaw: '2026-05-17'),
          RawCycleRecord(id: 's2', startDateRaw: '2026-06-01', endDateRaw: null), // 21d cycle, assumed 7d bleed
        ],
        fallbackPeriodLength: 7,
      ));

      final winRes = engine.computeCurrentFertileWindow(history);
      final win = winRes.value!;
      expect(win.lengthInDays, 6);
      expect(win.overlapsBleeding, isTrue);
      expect(win.overlappingBleedingIsAssumed, isTrue);
      expect(win.bleedingOverlapRange, isNotNull);

      final overlapDay = engine.resolveDay(history, win.start);
      expect(overlapDay.isAssumedPeriodDay, isTrue);
      expect(overlapDay.isFertileWindowDay, isTrue);
      expect(overlapDay.fertileOverlapsBleeding, isTrue);
      expect(overlapDay.fertilityBand.value, FertilityBand.moderate);
    });

    test('8. Future fertility estimates for a non-late user across month +1 and month +2', () {
      final engine = ReproductiveHealthEngine(clock: FixedClock.onDate(2026, 6, 10));

      final history = engine.normalize(const ReproductiveInput(
        cycles: [
          RawCycleRecord(id: 'c1', startDateRaw: '2026-04-06', endDateRaw: '2026-04-10'),
          RawCycleRecord(id: 'c2', startDateRaw: '2026-05-04', endDateRaw: '2026-05-08'),
          RawCycleRecord(id: 'c3', startDateRaw: '2026-06-01', endDateRaw: '2026-06-05'),
        ],
      ));

      // Month +1 projected cycle starts 2026-06-29 (28d) -> Ovulation Day 14 = 2026-07-12
      final m1Ov = engine.resolveDay(history, const CalendarDate(2026, 7, 12));
      expect(m1Ov.isOvulationDay, isTrue);
      expect(m1Ov.isFertileWindowDay, isTrue);
      expect(m1Ov.fertilityBand.value, FertilityBand.peak);
      expect(m1Ov.phase.evidenceType, EvidenceType.predicted);
      expect(m1Ov.cycleDay.value, 14);

      // Month +2 projected cycle starts 2026-07-27 (28d) -> Ovulation Day 14 = 2026-08-09
      final m2Ov = engine.resolveDay(history, const CalendarDate(2026, 8, 9));
      expect(m2Ov.isOvulationDay, isTrue);
      expect(m2Ov.isFertileWindowDay, isTrue);
      expect(m2Ov.fertilityBand.value, FertilityBand.peak);
      expect(m2Ov.phase.evidenceType, EvidenceType.predicted);
      expect(m2Ov.cycleDay.value, 14);
      expect(m2Ov.phase.confidence, isNotNull);

      // Month +2 predicted period start (2026-07-27)
      final m2Start = engine.resolveDay(history, const CalendarDate(2026, 7, 27));
      expect(m2Start.isPredictedPeriodDay, isTrue);
      expect(m2Start.phase.value, CyclePhase.menstrual);
      expect(m2Start.cycleDay.value, 1);
    });
  });
}
