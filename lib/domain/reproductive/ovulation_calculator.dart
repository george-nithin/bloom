import 'dart:math' as math;

import 'calendar_date.dart';
import 'evidence_models.dart';
import 'reproductive_models.dart';

/// Calendar-anchored ovulation estimator with non-destructive biomarker signal
/// attachment.
///
/// Clinical responsibility note:
/// - Calendar ovulation is estimated using an assumed luteal phase length of
///   [defaultAssumedLutealLengthDays] (14 days), clamped strictly after the
///   bleeding window (`max(periodLength + 2, 8)`) and at least 10 days before
///   the end of the cycle (`cycleLength - 10`).
/// - Observed biomarkers (LH surge, BBT rise, fertile cervical mucus) are
///   attached transparently as [ObservedBiomarkerSignal] entries with
///   directional clinical notes, rather than applying unvalidated heuristic
///   probability shifts or inventing medical percentages.
final class OvulationCalculator {
  static const String methodId = 'luteal_anchored_ovulation_v1';
  static const String version = '1.1.0';
  static const int defaultAssumedLutealLengthDays = 14;
  static const double bbtRiseThresholdC = 0.2;

  final Clock clock;

  const OvulationCalculator({this.clock = const SystemClock()});

  HealthResult<OvulationEstimate> estimateForCycle({
    required CalendarDate cycleStart,
    required int cycleLength,
    required int periodLength,
    required NormalizedCycleHistory history,
    required CycleStatistics stats,
    List<String>? relevantCycleRecordIds,
    int assumedLutealLengthDays = defaultAssumedLutealLengthDays,
  }) {
    final safeCycleLen = cycleLength.clamp(15, 90);
    final safePeriodLen = periodLength.clamp(1, 15);

    // 1-based cycle day bounds: strictly after period, leaving room for luteal phase.
    final minOvDay = math.max(safePeriodLen + 2, 8);
    final maxOvDay = math.max(minOvDay, safeCycleLen - 10);
    final rawOvDay = safeCycleLen - assumedLutealLengthDays;
    final ovCycleDay = rawOvDay.clamp(minOvDay, maxOvDay);

    // Cycle Day 1 is cycleStart, so Day N is cycleStart.addDays(N - 1).
    final estimatedDate = cycleStart.addDays(ovCycleDay - 1);

    final cycleEnd = cycleStart.addDays(safeCycleLen - 1);
    final signals = _collectObservedSignals(
      history.biomarkerLogs,
      cycleStart: cycleStart,
      cycleEnd: cycleEnd,
    );

    final missing = <MissingDataReason>[];
    final limitations = <String>[
      'Calendar ovulation assumes an average $assumedLutealLengthDays-day luteal phase; individual luteal phases commonly vary between 11 and 16 days.',
    ];

    if (stats.usedFallbackCycleLength) {
      missing.add(MissingDataReason.fewerThanTwoCycles);
    }
    if (signals.isEmpty) {
      missing.add(MissingDataReason.noBiomarkersLogged);
      limitations.add(
        'No LH, basal body temperature, or cervical mucus observations were logged for this cycle.',
      );
    }

    final confidence =
        _classifyConfidence(stats, hasBiomarkers: signals.isNotEmpty);

    // Reference only the relevant cycle record IDs when provided (e.g. for a
    // specific historical cycle) rather than over-attributing all history.
    final cycleIds = relevantCycleRecordIds ??
        history.statisticalCyclesAsc.map((c) => c.id).toList(growable: false);
    final inputIds = <String>{
      ...cycleIds,
      ...signals.map((s) => s.recordId),
    }.toList(growable: false);

    final estimate = OvulationEstimate(
      cycleStart: cycleStart,
      estimatedOvulationDate: estimatedDate,
      estimatedCycleDay: ovCycleDay,
      assumedLutealLengthDays: assumedLutealLengthDays,
      observedSignals: List.unmodifiable(signals),
    );

    return HealthResult<OvulationEstimate>(
      value: estimate,
      evidenceType: EvidenceType.predicted,
      source: EvidenceSource.ovulationEstimateModel,
      inputRecordIds: List.unmodifiable(inputIds),
      calculationMethod: methodId,
      calculationVersion: version,
      confidence: confidence,
      calculatedAt: clock.nowUtc(),
      applicableRange: DateRange(start: estimatedDate, end: estimatedDate),
      missingData: List.unmodifiable(missing),
      limitations: List.unmodifiable(limitations),
      clinicalReviewFlags: const [
        'Assumed 14-day luteal phase is a population baseline and requires clinical review before any biomarker-driven date shifting is enabled.',
        'LH surge, BBT shift (>=0.2°C), and cervical mucus are currently surfaced as observational signals only, not deterministic date overrides.',
      ],
    );
  }

  List<ObservedBiomarkerSignal> _collectObservedSignals(
    Map<CalendarDate, RawBiomarkerLog> logs, {
    required CalendarDate cycleStart,
    required CalendarDate cycleEnd,
  }) {
    if (logs.isEmpty) return const [];

    final signals = <ObservedBiomarkerSignal>[];
    final sortedDates = logs.keys
        .where((d) => d.isOnOrAfter(cycleStart) && d.isOnOrBefore(cycleEnd))
        .toList()
      ..sort();

    for (final date in sortedDates) {
      final log = logs[date]!;

      final lh = log.lhTestResult?.trim().toLowerCase();
      if (lh == 'peak' || lh == 'positive') {
        signals.add(ObservedBiomarkerSignal(
          date: date,
          recordId: log.recordId,
          signalType: lh == 'peak' ? 'lh_peak' : 'lh_positive',
          directionalNote:
              'Observed LH $lh typically precedes ovulation by approximately 24–36 hours.',
        ));
      }

      final mucus = log.cervicalMucus?.trim().toLowerCase();
      if (mucus == 'egg_white' || mucus == 'egg white' || mucus == 'watery') {
        signals.add(ObservedBiomarkerSignal(
          date: date,
          recordId: log.recordId,
          signalType: mucus == 'watery' ? 'watery_mucus' : 'egg_white_mucus',
          directionalNote:
              'Observed fertile-type cervical mucus correlates with rising estrogen approaching ovulation.',
        ));
      }

      if (log.basalBodyTemperatureC != null) {
        final prevLog = logs[date.subtractDays(1)];
        if (prevLog?.basalBodyTemperatureC != null) {
          final rise =
              log.basalBodyTemperatureC! - prevLog!.basalBodyTemperatureC!;
          if (rise >= bbtRiseThresholdC) {
            signals.add(ObservedBiomarkerSignal(
              date: date,
              recordId: log.recordId,
              signalType: 'bbt_rise',
              directionalNote:
                  'Observed temperature rise (+${rise.toStringAsFixed(2)}°C) typically follows ovulation retrospectively.',
            ));
          }
        }
      }
    }

    return signals;
  }

  ConfidenceLevel _classifyConfidence(
    CycleStatistics stats, {
    required bool hasBiomarkers,
  }) {
    if (stats.validIntervalCount == 0 && !hasBiomarkers) {
      return ConfidenceLevel.insufficientData;
    }
    if (stats.validIntervalCount < 2) {
      return ConfidenceLevel.low;
    }
    final spread = stats.variationSpreadDays ?? 0;
    if (spread > 9) return ConfidenceLevel.low;
    if (stats.validIntervalCount >= 3 && spread <= 5 && hasBiomarkers) {
      return ConfidenceLevel.high;
    }
    return ConfidenceLevel.moderate;
  }
}
