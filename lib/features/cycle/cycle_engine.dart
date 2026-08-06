import 'package:flutter/material.dart';
import '../../models/cycle.dart';
import '../../models/daily_log.dart';
import '../../models/shared_event.dart';
import '../../utils/date_extensions.dart';
import '../../theme/cycle_colors.dart';
import '../../utils/fertility_utils.dart';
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
  
  // Caches
  final Map<String, CycleStatus> _statusCache = {};
  final Map<String, bool> _hasEventCache = {};
  final Map<String, bool> _hasLogCache = {};
  final DateFormat _formatter = DateFormat('yyyy-MM-dd');

  CycleEngine({
    required this.cycles,
    this.logs = const [],
    this.events = const [],
    this.averageCycleLength = 28,
    this.averagePeriodLength = 5,
    this.isPregnancyMode = false,
  }) {
    _buildCaches();
  }

  void _buildCaches() {
    // 1. Cache Events
    for (final event in events) {
      if (event.event_date.isNotEmpty) {
        _hasEventCache[event.event_date] = true;
      }
    }

    // 2. Cache Logs
    for (final log in logs) {
      if (log.date.isNotEmpty) {
        _hasLogCache[log.date] = true;
      }
    }

    // 3. Cache Cycle Status
    if (isPregnancyMode) return;

    for (final cycle in cycles) {
      if (cycle.startDate.isEmpty) continue;
      final start = DateTime.tryParse(cycle.startDate)?.dateOnly;
      if (start == null) continue;

      final end = cycle.endDate != null && cycle.endDate!.isNotEmpty
          ? DateTime.tryParse(cycle.endDate!)?.dateOnly
          : start.add(Duration(days: averagePeriodLength - 1));
      
      final effectiveEnd = end ?? start.add(Duration(days: averagePeriodLength - 1));

      // Mark Logged Period
      var current = start;
      while (!current.isAfter(effectiveEnd)) {
        _statusCache[_formatter.format(current)] = CycleStatus.loggedPeriod;
        current = current.add(const Duration(days: 1));
      }

      // Mark predicted next period, fertile window, ovulation, PMS based on this cycle
      // If cycle is not active/current, maybe we don't predict for the future.
      // But for simplicity, we predict the immediate next cycle if it's the latest.
    }
    
    // Add Predictions
    _addPredictions();
  }
  
  void _addPredictions() {
    // Only predict based on the latest cycle
    if (cycles.isEmpty) return;
    
    // Find latest cycle
    var latestCycle = cycles.first;
    for (final c in cycles) {
      final sd1 = DateTime.tryParse(c.startDate)?.dateOnly;
      final sd2 = DateTime.tryParse(latestCycle.startDate)?.dateOnly;
      if (sd1 != null && sd2 != null && sd1.isAfter(sd2)) {
        latestCycle = c;
      }
    }
    
    final start = DateTime.tryParse(latestCycle.startDate)?.dateOnly;
    if (start == null) return;
    
    final nextPeriodStart = start.add(Duration(days: averageCycleLength));
    final nextPeriodEnd = nextPeriodStart.add(Duration(days: averagePeriodLength - 1));
    
    // Mark predicted period
    var current = nextPeriodStart;
    while (!current.isAfter(nextPeriodEnd)) {
      final key = _formatter.format(current);
      if (_statusCache[key] == null) {
        _statusCache[key] = CycleStatus.predictedPeriod;
      }
      current = current.add(const Duration(days: 1));
    }
    
    // Fertility & Ovulation (using FertilityUtils if available, else simple estimation)
    final ovulationDay = start.add(Duration(days: averageCycleLength - 14));
    final fertileStart = ovulationDay.subtract(const Duration(days: 5));
    final fertileEnd = ovulationDay.add(const Duration(days: 1));
    
    current = fertileStart;
    while (!current.isAfter(fertileEnd)) {
      final key = _formatter.format(current);
      if (_statusCache[key] == null) {
        if (current.isSameDay(ovulationDay)) {
          _statusCache[key] = CycleStatus.ovulation;
        } else {
          _statusCache[key] = CycleStatus.fertile;
        }
      }
      current = current.add(const Duration(days: 1));
    }
    
    // PMS
    final pmsStart = nextPeriodStart.subtract(const Duration(days: 4));
    final pmsEnd = nextPeriodStart.subtract(const Duration(days: 1));
    
    current = pmsStart;
    while (!current.isAfter(pmsEnd)) {
      final key = _formatter.format(current);
      if (_statusCache[key] == null) {
        _statusCache[key] = CycleStatus.pms;
      }
      current = current.add(const Duration(days: 1));
    }
  }

  CalendarDayState getDayState(DateTime date) {
    final dateOnly = date.dateOnly;
    final key = _formatter.format(dateOnly);
    final isToday = dateOnly.isSameDay(DateTime.now().dateOnly);
    final status = _statusCache[key] ?? CycleStatus.none;
    
    final hasEvent = _hasEventCache[key] ?? false;
    final hasLog = _hasLogCache[key] ?? false;

    // Resolve color and icon based on status
    Color? color;
    String icon = '';

    if (isPregnancyMode) {
      color = CycleColors.veryLightPink;
      // You can add more pregnancy specific logic here
    } else {
      switch (status) {
        case CycleStatus.loggedPeriod:
          color = CycleColors.primary;
          icon = '💧';
          break;
        case CycleStatus.predictedPeriod:
          color = CycleColors.borderGray; // Or predicted color
          icon = '💧';
          break;
        case CycleStatus.ovulation:
          color = CycleColors.purple;
          icon = '🌸';
          break;
        case CycleStatus.fertile:
          color = CycleColors.lightPink;
          break;
        case CycleStatus.pms:
          color = CycleColors.bgLightCream;
          icon = '☁️';
          break;
        case CycleStatus.none:
          break;
      }
    }

    return CalendarDayState(
      isToday: isToday,
      isLoggedPeriod: status == CycleStatus.loggedPeriod,
      isPredictedPeriod: status == CycleStatus.predictedPeriod,
      isOvulation: status == CycleStatus.ovulation,
      isFertile: status == CycleStatus.fertile,
      isPMS: status == CycleStatus.pms,
      isPregnancy: isPregnancyMode,
      hasEvent: hasEvent,
      hasLog: hasLog,
      icon: icon,
      color: color,
    );
  }
}
