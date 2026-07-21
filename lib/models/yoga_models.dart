class YogaCategory {
  final String id;
  final String title;
  final String description;
  final String illustration;
  final String benefits;

  const YogaCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.illustration,
    required this.benefits,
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

class PregnancyYogaWeek {
  final int weekNumber;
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
  });

  factory YogaWeeklyChallenge.fromJson(Map<String, dynamic> json) {
    return YogaWeeklyChallenge(
      id: json['id'] as String? ?? '',
      weekNumber: json['week_number'] as int? ?? 1,
      dayNumber: json['day_number'] as int? ?? 1,
      dayName: json['day_name'] as String? ?? '',
      title: json['title'] as String? ?? '',
      sessionId: json['session_id'] as String?,
      durationMinutes: json['duration_minutes'] as int? ?? 15,
      calories: json['calories'] as int? ?? 50,
      xp: json['xp'] as int? ?? 50,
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
