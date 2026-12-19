import 'package:flutter/material.dart';
import '../../domain/reproductive/reproductive.dart';

/// Visual classification status for a calendar day cell.
enum CycleStatus {
  none,
  loggedPeriod,
  predictedPeriod,
  fertile,
  ovulation,
  pms,
}

/// Immutable per-date calendar presentation model populated from
/// BloomState's central Reproductive SSOT via [CycleRepository].
class CalendarDayState {
  final bool isToday;
  final bool isLoggedPeriod;
  final bool isPredictedPeriod;
  final bool isOvulation;
  final bool isFertile;
  final bool isPMS;
  final bool isPregnancy;
  final bool isPostpartum;
  final bool isLatePeriod;
  final bool isDueToday;
  final bool isPregnancyWeekStart;
  final int? cycleDay;
  final CyclePhase? cyclePhase;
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
    this.isPostpartum = false,
    this.isLatePeriod = false,
    this.isDueToday = false,
    this.isPregnancyWeekStart = false,
    this.cycleDay,
    this.cyclePhase,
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
