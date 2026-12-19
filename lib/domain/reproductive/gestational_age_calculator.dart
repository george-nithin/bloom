import 'calendar_date.dart';
import 'evidence_models.dart';
import 'reproductive_models.dart';

/// Authoritative UTC gestational age, trimester, and EDD calculator.
///
/// Key clinical & architectural invariants:
/// - All arithmetic uses UTC [CalendarDate] (zero DST drift).
/// - Preserves original LMP verbatim in [PregnancyStatus.originalLmpDate].
/// - Strict EDD precedence:
///   1. Clinician-confirmed EDD (`EvidenceType.confirmed`, never overwritten).
///   2. Cycle-adjusted Naegele's rule (`LMP + 280 + (usualCycleLength - 28)`).
///   3. Standard Naegele's rule (`LMP + 280`).
/// - Exposes both [GestationalAge.completedWeeks] (`0`-based, e.g., `13w 4d`)
///   and [GestationalAge.displayWeek] (`1`-based, e.g., `"Week 14"`).
/// - ACOG trimester boundaries strictly use completed weeks:
///   - First trimester: `0w 0d` – `13w 6d` (`completedWeeks <= 13`)
///   - Second trimester: `14w 0d` – `27w 6d` (`14 <= completedWeeks <= 27`)
///   - Third trimester: `28w 0d+` (`completedWeeks >= 28`)
final class GestationalAgeCalculator {
  static const String methodId = 'utc_acog_gestational_dating_v1';
  static const String version = '1.1.0';
  static const int standardGestationDays = 280;
  static const int standardCycleDays = 28;
  static const int stalePregnancyThresholdWeeks = 43;

  final Clock clock;

  const GestationalAgeCalculator({this.clock = const SystemClock()});

  HealthResult<PregnancyStatus> resolve(
    PregnancyInput input, {
    CalendarDate? asOf,
  }) {
    final today = asOf ?? clock.today();

    // Postpartum mode (not currently pregnant).
    if (!input.isPregnant) {
      if (input.isPostpartum && input.postpartumStartDate != null) {
        final rawDays = today.daysSince(input.postpartumStartDate!);
        final ppDays = rawDays < 0 ? 0 : rawDays;
        final ppWeeks = ppDays ~/ 7;
        final limitations = <String>[
          if (rawDays < 0)
            'Reference date precedes postpartum start date; postpartum duration clamped to 0 days.',
        ];
        return HealthResult<PregnancyStatus>(
          value: PregnancyStatus(
            isPregnant: false,
            isPostpartum: true,
            originalLmpDate: input.lmpDate,
            postpartumDays: ppDays,
            postpartumWeeks: ppWeeks,
          ),
          evidenceType: EvidenceType.calculated,
          source: EvidenceSource.gestationalDatingModel,
          inputRecordIds: [
            if (input.lmpRecordId != null) input.lmpRecordId!,
          ],
          calculationMethod: methodId,
          calculationVersion: version,
          calculatedAt: clock.nowUtc(),
          applicableRange: DateRange(start: today, end: today),
          limitations: List.unmodifiable(limitations),
        );
      }

      return HealthResult<PregnancyStatus>(
        value: PregnancyStatus(
          isPregnant: false,
          isPostpartum: false,
          originalLmpDate: input.lmpDate,
        ),
        evidenceType: EvidenceType.observed,
        source: EvidenceSource.userLog,
        inputRecordIds: const [],
        calculationMethod: methodId,
        calculationVersion: version,
        calculatedAt: clock.nowUtc(),
      );
    }

    // Active pregnancy mode.
    final missing = <MissingDataReason>[];
    final limitations = <String>[];
    final reviewFlags = <String>[];

    if (input.clinicianConfirmedEdd == null) {
      missing.add(MissingDataReason.missingClinicianEdd);
    }

    if (input.clinicianConfirmedEdd == null && input.lmpDate == null) {
      missing.add(MissingDataReason.missingLmpDate);
      return HealthResult<PregnancyStatus>(
        value: const PregnancyStatus(
          isPregnant: true,
          isPostpartum: false,
        ),
        evidenceType: EvidenceType.observed,
        source: EvidenceSource.userLog,
        inputRecordIds: const [],
        calculationMethod: methodId,
        calculationVersion: version,
        calculatedAt: clock.nowUtc(),
        missingData: List.unmodifiable(missing),
        limitations: const [
          'Either a Last Menstrual Period (LMP) date or clinician-confirmed due date is required to calculate gestational age.',
        ],
      );
    }

    final CalendarDate edd;
    final CalendarDate effectiveAnchor;
    final EddPrecedenceSource eddSource;
    final EvidenceType eddEvidence;
    final EvidenceSource eddOrigin;
    final eddRecordIds = <String>[];

    if (input.clinicianConfirmedEdd != null) {
      edd = input.clinicianConfirmedEdd!;
      effectiveAnchor = edd.subtractDays(standardGestationDays);
      eddSource = EddPrecedenceSource.clinicianConfirmed;
      eddEvidence = EvidenceType.confirmed;
      eddOrigin = EvidenceSource.clinicianRecord;
      if (input.clinicianEddRecordId != null) {
        eddRecordIds.add(input.clinicianEddRecordId!);
      }
    } else {
      final lmp = input.lmpDate!;
      if (input.lmpRecordId != null) {
        eddRecordIds.add(input.lmpRecordId!);
      }
      final cycleLen = input.usualCycleLength;
      if (cycleLen != null &&
          cycleLen >= 15 &&
          cycleLen <= 90 &&
          cycleLen != standardCycleDays) {
        final cycleShift = cycleLen - standardCycleDays;
        edd = lmp.addDays(standardGestationDays + cycleShift);
        effectiveAnchor = lmp.addDays(cycleShift);
        eddSource = EddPrecedenceSource.cycleAdjustedLmp;
        reviewFlags.add(
          'Cycle-adjusted Naegele dating (+$cycleShift days for $cycleLen-day cycle) is an estimate until confirmed by first-trimester ultrasound.',
        );
      } else {
        edd = lmp.addDays(standardGestationDays);
        effectiveAnchor = lmp;
        eddSource = EddPrecedenceSource.standardLmp;
      }
      eddEvidence = EvidenceType.calculated;
      eddOrigin = EvidenceSource.gestationalDatingModel;
      limitations.add(
        'Due date is estimated from LMP; a first-trimester ultrasound provides the most accurate clinical dating.',
      );
    }

    final rawElapsed = today.daysSince(effectiveAnchor);
    final elapsedDays = rawElapsed < 0 ? 0 : rawElapsed;
    if (rawElapsed < 0) {
      limitations.add(
        'Reference date precedes the pregnancy dating anchor; gestational age clamped to 0w 0d.',
      );
    }

    final completedWeeks = elapsedDays ~/ 7;
    final daysIntoWeek = elapsedDays % 7;
    final displayWeek = completedWeeks + 1;
    final trimester = _trimesterForCompletedWeeks(completedWeeks);
    final daysUntilDue = edd.daysSince(today);

    if (completedWeeks >= stalePregnancyThresholdWeeks) {
      limitations.add(
        'Calculated gestational age ($completedWeeks weeks) exceeds typical pregnancy duration; verify whether pregnancy status should be updated.',
      );
      reviewFlags.add(
        'Gestational age >= $stalePregnancyThresholdWeeks weeks detected; confirm active pregnancy status.',
      );
    }

    final eddResult = HealthResult<CalendarDate>(
      value: edd,
      evidenceType: eddEvidence,
      source: eddOrigin,
      inputRecordIds: List.unmodifiable(eddRecordIds),
      calculationMethod: methodId,
      calculationVersion: version,
      confidence: null, // Confirmed clinician record or deterministic calculation
      calculatedAt: clock.nowUtc(),
      applicableRange: DateRange(start: edd, end: edd),
      missingData: List.unmodifiable(missing),
      limitations: List.unmodifiable(limitations),
      clinicalReviewFlags: List.unmodifiable(reviewFlags),
    );

    final age = GestationalAge(
      elapsedDays: elapsedDays,
      completedWeeks: completedWeeks,
      daysIntoWeek: daysIntoWeek,
      displayWeek: displayWeek,
      trimester: trimester,
      daysUntilDue: daysUntilDue,
    );

    final status = PregnancyStatus(
      isPregnant: true,
      isPostpartum: false,
      originalLmpDate: input.lmpDate,
      effectiveDatingAnchor: effectiveAnchor,
      estimatedDueDate: eddResult,
      eddSource: eddSource,
      gestationalAge: age,
    );

    // Preserve provenance of both clinician EDD and original LMP record IDs.
    final statusRecordIds = <String>{
      ...eddRecordIds,
      if (input.lmpRecordId != null) input.lmpRecordId!,
    }.toList(growable: false);

    return HealthResult<PregnancyStatus>(
      value: status,
      evidenceType: EvidenceType.calculated,
      source: EvidenceSource.gestationalDatingModel,
      inputRecordIds: List.unmodifiable(statusRecordIds),
      calculationMethod: methodId,
      calculationVersion: version,
      calculatedAt: clock.nowUtc(),
      applicableRange: DateRange(start: today, end: today),
      missingData: List.unmodifiable(missing),
      limitations: List.unmodifiable(limitations),
      clinicalReviewFlags: List.unmodifiable(reviewFlags),
    );
  }

  Trimester _trimesterForCompletedWeeks(int completedWeeks) {
    if (completedWeeks < 14) return Trimester.first;
    if (completedWeeks < 28) return Trimester.second;
    return Trimester.third;
  }
}
