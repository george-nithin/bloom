import 'calendar_date.dart';
import 'evidence_models.dart';

// ─────────────────────────────────────────────────────────────────────────────
// INPUT MODELS (Pure Dart — decoupled from Flutter/Supabase/BloomState)
// ─────────────────────────────────────────────────────────────────────────────

/// Immutable representation of a user's raw recorded cycle/period entry.
final class RawCycleRecord {
  final String id;
  final String startDateRaw;
  final String? endDateRaw;
  final int? recordedPeriodLength;
  final int? recordedCycleLength;
  final String? sourceLabel;

  const RawCycleRecord({
    required this.id,
    required this.startDateRaw,
    this.endDateRaw,
    this.recordedPeriodLength,
    this.recordedCycleLength,
    this.sourceLabel,
  });
}

/// Immutable representation of a daily biomarker observation.
final class RawBiomarkerLog {
  final String recordId;
  final CalendarDate date;
  final bool isPeriodDay;
  final double? basalBodyTemperatureC;
  final String? cervicalMucus; // e.g. 'dry', 'sticky', 'creamy', 'watery', 'egg_white'
  final String? lhTestResult; // e.g. 'negative', 'positive', 'peak'
  final String? pregnancyTestResult;

  const RawBiomarkerLog({
    required this.recordId,
    required this.date,
    this.isPeriodDay = false,
    this.basalBodyTemperatureC,
    this.cervicalMucus,
    this.lhTestResult,
    this.pregnancyTestResult,
  });
}

/// Historical or active pregnancy span used to exclude gestation gaps from
/// menstrual cycle averages without deleting LMP or historical cycles.
final class PregnancySpan {
  final String id;
  final CalendarDate lmpDate;
  final CalendarDate? endDate; // delivery/outcome date; null if ongoing

  const PregnancySpan({
    required this.id,
    required this.lmpDate,
    this.endDate,
  });
}

/// Input contract for gestational age and EDD resolution.
final class PregnancyInput {
  final bool isPregnant;
  final CalendarDate? lmpDate;
  final String? lmpRecordId;
  final CalendarDate? clinicianConfirmedEdd;
  final String? clinicianEddRecordId;
  final CalendarDate? confirmationDate;
  final String? confirmationMethod;
  final int? usualCycleLength;
  final bool isPostpartum;
  final CalendarDate? postpartumStartDate;
  final List<PregnancySpan> history;

  const PregnancyInput({
    this.isPregnant = false,
    this.lmpDate,
    this.lmpRecordId,
    this.clinicianConfirmedEdd,
    this.clinicianEddRecordId,
    this.confirmationDate,
    this.confirmationMethod,
    this.usualCycleLength,
    this.isPostpartum = false,
    this.postpartumStartDate,
    this.history = const [],
  });
}

/// Top-level immutable input snapshot for [ReproductiveHealthEngine].
final class ReproductiveInput {
  final List<RawCycleRecord> cycles;
  final Map<CalendarDate, RawBiomarkerLog> biomarkerLogs;
  final int fallbackCycleLength;
  final int fallbackPeriodLength;
  final bool tryingToConceive;
  final PregnancyInput pregnancy;

  const ReproductiveInput({
    required this.cycles,
    this.biomarkerLogs = const {},
    this.fallbackCycleLength = 28,
    this.fallbackPeriodLength = 5,
    this.tryingToConceive = false,
    this.pregnancy = const PregnancyInput(),
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// NORMALIZED HISTORY MODELS (Non-destructive; preserves original records)
// ─────────────────────────────────────────────────────────────────────────────

enum CycleDataIssueType {
  invalidStartDate,
  invalidEndDate,
  endBeforeStart,
  missingEndDate,
  prolongedBleedingFlagged,
  duplicateStartDate,
  conflictingDuplicateEndDates,
  overlappingCycle,
  subMinimumIntervalExcluded,
  longUntrackedGapExcluded,
  pregnancyGapExcluded,
}

/// Non-destructive flag describing an anomaly detected during normalization.
final class CycleDataIssue {
  final CycleDataIssueType type;
  final List<String> recordIds;
  final String message;

  const CycleDataIssue({
    required this.type,
    required this.recordIds,
    required this.message,
  });
}

/// Non-destructive view of a single recorded cycle with resolved safe bounds.
final class NormalizedCycle {
  /// Original untouched record preserved verbatim.
  final RawCycleRecord original;

  final String id;
  final CalendarDate startDate;

  /// Observed end date if explicitly provided and valid; otherwise `null`.
  final CalendarDate? observedEndDate;

  /// Safe, bounded effective end date used for calendar/phase calculation.
  /// Never extends indefinitely when [observedEndDate] is `null`, and stays
  /// separate from [rawObservedBleedingDays] when bleeding exceeds the 15-day
  /// application-level calculation boundary.
  final CalendarDate effectiveEndDate;

  /// True when [effectiveEndDate] was inferred from fallback period length.
  final bool isEndDateAssumed;

  /// Original observed bleeding duration in days (`observedEndDate - startDate + 1`),
  /// preserved verbatim even when it exceeds the 15-day calculation boundary.
  final int? rawObservedBleedingDays;

  /// True when [rawObservedBleedingDays] exceeds the application-level 15-day
  /// review threshold.
  final bool isProlongedBleeding;

  /// Observed bleeding duration within normal calculation bounds (`1..15` days)
  /// used for average period length statistics; `null` if assumed or prolonged.
  final int? observedPeriodLength;

  final bool isDuplicateStart;
  final bool isOverlapping;

  const NormalizedCycle({
    required this.original,
    required this.id,
    required this.startDate,
    required this.observedEndDate,
    required this.effectiveEndDate,
    required this.isEndDateAssumed,
    required this.rawObservedBleedingDays,
    this.isProlongedBleeding = false,
    required this.observedPeriodLength,
    this.isDuplicateStart = false,
    this.isOverlapping = false,
  });

  DateRange get effectiveBleedingRange =>
      DateRange(start: startDate, end: effectiveEndDate);
}

/// Validated inter-cycle interval between two consecutive cycle starts.
final class CycleInterval {
  final String fromCycleId;
  final String toCycleId;
  final CalendarDate startDate;
  final CalendarDate nextStartDate;
  final int lengthDays;

  const CycleInterval({
    required this.fromCycleId,
    required this.toCycleId,
    required this.startDate,
    required this.nextStartDate,
    required this.lengthDays,
  });
}

/// Reason a recorded inter-cycle interval was excluded from statistical averages.
enum IntervalExclusionReason {
  subMinimumGap,
  longUntrackedGap,
  pregnancySpan,
}

/// Structured record of an inter-cycle interval excluded from average cycle
/// length calculations, preserved intact for irregularity and clinical analysis.
final class ExcludedCycleInterval {
  final String fromCycleId;
  final String toCycleId;
  final CalendarDate startDate;
  final CalendarDate nextStartDate;
  final int lengthDays;
  final IntervalExclusionReason reason;
  final bool involvesPregnancy;
  final bool involvesDataQualityIssue;

  const ExcludedCycleInterval({
    required this.fromCycleId,
    required this.toCycleId,
    required this.startDate,
    required this.nextStartDate,
    required this.lengthDays,
    required this.reason,
    required this.involvesPregnancy,
    required this.involvesDataQualityIssue,
  });

  List<String> get recordIds => [fromCycleId, toCycleId];
}

/// Complete non-destructive normalized cycle history.
final class NormalizedCycleHistory {
  /// All parseable cycles sorted ascending by [NormalizedCycle.startDate].
  /// Original records are preserved; duplicates/overlaps are flagged, not erased.
  final List<NormalizedCycle> allCyclesAsc;

  /// Deterministic canonical cycle representatives used for statistical
  /// interval calculation (one per unique startDate, and anchored to the
  /// earliest start of an overlapping bleeding cluster so overlapping records
  /// do not shift subsequent intervals).
  final List<NormalizedCycle> statisticalCyclesAsc;

  /// Validated intervals (`15..90` days, excluding pregnancy spans).
  final List<CycleInterval> validIntervals;

  /// Structured intervals excluded from statistical averages (`<15d`, `>90d`,
  /// or spanning a recorded pregnancy), preserved for irregularity analysis.
  final List<ExcludedCycleInterval> excludedIntervals;

  /// All detected data-quality issues.
  final List<CycleDataIssue> issues;

  final Map<CalendarDate, RawBiomarkerLog> biomarkerLogs;
  final int fallbackCycleLength;
  final int fallbackPeriodLength;
  final bool tryingToConceive;
  final PregnancyInput pregnancy;

  const NormalizedCycleHistory({
    required this.allCyclesAsc,
    required this.statisticalCyclesAsc,
    required this.validIntervals,
    required this.excludedIntervals,
    required this.issues,
    required this.biomarkerLogs,
    required this.fallbackCycleLength,
    required this.fallbackPeriodLength,
    required this.tryingToConceive,
    required this.pregnancy,
  });

  bool get isEmpty => statisticalCyclesAsc.isEmpty;

  NormalizedCycle? get latestCycle =>
      statisticalCyclesAsc.isEmpty ? null : statisticalCyclesAsc.last;

  bool get hasDuplicates =>
      issues.any((i) => i.type == CycleDataIssueType.duplicateStartDate);

  bool get hasOverlaps =>
      issues.any((i) => i.type == CycleDataIssueType.overlappingCycle);

  bool get hasProlongedBleeding =>
      issues.any((i) => i.type == CycleDataIssueType.prolongedBleedingFlagged);
}

// ─────────────────────────────────────────────────────────────────────────────
// OUTPUT MODELS
// ─────────────────────────────────────────────────────────────────────────────

/// Derived cycle and period length statistics.
final class CycleStatistics {
  final int effectiveCycleLength;
  final double weightedAverageCycleLength;
  final double? arithmeticMeanCycleLength;
  final double? medianCycleLength;
  final double? standardDeviationDays;
  final int? shortestCycleDays;
  final int? longestCycleDays;
  final int? variationSpreadDays;
  final int effectivePeriodLength;
  final double? observedMeanPeriodLength;
  final int validIntervalCount;
  final int observedPeriodCount;
  final bool usedFallbackCycleLength;
  final bool usedFallbackPeriodLength;

  const CycleStatistics({
    required this.effectiveCycleLength,
    required this.weightedAverageCycleLength,
    required this.arithmeticMeanCycleLength,
    required this.medianCycleLength,
    required this.standardDeviationDays,
    required this.shortestCycleDays,
    required this.longestCycleDays,
    required this.variationSpreadDays,
    required this.effectivePeriodLength,
    required this.observedMeanPeriodLength,
    required this.validIntervalCount,
    required this.observedPeriodCount,
    required this.usedFallbackCycleLength,
    required this.usedFallbackPeriodLength,
  });
}

/// Explicit late-period classification (replaces silent phantom cycle rolling).
final class LatePeriodStatus {
  final bool isLate;
  final int daysLate;

  /// True when elapsed time exceeds typical short-term delay (> 30 days late or
  /// > 60 days since last period start), indicating a long absence / missed
  /// logging rather than a normal short delay.
  final bool isLongAbsence;

  /// True when the user is trying to conceive and is at least 1 day past the
  /// expected period date (informational prompt, not a diagnosis).
  final bool suggestPregnancyTestCheck;

  const LatePeriodStatus({
    required this.isLate,
    required this.daysLate,
    required this.isLongAbsence,
    required this.suggestPregnancyTestCheck,
  });
}

/// Next-period prediction output.
final class PeriodPrediction {
  final CalendarDate anchorCycleStart;
  final CalendarDate predictedStartDate;
  final CalendarDate earliestExpectedDate;
  final CalendarDate latestExpectedDate;
  final int predictedPeriodLength;
  final int daysUntilPredictedStart; // 0 when due today; negative when late
  final LatePeriodStatus lateStatus;

  const PeriodPrediction({
    required this.anchorCycleStart,
    required this.predictedStartDate,
    required this.earliestExpectedDate,
    required this.latestExpectedDate,
    required this.predictedPeriodLength,
    required this.daysUntilPredictedStart,
    required this.lateStatus,
  });

  bool get isDueToday => daysUntilPredictedStart == 0;

  DateRange get predictedPeriodRange => DateRange(
        start: predictedStartDate,
        end: predictedStartDate.addDays(predictedPeriodLength - 1),
      );

  DateRange get expectedStartWindow =>
      DateRange(start: earliestExpectedDate, end: latestExpectedDate);
}

/// Observed biomarker signal relevant to ovulation timing.
final class ObservedBiomarkerSignal {
  final CalendarDate date;
  final String recordId;
  final String signalType; // 'lh_positive', 'lh_peak', 'bbt_rise', 'egg_white_mucus', 'watery_mucus'
  final String directionalNote;

  const ObservedBiomarkerSignal({
    required this.date,
    required this.recordId,
    required this.signalType,
    required this.directionalNote,
  });
}

/// Ovulation timing estimate for a specific cycle.
final class OvulationEstimate {
  final CalendarDate cycleStart;
  final CalendarDate estimatedOvulationDate;
  final int estimatedCycleDay; // 1-based
  final int assumedLutealLengthDays;
  final List<ObservedBiomarkerSignal> observedSignals;

  const OvulationEstimate({
    required this.cycleStart,
    required this.estimatedOvulationDate,
    required this.estimatedCycleDay,
    required this.assumedLutealLengthDays,
    this.observedSignals = const [],
  });
}

/// Qualitative relative fertility band (never an invented medical percentage).
enum FertilityBand {
  low,
  moderate,
  high,
  peak,
}

/// Clinical 6-day fertile window (`O-5..O`).
///
/// Preserves the full biological window without silently trimming days that
/// overlap bleeding; any overlap with observed or assumed bleeding is surfaced
/// explicitly via [overlapsBleeding], [bleedingOverlapRange], and
/// [overlappingBleedingIsAssumed].
final class FertilityWindow {
  final CalendarDate cycleStart;
  final CalendarDate start;
  final CalendarDate end;
  final CalendarDate estimatedOvulationDate;
  final bool overlapsBleeding;
  final DateRange? bleedingOverlapRange;
  final bool overlappingBleedingIsAssumed;

  const FertilityWindow({
    required this.cycleStart,
    required this.start,
    required this.end,
    required this.estimatedOvulationDate,
    this.overlapsBleeding = false,
    this.bleedingOverlapRange,
    this.overlappingBleedingIsAssumed = false,
  });

  DateRange get range => DateRange(start: start, end: end);
  int get lengthInDays => end.daysSince(start) + 1;
  bool contains(CalendarDate date) => range.contains(date);
}

/// Authoritative reproductive phase for a calendar date.
enum CyclePhase {
  menstrual,
  follicular,
  fertileWindow,
  ovulation,
  luteal,
  latePeriod,
  pregnant,
  postpartum,
  unknown,
}

/// Authoritative per-date reproductive state consumed by Home, Calendar,
/// Day Details, and Fertility screens.
final class DayReproductiveState {
  final CalendarDate date;
  final HealthResult<CyclePhase> phase;
  final HealthResult<int> cycleDay;
  final HealthResult<FertilityBand> fertilityBand;
  final bool isObservedPeriodDay;
  final bool isAssumedPeriodDay;
  final bool isPredictedPeriodDay;
  final bool isOvulationDay;
  final bool isFertileWindowDay;

  /// True when an estimated fertile-window day coincides with observed or
  /// assumed bleeding (e.g. short cycles or prolonged bleeding).
  final bool fertileOverlapsBleeding;

  final HealthResult<PregnancyStatus>? pregnancyStatus;

  const DayReproductiveState({
    required this.date,
    required this.phase,
    required this.cycleDay,
    required this.fertilityBand,
    required this.isObservedPeriodDay,
    required this.isAssumedPeriodDay,
    required this.isPredictedPeriodDay,
    required this.isOvulationDay,
    required this.isFertileWindowDay,
    this.fertileOverlapsBleeding = false,
    this.pregnancyStatus,
  });
}

/// ACOG trimester classification derived from completed gestational weeks.
enum Trimester {
  first, // 0w0d – 13w6d
  second, // 14w0d – 27w6d
  third, // 28w0d+
}

enum EddPrecedenceSource {
  clinicianConfirmed,
  cycleAdjustedLmp,
  standardLmp,
}

/// Exact UTC gestational age exposing both completed weeks and display week
/// so screens never disagree by 1 week.
final class GestationalAge {
  final int elapsedDays;
  final int completedWeeks; // e.g. 13 for 13w4d
  final int daysIntoWeek; // 0..6
  final int displayWeek; // 1-based ("Week 14" during 13w0d..13w6d)
  final Trimester trimester;
  final int daysUntilDue; // may be negative if past EDD

  const GestationalAge({
    required this.elapsedDays,
    required this.completedWeeks,
    required this.daysIntoWeek,
    required this.displayWeek,
    required this.trimester,
    required this.daysUntilDue,
  });

  String get formattedWeeksDays => '${completedWeeks}w ${daysIntoWeek}d';
}

/// Authoritative pregnancy dating and gestational status.
final class PregnancyStatus {
  final bool isPregnant;
  final bool isPostpartum;
  final CalendarDate? originalLmpDate;
  final CalendarDate? effectiveDatingAnchor;
  final HealthResult<CalendarDate>? estimatedDueDate;
  final EddPrecedenceSource? eddSource;
  final GestationalAge? gestationalAge;
  final int? postpartumDays;
  final int? postpartumWeeks;

  const PregnancyStatus({
    required this.isPregnant,
    required this.isPostpartum,
    this.originalLmpDate,
    this.effectiveDatingAnchor,
    this.estimatedDueDate,
    this.eddSource,
    this.gestationalAge,
    this.postpartumDays,
    this.postpartumWeeks,
  });
}
