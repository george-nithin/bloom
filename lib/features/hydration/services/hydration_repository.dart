import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/hydration_models.dart';

class HydrationRepository {
  static const String _settingsKey = 'bloom_hydration_settings';
  static const String _dailyPrefix = 'bloom_hydration_daily_';

  final SharedPreferences _prefs;

  HydrationRepository(this._prefs);

  HydrationSettings getSettings() {
    final str = _prefs.getString(_settingsKey);
    if (str != null) {
      return HydrationSettings.fromMap(jsonDecode(str));
    }
    return HydrationSettings();
  }

  Future<void> saveSettings(HydrationSettings settings) async {
    await _prefs.setString(_settingsKey, jsonEncode(settings.toMap()));
  }

  DailyHydration? getDailyHydration(DateTime date) {
    final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    final str = _prefs.getString('$_dailyPrefix$dateStr');
    if (str != null) {
      return DailyHydration.fromMap(jsonDecode(str));
    }
    return null;
  }

  Future<void> saveDailyHydration(DailyHydration daily) async {
    final dateStr = "${daily.date.year}-${daily.date.month.toString().padLeft(2, '0')}-${daily.date.day.toString().padLeft(2, '0')}";
    await _prefs.setString('$_dailyPrefix$dateStr', jsonEncode(daily.toMap()));
  }

  List<DailyHydration> getAllHistory() {
    final keys = _prefs.getKeys().where((k) => k.startsWith(_dailyPrefix)).toList();
    keys.sort((a, b) => b.compareTo(a)); // sort descending
    
    List<DailyHydration> history = [];
    for (var key in keys) {
      final str = _prefs.getString(key);
      if (str != null) {
        history.add(DailyHydration.fromMap(jsonDecode(str)));
      }
    }
    return history;
  }
}
