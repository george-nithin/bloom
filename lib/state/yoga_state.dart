import 'package:flutter/foundation.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/exercise_model.dart';
import '../models/yoga_models.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

/// Manages all yoga and exercise related state.
/// Extracted from [BloomState] to enable selective rebuilds.
class YogaState extends ChangeNotifier {
  

  List<Exercise> _exercises = [];
  List<YogaCategory> _yogaCategories = [];
  List<YogaDailyPlan> _yogaDailyPlans = [];
  List<YogaWeeklyChallenge> _yogaWeeklyChallenges = [];
  List<PregnancyYogaWeek> _pregnancyYogaWeeks = [];
  List<YogaHistoryRecord> _yogaHistory = [];
  List<YogaSavedSession> _yogaSavedSessions = [];

  // ── Getters ──────────────────────────────────────────────────────────────
  List<Exercise> get exercises => _exercises;
  List<YogaCategory> get yogaCategories => _yogaCategories;
  List<YogaDailyPlan> get yogaDailyPlans => _yogaDailyPlans;
  List<YogaWeeklyChallenge> get yogaWeeklyChallenges => _yogaWeeklyChallenges;
  List<PregnancyYogaWeek> get pregnancyYogaWeeks => _pregnancyYogaWeeks;
  List<YogaHistoryRecord> get yogaHistory => _yogaHistory;
  List<YogaSavedSession> get yogaSavedSessions => _yogaSavedSessions;

  // ── Initialisation ───────────────────────────────────────────────────────

  Future<void> init(String? userId) async {
    await _loadLocalExercises();
    if (userId != null) {
      await fetchYogaExpandedData(userId);
    }
  }

  Future<void> _loadLocalExercises() async {
    try {
      final String jsonStr = await rootBundle.loadString('assets/yoga_sessions.json');
      final List<dynamic> list = jsonDecode(jsonStr) as List<dynamic>;
      _exercises = list.map((e) => Exercise.fromJson(e as Map<String, dynamic>)).toList();
      notifyListeners();
    } catch (_) {
      // No mock fallback — exercises load from asset or Supabase
      notifyListeners();
    }
  }

  Future<void> fetchYogaSessionsFromSupabase() async {
    try {
      await Supabase.instance.client
          .from('yoga_sessions')
          .select()
          .order('created_at', ascending: false);
      notifyListeners();
    } catch (e) {
      debugPrint('YogaState.fetchYogaSessionsFromSupabase: $e');
    }
  }

  Future<void> fetchYogaExpandedData(String userId) async {
    try {
      final client = Supabase.instance.client;

      final catRes = await client.from('yoga_categories').select();
      _yogaCategories = (catRes as List).map((e) => YogaCategory.fromJson(e)).toList();

      final dailyRes = await client.from('yoga_daily_plans').select().order('target_date', ascending: false);
      _yogaDailyPlans = (dailyRes as List).map((e) => YogaDailyPlan.fromJson(e)).toList();

      final weeklyRes = await client.from('yoga_weekly_challenges').select().order('week_number').order('day_number');
      _yogaWeeklyChallenges = (weeklyRes as List).map((e) => YogaWeeklyChallenge.fromJson(e)).toList();

      final pregRes = await client.from('pregnancy_yoga_weeks').select().order('week_number');
      _pregnancyYogaWeeks = (pregRes as List).map((e) => PregnancyYogaWeek.fromJson(e)).toList();

      final historyRes = await client
          .from('yoga_history')
          .select()
          .eq('user_id', userId)
          .order('completed_at', ascending: false);
      _yogaHistory = (historyRes as List).map((e) => YogaHistoryRecord.fromJson(e)).toList();

      final savedRes = await client
          .from('yoga_saved_sessions')
          .select()
          .eq('user_id', userId)
          .order('saved_at', ascending: false);
      _yogaSavedSessions = (savedRes as List).map((e) => YogaSavedSession.fromJson(e)).toList();

      notifyListeners();
    } catch (e) {
      debugPrint('YogaState.fetchYogaExpandedData: $e');
    }
  }

  // ── Mutations ─────────────────────────────────────────────────────────────

  Future<void> logYogaSession(YogaHistoryRecord record, String userId) async {
    _yogaHistory.insert(0, record);
    notifyListeners();
    try {
      await Supabase.instance.client.from('yoga_history').upsert({
        'id': record.id,
        'user_id': userId,
        'session_id': record.sessionId,
        'duration_minutes': record.durationMinutes,
        'calories_burned': record.caloriesBurned,
        'completed_at': record.completedAt.toIso8601String(),
        'xp_earned': record.xpEarned,
      });
    } catch (e) {
      debugPrint('YogaState.logYogaSession: $e');
    }
  }

  Future<void> saveYogaSession(YogaSavedSession session, String userId) async {
    if (_yogaSavedSessions.any((s) => s.sessionId == session.sessionId)) return;
    _yogaSavedSessions.insert(0, session);
    notifyListeners();
    try {
      await Supabase.instance.client.from('yoga_saved_sessions').upsert({
        'user_id': userId,
        'session_id': session.sessionId,
        'saved_at': session.savedAt.toIso8601String(),
      });
    } catch (e) {
      debugPrint('YogaState.saveYogaSession: $e');
    }
  }

  Future<void> unsaveYogaSession(String sessionId, String userId) async {
    _yogaSavedSessions.removeWhere((s) => s.sessionId == sessionId);
    notifyListeners();
    try {
      await Supabase.instance.client
          .from('yoga_saved_sessions')
          .delete()
          .eq('user_id', userId)
          .eq('session_id', sessionId);
    } catch (e) {
      debugPrint('YogaState.unsaveYogaSession: $e');
    }
  }

  bool isSessionSaved(String sessionId) =>
      _yogaSavedSessions.any((s) => s.sessionId == sessionId);

  // ── Serialisation (for BloomState save/load) ─────────────────────────────

  Map<String, dynamic> toJson() => {
    'yogaHistory': _yogaHistory.map((r) => {
      'id': r.id,
      'user_id': r.userId,
      'session_id': r.sessionId,
      'completed_at': r.completedAt.toIso8601String(),
      'duration_minutes': r.durationMinutes,
      'calories_burned': r.caloriesBurned,
      'xp_earned': r.xpEarned,
    }).toList(),
    'yogaSavedSessions': _yogaSavedSessions.map((s) => {
      'user_id': s.userId,
      'session_id': s.sessionId,
      'saved_at': s.savedAt.toIso8601String(),
    }).toList(),
  };

  void fromJson(Map<String, dynamic> json) {
    if (json['yogaHistory'] != null) {
      _yogaHistory = (json['yogaHistory'] as List)
          .map((e) => YogaHistoryRecord.fromJson(e))
          .toList();
    }
    if (json['yogaSavedSessions'] != null) {
      _yogaSavedSessions = (json['yogaSavedSessions'] as List)
          .map((e) => YogaSavedSession.fromJson(e))
          .toList();
    }
    notifyListeners();
  }

  void clear() {
    _yogaHistory.clear();
    _yogaSavedSessions.clear();
    notifyListeners();
  }

  // ── Sync bridge (called by BloomState after Supabase fetch) ──────────────
  void syncFromBloomState({
    List<Exercise>? exercises,
    List<YogaCategory>? categories,
    List<YogaDailyPlan>? dailyPlans,
    List<YogaWeeklyChallenge>? weeklyChallenges,
    List<PregnancyYogaWeek>? pregnancyWeeks,
    List<YogaHistoryRecord>? history,
    List<YogaSavedSession>? savedSessions,
  }) {
    if (exercises != null) _exercises = exercises;
    if (categories != null) _yogaCategories = categories;
    if (dailyPlans != null) _yogaDailyPlans = dailyPlans;
    if (weeklyChallenges != null) _yogaWeeklyChallenges = weeklyChallenges;
    if (pregnancyWeeks != null) _pregnancyYogaWeeks = pregnancyWeeks;
    if (history != null) _yogaHistory = history;
    if (savedSessions != null) _yogaSavedSessions = savedSessions;
    notifyListeners();
  }

  }
