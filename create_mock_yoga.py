import os

code = """import '../models/yoga_models.dart';

class MockYogaData {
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
      title: 'Child\\'s Pose',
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
"""

with open("lib/data/mock_yoga_data.dart", "w") as f:
    f.write(code)

print("Mock data created.")
