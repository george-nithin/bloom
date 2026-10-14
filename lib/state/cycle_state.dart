import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cycle.dart';
import '../models/daily_log.dart';
import '../models/mood_log.dart';

/// Manages menstrual cycle, daily logs, and mood tracking state.
class CycleState extends ChangeNotifier {
  List<Cycle> _cycles = [];
  Map<String, DailyLog> _dailyLogs = {};
  List<MoodLog> _moodLogs = [];

  int _cyLen = 28;
  int _pLen = 5;
  bool _tryingToConceive = false;

  List<Cycle> get cycles => _cycles;
  Map<String, DailyLog> get dailyLogs => _dailyLogs;
  List<MoodLog> get moodLogs => _moodLogs;
  int get cyLen {
    if (_cycles.length >= 2) {
      final sortedCycles = List<Cycle>.from(_cycles)
        ..sort((a, b) => a.startDate.compareTo(b.startDate));
      int totalDays = 0;
      for (int i = 0; i < sortedCycles.length - 1; i++) {
        final d1 = DateTime.parse(sortedCycles[i].startDate);
        final d2 = DateTime.parse(sortedCycles[i+1].startDate);
        totalDays += d2.difference(d1).inDays.abs();
      }
      return totalDays ~/ (sortedCycles.length - 1);
    }
    return _cyLen;
  }

  int get pLen {
    if (_cycles.isNotEmpty) {
      int totalDays = 0;
      int count = 0;
      for (var c in _cycles) {
        if (c.endDate != null) {
          final d1 = DateTime.parse(c.startDate);
          final d2 = DateTime.parse(c.endDate!);
          totalDays += d2.difference(d1).inDays.abs() + 1;
          count++;
        }
      }
      if (count > 0) return totalDays ~/ count;
    }
    return _pLen;
  }

  bool get tryingToConceive => _tryingToConceive;

  DailyLog? getDailyLog(String dateStr) {
    return _dailyLogs[dateStr];
  }

  void syncFromBloomState({
    List<Cycle>? cycles,
    Map<String, DailyLog>? dailyLogs,
    List<MoodLog>? moodLogs,
    int? cyLen,
    int? pLen,
    bool? tryingToConceive,
  }) {
    if (cycles != null) _cycles = cycles;
    if (dailyLogs != null) _dailyLogs = dailyLogs;
    if (moodLogs != null) _moodLogs = moodLogs;
    if (cyLen != null) _cyLen = cyLen;
    if (pLen != null) _pLen = pLen;
    if (tryingToConceive != null) _tryingToConceive = tryingToConceive;
    notifyListeners();
  }

  Future<void> addOrUpdateDailyLog(dynamic log, [String? userId]) async {
    _dailyLogs[log.date] = log;
    notifyListeners();
    try {
      final actualUserId = (userId != null && userId.isNotEmpty)
          ? userId
          : Supabase.instance.client.auth.currentUser?.id;
      if (actualUserId != null && actualUserId.isNotEmpty) {
        final data = log.toJson();
        data['user_id'] = actualUserId;
        await Supabase.instance.client.from('daily_logs').upsert(data);
      }
    } catch (e) {
      debugPrint('Error saving daily log: $e');
    }
  }

  void setDailyLogLocal(String date, DailyLog log) {
    _dailyLogs[date] = log;
    notifyListeners();
  }

  void addOrUpdateCycle(Cycle cycle) {
    final idx = _cycles.indexWhere((c) => c.id == cycle.id);
    if (idx != -1) {
      _cycles[idx] = cycle;
    } else {
      _cycles.add(cycle);
    }
    _cycles.sort((a, b) => b.startDate.compareTo(a.startDate));
    notifyListeners();
  }

  void removeCycle(String cycleId) {
    _cycles.removeWhere((c) => c.id == cycleId);
    notifyListeners();
  }

  void clearCycles() {
    _cycles.clear();
    notifyListeners();
  }

  void updatePeriodLength(int newLen) {
    _pLen = newLen;
    notifyListeners();
  }

  void updateCycleLength(int newLen) {
    _cyLen = newLen;
    notifyListeners();
  }

  void setTryingToConceive(bool val) {
    _tryingToConceive = val;
    notifyListeners();
  }

  void removeAllCyclesWhere(bool Function(Cycle) test) {
    _cycles.removeWhere(test);
    notifyListeners();
  }

  void removeAllDailyLogsWhere(bool Function(String, DailyLog) test) {
    _dailyLogs.removeWhere(test);
    notifyListeners();
  }

  void updateCyclePreferences(int periodLength, {int? cycleLength}) {
    _pLen = periodLength;
    if (cycleLength != null) _cyLen = cycleLength;
    notifyListeners();
  }
}
