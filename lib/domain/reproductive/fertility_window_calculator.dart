import 'calendar_date.dart';
import 'evidence_models.dart';
import 'reproductive_models.dart';

/// Authoritative clinical 6-day fertile window calculator (`O-5` through `O`).
///
/// Methodology:
/// - Biologically grounded in sperm survival (up to ~5 days in fertile mucus)
///   and egg viability (~12–24 hours post-ovulation): the fertile window spans
///   the 5 days preceding estimated ovulation through estimated ovulation day
///   (6 days total), never overlapping observed bleeding days.
/// - Outputs qualitative [FertilityBand] classifications (`peak`, `high`,
///   `moderate`, `low`) rather than invented conception percentages.
/// - Works consistently for historical, current, and future projected cycles.
final class FertilityWindowCalculator {
  static const String methodId = 'six_day_fertile_window_v1';
  static const String version = '1.0.0';
  static const int spermSurvivalLeadDays = 5;

  final Clock clock;

  const FertilityWindowCalculator({this.clock = const SystemClock()});

  /// Computes the 6-day fertile window for a single cycle anchored at
  /// [ovulationEstimate] and bounded strictly after [bleedingEndDate].
  HealthResult<FertilityWindow> computeWindow({
    required HealthResult<OvulationEstimate> ovulationResult,
    required CalendarDate bleedingEndDate,
  }) {
    final estimate = ovulationResult.value;
    if (estimate == null) {
      return HealthResult<FertilityWindow>(
        value: null,
        evidenceType: EvidenceType.predicted,
        source: EvidenceSource.fertilityWindowModel,
        inputRecordIds: ovulationResult.inputRecordIds,
        calculationMethod: methodId,
        calculationVersion: version,
        confidence: ConfidenceLevel.insufficientData,
        calculatedAt: clock.nowUtc(),
        missingData: ovulationResult.missingData,
        limitations: const [
          'Cannot estimate fertile window without an ovulation estimate.',
        ],
      );
    }

    final ovDate = estimate.estimatedOvulationDate;
    final rawStart = ovDate.subtractDays(spermSurvivalLeadDays);
    final earliestAfterBleed = bleedingEndDate.addDays(1);
    final trimmed = rawStart.isBefore(earliestAfterBleed);
    final effectiveStart = trimmed
        ? (earliestAfterBleed.isAfter(ovDate) ? ovDate : earliestAfterBleed)
        : rawStart;

    final window = FertilityWindow(
      cycleStart: estimate.cycleStart,
      start: effectiveStart,
      end: ovDate,
      estimatedOvulationDate: ovDate,
      wasTrimmedAfterBleeding: trimmed,
    );

    return HealthResult<FertilityWindow>(
      value: window,
      evidenceType: EvidenceType.predicted,
      source: EvidenceSource.fertilityWindowModel,
      inputRecordIds: ovulationResult.inputRecordIds,
      calculationMethod: methodId,
      calculationVersion: version,
      confidence: ovulationResult.confidence,
      calculatedAt: clock.nowUtc(),
      applicableRange: window.range,
      missingData: ovulationResult.missingData,
      limitations: const [
        'Fertile window is an estimate based on calendar ovulation and is not suitable for contraception.',
      ],
      clinicalReviewFlags: const [
        '6-day fertile window (O-5 through O) and qualitative band boundaries (O-1..O Peak, O-3..O-2 High, O-5..O-4 Moderate, O+1 Low) should be confirmed against clinical guidelines.',
      ],
    );
  }

  /// Classifies qualitative [FertilityBand] for [date] given its cycle's
  /// [windowResult] and whether [date] is an observed/assumed bleeding day.
  HealthResult<FertilityBand> bandForDate({
    required CalendarDate date,
    required HealthResult<FertilityWindow> windowResult,
    required bool isBleedingDay,
  }) {
    if (isBleedingDay) {
      return HealthResult<FertilityBand>(
        value: FertilityBand.low,
        evidenceType: EvidenceType.predicted,
        source: EvidenceSource.fertilityWindowModel,
        inputRecordIds: windowResult.inputRecordIds,
        calculationMethod: methodId,
        calculationVersion: version,
        confidence: windowResult.confidence ?? ConfidenceLevel.low,
        calculatedAt: clock.nowUtc(),
        applicableRange: DateRange(start: date, end: date),
        limitations: const [
          'Fertility is typically low during menstrual bleeding, though early ovulation can occasionally occur in short cycles.',
        ],
      );
    }

    final window = windowResult.value;
    if (window == null) {
      return HealthResult<FertilityBand>(
        value: null,
        evidenceType: EvidenceType.predicted,
        source: EvidenceSource.fertilityWindowModel,
        inputRecordIds: windowResult.inputRecordIds,
        calculationMethod: methodId,
        calculationVersion: version,
        confidence: ConfidenceLevel.insufficientData,
        calculatedAt: clock.nowUtc(),
        applicableRange: DateRange(start: date, end: date),
        missingData: windowResult.missingData,
        limitations: const [
          'Log a period start date to estimate daily fertility.',
        ],
      );
    }

    final offsetFromOv = date.daysSince(window.estimatedOvulationDate);
    final FertilityBand band;
    if (!window.contains(date)) {
      band = FertilityBand.low;
    } else if (offsetFromOv == 0 || offsetFromOv == -1) {
      band = FertilityBand.peak;
    } else if (offsetFromOv == -2 || offsetFromOv == -3) {
      band = FertilityBand.high;
    } else {
      // O-5 or O-4 inside the 6-day window
      band = FertilityBand.moderate;
    }

    return HealthResult<FertilityBand>(
      value: band,
      evidenceType: EvidenceType.predicted,
      source: EvidenceSource.fertilityWindowModel,
      inputRecordIds: windowResult.inputRecordIds,
      calculationMethod: methodId,
      calculationVersion: version,
      confidence: windowResult.confidence,
      calculatedAt: clock.nowUtc(),
      applicableRange: DateRange(start: date, end: date),
      missingData: windowResult.missingData,
      limitations: const [
        'Relative fertility band indicates timing within the estimated fertile window, not an individual pregnancy probability.',
      ],
    );
  }
}
