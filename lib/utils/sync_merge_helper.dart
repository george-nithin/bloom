import '../models/cycle.dart';
import '../models/daily_log.dart';

/// Pure-Dart timestamp-aware conflict resolution and merge helpers for
/// cloud-to-local synchronization of [DailyLog] and [Cycle] records.
class SyncMergeHelper {
  /// Parses an ISO-8601 timestamp string into UTC [DateTime].
  /// Returns `null` if [raw] is null, empty, or invalid.
  static DateTime? parseUtcTimestamp(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final parsed = DateTime.tryParse(trimmed);
    return parsed?.toUtc();
  }

  /// Normalizes a date string (`YYYY-MM-DD` or ISO timestamp) to `YYYY-MM-DD`.
  static String normalizeDateKey(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.contains('T') ? trimmed.split('T').first : trimmed;
  }

  /// Compares two optional timestamps using an explicit UTC policy:
  /// - Both valid: chronological UTC comparison (`> 0` local newer, `< 0` cloud newer, `0` equal)
  /// - Only local valid: `1` (local wins; an undated cloud record never overwrites a timestamped local edit)
  /// - Only cloud valid: `-1` (cloud wins; a timestamped cloud record updates an undated local record)
  /// - Both missing/invalid: `0` (triggers deterministic equal-timestamp merge)
  static int compareTimestamps(String? localRaw, String? cloudRaw) {
    final localTs = parseUtcTimestamp(localRaw);
    final cloudTs = parseUtcTimestamp(cloudRaw);
    if (localTs != null && cloudTs != null) {
      return localTs.compareTo(cloudTs);
    }
    if (localTs != null && cloudTs == null) return 1;
    if (localTs == null && cloudTs != null) return -1;
    return 0;
  }

  /// Resolves the effective timestamp string for a [DailyLog] (`updatedAt`,
  /// falling back to `createdAt` only when `updatedAt` is missing/invalid).
  static String? effectiveDailyLogTimestamp(DailyLog log) {
    if (parseUtcTimestamp(log.updatedAt) != null) return log.updatedAt;
    if (parseUtcTimestamp(log.createdAt) != null) return log.createdAt;
    return null;
  }

  /// Resolves the effective timestamp string for a [Cycle] (`updatedAt`,
  /// falling back to `createdAt` when `updatedAt` is absent).
  static String? effectiveCycleTimestamp(Cycle cycle) {
    if (parseUtcTimestamp(cycle.updatedAt) != null) return cycle.updatedAt;
    if (parseUtcTimestamp(cycle.createdAt) != null) return cycle.createdAt;
    return null;
  }

  /// Merges a single [local] and [cloud] [DailyLog] for the same calendar date.
  static DailyLog mergeDailyLog(DailyLog local, DailyLog cloud) {
    final cmp = compareTimestamps(
      effectiveDailyLogTimestamp(local),
      effectiveDailyLogTimestamp(cloud),
    );

    if (cmp > 0) {
      // Local is strictly newer — keep local intact.
      return local;
    }

    if (cmp < 0) {
      // Cloud is strictly newer — adopt cloud while preserving local-only
      // unmigrated lifestyle/biomarker fields when cloud returns null.
      return cloud.copyWith(
        date: normalizeDateKey(cloud.date).isNotEmpty
            ? normalizeDateKey(cloud.date)
            : normalizeDateKey(local.date),
        isPeriodDayAssumed: false,
        cervicalMucus: cloud.cervicalMucus ?? local.cervicalMucus,
        travelStatus: cloud.travelStatus ?? local.travelStatus,
        illnessStatus: cloud.illnessStatus ?? local.illnessStatus,
      );
    }

    // Equal timestamps (or both missing/invalid): deterministic merge
    // preserving non-null values (preferring local when both are present)
    // and unioning list fields without duplicates.
    final mergedDate = normalizeDateKey(local.date).isNotEmpty
        ? normalizeDateKey(local.date)
        : normalizeDateKey(cloud.date);

    return DailyLog(
      date: mergedDate,
      cycleId: local.cycleId ?? cloud.cycleId,
      isPeriodDay: local.isPeriodDay || cloud.isPeriodDay,
      isPeriodDayAssumed:
          (local.isPeriodDay && !local.isPeriodDayAssumed) ||
                  (cloud.isPeriodDay && !cloud.isPeriodDayAssumed)
              ? false
              : (local.isPeriodDayAssumed && cloud.isPeriodDayAssumed),
      periodDayNumber: local.periodDayNumber ?? cloud.periodDayNumber,
      flow: local.flow ?? cloud.flow,
      clots: local.clots ?? cloud.clots,
      painLevel: local.painLevel ?? cloud.painLevel,
      symptoms: _unionStrings(local.symptoms, cloud.symptoms),
      medicines: _unionStrings(local.medicines, cloud.medicines),
      weight: local.weight ?? cloud.weight,
      temperature: local.temperature ?? cloud.temperature,
      mood: local.mood ?? cloud.mood,
      waterIntake: local.waterIntake ?? cloud.waterIntake,
      sleep: local.sleep ?? cloud.sleep,
      activity: local.activity ?? cloud.activity,
      notes: _unionNotes(local.notes, cloud.notes),
      createdAt: parseUtcTimestamp(local.createdAt) != null
          ? local.createdAt
          : cloud.createdAt,
      updatedAt: parseUtcTimestamp(local.updatedAt) != null
          ? local.updatedAt
          : cloud.updatedAt,
      cervicalMucus: local.cervicalMucus ?? cloud.cervicalMucus,
      libido: local.libido ?? cloud.libido,
      lhTestResult: local.lhTestResult ?? cloud.lhTestResult,
      pregnancyTestResult:
          local.pregnancyTestResult ?? cloud.pregnancyTestResult,
      sexActivities: _unionStrings(local.sexActivities, cloud.sexActivities),
      travelStatus: local.travelStatus ?? cloud.travelStatus,
      illnessStatus: local.illnessStatus ?? cloud.illnessStatus,
    );
  }

  /// Merges [cloudLogs] into [localLogs] keyed by normalized `YYYY-MM-DD`,
  /// preserving all local-only logs and preventing duplicate user/date entries.
  static Map<String, DailyLog> mergeDailyLogs(
    Map<String, DailyLog> localLogs,
    Iterable<DailyLog> cloudLogs,
  ) {
    final Map<String, DailyLog> merged = {};

    // Seed with normalized local logs first.
    for (final entry in localLogs.entries) {
      final key = normalizeDateKey(
        entry.key.isNotEmpty ? entry.key : entry.value.date,
      );
      if (key.isEmpty) continue;
      final normalized =
          entry.value.date == key ? entry.value : entry.value.copyWith(date: key);
      if (merged.containsKey(key)) {
        merged[key] = mergeDailyLog(merged[key]!, normalized);
      } else {
        merged[key] = normalized;
      }
    }

    // Merge incoming cloud logs with timestamp-aware conflict resolution.
    for (final cloud in cloudLogs) {
      final key = normalizeDateKey(cloud.date);
      if (key.isEmpty) continue;
      final normalizedCloud = cloud.copyWith(
        date: key,
        isPeriodDayAssumed: false,
      );
      final existing = merged[key];
      if (existing == null) {
        merged[key] = normalizedCloud;
      } else {
        merged[key] = mergeDailyLog(existing, normalizedCloud);
      }
    }

    return merged;
  }

  /// Merges a matched pair of [local] and [cloud] [Cycle] records using
  /// timestamp-aware conflict resolution while preserving stable IDs and
  /// Phase 2.1 null `endDate` semantics.
  static Cycle mergeMatchedCycle(Cycle local, Cycle cloud) {
    final cmp = compareTimestamps(
      effectiveCycleTimestamp(local),
      effectiveCycleTimestamp(cloud),
    );
    final stableId = local.id.isNotEmpty ? local.id : cloud.id;

    if (cmp > 0) {
      return local;
    }
    if (cmp < 0) {
      return Cycle(
        id: cloud.id.isNotEmpty ? cloud.id : stableId,
        startDate: normalizeDateKey(cloud.startDate),
        endDate: cloud.endDate != null && cloud.endDate!.trim().isNotEmpty
            ? normalizeDateKey(cloud.endDate!)
            : null,
        periodLength: cloud.periodLength ?? local.periodLength,
        cycleLength: cloud.cycleLength ?? local.cycleLength,
        createdAt: parseUtcTimestamp(cloud.createdAt) != null
            ? cloud.createdAt
            : local.createdAt,
        updatedAt: cloud.updatedAt ?? local.updatedAt,
        predictedStartDate: cloud.predictedStartDate ?? local.predictedStartDate,
        isIrregular: cloud.isIrregular ?? local.isIrregular,
        daysDeviation: cloud.daysDeviation ?? local.daysDeviation,
      );
    }

    // Equal timestamps (or both missing): deterministic merge preserving
    // explicit recorded fields without fabricating an endDate if both are null.
    final String? mergedEnd =
        (local.endDate != null && local.endDate!.trim().isNotEmpty)
            ? normalizeDateKey(local.endDate!)
            : ((cloud.endDate != null && cloud.endDate!.trim().isNotEmpty)
                ? normalizeDateKey(cloud.endDate!)
                : null);

    return Cycle(
      id: stableId,
      startDate: normalizeDateKey(local.startDate).isNotEmpty
          ? normalizeDateKey(local.startDate)
          : normalizeDateKey(cloud.startDate),
      endDate: mergedEnd,
      periodLength: local.periodLength ?? cloud.periodLength,
      cycleLength: local.cycleLength ?? cloud.cycleLength,
      createdAt: parseUtcTimestamp(local.createdAt) != null
          ? local.createdAt
          : cloud.createdAt,
      updatedAt: local.updatedAt ?? cloud.updatedAt,
      predictedStartDate: local.predictedStartDate ?? cloud.predictedStartDate,
      isIrregular: local.isIrregular ?? cloud.isIrregular,
      daysDeviation: local.daysDeviation ?? cloud.daysDeviation,
    );
  }

  /// Merges [cloudCycles] into [localCycles]:
  /// - Matches by stable ID first, then by normalized UTC `startDate`
  ///   (Phase 2.3 duplicate-start protection).
  /// - Never merges or deletes distinct cycles solely because their date
  ///   ranges overlap.
  /// - Preserves all local-only cycles that have not yet been synchronized.
  static List<Cycle> mergeCycles(
    List<Cycle> localCycles,
    List<Cycle> cloudCycles,
  ) {
    final List<Cycle> result = List<Cycle>.from(localCycles);

    for (final cloud in cloudCycles) {
      final cloudStart = normalizeDateKey(cloud.startDate);
      if (cloudStart.isEmpty && cloud.id.isEmpty) continue;

      int matchIdx = -1;
      if (cloud.id.isNotEmpty) {
        matchIdx = result.indexWhere((c) => c.id == cloud.id);
      }
      if (matchIdx == -1 && cloudStart.isNotEmpty) {
        matchIdx = result.indexWhere(
          (c) => normalizeDateKey(c.startDate) == cloudStart,
        );
      }

      if (matchIdx == -1) {
        result.add(
          Cycle(
            id: cloud.id,
            startDate: cloudStart,
            endDate: cloud.endDate != null && cloud.endDate!.trim().isNotEmpty
                ? normalizeDateKey(cloud.endDate!)
                : null,
            periodLength: cloud.periodLength,
            cycleLength: cloud.cycleLength,
            createdAt: cloud.createdAt,
            updatedAt: cloud.updatedAt,
            predictedStartDate: cloud.predictedStartDate,
            isIrregular: cloud.isIrregular,
            daysDeviation: cloud.daysDeviation,
          ),
        );
      } else {
        result[matchIdx] = mergeMatchedCycle(result[matchIdx], cloud);
      }
    }

    result.sort((a, b) => b.startDate.compareTo(a.startDate));
    return result;
  }

  static List<String> _unionStrings(List<String> first, List<String> second) {
    final seen = <String>{};
    final out = <String>[];
    for (final item in [...first, ...second]) {
      if (seen.add(item)) out.add(item);
    }
    return out;
  }

  static List<NoteEntry> _unionNotes(
    List<NoteEntry> first,
    List<NoteEntry> second,
  ) {
    final seen = <String>{};
    final out = <NoteEntry>[];
    for (final n in [...first, ...second]) {
      final key = '${n.timestamp}|${n.text}';
      if (seen.add(key)) out.add(n);
    }
    return out;
  }
}
