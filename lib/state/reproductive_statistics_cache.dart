import '../domain/reproductive/reproductive.dart';

/// Revision- and date-aware production cache for SSOT [NormalizedCycleHistory],
/// [CycleStatistics], [PeriodPrediction], and [DayReproductiveState].
///
/// Guarantees:
/// - O(1) cache hit when [revision] (and [asOf] for day/prediction queries) has
///   not changed (unrelated UI/XP/journal/shop/self-care updates never trigger
///   adapter or calculator work).
/// - When [asOf] changes to a new calendar day, immediately recomputes
///   [PeriodPrediction] and [DayReproductiveState] while reusing cached
///   [NormalizedCycleHistory] and [CycleStatistics] if [revision] is unchanged.
/// - When [revision] changes (e.g. cloud restore), computes a deterministic
///   value fingerprint; if content is identical, reuses cached immutable
///   results without unnecessary recomputation.
/// - Never mutates source models and exposes read-only telemetry counters.
final class ReproductiveStatisticsCache {
  final ReproductiveHealthEngine _engine;

  int _cachedRevision = -1;
  String? _cachedFingerprint;
  NormalizedCycleHistory? _cachedHistory;
  HealthResult<CycleStatistics>? _cachedStatistics;

  // Date-aware cache for period prediction, ovulation, fertile window & day state.
  int _cachedDayRevision = -1;
  CalendarDate? _cachedAsOf;
  String? _cachedDayFingerprint;
  HealthResult<PeriodPrediction>? _cachedPeriodPrediction;
  HealthResult<OvulationEstimate>? _cachedOvulationEstimate;
  HealthResult<FertilityWindow>? _cachedFertileWindow;
  HealthResult<PregnancyStatus>? _cachedPregnancyStatus;
  DayReproductiveState? _cachedDayState;

  // Bounded per-(revision, asOf) calendar-date cache so month grids resolve
  // normalization/statistics/periodPrediction once and hit O(1) on rebuilds.
  static const int _maxCalendarCacheEntries = 180;
  CalendarDate? _cachedCalendarAsOf;
  String? _cachedCalendarFingerprint;
  final Map<CalendarDate, DayReproductiveState> _calendarDayCache = {};

  int _calculationCount = 0;
  int _cacheHits = 0;
  int _cacheMisses = 0;

  int _dayCalculationCount = 0;
  int _dayCacheHits = 0;
  int _dayCacheMisses = 0;

  int _calendarCalculationCount = 0;
  int _calendarCacheHits = 0;
  int _calendarCacheMisses = 0;

  ReproductiveStatisticsCache({Clock clock = const SystemClock()})
      : _engine = ReproductiveHealthEngine(clock: clock);

  int get calculationCount => _calculationCount;
  int get cacheHits => _cacheHits;
  int get cacheMisses => _cacheMisses;
  int get cachedRevision => _cachedRevision;

  int get dayCalculationCount => _dayCalculationCount;
  int get dayCacheHits => _dayCacheHits;
  int get dayCacheMisses => _dayCacheMisses;
  CalendarDate? get cachedAsOf => _cachedAsOf;

  int get calendarCalculationCount => _calendarCalculationCount;
  int get calendarCacheHits => _calendarCacheHits;
  int get calendarCacheMisses => _calendarCacheMisses;

  /// Resets cache entries and telemetry counters (useful for deterministic tests).
  void reset() {
    _cachedRevision = -1;
    _cachedFingerprint = null;
    _cachedHistory = null;
    _cachedStatistics = null;
    _cachedDayRevision = -1;
    _cachedAsOf = null;
    _cachedDayFingerprint = null;
    _cachedPeriodPrediction = null;
    _cachedOvulationEstimate = null;
    _cachedFertileWindow = null;
    _cachedPregnancyStatus = null;
    _cachedDayState = null;
    _cachedCalendarAsOf = null;
    _cachedCalendarFingerprint = null;
    _calendarDayCache.clear();
    _calculationCount = 0;
    _cacheHits = 0;
    _cacheMisses = 0;
    _dayCalculationCount = 0;
    _dayCacheHits = 0;
    _dayCacheMisses = 0;
    _calendarCalculationCount = 0;
    _calendarCacheHits = 0;
    _calendarCacheMisses = 0;
  }

  /// Resolves immutable SSOT [NormalizedCycleHistory] and
  /// [HealthResult<CycleStatistics>] for the given [revision].
  ({
    NormalizedCycleHistory history,
    HealthResult<CycleStatistics> statistics,
  }) resolve({
    required int revision,
    required ReproductiveInput Function() inputBuilder,
  }) {
    // Fast path: revision unchanged -> guaranteed identical reproductive inputs.
    if (_cachedRevision == revision &&
        _cachedHistory != null &&
        _cachedStatistics != null) {
      _cacheHits++;
      return (history: _cachedHistory!, statistics: _cachedStatistics!);
    }

    final input = inputBuilder();
    final fingerprint = computeStatisticsFingerprint(input);

    // Content-identical restore/sync path: revision bumped, but normalized
    // reproductive content is identical -> avoid unnecessary SSOT recomputation.
    if (_cachedFingerprint == fingerprint &&
        _cachedHistory != null &&
        _cachedStatistics != null) {
      _cachedRevision = revision;
      _cacheHits++;
      return (history: _cachedHistory!, statistics: _cachedStatistics!);
    }

    // Cache miss: compute authoritative SSOT normalization & cycle statistics.
    final history = _engine.normalize(input);
    final statistics = _engine.computeStatistics(history);

    _cachedRevision = revision;
    _cachedFingerprint = fingerprint;
    _cachedHistory = history;
    _cachedStatistics = statistics;
    _calculationCount++;
    _cacheMisses++;

    return (history: history, statistics: statistics);
  }

  /// Resolves date-aware SSOT [PeriodPrediction] and [DayReproductiveState]
  /// alongside [NormalizedCycleHistory] and [CycleStatistics], keyed by
  /// `([revision], [asOf])` and deterministic value fingerprint.
  ({
    NormalizedCycleHistory history,
    HealthResult<CycleStatistics> statistics,
    HealthResult<PeriodPrediction> periodPrediction,
    DayReproductiveState dayState,
  }) resolveForDate({
    required int revision,
    required CalendarDate asOf,
    required ReproductiveInput Function() inputBuilder,
  }) {
    // O(1) fast path: both revision AND calendar date unchanged.
    if (_cachedDayRevision == revision &&
        _cachedAsOf == asOf &&
        _cachedHistory != null &&
        _cachedStatistics != null &&
        _cachedPeriodPrediction != null &&
        _cachedDayState != null) {
      _dayCacheHits++;
      return (
        history: _cachedHistory!,
        statistics: _cachedStatistics!,
        periodPrediction: _cachedPeriodPrediction!,
        dayState: _cachedDayState!,
      );
    }

    // Resolve (or reuse) statistics & normalized history first.
    ReproductiveInput? builtInput;
    ReproductiveInput getInput() => builtInput ??= inputBuilder();

    final base = resolve(revision: revision, inputBuilder: getInput);
    final dayFp = computeDayFingerprint(
      builtInput ?? inputBuilder(),
      asOf,
    );

    // Content-identical restore for the same date -> reuse day/prediction cache.
    if (_cachedDayFingerprint == dayFp &&
        _cachedAsOf == asOf &&
        _cachedPeriodPrediction != null &&
        _cachedDayState != null) {
      _cachedDayRevision = revision;
      _dayCacheHits++;
      return (
        history: base.history,
        statistics: base.statistics,
        periodPrediction: _cachedPeriodPrediction!,
        dayState: _cachedDayState!,
      );
    }

    final periodPrediction = _engine.predictNextPeriod(
      base.history,
      statisticsResult: base.statistics,
      asOf: asOf,
    );
    final dayState = _engine.resolveDay(
      base.history,
      asOf,
      statisticsResult: base.statistics,
      periodPrediction: periodPrediction,
      asOf: asOf,
    );

    _cachedDayRevision = revision;
    _cachedAsOf = asOf;
    _cachedDayFingerprint = dayFp;
    _cachedPeriodPrediction = periodPrediction;
    _cachedOvulationEstimate = null;
    _cachedFertileWindow = null;
    _cachedPregnancyStatus = null;
    _cachedDayState = dayState;
    _dayCalculationCount++;
    _dayCacheMisses++;

    return (
      history: base.history,
      statistics: base.statistics,
      periodPrediction: periodPrediction,
      dayState: dayState,
    );
  }

  /// Resolves date-aware authoritative SSOT [OvulationEstimate] and
  /// [FertilityWindow] alongside normalized history, cycle statistics, period
  /// prediction, and day state, reusing the existing `(revision, asOf)` cache.
  ({
    NormalizedCycleHistory history,
    HealthResult<CycleStatistics> statistics,
    HealthResult<PeriodPrediction> periodPrediction,
    HealthResult<OvulationEstimate> ovulation,
    HealthResult<FertilityWindow> fertileWindow,
    DayReproductiveState dayState,
  }) resolveOvulationAndFertility({
    required int revision,
    required CalendarDate asOf,
    required ReproductiveInput Function() inputBuilder,
  }) {
    final base = resolveForDate(
      revision: revision,
      asOf: asOf,
      inputBuilder: inputBuilder,
    );

    if (_cachedOvulationEstimate != null && _cachedFertileWindow != null) {
      return (
        history: base.history,
        statistics: base.statistics,
        periodPrediction: base.periodPrediction,
        ovulation: _cachedOvulationEstimate!,
        fertileWindow: _cachedFertileWindow!,
        dayState: base.dayState,
      );
    }

    final ovulation = _engine.estimateCurrentOvulation(
      base.history,
      statisticsResult: base.statistics,
    );
    final latest = base.history.latestCycle;
    final fertileWindow = (latest == null || ovulation.value == null)
        ? _engine.fertilityWindowCalculator.computeWindow(
            ovulationResult: ovulation,
            bleedingEndDate: asOf,
          )
        : _engine.fertilityWindowCalculator.computeWindow(
            ovulationResult: ovulation,
            bleedingEndDate: latest.effectiveEndDate,
            isBleedingEndAssumed: latest.isEndDateAssumed,
          );

    _cachedOvulationEstimate = ovulation;
    _cachedFertileWindow = fertileWindow;

    return (
      history: base.history,
      statistics: base.statistics,
      periodPrediction: base.periodPrediction,
      ovulation: ovulation,
      fertileWindow: fertileWindow,
      dayState: base.dayState,
    );
  }

  /// Resolves date-aware authoritative SSOT [PregnancyStatus] (gestational age,
  /// completed/display weeks, trimester, EDD precedence, and postpartum day/week)
  /// reusing the existing `(revision, asOf)` cache slot.
  HealthResult<PregnancyStatus> resolvePregnancyStatus({
    required int revision,
    required CalendarDate asOf,
    required ReproductiveInput Function() inputBuilder,
  }) {
    final base = resolveForDate(
      revision: revision,
      asOf: asOf,
      inputBuilder: inputBuilder,
    );
    if (_cachedPregnancyStatus != null) {
      return _cachedPregnancyStatus!;
    }
    final status = _engine.resolvePregnancy(base.history.pregnancy, asOf: asOf);
    _cachedPregnancyStatus = status;
    return status;
  }

  /// Resolves an arbitrary calendar [date] relative to reference date [asOf],
  /// reusing the cached `(history, statistics, periodPrediction)` for
  /// `([revision], [asOf])` and memoizing per-cell [DayReproductiveState] in a
  /// bounded map so month grid rebuilds are O(1) without instantiating extra
  /// engines.
  ({
    NormalizedCycleHistory history,
    HealthResult<CycleStatistics> statistics,
    HealthResult<PeriodPrediction> periodPrediction,
    DayReproductiveState dayState,
  }) resolveCalendarDate({
    required int revision,
    required CalendarDate date,
    required CalendarDate asOf,
    required ReproductiveInput Function() inputBuilder,
  }) {
    final base = resolveForDate(
      revision: revision,
      asOf: asOf,
      inputBuilder: inputBuilder,
    );

    // If querying "today" (`date == asOf`), reuse base.dayState directly.
    if (date == asOf) {
      _calendarCacheHits++;
      return base;
    }

    // Invalidate per-date calendar map only when (asOf) or effective day
    // fingerprint changes; preserve entries on content-identical restores.
    if (_cachedCalendarAsOf != asOf ||
        _cachedCalendarFingerprint != _cachedDayFingerprint) {
      _calendarDayCache.clear();
      _cachedCalendarAsOf = asOf;
      _cachedCalendarFingerprint = _cachedDayFingerprint;
    }

    final cached = _calendarDayCache[date];
    if (cached != null) {
      _calendarCacheHits++;
      return (
        history: base.history,
        statistics: base.statistics,
        periodPrediction: base.periodPrediction,
        dayState: cached,
      );
    }

    final resolvedDay = _engine.resolveDay(
      base.history,
      date,
      statisticsResult: base.statistics,
      periodPrediction: base.periodPrediction,
      asOf: asOf,
    );

    if (_calendarDayCache.length >= _maxCalendarCacheEntries) {
      _calendarDayCache.remove(_calendarDayCache.keys.first);
    }
    _calendarDayCache[date] = resolvedDay;
    _calendarCalculationCount++;
    _calendarCacheMisses++;

    return (
      history: base.history,
      statistics: base.statistics,
      periodPrediction: base.periodPrediction,
      dayState: resolvedDay,
    );
  }

  /// Deterministic, PII-free value fingerprint covering all inputs that can
  /// affect [CycleHistoryNormalizer] and [CycleStatisticsCalculator].
  static String computeStatisticsFingerprint(ReproductiveInput input) {
    final buf = StringBuffer()
      ..write('fb=${input.fallbackCycleLength}/${input.fallbackPeriodLength}|')
      ..write('p=${input.pregnancy.isPregnant},')
      ..write('${input.pregnancy.lmpDate?.toIsoDateString()},')
      ..write('${input.pregnancy.clinicianConfirmedEdd?.toIsoDateString()},')
      ..write('${input.pregnancy.confirmationDate?.toIsoDateString()},')
      ..write('${input.pregnancy.confirmationMethod ?? ''},')
      ..write('${input.pregnancy.isPostpartum},')
      ..write('${input.pregnancy.postpartumStartDate?.toIsoDateString()},')
      ..write('h=${input.pregnancy.history.length}:');

    for (final span in input.pregnancy.history) {
      buf.write(
        '${span.id}:${span.lmpDate.toIsoDateString()}-${span.endDate?.toIsoDateString()};',
      );
    }

    buf.write('|c=${input.cycles.length}:');
    for (final c in input.cycles) {
      buf.write(
        '${c.id}:${c.startDateRaw}:${c.endDateRaw}:${c.recordedPeriodLength}:${c.recordedCycleLength};',
      );
    }

    // Include biomarker & period-day logs because NormalizedCycleHistory
    // carries biomarkerLogs for CycleDayPhaseResolver and OvulationCalculator.
    buf.write('|b=${input.biomarkerLogs.length}:');
    final entries = input.biomarkerLogs.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    for (final entry in entries) {
      final b = entry.value;
      if (b.isPeriodDay ||
          b.lhTestResult != null ||
          b.basalBodyTemperatureC != null ||
          b.cervicalMucus != null ||
          b.pregnancyTestResult != null) {
        buf.write(
          '${b.date.toIsoDateString()}:${b.isPeriodDay ? 1 : 0}:${b.lhTestResult ?? ''}:${b.basalBodyTemperatureC ?? ''}:${b.cervicalMucus ?? ''}:${b.pregnancyTestResult ?? ''};',
        );
      }
    }

    return buf.toString();
  }

  /// Deterministic value fingerprint for date-dependent [PeriodPrediction] and
  /// [DayReproductiveState] queries.
  static String computeDayFingerprint(
    ReproductiveInput input,
    CalendarDate asOf,
  ) {
    final buf = StringBuffer()
      ..write('asOf=${asOf.toIsoDateString()}|')
      ..write('ttc=${input.tryingToConceive}|')
      ..write('edd=${input.pregnancy.clinicianConfirmedEdd?.toIsoDateString()}|')
      ..write(computeStatisticsFingerprint(input));
    return buf.toString();
  }
}
