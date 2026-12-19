import '../models/prediction.dart';

/// Static pregnancy data: baby sizes by week, developmental milestones,
/// appointment schedules, warning signs, and nutrition/exercise tips.
///
/// All content is evidence-based standard prenatal information.
/// No AI calls — pure static lookup table.
class PregnancyData {
  // ── Baby Size by Week ────────────────────────────────────────────────────

  static const Map<int, String> babySizeByWeek = {
    4: 'Poppy seed',
    5: 'Sesame seed',
    6: 'Lentil',
    7: 'Blueberry',
    8: 'Raspberry',
    9: 'Grape',
    10: 'Kumquat',
    11: 'Fig',
    12: 'Lime',
    13: 'Lemon',
    14: 'Peach',
    15: 'Apple',
    16: 'Avocado',
    17: 'Pear',
    18: 'Bell pepper',
    19: 'Mango',
    20: 'Banana',
    21: 'Carrot',
    22: 'Papaya',
    23: 'Grapefruit',
    24: 'Corn',
    25: 'Rutabaga',
    26: 'Scallion',
    27: 'Cauliflower',
    28: 'Eggplant',
    29: 'Acorn squash',
    30: 'Cabbage',
    31: 'Coconut',
    32: 'Squash',
    33: 'Pineapple',
    34: 'Cantaloupe',
    35: 'Honeydew melon',
    36: 'Head of romaine',
    37: 'Winter melon',
    38: 'Leek',
    39: 'Mini watermelon',
    40: 'Small pumpkin',
  };

  static String babySizeForWeek(int week) {
    final clamped = week.clamp(4, 40);
    return babySizeByWeek[clamped] ?? 'Tiny miracle';
  }

  // ── Baby Weight & Length by Week (approximate) ───────────────────────────

  static const Map<int, ({String weight, String length})> babyMeasurements = {
    8: (weight: '1g', length: '1.6 cm'),
    12: (weight: '14g', length: '5.4 cm'),
    16: (weight: '100g', length: '11.6 cm'),
    20: (weight: '300g', length: '25.6 cm'),
    24: (weight: '600g', length: '30 cm'),
    28: (weight: '1 kg', length: '37.6 cm'),
    32: (weight: '1.7 kg', length: '42.4 cm'),
    36: (weight: '2.6 kg', length: '47.4 cm'),
    40: (weight: '3.4 kg', length: '51 cm'),
  };

  static ({String weight, String length}) measurementsForWeek(int week) {
    // Find closest defined week
    int closest = 40;
    int minDist = 999;
    babyMeasurements.forEach((w, _) {
      if ((w - week).abs() < minDist) {
        minDist = (w - week).abs();
        closest = w;
      }
    });
    return babyMeasurements[closest] ??
        (weight: 'Developing', length: 'Developing');
  }

  // ── Developmental Milestones by Week ────────────────────────────────────

  static const Map<int, List<String>> milestonesByWeek = {
    4: ['Embryo implanting', 'Heart cells forming'],
    6: ['Heart starts beating', 'Neural tube forming'],
    8: ['Fingers & toes forming', 'Facial features appearing'],
    10: ['All vital organs present', 'Baby can swallow'],
    12: ['Reflexes developing', 'Nails starting to grow'],
    14: ['Baby can make facial expressions', 'Kidneys producing urine'],
    16: ['Hearing developing', 'Baby can suck thumb'],
    18: ['Ears fully formed', 'Baby reacts to sound'],
    20: ['Halfway point!', 'Swallowing amniotic fluid'],
    22: ['Sense of touch developing', 'Eyelids formed'],
    24: ['Lungs developing surfactant', 'Baby has regular sleep cycles'],
    28: ['Eyes open for first time', 'Brain developing rapidly'],
    32: ['Bones hardening', 'Practicing breathing movements'],
    36: ['Baby is almost full-term', 'Immune system strengthening'],
    40: ['Full term!', 'Ready to meet the world'],
  };

  static List<String> milestonesForWeek(int week) {
    // Find closest defined week (round down)
    int best = 4;
    for (final w in milestonesByWeek.keys) {
      if (w <= week && w > best) best = w;
    }
    return milestonesByWeek[best] ?? [];
  }

  // ── Standard Prenatal Appointment Schedule ───────────────────────────────

  static const List<({int week, String title, String description})>
      appointmentSchedule = [
    (week: 8, title: 'First Prenatal Visit', description: 'Confirmation, blood tests, medical history'),
    (week: 10, title: 'NIPT / Genetic Screening', description: 'Optional non-invasive prenatal testing'),
    (week: 12, title: 'First Trimester Ultrasound', description: 'Nuchal translucency scan'),
    (week: 16, title: 'Midwife / OB Check', description: 'Blood pressure, urine test, heartbeat'),
    (week: 20, title: 'Anatomy Ultrasound', description: 'Detailed scan of baby\'s organs'),
    (week: 24, title: 'Glucose Screening', description: 'Gestational diabetes test'),
    (week: 28, title: 'Third Trimester Begins', description: 'Rh factor injection if needed'),
    (week: 32, title: 'Growth Ultrasound', description: 'Check baby\'s position and growth'),
    (week: 36, title: 'Weekly Check-ups Begin', description: 'GBS test, cervical check'),
    (week: 40, title: 'Due Date', description: 'Induction discussion if overdue'),
  ];

  static List<({int week, String title, String description})>
      upcomingAppointments(int currentWeek) {
    return appointmentSchedule
        .where((a) => a.week >= currentWeek && a.week <= currentWeek + 4)
        .toList();
  }

  // ── Warning Signs by Trimester ───────────────────────────────────────────

  static const List<String> firstTrimesterWarnings = [
    'Heavy bleeding or large clots',
    'Severe abdominal pain or cramping',
    'High fever (above 38°C / 100.4°F)',
    'Painful urination (possible UTI)',
    'Dizziness with fainting',
  ];

  static const List<String> secondTrimesterWarnings = [
    'Sudden swelling of face, hands, or feet',
    'Severe headache that won\'t go away',
    'Vision changes or spots',
    'Decreased fetal movement after week 20',
    'Contractions before week 37',
  ];

  static const List<String> thirdTrimesterWarnings = [
    'Baby moving less than usual',
    'Gush of fluid (possible water breaking)',
    'Severe abdominal pain',
    'Signs of preeclampsia (headache + swelling + vision)',
    'Regular contractions before 37 weeks',
  ];

  static List<String> warningSignsForWeek(int week) {
    if (week <= 12) return firstTrimesterWarnings;
    if (week <= 27) return secondTrimesterWarnings;
    return thirdTrimesterWarnings;
  }

  // ── Nutrition Tips by Trimester ──────────────────────────────────────────

  static const List<String> firstTrimesterNutrition = [
    '🥦 Folate-rich foods: spinach, broccoli, fortified cereals',
    '🫐 Vitamin B6 for nausea: ginger, bananas, avocado',
    '🥛 Calcium: dairy, fortified plant milk, sardines',
    '💊 Prenatal vitamins daily (with folic acid)',
    '🚫 Avoid raw fish, soft cheeses, deli meats',
  ];

  static const List<String> secondTrimesterNutrition = [
    '🥩 Iron-rich foods: red meat, lentils, dark leafy greens',
    '🦷 Calcium for baby\'s bones: dairy, almonds, tofu',
    '🐟 Omega-3 DHA: salmon, sardines, walnuts',
    '🥕 Vitamin A: sweet potato, carrots, pumpkin',
    '💧 Stay hydrated — aim for 8-10 glasses daily',
  ];

  static const List<String> thirdTrimesterNutrition = [
    '🫀 Iron to prevent anemia: beans, spinach, fortified cereal',
    '⚡ Energy foods: complex carbs, whole grains, oats',
    '🥛 Calcium & Vitamin D for bone density',
    '🍌 Potassium to reduce cramps: bananas, sweet potatoes',
    '🥗 Small, frequent meals to manage heartburn',
  ];

  static List<String> nutritionTipsForWeek(int week) {
    if (week <= 12) return firstTrimesterNutrition;
    if (week <= 27) return secondTrimesterNutrition;
    return thirdTrimesterNutrition;
  }

  // ── Exercise Tips by Trimester ───────────────────────────────────────────

  static const List<String> firstTrimesterExercise = [
    '🚶‍♀️ Walking 20-30 minutes daily is ideal',
    '🧘‍♀️ Prenatal yoga for relaxation and flexibility',
    '🏊‍♀️ Swimming: gentle, low-impact, and cooling',
    '⚠️ Avoid high-intensity workouts if experiencing nausea',
    '💙 Listen to your body — rest when tired',
  ];

  static const List<String> secondTrimesterExercise = [
    '🧘 Prenatal yoga and stretching',
    '🚴‍♀️ Stationary cycling (avoid falling risk)',
    '🦺 Avoid lying flat on your back after week 20',
    '💪 Pelvic floor exercises (Kegels) daily',
    '🏋️‍♀️ Light strength training with guidance',
  ];

  static const List<String> thirdTrimesterExercise = [
    '🚶‍♀️ Gentle walks are best',
    '🧘 Prenatal yoga with support',
    '💆‍♀️ Gentle stretching to ease back pain',
    '🏊 Water aerobics if available',
    '⚠️ Stop if you experience pain, dizziness, or contractions',
  ];

  static List<String> exerciseTipsForWeek(int week) {
    if (week <= 12) return firstTrimesterExercise;
    if (week <= 27) return secondTrimesterExercise;
    return thirdTrimesterExercise;
  }

  // ── Daily Insights ───────────────────────────────────────────────────────

  static const List<String> dailyInsights = [
    'Your baby\'s brain is forming millions of neural connections right now 🧠',
    'Deep breathing helps deliver more oxygen to your growing baby 🫁',
    'Short naps are wonderful — your body is doing incredible work 💤',
    'Staying hydrated supports the placenta and amniotic fluid 💧',
    'Your baby can already feel when you touch your belly 🤲',
    'Gentle movement helps with circulation and reduces swelling 🚶‍♀️',
    'Reading or talking to your baby helps with bonding even now 📖',
    'Your mood affects your baby — take time for joy every day 🌸',
  ];

  static String dailyInsightForWeek(int week) {
    return dailyInsights[week % dailyInsights.length];
  }

  /// Builds a [PregnancyInsight] by combining SSOT gestational age / due-date
  /// values with static weekly educational copy from [PregnancyData].
  static PregnancyInsight buildInsight({
    required int week,
    required int trimester,
    required DateTime dueDate,
    required int daysUntilDue,
  }) {
    final clampedWeek = week.clamp(1, 42);
    final measurements = measurementsForWeek(clampedWeek);
    return PregnancyInsight(
      currentWeek: clampedWeek,
      currentTrimester: trimester,
      babySize: babySizeForWeek(clampedWeek),
      babyWeight: measurements.weight,
      babyLength: measurements.length,
      developmentalMilestones: milestonesForWeek(clampedWeek),
      suggestedAppointments: upcomingAppointments(clampedWeek)
          .map((a) => '${a.title} (Week ${a.week}): ${a.description}')
          .toList(),
      warningSignsForWeek: warningSignsForWeek(clampedWeek),
      nutritionTips: nutritionTipsForWeek(clampedWeek),
      exerciseTips: exerciseTipsForWeek(clampedWeek),
      dailyInsight: dailyInsightForWeek(clampedWeek),
      dueDate: dueDate,
      daysUntilDue: daysUntilDue.clamp(0, 280),
    );
  }
}
