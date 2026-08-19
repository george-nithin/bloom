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
  int get cyLen => _cyLen;
  int get pLen => _pLen;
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

  Future<void> addOrUpdateDailyLog(dynamic log, String userId) async {
    _dailyLogs[log.date] = log;
    notifyListeners();
    try {
      final data = log.toJson();
      data['user_id'] = userId;
      await Supabase.instance.client.from('daily_logs').upsert(data);
    } catch (e) {
      debugPrint('Error saving daily log: $e');
    }
  }

  void updatePeriodLength(int newLen) {
    _pLen = newLen;
    notifyListeners();
  }

  void updateCycleLength(int newLen) {
    _cyLen = newLen;
    notifyListeners();
  }
}
