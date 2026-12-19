import 'calendar_date.dart';

/// Epistemic classification of a reproductive health datum.
///
/// Strictly separates how a value was obtained from model uncertainty
/// ([ConfidenceLevel]). Predictions must never be silently promoted to
/// [observed] or [confirmed].
enum EvidenceType {
  /// Directly reported by the user or recorded by a sensor/test.
  observed,

  /// Deterministically derived from observed or confirmed records.
  calculated,

  /// Forward-looking or inferred estimate produced by a model.
  predicted,

  /// Explicitly confirmed by a clinician or authoritative clinical record.
  confirmed,
}

/// Origin of the input or calculation that produced a [HealthResult].
enum EvidenceSource {
  userLog,
  onboardingBaseline,
  cycleStatistics,
  periodPredictionModel,
  ovulationEstimateModel,
  fertilityWindowModel,
  gestationalDatingModel,
  clinicianRecord,
}

/// Qualitative uncertainty classification for [EvidenceType.predicted] results.
///
/// Kept intentionally qualitative (never arbitrary invented percentages) and
/// separated from [EvidenceType]. For [EvidenceType.observed],
/// [EvidenceType.calculated], or [EvidenceType.confirmed] values, `confidence`
/// on [HealthResult] is `null`.
enum ConfidenceLevel {
  insufficientData,
  low,
  moderate,
  high,
}

/// Structured reasons why a calculation had incomplete or degraded inputs.
enum MissingDataReason {
  noCyclesLogged,
  fewerThanTwoCycles,
  fewerThanThreeCycles,
  openEndedPeriodAssumed,
  noObservedPeriodLengths,
  noBiomarkersLogged,
  untrackedLongGapExcluded,
  subMinimumGapExcluded,
  pregnancyGapExcluded,
  duplicateCycleStartFlagged,
  overlappingCycleFlagged,
  prolongedBleedingFlagged,
  latePeriodFutureUncertain,
  missingLmpDate,
  missingClinicianEdd,
}

/// Inclusive UTC calendar date range (`[start, end]`).
final class DateRange {
  final CalendarDate start;
  final CalendarDate end;

  const DateRange({required this.start, required this.end});

  int get lengthInDays => end.daysSince(start) + 1;

  bool contains(CalendarDate date) =>
      date.isOnOrAfter(start) && date.isOnOrBefore(end);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DateRange && start == other.start && end == other.end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '${start.toIsoDateString()}..${end.toIsoDateString()}';
}

/// Reusable, provenance-bearing result contract for all SSOT calculations.
final class HealthResult<T> {
  final T? value;
  final EvidenceType evidenceType;
  final EvidenceSource source;
  final List<String> inputRecordIds;
  final String calculationMethod;
  final String calculationVersion;

  /// Model uncertainty for [EvidenceType.predicted] outputs.
  /// Must be `null` for [EvidenceType.observed], [EvidenceType.calculated],
  /// and [EvidenceType.confirmed].
  final ConfidenceLevel? confidence;

  final DateTime calculatedAt;
  final DateRange? applicableRange;
  final List<MissingDataReason> missingData;
  final List<String> limitations;

  /// Clinical assumptions embedded in this result that require medical review
  /// before being presented as clinical guidance.
  final List<String> clinicalReviewFlags;

  const HealthResult({
    required this.value,
    required this.evidenceType,
    required this.source,
    required this.inputRecordIds,
    required this.calculationMethod,
    required this.calculationVersion,
    this.confidence,
    required this.calculatedAt,
    this.applicableRange,
    this.missingData = const [],
    this.limitations = const [],
    this.clinicalReviewFlags = const [],
  });

  bool get hasValue => value != null;
  bool get hasMissingData => missingData.isNotEmpty;
}
