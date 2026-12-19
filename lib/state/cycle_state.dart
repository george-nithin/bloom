import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cycle.dart';
import '../models/daily_log.dart';
import '../models/mood_log.dart';
import 'safe_change_notifier.dart';

/// Manages menstrual cycle, daily logs, and mood tracking state.
class CycleState extends ChangeNotifier with SafeChangeNotifier {
  List<Cycle> _cycles = [];
  Map<String, DailyLog> _dailyLogs = {};
  List<MoodLog> _moodLogs = [];

  int _cyLen = 28;
  int _pLen = 5;
  bool _tryingToConceive = false;

  List<Cycle> get cycles => _cycles;
  Map<String, DailyLog> get dailyLogs => _dailyLogs;
  List<MoodLog> get moodLogs => _moodLogs;

  /// Raw user-configured fallback cycle length preference (without cycle-history averaging).
  int get preferredCycleLength => _cyLen;

  /// Raw user-configured fallback period length preference (without cycle-history averaging).
  int get preferredPeriodLength => _pLen;
  int get cyLen {
    if (_cycles.length >= 2) {
      final sortedCycles = List<Cycle>.from(_cycles)
        ..sort((a, b) => a.startDate.compareTo(b.startDate));
      int totalDays = 0;
      int validPairs = 0;
      for (int i = 0; i < sortedCycles.length - 1; i++) {
        final d1 = DateTime.tryParse(sortedCycles[i].startDate);
        final d2 = DateTime.tryParse(sortedCycles[i + 1].startDate);
        if (d1 != null && d2 != null) {
          final u1 = DateTime.utc(d1.year, d1.month, d1.day);
          final u2 = DateTime.utc(d2.year, d2.month, d2.day);
          final diff = u2.difference(u1).inDays.abs();
          if (diff > 0) {
            totalDays += diff;
            validPairs++;
          }
        }
      }
      if (validPairs > 0) return totalDays ~/ validPairs;
    }
    return _cyLen;
  }

  int get pLen {
    if (_cycles.isNotEmpty) {
      int totalDays = 0;
      int count = 0;
      for (var c in _cycles) {
        if (c.endDate != null) {
          final d1 = DateTime.tryParse(c.startDate);
          final d2 = DateTime.tryParse(c.endDate!);
          if (d1 != null && d2 != null) {
            final u1 = DateTime.utc(d1.year, d1.month, d1.day);
            final u2 = DateTime.utc(d2.year, d2.month, d2.day);
            totalDays += u2.difference(u1).inDays.abs() + 1;
            count++;
          }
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

  Future<void> addOrUpdateDailyLog(DailyLog log, [String? userId]) async {
    _dailyLogs[log.date] = log;
    notifyListeners();
    try {
      final actualUserId = (userId != null && userId.isNotEmpty)
          ? userId
          : Supabase.instance.client.auth.currentUser?.id;
      if (actualUserId != null && actualUserId.isNotEmpty) {
        final payload = log.toSupabaseJson(actualUserId);
        try {
          await Supabase.instance.client
              .from('daily_logs')
              .upsert(payload, onConflict: 'user_id, date');
        } catch (_) {
          // Tier 2 fallback: core + migrated columns (libido, lh_test_result,
          // pregnancy_test_result, sex_activities) so supported fields are
          // never discarded if unmigrated lifestyle columns are absent.
          try {
            final migratedPayload = log.toMigratedSupabaseJson(actualUserId);
            await Supabase.instance.client
                .from('daily_logs')
                .upsert(migratedPayload, onConflict: 'user_id, date');
          } catch (_) {
            // Tier 3 fallback: core columns for oldest schemas.
            final corePayload = log.toCoreSupabaseJson(actualUserId);
            await Supabase.instance.client
                .from('daily_logs')
                .upsert(corePayload, onConflict: 'user_id, date')
                .catchError((_) => Supabase.instance.client
                    .from('daily_logs')
                    .upsert(corePayload));
          }
        }
      }
    } catch (e) {
      debugPrint('Error saving daily log: $e');
    }
  }

  void setDailyLogLocal(String date, DailyLog log, {bool notify = true}) {
    _dailyLogs[date] = log;
    if (notify) notifyListeners();
  }

  /// Updates multiple daily log entries atomically with a single notification.
  void setDailyLogsBatch(Map<String, DailyLog> updates) {
    if (updates.isEmpty) return;
    _dailyLogs.addAll(updates);
    notifyListeners();
  }

  void addOrUpdateCycle(Cycle cycle, {bool notify = true}) {
    final idx = _cycles.indexWhere((c) => c.id == cycle.id);
    if (idx != -1) {
      _cycles[idx] = cycle;
    } else {
      _cycles.add(cycle);
    }
    _cycles.sort((a, b) => b.startDate.compareTo(a.startDate));
    if (notify) notifyListeners();
  }

  void removeCycle(String cycleId, {bool notify = true}) {
    _cycles.removeWhere((c) => c.id == cycleId);
    if (notify) notifyListeners();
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
