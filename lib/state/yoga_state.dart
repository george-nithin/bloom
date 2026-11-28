import 'package:flutter/foundation.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/exercise_model.dart';
import '../models/yoga_models.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'safe_change_notifier.dart';

/// Manages all yoga and exercise related state.
/// Extracted from [BloomState] to enable selective rebuilds.
class YogaState extends ChangeNotifier with SafeChangeNotifier {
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
    await Future.wait([_loadLocalExercises(), fetchYogaExpandedData(userId)]);
  }

  Future<void> _loadLocalExercises() async {
    try {
      // Load seed exercises once — reused for enrichment AND offline fallback (no double parsing)
      Map<String, Exercise> seedMap = {};
      List<Exercise> seedList = [];
      try {
        final String jsonStr = await rootBundle.loadString(
          'assets/data/exercises.json',
        );
        final Map<String, dynamic> data = jsonDecode(jsonStr);
        final List<dynamic> list = data['exercises'] as List<dynamic>;
        for (final item in list) {
          final ex = Exercise.fromJson(item as Map<String, dynamic>);
          seedList.add(ex);
          seedMap[ex.id.toLowerCase()] = ex;
          seedMap[ex.name.toLowerCase()] = ex;
          final clean = ex.name.split(' — ')[0].trim().toLowerCase();
          seedMap[clean] = ex;
          final norm = clean.replaceAll('-', ' ').replaceAll('_', ' ');
          seedMap[norm] = ex;
        }
      } catch (e) {
        debugPrint('Could not pre-load exercises seed JSON: $e');
      }

      // 1. Try to fetch from Supabase first
      try {
        final res = await Supabase.instance.client.from('exercises').select();
        if ((res as List).isNotEmpty) {
          // Map Supabase SQL format back to local JSON Exercise format for the UI
          _exercises = res.map((e) {
            final id = (e['slug'] ?? e['id'] ?? '').toString();
            final name = (e['name'] ?? '').toString();
            final cleanName = name.split(' — ')[0].trim().toLowerCase();
            final normName = cleanName
                .replaceAll('-', ' ')
                .replaceAll('_', ' ');
            final seed =
                seedMap[id.toLowerCase()] ??
                seedMap[name.toLowerCase()] ??
                seedMap[cleanName] ??
                seedMap[normName];

            final parsedTags =
                (e['women_wellness_tags'] as List<dynamic>? ?? [])
                    .map((t) => t.toString())
                    .toList();
            final tags = parsedTags.isNotEmpty
                ? parsedTags
                : (seed?.womenWellnessTags ??
                      _defaultTags(
                        name,
                        e['exercise_type'] ?? 'Yoga',
                        e['intensity'] ?? 'Low',
                      ));

            final rawMenstrual = e['menstrual_cycle'];
            final menstrual = (rawMenstrual is Map && rawMenstrual.isNotEmpty)
                ? Exercise.fromJson({
                    'menstrual_cycle': rawMenstrual,
                  }).menstrualCycle
                : (seed?.menstrualCycle.isNotEmpty == true
                      ? seed!.menstrualCycle
                      : _defaultMenstrualCycle(name, e['intensity'] ?? 'Low'));

            final rawPregnancy = e['pregnancy'];
            final pregnancy = (rawPregnancy is Map && rawPregnancy.isNotEmpty)
                ? Exercise.fromJson({'pregnancy': rawPregnancy}).pregnancy
                : (seed?.pregnancy.isNotEmpty == true
                      ? seed!.pregnancy
                      : _defaultPregnancy(e['exercise_type'] ?? 'Yoga', name));

            final img =
                (e['image_url'] != null && e['image_url'].toString().isNotEmpty)
                ? e['image_url'].toString()
                : (seed?.imageUrl.isNotEmpty == true ? seed!.imageUrl : '');
            final thumb =
                (e['thumbnail_url'] != null &&
                    e['thumbnail_url'].toString().isNotEmpty)
                ? e['thumbnail_url'].toString()
                : (seed?.thumbnailUrl.isNotEmpty == true
                      ? seed!.thumbnailUrl
                      : img);

            return Exercise(
              id: id,
              name: name,
              category: e['exercise_type'] ?? 'Yoga',
              subcategory: e['morning_exercise'] == true
                  ? 'Morning'
                  : (e['evening_exercise'] == true ? 'Evening' : ''),
              difficulty: e['difficulty'] ?? 'Beginner',
              durationOptionsSeconds: [e['duration_seconds'] ?? 600],
              equipment: ((e['equipment'] as String?) ?? '')
                  .split(',')
                  .map((s) => s.trim())
                  .toList(),
              equipmentRequired:
                  e['equipment'] != null &&
                  e['equipment'].toString().toLowerCase() != 'none' &&
                  e['equipment'].toString().trim().isNotEmpty,
              bodyArea: ((e['target_area'] as String?) ?? '')
                  .split(',')
                  .map((s) => s.trim())
                  .toList(),
              goal: seed?.goal ?? [],
              intensity: e['intensity'] ?? 'Low',
              workoutType: e['exercise_type'] ?? 'Flow',
              location: seed?.location ?? [],
              impact: 'Low',
              muscleGroups: (e['muscle_groups'] as List<dynamic>? ?? [])
                  .map((m) => m.toString())
                  .toList(),
              primaryMuscles: seed?.primaryMuscles ?? [],
              secondaryMuscles: seed?.secondaryMuscles ?? [],
              movementType: 'Dynamic',
              instructions: e['instructions'] ?? seed?.instructions ?? '',
              benefits: e['benefits'] ?? seed?.benefits ?? '',
              estimatedCaloriesPerMinute: 4,
              precautions: e['contraindications'] ?? '',
              contraindications: e['contraindications'] ?? '',
              beginnerFriendly: e['suitable_for_beginner'] == true,
              womenWellnessTags: tags,
              ageGroups: seed?.ageGroups ?? [],
              menstrualCycle: menstrual,
              pregnancy: pregnancy,
              postpartum: seed?.postpartum ?? {},
              menopause: seed?.menopause ?? {},
              videoUrl: seed?.videoUrl ?? '',
              imageUrl: img,
              thumbnailUrl: thumb,
              searchKeywords: seed?.searchKeywords ?? [],
              cyclePersonalizationNote: seed?.cyclePersonalizationNote ?? '',
              pregnancySafetyNote: seed?.pregnancySafetyNote ?? '',
              postpartumSafetyNote: seed?.postpartumSafetyNote ?? '',
            );
          }).toList();

          notifyListeners();
          return;
        }
      } catch (e) {
        debugPrint(
          'Supabase fetch exercises failed, falling back to local JSON: $e',
        );
      }

      // 2. Fallback to already-parsed local JSON if Supabase is empty or errors
      if (seedList.isNotEmpty) {
        _exercises = seedList;
        notifyListeners();
        return;
      }
      throw StateError('No local seed exercises available');
    } catch (_) {
      // Fallback mock exercises if asset or Supabase fails
      _exercises = [
        Exercise(
          id: 'mock_1',
          name: 'Morning Flow',
          category: 'Yoga',
          subcategory: 'Morning',
          difficulty: 'Beginner',
          durationOptionsSeconds: [900],
          equipment: [],
          equipmentRequired: false,
          bodyArea: [],
          goal: ['Energy'],
          intensity: 'Low',
          workoutType: 'Flow',
          location: ['Home'],
          impact: 'Low',
          muscleGroups: [],
          primaryMuscles: [],
          secondaryMuscles: [],
          movementType: 'Dynamic',
          instructions:
              'A quick full body routine to energize your body and boost your mood.',
          benefits: '',
          estimatedCaloriesPerMinute: 3,
          precautions: '',
          contraindications: '',
          beginnerFriendly: true,
          womenWellnessTags: [],
          ageGroups: [],
          menstrualCycle: {},
          pregnancy: {},
          postpartum: {},
          menopause: {},
          videoUrl: '',
          imageUrl:
              'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop',
          thumbnailUrl:
              'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop',
          searchKeywords: [],
          cyclePersonalizationNote: '',
          pregnancySafetyNote: '',
          postpartumSafetyNote: '',
        ),
      ];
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

  Future<void> fetchYogaExpandedData(String? userId) async {
    try {
      final client = Supabase.instance.client;

      final results = await Future.wait<dynamic>([
        client.from('yoga_categories').select(),
        client
            .from('yoga_daily_plans')
            .select()
            .order('target_date', ascending: false),
        client
            .from('yoga_weekly_challenges')
            .select()
            .order('week_number')
            .order('day_number'),
        client.from('pregnancy_yoga_weeks').select().order('week_number'),
        if (userId != null)
          client
              .from('yoga_history')
              .select()
              .eq('user_id', userId)
              .order('completed_at', ascending: false),
        if (userId != null)
          client
              .from('yoga_saved_sessions')
              .select()
              .eq('user_id', userId)
              .order('saved_at', ascending: false),
      ]);

      _yogaCategories = (results[0] as List)
          .map((e) => YogaCategory.fromJson(e))
          .toList();
      _yogaDailyPlans = (results[1] as List)
          .map((e) => YogaDailyPlan.fromJson(e))
          .toList();
      _yogaWeeklyChallenges = (results[2] as List)
          .map((e) => YogaWeeklyChallenge.fromJson(e))
          .toList();
      _pregnancyYogaWeeks = (results[3] as List)
          .map((e) => PregnancyYogaWeek.fromJson(e))
          .toList();

      if (userId != null && results.length >= 6) {
        _yogaHistory = (results[4] as List)
            .map((e) => YogaHistoryRecord.fromJson(e))
            .toList();
        _yogaSavedSessions = (results[5] as List)
            .map((e) => YogaSavedSession.fromJson(e))
            .toList();
      }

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
    'yogaHistory': _yogaHistory
        .map(
          (r) => {
            'id': r.id,
            'user_id': r.userId,
            'session_id': r.sessionId,
            'completed_at': r.completedAt.toIso8601String(),
            'duration_minutes': r.durationMinutes,
            'calories_burned': r.caloriesBurned,
            'xp_earned': r.xpEarned,
          },
        )
        .toList(),
    'yogaSavedSessions': _yogaSavedSessions
        .map(
          (s) => {
            'user_id': s.userId,
            'session_id': s.sessionId,
            'saved_at': s.savedAt.toIso8601String(),
          },
        )
        .toList(),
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

  List<String> _defaultTags(String name, String type, String intensity) {
    final lower = name.toLowerCase();
    final tags = <String>[];
    if (lower.contains('yin') ||
        lower.contains('restorative') ||
        lower.contains('stretch') ||
        lower.contains('child') ||
        intensity.toLowerCase() == 'low') {
      tags.addAll(['period_relief', 'cramp_relief', 'menstrual', 'gentle']);
    }
    if (lower.contains('core') ||
        lower.contains('strength') ||
        lower.contains('flow') ||
        lower.contains('vinyasa')) {
      tags.addAll(['energy_boost', 'follicular', 'ovulation']);
    }
    if (lower.contains('prenatal') ||
        lower.contains('pregnancy') ||
        type.toLowerCase() == 'yoga') {
      tags.addAll(['pregnancy_safe', 'prenatal']);
    }
    return tags;
  }

  Map<String, WellnessModification> _defaultMenstrualCycle(
    String name,
    String intensity,
  ) {
    final lower = name.toLowerCase();
    final isLow =
        intensity.toLowerCase() == 'low' ||
        lower.contains('gentle') ||
        lower.contains('yin') ||
        lower.contains('restorative') ||
        lower.contains('stretch');
    final isHigh =
        intensity.toLowerCase() == 'high' ||
        lower.contains('hiit') ||
        lower.contains('power');

    return {
      'menstruation': WellnessModification(
        status: isLow ? 'recommended' : (isHigh ? 'avoid' : 'modify'),
        modification: isLow
            ? 'Gentle restorative movements'
            : 'Reduce intensity and skip inversions',
      ),
      'period': WellnessModification(
        status: isLow ? 'recommended' : (isHigh ? 'avoid' : 'modify'),
        modification: isLow
            ? 'Gentle restorative movements'
            : 'Reduce intensity',
      ),
      'follicular': const WellnessModification(
        status: 'recommended',
        modification: 'Build strength and energy',
      ),
      'ovulation': const WellnessModification(
        status: 'recommended',
        modification: 'Peak energy phase',
      ),
      'luteal': WellnessModification(
        status: isHigh ? 'modify' : 'recommended',
        modification: isHigh ? 'Reduce intensity 20%' : 'Focus on grounding',
      ),
    };
  }

  Map<String, WellnessModification> _defaultPregnancy(
    String type,
    String name,
  ) {
    final lower = name.toLowerCase();
    final isSafe =
        type.toLowerCase() == 'yoga' ||
        lower.contains('prenatal') ||
        lower.contains('gentle') ||
        lower.contains('stretch') ||
        lower.contains('relax');
    final isAvoid =
        lower.contains('hiit') ||
        lower.contains('jump') ||
        lower.contains('heavy') ||
        lower.contains('intense');

    final status = isAvoid ? 'avoid' : (isSafe ? 'recommended' : 'modify');
    return {
      'trimester_1': WellnessModification(
        status: status,
        modification: 'Listen to body, stay hydrated',
      ),
      'trimester_2': WellnessModification(
        status: status,
        modification: 'Avoid lying flat on back',
      ),
      'trimester_3': WellnessModification(
        status: isAvoid ? 'avoid' : 'modify',
        modification: 'Use props and support',
      ),
      'first': WellnessModification(
        status: status,
        modification: 'Listen to body',
      ),
      'second': WellnessModification(
        status: status,
        modification: 'Avoid supine position',
      ),
      'third': WellnessModification(
        status: isAvoid ? 'avoid' : 'modify',
        modification: 'Use chair or wall for balance',
      ),
    };
  }
}
