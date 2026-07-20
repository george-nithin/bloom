import '../models/yoga_models.dart';

class WeeklyChallengeDay {
  final String dayName;
  final String title;
  final bool isCompleted;
  final int durationMinutes;
  final int calories;
  final int xp;

  const WeeklyChallengeDay({
    required this.dayName,
    required this.title,
    required this.isCompleted,
    required this.durationMinutes,
    required this.calories,
    required this.xp,
  });
}

class WeeklyChallenge {
  final int weekNumber;
  final List<WeeklyChallengeDay> days;
  final double completionPercentage;

  const WeeklyChallenge({
    required this.weekNumber,
    required this.days,
    required this.completionPercentage,
  });

  int get daysCompleted => days.where((d) => d.isCompleted).length;
  int get totalMinutes => days.fold(0, (sum, d) => sum + d.durationMinutes);
  int get totalCalories => days.fold(0, (sum, d) => sum + d.calories);
  int get totalXp => days.fold(0, (sum, d) => sum + d.xp);
}
class MockYogaData {
  static const WeeklyChallenge mockWeeklyChallenge = WeeklyChallenge(
    weekNumber: 42,
    completionPercentage: 0.42,
    days: [
      WeeklyChallengeDay(dayName: 'Monday', title: 'Morning Stretch', isCompleted: true, durationMinutes: 15, calories: 50, xp: 50),
      WeeklyChallengeDay(dayName: 'Tuesday', title: 'Hip Opening', isCompleted: true, durationMinutes: 20, calories: 75, xp: 60),
      WeeklyChallengeDay(dayName: 'Wednesday', title: 'Core Balance', isCompleted: true, durationMinutes: 25, calories: 100, xp: 80),
      WeeklyChallengeDay(dayName: 'Thursday', title: 'Breathing Exercise', isCompleted: false, durationMinutes: 10, calories: 30, xp: 40),
      WeeklyChallengeDay(dayName: 'Friday', title: 'Evening Relaxation', isCompleted: false, durationMinutes: 20, calories: 60, xp: 70),
      WeeklyChallengeDay(dayName: 'Saturday', title: 'Power Vinyasa', isCompleted: false, durationMinutes: 45, calories: 250, xp: 150),
      WeeklyChallengeDay(dayName: 'Sunday', title: 'Recovery Yoga', isCompleted: false, durationMinutes: 30, calories: 120, xp: 100),
    ],
  );

  // Mock Analytics Data
  static const int totalYogaMinutes = 190;
  
  static Set<DateTime> get mockCompletedDates {
    final now = DateTime.now();
    final dates = <DateTime>{};
    // Add some random dates in the last 3 months
    for (int i = 0; i < 90; i++) {
      if (i % 3 == 0 || i % 7 == 0) { // arbitrary logic to generate dots
        dates.add(now.subtract(Duration(days: i)));
      }
    }
    // ensure today is not always done just for variation, or add it specifically
    return dates;
  }

  static const List<YogaCategory> categories = [
    YogaCategory(
      id: 'cat_morning',
      title: 'Morning Yoga',
      description: 'Start your day with energy and focus.',
      illustration: '🌅',
      benefits: 'Boosts energy, improves flexibility, and centers the mind.',
      workoutCount: 5,
      durationRange: '10-20 min',
    ),
    YogaCategory(
      id: 'cat_flexibility',
      title: 'Flexibility',
      description: 'Deep stretches to improve range of motion.',
      illustration: '🤸‍♀️',
      benefits: 'Reduces injury risk, relieves muscle tension.',
      workoutCount: 8,
      durationRange: '15-30 min',
    ),
    YogaCategory(
      id: 'cat_stress',
      title: 'Stress Relief',
      description: 'Calming sequences to lower cortisol.',
      illustration: '🧘‍♀️',
      benefits: 'Promotes relaxation, improves sleep.',
      workoutCount: 6,
      durationRange: '15-40 min',
    ),
  ];

  static const List<PregnancyWeekData> pregnancyWeeks = [
    PregnancyWeekData(
      week: 12,
      title: 'Week 12: End of First Trimester',
      babyDevelopment: 'Your baby is fully formed! Fingers and toes are distinct.',
      motherTips: 'Morning sickness might start fading. Keep up gentle movements.',
      safetyNotice: 'Avoid deep twists and core-intensive poses.',
      illustration: '👶',
    ),
    PregnancyWeekData(
      week: 20,
      title: 'Week 20: Halfway There',
      babyDevelopment: 'Your baby can hear your heartbeat and voice.',
      motherTips: 'You might start feeling the baby move (quickening).',
      safetyNotice: 'Do not lie flat on your back (supine position) for long periods.',
      illustration: '🤰',
    ),
  ];

  static const List<YogaExercise> _basicExercises = [
    YogaExercise(
      id: 'ex1',
      title: 'Child\'s Pose',
      durationSeconds: 60,
      instructions: 'Kneel on the floor, toes together, knees wide. Exhale and lay your torso down between your thighs.',
      illustration: '🧘',
    ),
    YogaExercise(
      id: 'ex2',
      title: 'Cat-Cow Stretch',
      durationSeconds: 60,
      instructions: 'On hands and knees, alternate arching your back and rounding it.',
      illustration: '🐈',
      reps: 10,
    ),
    YogaExercise(
      id: 'ex3',
      title: 'Downward-Facing Dog',
      durationSeconds: 45,
      instructions: 'Push your hips up and back, keeping your spine straight and legs active.',
      illustration: '🐕',
    ),
  ];

  static const List<YogaWorkout> workouts = [
    YogaWorkout(
      id: 'w1',
      title: 'Morning Awakening',
      durationMinutes: 15,
      difficulty: 'Beginner',
      calories: 80,
      equipment: 'Yoga Mat',
      illustration: '🌅',
      categoryId: 'cat_morning',
      exercises: _basicExercises,
    ),
    YogaWorkout(
      id: 'w2',
      title: 'Follicular Flow',
      durationMinutes: 20,
      difficulty: 'Intermediate',
      calories: 120,
      equipment: 'Yoga Mat, Blocks',
      illustration: '🌱',
      phase: 'Follicular Phase',
      exercises: _basicExercises,
    ),
    YogaWorkout(
      id: 'w3',
      title: 'Luteal Restorative',
      durationMinutes: 30,
      difficulty: 'Beginner',
      calories: 90,
      equipment: 'Yoga Mat, Bolster',
      illustration: '🍂',
      phase: 'Luteal Phase',
      exercises: _basicExercises,
    ),
    YogaWorkout(
      id: 'w4',
      title: 'First Trimester Gentle Flow',
      durationMinutes: 20,
      difficulty: 'Beginner',
      calories: 100,
      equipment: 'Yoga Mat',
      illustration: '🌸',
      pregnancyWeek: 12,
      exercises: _basicExercises,
    ),
    YogaWorkout(
      id: 'w_daily',
      title: 'Daily Flexibility Challenge',
      durationMinutes: 20,
      difficulty: 'Intermediate',
      calories: 150,
      equipment: 'Yoga Mat',
      illustration: '🏆',
      isDailyChallenge: true,
      exercises: _basicExercises,
    ),
  ];
}
