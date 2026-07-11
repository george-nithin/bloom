class YogaExercise {
  final String id;
  final String title;
  final int durationSeconds; // or reps if we interpret it that way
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

class YogaWorkout {
  final String id;
  final String title;
  final int durationMinutes;
  final String difficulty;
  final int calories;
  final String equipment;
  final String illustration;
  final List<YogaExercise> exercises;
  final String? categoryId; // Optional category mapping
  final String? phase; // Menstrual, Follicular, Ovulation, Luteal
  final int? pregnancyWeek; // 1-40
  final bool isDailyChallenge;

  const YogaWorkout({
    required this.id,
    required this.title,
    required this.durationMinutes,
    required this.difficulty,
    required this.calories,
    required this.equipment,
    required this.illustration,
    required this.exercises,
    this.categoryId,
    this.phase,
    this.pregnancyWeek,
    this.isDailyChallenge = false,
  });
}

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
    required this.workoutCount,
    required this.durationRange,
  });
}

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
