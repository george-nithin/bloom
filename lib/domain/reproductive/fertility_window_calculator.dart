import 'calendar_date.dart';
import 'evidence_models.dart';
import 'reproductive_models.dart';

/// Authoritative clinical 6-day fertile window calculator (`O-5` through `O`).
///
/// Methodology:
/// - Preserves the full biological 6-day fertile window (`O-5..O`) without
///   silently trimming days that overlap observed or assumed bleeding.
/// - Any overlap with bleeding is surfaced explicitly via
///   [FertilityWindow.overlapsBleeding], [FertilityWindow.bleedingOverlapRange],
///   and [FertilityWindow.overlappingBleedingIsAssumed].
/// - Outputs qualitative [FertilityBand] classifications (`peak`, `high`,
///   `moderate`, `low`) rather than invented conception percentages.
final class FertilityWindowCalculator {
  static const String methodId = 'six_day_fertile_window_v1';
  static const String version = '1.1.0';
  static const int spermSurvivalLeadDays = 5;

  final Clock clock;

  const FertilityWindowCalculator({this.clock = const SystemClock()});

  /// Computes the full 6-day fertile window for a single cycle anchored at
  /// [ovulationResult], recording any overlap with [bleedingEndDate].
  HealthResult<FertilityWindow> computeWindow({
    required HealthResult<OvulationEstimate> ovulationResult,
    required CalendarDate bleedingEndDate,
    bool isBleedingEndAssumed = false,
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
        clinicalReviewFlags: ovulationResult.clinicalReviewFlags,
      );
    }

    final ovDate = estimate.estimatedOvulationDate;
    final windowStart = ovDate.subtractDays(spermSurvivalLeadDays);
    final overlapsBleeding = windowStart.isOnOrBefore(bleedingEndDate);

    DateRange? overlapRange;
    if (overlapsBleeding) {
      final overlapEnd =
          bleedingEndDate.isBefore(ovDate) ? bleedingEndDate : ovDate;
      overlapRange = DateRange(start: windowStart, end: overlapEnd);
    }

    final window = FertilityWindow(
      cycleStart: estimate.cycleStart,
      start: windowStart,
      end: ovDate,
      estimatedOvulationDate: ovDate,
      overlapsBleeding: overlapsBleeding,
      bleedingOverlapRange: overlapRange,
      overlappingBleedingIsAssumed: overlapsBleeding && isBleedingEndAssumed,
    );

    final limitations = <String>[
      'Fertile window is an estimate based on calendar ovulation and is not suitable for contraception.',
      if (overlapsBleeding)
        isBleedingEndAssumed
            ? 'The start of the estimated fertile window overlaps an assumed bleeding window; log your period end date to refine bleeding overlap.'
            : 'The start of the estimated fertile window overlaps recorded bleeding; early ovulation can still overlap late menstrual bleeding in shorter cycles.',
    ];

    final reviewFlags = <String>{
      ...ovulationResult.clinicalReviewFlags,
      '6-day fertile window (O-5 through O) and qualitative band boundaries (O-1..O Peak, O-3..O-2 High, O-5..O-4 Moderate, O+1 Low) require clinical review.',
    }.toList(growable: false);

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
      limitations: List.unmodifiable(limitations),
      clinicalReviewFlags: List.unmodifiable(reviewFlags),
    );
  }

  /// Classifies qualitative [FertilityBand] for [date] given its cycle's
  /// [windowResult] and whether [date] is an observed/assumed bleeding day.
  ///
  /// Preserves the estimated fertile band even when [date] overlaps bleeding
  /// (surfacing an explicit limitation instead of silently hiding potentially
  /// fertile days).
  HealthResult<FertilityBand> bandForDate({
    required CalendarDate date,
    required HealthResult<FertilityWindow> windowResult,
    required bool isBleedingDay,
    bool isBleedingAssumed = false,
  }) {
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
        clinicalReviewFlags: windowResult.clinicalReviewFlags,
      );
    }

    final offsetFromOv = date.daysSince(window.estimatedOvulationDate);
    final inWindow = window.contains(date);

    final FertilityBand band;
    if (!inWindow) {
      band = FertilityBand.low;
    } else if (offsetFromOv == 0 || offsetFromOv == -1) {
      band = FertilityBand.peak;
    } else if (offsetFromOv == -2 || offsetFromOv == -3) {
      band = FertilityBand.high;
    } else {
      // O-5 or O-4 inside the full 6-day window
      band = FertilityBand.moderate;
    }

    final limitations = <String>[
      'Relative fertility band indicates timing within the estimated fertile window, not an individual pregnancy probability.',
      if (isBleedingDay && inWindow)
        isBleedingAssumed
            ? 'This estimated fertile-window day overlaps an assumed bleeding day; fertility may still be present.'
            : 'This estimated fertile-window day overlaps recorded bleeding; sperm can survive up to 5 days in shorter cycles.',
    ];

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
      limitations: List.unmodifiable(limitations),
      clinicalReviewFlags: windowResult.clinicalReviewFlags,
    );
  }
}
