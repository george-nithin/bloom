import 'package:flutter/material.dart';
import '../../models/cycle.dart';
import '../../models/daily_log.dart';
import '../../models/shared_event.dart';
import '../../utils/date_extensions.dart';
import '../../theme/cycle_colors.dart';
import 'package:intl/intl.dart';


enum CycleStatus {
  none,
  loggedPeriod,
  predictedPeriod,
  fertile,
  ovulation,
  pms,
}

class CalendarDayState {
  final bool isToday;
  final bool isLoggedPeriod;
  final bool isPredictedPeriod;
  final bool isOvulation;
  final bool isFertile;
  final bool isPMS;
  final bool isPregnancy;
  final bool hasEvent;
  final bool hasLog;
  final bool isIrregular;
  final String icon;
  final Color? color;

  const CalendarDayState({
    this.isToday = false,
    this.isLoggedPeriod = false,
    this.isPredictedPeriod = false,
    this.isOvulation = false,
    this.isFertile = false,
    this.isPMS = false,
    this.isPregnancy = false,
    this.hasEvent = false,
    this.hasLog = false,
    this.isIrregular = false,
    this.icon = '',
    this.color,
  });

  CycleStatus get primaryStatus {
    if (isLoggedPeriod) return CycleStatus.loggedPeriod;
    if (isPredictedPeriod) return CycleStatus.predictedPeriod;
    if (isOvulation) return CycleStatus.ovulation;
    if (isFertile) return CycleStatus.fertile;
    if (isPMS) return CycleStatus.pms;
    return CycleStatus.none;
  }
}

class CycleEngine {
  final List<Cycle> cycles;
  final List<DailyLog> logs;
  final List<SharedEvent> events;
  final int averageCycleLength;
  final int averagePeriodLength;
  final bool isPregnancyMode;
  DateTime? smartNextPeriodStart;
  DateTime? smartOvulationDay;

  final Map<String, CycleStatus> _statusCache = {};
  final Map<String, bool> _hasEventCache = {};
  final Map<String, bool> _hasLogCache = {};
  final Map<String, bool> _isIrregularCache = {};
  final DateFormat _formatter = DateFormat('yyyy-MM-dd');

  CycleEngine({
    required this.cycles,
    this.logs = const [],
    this.events = const [],
    this.averageCycleLength = 28,
    this.averagePeriodLength = 5,
    this.isPregnancyMode = false,
    this.smartNextPeriodStart,
    this.smartOvulationDay,
  }) {
    _buildCaches();
  }

  void _buildCaches() {
    for (final event in events) {
      if (event.event_date.isNotEmpty) _hasEventCache[event.event_date] = true;
    }

    for (final log in logs) {
      if (log.date.isNotEmpty) _hasLogCache[log.date] = true;
    }

    if (isPregnancyMode) return;

    final safePeriodLen = averagePeriodLength.clamp(1, 15);
    for (final cycle in cycles) {
      if (cycle.startDate.isEmpty) continue;
      final start = DateTime.tryParse(cycle.startDate)?.dateOnly;
      if (start == null) continue;

      DateTime end = (cycle.endDate != null && cycle.endDate!.isNotEmpty
              ? DateTime.tryParse(cycle.endDate!)?.dateOnly
              : null) ??
          start.add(Duration(days: safePeriodLen - 1));
      if (end.isBefore(start)) {
        end = start;
      } else if (end.difference(start).inDays > 30) {
        end = start.add(const Duration(days: 30));
      }

      final irregular = cycle.isIrregular ?? false;

      var current = start;
      while (!current.isAfter(end)) {
        final key = _formatter.format(current);
        _statusCache[key] = CycleStatus.loggedPeriod;
        if (irregular) _isIrregularCache[key] = true;
        current = current.add(const Duration(days: 1));
      }
    }
    _addPredictions();
  }

  void _addPredictions() {
    if (cycles.isEmpty) return;

    var latestCycle = cycles.first;
    for (final c in cycles) {
      final sd1 = DateTime.tryParse(c.startDate)?.dateOnly;
      final sd2 = DateTime.tryParse(latestCycle.startDate)?.dateOnly;
      if (sd1 != null && sd2 != null && sd1.isAfter(sd2)) latestCycle = c;
    }
    final start = DateTime.tryParse(latestCycle.startDate)?.dateOnly;
    if (start == null) return;

    final safeCycleLen = averageCycleLength.clamp(15, 90);
    final safePeriodLen = averagePeriodLength.clamp(1, 15);
    final defaultNextStart = start.add(Duration(days: safeCycleLen));
    final nextPeriodStart = (smartNextPeriodStart != null &&
            smartNextPeriodStart!.dateOnly.difference(start).inDays >= 15)
        ? smartNextPeriodStart!.dateOnly
        : defaultNextStart;
    final nextPeriodEnd = nextPeriodStart.add(Duration(days: safePeriodLen - 1));

    var current = nextPeriodStart;
    while (!current.isAfter(nextPeriodEnd)) {
      final key = _formatter.format(current);
      if (_statusCache[key] == null) _statusCache[key] = CycleStatus.predictedPeriod;
      current = current.add(const Duration(days: 1));
    }

    final earliestValidOv = start.add(Duration(days: safePeriodLen + 1));
    final ovOffset = (safeCycleLen - 14).clamp(safePeriodLen + 1, safeCycleLen - 2);
    final defaultOvDay = start.add(Duration(days: ovOffset));
    final smartOv = smartOvulationDay?.dateOnly;
    final ovulationDay = (smartOv != null &&
            !smartOv.isBefore(earliestValidOv) &&
            smartOv.isBefore(nextPeriodStart))
        ? smartOv
        : defaultOvDay;

    final rawFertileStart = ovulationDay.subtract(const Duration(days: 5));
    final periodEnd = start.add(Duration(days: safePeriodLen - 1));
    final fertileStart = rawFertileStart.isAfter(periodEnd)
        ? rawFertileStart
        : periodEnd.add(const Duration(days: 1));
    final fertileEnd = ovulationDay.add(const Duration(days: 1));

    current = fertileStart;
    while (!current.isAfter(fertileEnd)) {
      final key = _formatter.format(current);
      if (_statusCache[key] == null && current.isBefore(nextPeriodStart)) {
        _statusCache[key] = current.isSameDay(ovulationDay) ? CycleStatus.ovulation : CycleStatus.fertile;
      }
      current = current.add(const Duration(days: 1));
    }

    final pmsStart = nextPeriodStart.subtract(const Duration(days: 4));
    final pmsEnd = nextPeriodStart.subtract(const Duration(days: 1));
    current = pmsStart;
    while (!current.isAfter(pmsEnd)) {
      final key = _formatter.format(current);
      if (_statusCache[key] == null) _statusCache[key] = CycleStatus.pms;
      current = current.add(const Duration(days: 1));
    }
  }

  CalendarDayState getDayState(DateTime date) {
    final dateOnly = date.dateOnly;
    final key = _formatter.format(dateOnly);
    final status = _statusCache[key] ?? CycleStatus.none;
    
    Color? color;
    String icon = '';

    if (isPregnancyMode) {
      color = CycleColors.veryLightPink;
    } else {
      switch (status) {
        case CycleStatus.loggedPeriod: color = CycleColors.primary; icon = '💧'; break;
        case CycleStatus.predictedPeriod: color = CycleColors.borderGray; icon = '💧'; break;
        case CycleStatus.ovulation: color = CycleColors.purple; icon = '🌸'; break;
        case CycleStatus.fertile: color = CycleColors.lightPink; break;
        case CycleStatus.pms: color = CycleColors.bgLightCream; icon = '☁️'; break;
        case CycleStatus.none: break;
      }
    }

    return CalendarDayState(
      isToday: dateOnly.isSameDay(DateTime.now().dateOnly),
      isLoggedPeriod: status == CycleStatus.loggedPeriod,
      isPredictedPeriod: status == CycleStatus.predictedPeriod,
      isOvulation: status == CycleStatus.ovulation,
      isFertile: status == CycleStatus.fertile,
      isPMS: status == CycleStatus.pms,
      isPregnancy: isPregnancyMode,
      hasEvent: _hasEventCache[key] ?? false,
      hasLog: _hasLogCache[key] ?? false,
      isIrregular: _isIrregularCache[key] ?? false,
      icon: icon,
      color: color,
    );
  }

  /// Re-runs prediction marking after [smartNextPeriodStart] or
  /// [smartOvulationDay] have been updated externally.
  /// Only clears predicted/fertile/ovulation/PMS entries so logged period
  /// days (set in _buildCaches) are preserved.
  void rebuildPredictions() {
    _statusCache.removeWhere((_, v) =>
        v == CycleStatus.predictedPeriod ||
        v == CycleStatus.fertile ||
        v == CycleStatus.ovulation ||
        v == CycleStatus.pms);
    _addPredictions();
  }
}
