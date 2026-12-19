import 'package:flutter/material.dart';
import '../../domain/reproductive/reproductive.dart';
import '../../state/bloom_state.dart';
import '../../models/cycle.dart';
import '../../theme/cycle_colors.dart';
import 'calendar_day_state.dart';
import '../../utils/cycle_validator.dart';
import '../../intelligence/health_intelligence_service.dart';
import '../../intelligence/models/health_data_snapshot.dart';

/// Calendar data repository backed by BloomState's central Reproductive SSOT
/// (`resolveCalendarDate`) and date-aware revision cache.
class CycleRepository extends ChangeNotifier {
  final BloomState state;
  HealthIntelligenceService? _intelligenceService;
  int _intelligenceRevision = -1;
  CalendarDate? _intelligenceDate;
  int _indexRevision = -1;
  int _eventsCount = -1;
  final Set<String> _eventDates = {};
  final Set<String> _irregularPeriodDates = {};
  bool _disposed = false;

  CycleRepository(this.state) {
    _rebuildAuxiliaryIndexes();
    state.addListener(_onStateChange);
  }

  /// Lazily initialized intelligence service (Phase 3.9 owns full intelligence
  /// migration; kept lazy here so unrelated UI/XP/journal updates do not
  /// rebuild intelligence or instantiate extra reproductive engines).
  HealthIntelligenceService get intelligenceService {
    final todayCal = state.currentReproductiveDate;
    if (_intelligenceService == null ||
        _intelligenceRevision != state.reproductiveDataRevision ||
        _intelligenceDate != todayCal) {
      final snapshot = HealthDataSnapshot.fromBloomState(state);
      _intelligenceService = HealthIntelligenceService.fromSnapshot(snapshot);
      _intelligenceRevision = state.reproductiveDataRevision;
      _intelligenceDate = todayCal;
    }
    return _intelligenceService!;
  }

  void _onStateChange() {
    if (_disposed) return;
    refresh();
  }

  @override
  void dispose() {
    _disposed = true;
    state.removeListener(_onStateChange);
    super.dispose();
  }

  void _rebuildAuxiliaryIndexes() {
    final rev = state.reproductiveDataRevision;
    final evCount = state.events.length;
    if (_indexRevision != rev) {
      _irregularPeriodDates.clear();
      final history = state.normalizedCycleHistory;
      final irregularIds = <String>{
        for (final c in state.cycles)
          if (c.isIrregular == true) c.id,
      };
      if (irregularIds.isNotEmpty) {
        for (final nc in history.statisticalCyclesAsc) {
          if (!irregularIds.contains(nc.id)) continue;
          var cursor = nc.startDate;
          while (cursor.isOnOrBefore(nc.effectiveEndDate)) {
            _irregularPeriodDates.add(cursor.toIsoDateString());
            cursor = cursor.addDays(1);
          }
        }
      }
      _indexRevision = rev;
    }

    if (_eventsCount != evCount) {
      _eventDates.clear();
      for (final event in state.events) {
        if (event.event_date.isNotEmpty) {
          _eventDates.add(event.event_date);
        }
      }
      _eventsCount = evCount;
    }
  }

  /// Notifies calendar listeners when underlying state changes without
  /// instantiating a duplicate reproductive engine.
  void refresh() {
    if (_disposed) return;
    _rebuildAuxiliaryIndexes();
    notifyListeners();
  }

  /// Resolves [CalendarDayState] for [date] using date-only [CalendarDate]
  /// semantics via BloomState's central SSOT `resolveCalendarDate`.
  CalendarDayState getDayState(DateTime date, {DateTime? referenceDate}) {
    _rebuildAuxiliaryIndexes();

    final targetDate = CalendarDate.fromDateTime(date);
    final asOf = referenceDate != null
        ? CalendarDate.fromDateTime(referenceDate)
        : state.currentReproductiveDate;
    final resolved = state.resolveCalendarDate(targetDate, asOf: asOf);
    final dayState = resolved.dayState;
    final pred = resolved.periodPrediction.value;
    final phase = dayState.phase.value ?? CyclePhase.unknown;
    final isoKey = targetDate.toIsoDateString();

    final isToday = targetDate == asOf;
    final isPregnancy = phase == CyclePhase.pregnant;
    final isPostpartum = phase == CyclePhase.postpartum;
    final isLatePeriod = phase == CyclePhase.latePeriod;

    // Observed or bounded-open-ended user-logged period days stay distinct from
    // predicted future periods and never get masked by predicted fertile markers.
    final isLoggedPeriod =
        !isPregnancy &&
        !isPostpartum &&
        (dayState.isObservedPeriodDay || dayState.isAssumedPeriodDay);
    final isPredictedPeriod =
        !isPregnancy &&
        !isPostpartum &&
        !isLoggedPeriod &&
        dayState.isPredictedPeriodDay;
    final isDueToday =
        !isPregnancy &&
        !isPostpartum &&
        !isLoggedPeriod &&
        (pred?.isDueToday ?? false) &&
        targetDate == pred?.predictedStartDate;

    final isOvulation =
        !isPregnancy &&
        !isPostpartum &&
        !isLoggedPeriod &&
        !isPredictedPeriod &&
        dayState.isOvulationDay;
    final isFertile =
        !isPregnancy &&
        !isPostpartum &&
        !isLoggedPeriod &&
        !isPredictedPeriod &&
        !isOvulation &&
        dayState.isFertileWindowDay;

    // PMS window: final 4 luteal days immediately preceding SSOT predicted start
    // (never shown when pregnant, postpartum, overdue, or without a prediction).
    bool isPMS = false;
    if (!isPregnancy &&
        !isPostpartum &&
        !isLoggedPeriod &&
        !isPredictedPeriod &&
        !isOvulation &&
        !isFertile &&
        phase == CyclePhase.luteal &&
        pred != null &&
        !pred.lateStatus.isLate) {
      final daysBeforeNext = pred.predictedStartDate.daysSince(targetDate);
      if (daysBeforeNext >= 1 && daysBeforeNext <= 4) {
        isPMS = true;
      }
    }

    // Pregnancy week start uses SSOT gestational age (respects confirmed EDD
    // dating anchor when present, else LMP).
    final ga = dayState.pregnancyStatus?.value?.gestationalAge;
    final isPregnancyWeekStart =
        isPregnancy && ga != null && ga.elapsedDays >= 0 && ga.daysIntoWeek == 0;

    Color? color;
    String icon = '';
    if (isPregnancy) {
      color = CycleColors.veryLightPink;
    } else if (isLoggedPeriod) {
      color = CycleColors.primary;
      icon = '💧';
    } else if (isPredictedPeriod) {
      color = CycleColors.borderGray;
      icon = '💧';
    } else if (isOvulation) {
      color = CycleColors.purple;
      icon = '🌸';
    } else if (isFertile) {
      color = CycleColors.lightPink;
    } else if (isPMS) {
      color = CycleColors.bgLightCream;
      icon = '☁️';
    }

    return CalendarDayState(
      isToday: isToday,
      isLoggedPeriod: isLoggedPeriod,
      isPredictedPeriod: isPredictedPeriod,
      isOvulation: isOvulation,
      isFertile: isFertile,
      isPMS: isPMS,
      isPregnancy: isPregnancy,
      isPostpartum: isPostpartum,
      isLatePeriod: isLatePeriod,
      isDueToday: isDueToday,
      isPregnancyWeekStart: isPregnancyWeekStart,
      cycleDay: dayState.cycleDay.value,
      cyclePhase: phase,
      hasEvent: _eventDates.contains(isoKey),
      hasLog: state.dailyLogs.containsKey(isoKey),
      isIrregular: isLoggedPeriod && _irregularPeriodDates.contains(isoKey),
      icon: icon,
      color: color,
    );
  }

  /// Validates and adds a new cycle to the state.
  void addCycle(Cycle cycle) {
    CycleValidator.validateCycle(cycle, state.cycles);
    refresh();
  }

  /// Updates an existing cycle.
  void updateCycle(Cycle cycle) {
    CycleValidator.validateCycle(
      cycle,
      state.cycles,
      currentCycleIdToIgnore: cycle.id,
    );
    refresh();
  }
}

