import 'package:flutter/material.dart';

class YogaCategory {
  final String id;
  final String title;
  final String description;
  final String illustration;
  final String benefits;
  final int workoutCount;
  final String durationRange;

  const YogaCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.illustration,
    required this.benefits,
    this.workoutCount = 0,
    this.durationRange = '',
  });

  factory YogaCategory.fromJson(Map<String, dynamic> json) {
    return YogaCategory(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      illustration: json['illustration'] as String? ?? '',
      benefits: json['benefits'] as String? ?? '',
    );
  }
}

// ── YogaWorkout (mock / UI wrapper used by existing screens) ─────────────
class YogaWorkout {
  final String id;
  final String title;
  final int durationMinutes;
  final String difficulty;
  final int calories;
  final String equipment;
  final String illustration;
  final String? categoryId;
  final String? phase;
  final int? pregnancyWeek;
  final bool isDailyChallenge;
  final List<YogaExercise> exercises;

  const YogaWorkout({
    required this.id,
    required this.title,
    required this.durationMinutes,
    required this.difficulty,
    required this.calories,
    required this.equipment,
    required this.illustration,
    this.categoryId,
    this.phase,
    this.pregnancyWeek,
    this.isDailyChallenge = false,
    this.exercises = const [],
  });
}

// ── PregnancyWeekData (mock data used by pregnancy screens) ─────────────
class PregnancyWeekData {
  final int week;
  final String title;
  final String babyDevelopment;
  final String motherTips;
  final String safetyNotice;
  final String illustration;

  const PregnancyWeekData({
    required this.week,
    required this.title,
    required this.babyDevelopment,
    required this.motherTips,
    required this.safetyNotice,
    required this.illustration,
  });
}

class PregnancyYogaWeek {
  final int weekNumber;
  int get week => weekNumber;
  final String title;
  final String babyDevelopment;
  final String motherTips;
  final String safetyNotice;
  final String illustration;
  final String? sessionId;

  const PregnancyYogaWeek({
    required this.weekNumber,
    required this.title,
    required this.babyDevelopment,
    required this.motherTips,
    required this.safetyNotice,
    required this.illustration,
    this.sessionId,
  });

  factory PregnancyYogaWeek.fromJson(Map<String, dynamic> json) {
    return PregnancyYogaWeek(
      weekNumber: json['week_number'] as int? ?? 1,
      title: json['title'] as String? ?? '',
      babyDevelopment: json['baby_development'] as String? ?? '',
      motherTips: json['mother_tips'] as String? ?? '',
      safetyNotice: json['safety_notice'] as String? ?? '',
      illustration: json['illustration'] as String? ?? '',
      sessionId: json['session_id'] as String?,
    );
  }
}

class YogaDailyPlan {
  final String id;
  final DateTime targetDate;
  final String sessionId;

  const YogaDailyPlan({
    required this.id,
    required this.targetDate,
    required this.sessionId,
  });

  factory YogaDailyPlan.fromJson(Map<String, dynamic> json) {
    return YogaDailyPlan(
      id: json['id'] as String? ?? '',
      targetDate: json['target_date'] != null ? DateTime.parse(json['target_date']) : DateTime.now(),
      sessionId: json['session_id'] as String? ?? '',
    );
  }
}

class YogaWeeklyChallenge {
  final String id;
  final int weekNumber;
  final int dayNumber;
  final String dayName;
  final String title;
  final String? sessionId;
  final int durationMinutes;
  final int calories;
  final int xp;
  final String imageUrl;
  final String description;
  final String? exerciseId;
  final String badgeLabel;
  final String difficulty;

  const YogaWeeklyChallenge({
    required this.id,
    required this.weekNumber,
    required this.dayNumber,
    required this.dayName,
    required this.title,
    this.sessionId,
    required this.durationMinutes,
    required this.calories,
    required this.xp,
    this.imageUrl = '',
    this.description = '',
    this.exerciseId,
    this.badgeLabel = '',
    this.difficulty = 'Beginner',
  });

  factory YogaWeeklyChallenge.fromJson(Map<String, dynamic> json) {
    final dayNum = json['day_number'] as int? ?? 1;
    final fallbackImages = [
      'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=600&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1599901860904-17e6ed7083a0?q=80&w=600&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=600&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1506629082955-511b1aa562c8?q=80&w=600&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1575052814086-f385e2e2ad1b?q=80&w=600&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1552196563-5523098319f3?q=80&w=600&auto=format&fit=crop',
    ];
    final defaultImg = fallbackImages[(dayNum - 1) % fallbackImages.length];

    return YogaWeeklyChallenge(
      id: json['id'] as String? ?? '',
      weekNumber: json['week_number'] as int? ?? 1,
      dayNumber: dayNum,
      dayName: json['day_name'] as String? ?? 'Day $dayNum',
      title: json['title'] as String? ?? 'Daily Yoga Flow',
      sessionId: json['session_id'] as String?,
      durationMinutes: json['duration_minutes'] as int? ?? 15,
      calories: json['calories'] as int? ?? 50,
      xp: json['xp'] as int? ?? 50,
      imageUrl: (json['image_url'] as String?)?.isNotEmpty == true
          ? json['image_url'] as String
          : defaultImg,
      description: json['description'] as String? ?? 'Revitalizing mind & body movement session',
      exerciseId: json['exercise_id'] as String? ?? json['session_id'] as String?,
      badgeLabel: json['badge_label'] as String? ?? 'Day $dayNum',
      difficulty: json['difficulty'] as String? ?? 'Beginner',
    );
  }
}

class YogaHistoryRecord {
  final String id;
  final String userId;
  final String sessionId;
  final DateTime completedAt;
  final int durationMinutes;
  final int caloriesBurned;
  final int xpEarned;

  const YogaHistoryRecord({
    required this.id,
    required this.userId,
    required this.sessionId,
    required this.completedAt,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.xpEarned,
  });

  factory YogaHistoryRecord.fromJson(Map<String, dynamic> json) {
    return YogaHistoryRecord(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      sessionId: json['session_id'] as String? ?? '',
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at']) : DateTime.now(),
      durationMinutes: json['duration_minutes'] as int? ?? 0,
      caloriesBurned: json['calories_burned'] as int? ?? 0,
      xpEarned: json['xp_earned'] as int? ?? 0,
    );
  }
}

class YogaSavedSession {
  final String userId;
  final String sessionId;
  final DateTime savedAt;

  const YogaSavedSession({
    required this.userId,
    required this.sessionId,
    required this.savedAt,
  });

  factory YogaSavedSession.fromJson(Map<String, dynamic> json) {
    return YogaSavedSession(
      userId: json['user_id'] as String? ?? '',
      sessionId: json['session_id'] as String? ?? '',
      savedAt: json['saved_at'] != null ? DateTime.parse(json['saved_at']) : DateTime.now(),
    );
  }
}

class YogaExercise {
  final String id;
  final String title;
  final int durationSeconds; 
  final String instructions;
  final String illustration;
  final int reps;

  const YogaExercise({
    required this.id,
    required this.title,
    required this.durationSeconds,
    required this.instructions,
    required this.illustration,
    this.reps = 0,
  });
}

// ─────────────────────────────────────────────────────────────────
// YOGA V2 MODELS
// ─────────────────────────────────────────────────────────────────

class YogaPose {
  final String id;
  final String name;
  final String sanskrit;
  final String emoji;
  final String? imageUrl;
  final String difficulty;
  final int durationSeconds;
  final String category;
  final List<String> bodyFocus;
  final List<String> bestPhase;
  final List<String> benefits;
  final List<String> avoidIf;
  final List<String> steps;
  final String breathing;
  final String tips;
  final String modification;
  final bool isPregnancySafe;
  final bool isPeriodSafe;

  const YogaPose({
    required this.id,
    required this.name,
    required this.sanskrit,
    required this.emoji,
    this.imageUrl,
    required this.difficulty,
    required this.durationSeconds,
    required this.category,
    required this.bodyFocus,
    required this.bestPhase,
    required this.benefits,
    required this.avoidIf,
    required this.steps,
    required this.breathing,
    required this.tips,
    required this.modification,
    required this.isPregnancySafe,
    required this.isPeriodSafe,
  });

  factory YogaPose.fromJson(Map<String, dynamic> json) {
    List<String> _parseList(dynamic value) {
      if (value == null) return [];
      if (value is List) return value.map((e) => e.toString()).toList();
      return [];
    }
    return YogaPose(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      sanskrit: json['sanskrit'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '🧘',
      imageUrl: json['image_url'] as String?,
      difficulty: json['difficulty'] as String? ?? 'Beginner',
      durationSeconds: json['duration_seconds'] as int? ?? 60,
      category: json['category'] as String? ?? '',
      bodyFocus: _parseList(json['body_focus']),
      bestPhase: _parseList(json['best_phase']),
      benefits: _parseList(json['benefits']),
      avoidIf: _parseList(json['avoid_if']),
      steps: _parseList(json['steps']),
      breathing: json['breathing'] as String? ?? '',
      tips: json['tips'] as String? ?? '',
      modification: json['modification'] as String? ?? '',
      isPregnancySafe: json['is_pregnancy_safe'] as bool? ?? false,
      isPeriodSafe: json['is_period_safe'] as bool? ?? true,
    );
  }
}

class RoutinePose {
  final String poseId;
  final int sortOrder;
  final int durationSeconds;
  YogaPose? pose; // populated after join

  RoutinePose({
    required this.poseId,
    required this.sortOrder,
    required this.durationSeconds,
    this.pose,
  });

  factory RoutinePose.fromJson(Map<String, dynamic> json) {
    return RoutinePose(
      poseId: json['pose_id'] as String? ?? '',
      sortOrder: json['sort_order'] as int? ?? 0,
      durationSeconds: json['duration_seconds'] as int? ?? 60,
    );
  }
}

class YogaRoutine {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final String? imageUrl;
  final int durationMinutes;
  final String difficulty;
  final List<String> bestPhase;
  final String goal;
  final String category;
  final bool isPregnancySafe;
  final bool isPeriodSafe;
  final bool isFeatured;
  List<RoutinePose> poses; // populated from yoga_routine_poses

  YogaRoutine({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    this.imageUrl,
    required this.durationMinutes,
    required this.difficulty,
    required this.bestPhase,
    required this.goal,
    required this.category,
    required this.isPregnancySafe,
    required this.isPeriodSafe,
    required this.isFeatured,
    this.poses = const [],
  });

  factory YogaRoutine.fromJson(Map<String, dynamic> json) {
    List<String> _parseList(dynamic value) {
      if (value == null) return [];
      if (value is List) return value.map((e) => e.toString()).toList();
      return [];
    }
    return YogaRoutine(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '🌿',
      imageUrl: json['image_url'] as String?,
      durationMinutes: json['duration_minutes'] as int? ?? 10,
      difficulty: json['difficulty'] as String? ?? 'Beginner',
      bestPhase: _parseList(json['best_phase']),
      goal: json['goal'] as String? ?? '',
      category: json['category'] as String? ?? '',
      isPregnancySafe: json['is_pregnancy_safe'] as bool? ?? false,
      isPeriodSafe: json['is_period_safe'] as bool? ?? true,
      isFeatured: json['is_featured'] as bool? ?? false,
    );
  }
}

class YogaGoal {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final String category;

  const YogaGoal({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    required this.category,
  });

  factory YogaGoal.fromJson(Map<String, dynamic> json) {
    return YogaGoal(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '🎯',
      category: json['category'] as String? ?? 'wellness',
    );
  }
}

class YogaSymptom {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final List<String> recommendedPoseIds;
  final List<String> cyclePhases;

  const YogaSymptom({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    required this.recommendedPoseIds,
    required this.cyclePhases,
  });

  factory YogaSymptom.fromJson(Map<String, dynamic> json) {
    List<String> _parseList(dynamic value) {
      if (value == null) return [];
      if (value is List) return value.map((e) => e.toString()).toList();
      return [];
    }
    return YogaSymptom(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '💊',
      recommendedPoseIds: _parseList(json['recommended_pose_ids']),
      cyclePhases: _parseList(json['cycle_phases']),
    );
  }
}

class YogaPhaseCollection {
  final String id;
  final String phaseName;
  final String title;
  final String subtitle;
  final String description;
  final String emoji;
  final String colorHex;
  final List<String> goals;
  final List<String> recommendedPoseIds;
  final List<String> routineIds;

  const YogaPhaseCollection({
    required this.id,
    required this.phaseName,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.emoji,
    required this.colorHex,
    required this.goals,
    required this.recommendedPoseIds,
    required this.routineIds,
  });

  factory YogaPhaseCollection.fromJson(Map<String, dynamic> json) {
    List<String> _parseList(dynamic value) {
      if (value == null) return [];
      if (value is List) return value.map((e) => e.toString()).toList();
      return [];
    }
    return YogaPhaseCollection(
      id: json['id'] as String? ?? '',
      phaseName: json['phase_name'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      description: json['description'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '🌙',
      colorHex: json['color_hex'] as String? ?? '#FF6B6B',
      goals: _parseList(json['goals']),
      recommendedPoseIds: _parseList(json['recommended_pose_ids']),
      routineIds: _parseList(json['routine_ids']),
    );
  }

  Color get color {
    try {
      final hex = colorHex.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return const Color(0xFFFF6B6B);
    }
  }
}

class YogaFeaturedCollection {
  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final String? imageUrl;
  final String colorHex;
  final List<String> routineIds;
  final List<String> poseIds;
  final int sortOrder;

  const YogaFeaturedCollection({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    this.imageUrl,
    required this.colorHex,
    required this.routineIds,
    required this.poseIds,
    required this.sortOrder,
  });

  factory YogaFeaturedCollection.fromJson(Map<String, dynamic> json) {
    List<String> _parseList(dynamic value) {
      if (value == null) return [];
      if (value is List) return value.map((e) => e.toString()).toList();
      return [];
    }
    return YogaFeaturedCollection(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '⭐',
      imageUrl: json['image_url'] as String?,
      colorHex: json['color_hex'] as String? ?? '#9D88E3',
      routineIds: _parseList(json['routine_ids']),
      poseIds: _parseList(json['pose_ids']),
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }

  Color get color {
    try {
      final hex = colorHex.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return const Color(0xFF9D88E3);
    }
  }
}
