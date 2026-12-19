import '../../domain/reproductive/reproductive.dart';
import '../../models/cycle.dart';
import '../../models/daily_log.dart';
import '../../models/mood_log.dart';
import '../../models/shared_event.dart';
import '../../state/bloom_state.dart';

/// An immutable snapshot of all health data that intelligence engines
/// consume.
///
/// This decouples the intelligence layer from [BloomState] so engines
/// never hold a reference to the mutable ChangeNotifier. A new snapshot
/// is created on every [HealthIntelligenceService.refresh()] call.
class HealthDataSnapshot {
  // ── Cycle Data ────────────────────────────────────────────────────────────

  /// All recorded cycles, newest-first.
  final List<Cycle> cycles;

  /// Computed average cycle length (from BloomState.cyLen).
  final int averageCycleLength;

  /// Computed average period length (from BloomState.pLen).
  final int averagePeriodLength;

  // ── Daily Logs ────────────────────────────────────────────────────────────

  /// All daily logs keyed by date string (YYYY-MM-DD).
  final Map<String, DailyLog> dailyLogs;

  // ── Mood Data ─────────────────────────────────────────────────────────────

  /// All mood check-in logs.
  final List<MoodLog> moodLogs;

  // ── Events ────────────────────────────────────────────────────────────────

  /// Shared / personal events (for timeline and context).
  final List<SharedEvent> events;

  // ── User Profile ──────────────────────────────────────────────────────────

  final int? userAge;
  final double? height;
  final double? weight;
  final int stressLevel;
  final String? dob;

  // ── Modes ─────────────────────────────────────────────────────────────────

  final bool isPregnant;
  final DateTime? pregnancyStartDate;
  final bool isPostpartum;
  final DateTime? postpartumStartDate;
  final bool tryingToConceive;

  // ── Snapshot Metadata & Authoritative SSOT Context ───────────────────────

  /// When this snapshot was taken.
  final DateTime createdAt;

  /// BloomState reproductive revision at snapshot capture (prevents mixed-revision reads).
  final int? reproductiveRevision;

  /// Date-only calendar reference date from BloomState's central clock.
  final CalendarDate? referenceDate;

  /// Authoritative SSOT outputs captured atomically with this snapshot.
  final HealthResult<CycleStatistics>? ssotStatistics;
  final HealthResult<PeriodPrediction>? ssotPeriodPrediction;
  final HealthResult<OvulationEstimate>? ssotOvulation;
  final HealthResult<FertilityWindow>? ssotFertileWindow;
  final HealthResult<PregnancyStatus>? ssotPregnancy;
  final DayReproductiveState? ssotDayState;

  const HealthDataSnapshot({
    required this.cycles,
    required this.averageCycleLength,
    required this.averagePeriodLength,
    required this.dailyLogs,
    required this.moodLogs,
    required this.events,
    this.userAge,
    this.height,
    this.weight,
    this.stressLevel = 2,
    this.dob,
    this.isPregnant = false,
    this.pregnancyStartDate,
    this.isPostpartum = false,
    this.postpartumStartDate,
    this.tryingToConceive = false,
    required this.createdAt,
    this.reproductiveRevision,
    this.referenceDate,
    this.ssotStatistics,
    this.ssotPeriodPrediction,
    this.ssotOvulation,
    this.ssotFertileWindow,
    this.ssotPregnancy,
    this.ssotDayState,
  });

  /// Factory to construct a revision-consistent snapshot from [BloomState],
  /// capturing all authoritative SSOT reproductive results from the central
  /// date-aware cache in a single pass.
  factory HealthDataSnapshot.fromBloomState(
    BloomState state, {
    CalendarDate? asOfOverride,
  }) {
    final asOf = asOfOverride ?? state.currentReproductiveDate;
    final resolved = state.resolveOvulationAndFertility(asOf: asOf);
    final pregRes = state.resolvePregnancyStatus(asOf: asOf);
    final stats = resolved.statistics.value;

    return HealthDataSnapshot(
      cycles: state.cycles,
      averageCycleLength: stats?.effectiveCycleLength ?? (state.cyLen > 0 ? state.cyLen : 28),
      averagePeriodLength: stats?.effectivePeriodLength ?? (state.pLen > 0 ? state.pLen : 5),
      dailyLogs: state.dailyLogs,
      moodLogs: state.moods,
      events: state.events,
      userAge: state.age,
      height: state.height,
      weight: state.weight,
      stressLevel: state.stressLevel,
      dob: state.dob,
      isPregnant: state.isPregnant,
      pregnancyStartDate: state.pregnancyStartDate,
      isPostpartum: state.isPostpartum,
      postpartumStartDate: state.postpartumStartDate,
      tryingToConceive: state.tryingToConceive,
      createdAt: DateTime(asOf.year, asOf.month, asOf.day),
      reproductiveRevision: state.reproductiveDataRevision,
      referenceDate: asOf,
      ssotStatistics: resolved.statistics,
      ssotPeriodPrediction: resolved.periodPrediction,
      ssotOvulation: resolved.ovulation,
      ssotFertileWindow: resolved.fertileWindow,
      ssotPregnancy: pregRes,
      ssotDayState: resolved.dayState,
    );
  }

  // ── Convenience Getters ───────────────────────────────────────────────────

  /// Cycles sorted oldest-first (chronological).
  List<Cycle> get sortedCyclesAsc {
    final c = List<Cycle>.from(cycles);
    c.sort((a, b) => a.startDate.compareTo(b.startDate));
    return c;
  }

  /// Cycles sorted newest-first.
  List<Cycle> get sortedCyclesDesc {
    final c = List<Cycle>.from(cycles);
    c.sort((a, b) => b.startDate.compareTo(a.startDate));
    return c;
  }

  /// The most recent cycle, or null.
  Cycle? get latestCycle => cycles.isEmpty ? null : sortedCyclesDesc.first;

  /// All daily logs sorted newest-first.
  List<DailyLog> get sortedLogs {
    final logs = dailyLogs.values.toList();
    logs.sort((a, b) => b.date.compareTo(a.date));
    return logs;
  }

  /// Daily logs that are period days only.
  List<DailyLog> get periodLogs =>
      dailyLogs.values.where((l) => l.isPeriodDay).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  /// Computed cycle lengths (days between consecutive cycle starts).
  List<int> get cycleLengths {
    final sorted = sortedCyclesAsc;
    if (sorted.length < 2) return [];
    final lengths = <int>[];
    for (int i = 1; i < sorted.length; i++) {
      final prev = DateTime.tryParse(sorted[i - 1].startDate);
      final curr = DateTime.tryParse(sorted[i].startDate);
      if (prev != null && curr != null) {
        final d = curr.difference(prev).inDays;
        // Ignore sub-15-day gaps (spotting, duplicate logs, or period edits)
        // so they never corrupt cycle length or ovulation predictions.
        if (d >= 15 && d <= 90) lengths.add(d);
      }
    }
    return lengths;
  }

  /// Computed period lengths (days of bleeding per cycle).
  List<int> get periodLengths {
    return sortedCyclesAsc
        .where((c) => c.endDate != null && c.endDate!.isNotEmpty)
        .map((c) {
      final s = DateTime.parse(c.startDate);
      final e = DateTime.parse(c.endDate!);
      return e.difference(s).inDays + 1;
    }).toList();
  }

  /// Get the DailyLog for a specific date key, or null.
  DailyLog? logForDate(String dateKey) => dailyLogs[dateKey];

  /// Get DailyLog for a DateTime.
  DailyLog? logForDateTime(DateTime date) {
    final key =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return dailyLogs[key];
  }

  /// Get all logs within a date range (inclusive).
  List<DailyLog> logsInRange(DateTime start, DateTime end) {
    final logs = <DailyLog>[];
    var current = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    while (!current.isAfter(endDay)) {
      final log = logForDateTime(current);
      if (log != null) logs.add(log);
      current = current.add(const Duration(days: 1));
    }
    return logs;
  }

  /// Get logs for a specific cycle's period window.
  List<DailyLog> logsForCycle(Cycle cycle) {
    final start = DateTime.tryParse(cycle.startDate);
    if (start == null) return [];
    final end = cycle.endDate != null && cycle.endDate!.isNotEmpty
        ? DateTime.tryParse(cycle.endDate!)
        : start.add(const Duration(days: 5));
    if (end == null) return [];
    return logsInRange(start, end);
  }
}
