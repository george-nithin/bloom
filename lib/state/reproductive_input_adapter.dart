import '../domain/reproductive/reproductive.dart';
import '../models/cycle.dart';
import '../models/daily_log.dart';
import '../models/pregnancy_outcome.dart';
import 'bloom_state.dart';

/// Stateless adapter converting Bloom application state and raw persistence
/// models into immutable pure-Dart [ReproductiveInput] for
/// [ReproductiveHealthEngine].
///
/// Key invariants:
/// - Non-destructive: preserves all raw cycle records verbatim, including
///   `endDate == null`, malformed dates, duplicates, and overlaps so
///   [CycleHistoryNormalizer] can flag them without data loss.
/// - Observed vs. assumed separation: synthetic `isPeriodDayAssumed == true`
///   logs are never promoted to observed bleeding days.
/// - EDD epistemic separation: `clinicianConfirmedEdd` is populated ONLY when
///   `isDueDateConfirmed == true`; unconfirmed/estimated EDDs are left null so
///   [GestationalAgeCalculator] derives them from LMP without misclassifying
///   an estimate as `EvidenceType.confirmed`.
final class ReproductiveInputAdapter {
  const ReproductiveInputAdapter._();

  /// Builds an immutable [ReproductiveInput] snapshot from [state].
  static ReproductiveInput fromBloomState(BloomState state) {
    return fromRawData(
      cycles: state.cycles,
      dailyLogs: state.dailyLogs,
      fallbackCycleLength:
          state.preferredCycleLength > 0 ? state.preferredCycleLength : 28,
      fallbackPeriodLength:
          state.preferredPeriodLength > 0 ? state.preferredPeriodLength : 5,
      tryingToConceive: state.tryingToConceive,
      isPregnant: state.isPregnant,
      pregnancyStartDate: state.pregnancyStartDate,
      estimatedDueDate: state.estimatedDueDate,
      isDueDateConfirmed: state.isDueDateConfirmed,
      pregnancyConfirmationDate: state.pregnancyConfirmationDate,
      pregnancyConfirmationMethod: state.pregnancyConfirmationMethod,
      isPostpartum: state.isPostpartum,
      postpartumStartDate: state.postpartumStartDate,
      pregnancyOutcomes: state.pregnancyOutcomes,
    );
  }

  /// Builds an immutable [ReproductiveInput] directly from raw domain models.
  static ReproductiveInput fromRawData({
    required List<Cycle> cycles,
    required Map<String, DailyLog> dailyLogs,
    int fallbackCycleLength = 28,
    int fallbackPeriodLength = 5,
    bool tryingToConceive = false,
    bool isPregnant = false,
    DateTime? pregnancyStartDate,
    DateTime? estimatedDueDate,
    bool isDueDateConfirmed = false,
    DateTime? pregnancyConfirmationDate,
    String? pregnancyConfirmationMethod,
    bool isPostpartum = false,
    DateTime? postpartumStartDate,
    List<PregnancyOutcome> pregnancyOutcomes = const [],
  }) {
    final rawCycles = cycles
        .map(
          (c) => RawCycleRecord(
            id: c.id,
            startDateRaw: c.startDate,
            endDateRaw: c.endDate,
            recordedPeriodLength: c.periodLength,
            recordedCycleLength: c.cycleLength,
            sourceLabel: 'bloom_cycle',
          ),
        )
        .toList(growable: false);

    final Map<CalendarDate, RawBiomarkerLog> biomarkerLogs = {};
    for (final entry in dailyLogs.entries) {
      final log = entry.value;
      final date = CalendarDate.tryParse(
        log.date.trim().isNotEmpty ? log.date : entry.key,
      );
      if (date == null) continue;

      final bool isObservedPeriod = log.isPeriodDay && !log.isPeriodDayAssumed;
      final String? mucus = _normalizeOptionalToken(log.cervicalMucus);
      final String? lh = _normalizeOptionalToken(log.lhTestResult);
      final String? pregTest = _normalizeOptionalToken(log.pregnancyTestResult);

      final bool hasAnyObservation = isObservedPeriod ||
          log.temperature != null ||
          mucus != null ||
          lh != null ||
          pregTest != null;

      // Do not feed purely synthetic assumed period placeholders into SSOT
      // biomarker logs as if they were user observations.
      if (!hasAnyObservation) continue;

      biomarkerLogs[date] = RawBiomarkerLog(
        recordId: 'daily_log_${date.toIsoDateString()}',
        date: date,
        isPeriodDay: isObservedPeriod,
        basalBodyTemperatureC: log.temperature,
        cervicalMucus: mucus,
        lhTestResult: lh,
        pregnancyTestResult: pregTest,
      );
    }

    final CalendarDate? lmpDate = pregnancyStartDate != null
        ? CalendarDate.fromDateTime(pregnancyStartDate)
        : null;

    String? lmpRecordId;
    if (lmpDate != null) {
      for (final c in cycles) {
        final parsed = CalendarDate.tryParse(c.startDate);
        if (parsed == lmpDate && c.id.isNotEmpty) {
          lmpRecordId = c.id;
          break;
        }
      }
      lmpRecordId ??= 'lmp_${lmpDate.toIsoDateString()}';
    }

    // Strict epistemic separation: only forward clinicianConfirmedEdd when
    // explicitly confirmed; unconfirmed auto-estimated EDDs remain null.
    final CalendarDate? clinicianEdd =
        (isDueDateConfirmed && estimatedDueDate != null)
            ? CalendarDate.fromDateTime(estimatedDueDate)
            : null;
    final String? clinicianEddRecordId = clinicianEdd != null
        ? 'confirmed_edd_${clinicianEdd.toIsoDateString()}'
        : null;

    // Map ONLY completed historical PregnancyOutcomes into PregnancySpan.
    // Active pregnancy is represented separately by `isPregnant` + `lmpDate`
    // (CycleHistoryNormalizer adds the active span internally, and
    // CycleDayPhaseResolver treats `history` as historical spans).
    final List<PregnancySpan> history = [];
    for (int i = 0; i < pregnancyOutcomes.length; i++) {
      final outcome = pregnancyOutcomes[i];
      if (outcome.actualOutcome.trim().toLowerCase() == 'error') {
        continue;
      }
      final spanLmp = CalendarDate.fromDateTime(outcome.startDate);
      final spanEnd = CalendarDate.fromDateTime(outcome.endDate);
      history.add(
        PregnancySpan(
          id: 'pregnancy_outcome_${i}_${spanLmp.toIsoDateString()}',
          lmpDate: spanLmp,
          endDate: spanEnd,
        ),
      );
    }

    final pregnancyInput = PregnancyInput(
      isPregnant: isPregnant,
      lmpDate: lmpDate,
      lmpRecordId: lmpRecordId,
      clinicianConfirmedEdd: clinicianEdd,
      clinicianEddRecordId: clinicianEddRecordId,
      confirmationDate: pregnancyConfirmationDate != null
          ? CalendarDate.fromDateTime(pregnancyConfirmationDate)
          : null,
      confirmationMethod: _normalizeOptionalText(pregnancyConfirmationMethod),
      usualCycleLength: fallbackCycleLength > 0 ? fallbackCycleLength : null,
      isPostpartum: isPostpartum,
      postpartumStartDate: postpartumStartDate != null
          ? CalendarDate.fromDateTime(postpartumStartDate)
          : null,
      history: List.unmodifiable(history),
    );

    return ReproductiveInput(
      cycles: List.unmodifiable(rawCycles),
      biomarkerLogs: Map.unmodifiable(biomarkerLogs),
      fallbackCycleLength: fallbackCycleLength > 0 ? fallbackCycleLength : 28,
      fallbackPeriodLength: fallbackPeriodLength > 0 ? fallbackPeriodLength : 5,
      tryingToConceive: tryingToConceive,
      pregnancy: pregnancyInput,
    );
  }

  static String? _normalizeOptionalToken(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim().toLowerCase();
    if (trimmed.isEmpty || trimmed == 'didnt_take' || trimmed == 'none') {
      return null;
    }
    return trimmed;
  }

  static String? _normalizeOptionalText(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
