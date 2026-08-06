/// Static nutrition data: phase-based food recommendations,
/// supplement info, meal ideas, and micronutrient targets.
class NutritionData {
  // ── Phase-Based Foods ────────────────────────────────────────────────────

  static const Map<String, List<String>> phaseForwardFoods = {
    'menstrual': [
      '🥩 Iron-rich: red meat, spinach, lentils, tofu',
      '🍫 Dark chocolate (magnesium for cramps)',
      '🫚 Anti-inflammatory: turmeric, ginger, salmon',
      '🥣 Warm soups and stews (comfort + hydration)',
      '🫐 Antioxidants: blueberries, cherries, beets',
      '🌰 Nuts and seeds (zinc, omega-3)',
    ],
    'follicular': [
      '🌱 Fermented foods: yogurt, kimchi, kefir (gut health)',
      '🥚 Lean protein: eggs, chicken, legumes',
      '🥬 Leafy greens: kale, spinach, arugula',
      '🍊 Vitamin C: citrus, bell peppers, strawberries',
      '🫘 Phytoestrogens: flaxseeds, soy, chickpeas',
    ],
    'ovulation': [
      '🫐 Antioxidant-rich: berries, pomegranate, red grapes',
      '🐟 Omega-3: salmon, mackerel, chia seeds',
      '🌿 Zinc: pumpkin seeds, oysters, beef',
      '🥑 Healthy fats: avocado, olive oil, nuts',
      '🍅 Lycopene: tomatoes, watermelon, pink grapefruit',
    ],
    'luteal': [
      '🌾 Complex carbs: oats, brown rice, sweet potato',
      '🍌 Magnesium: bananas, leafy greens, dark chocolate',
      '🧀 B6 sources: chickpeas, tuna, poultry',
      '🥦 Calcium: broccoli, dairy, fortified plant milk',
      '🫛 Fibre: beans, lentils (reduce bloating)',
      '🚫 Reduce: caffeine, alcohol, salty foods',
    ],
    'pregnancy': [
      '🥦 Folate: spinach, fortified cereals, black-eyed peas',
      '🐟 DHA: salmon, sardines, algae-based omega-3',
      '🥛 Calcium: dairy or fortified alternatives',
      '🫀 Iron: lean red meat, lentils, tofu',
      '🥕 Vitamin A: sweet potato, carrots (not liver — too much A)',
      '💊 Prenatal vitamins daily',
    ],
  };

  static List<String> foodsForPhase(String phase) {
    return phaseForwardFoods[phase.toLowerCase()] ??
        phaseForwardFoods['follicular']!;
  }

  // ── Hydration Goals by Phase ─────────────────────────────────────────────

  static const Map<String, int> hydrationGoalMl = {
    'menstrual': 2200,  // replace fluid loss
    'follicular': 2000,
    'ovulation': 2200,  // increased cervical fluid production
    'luteal': 2000,
    'pregnancy': 2800,  // increased blood volume + amniotic fluid
  };

  static int hydrationGoalForPhase(String phase) {
    return hydrationGoalMl[phase.toLowerCase()] ?? 2000;
  }

  // ── Supplements by Phase ─────────────────────────────────────────────────

  static const Map<String, List<String>> phaseSupplements = {
    'menstrual': ['Iron', 'Magnesium', 'Vitamin B complex'],
    'follicular': ['Folate / B9', 'Vitamin D', 'Probiotics'],
    'ovulation': ['CoQ10 (if TTC)', 'Zinc', 'Vitamin E'],
    'luteal': ['Magnesium glycinate', 'Calcium', 'Vitamin B6'],
    'pregnancy': ['Prenatal multivitamin', 'DHA/EPA', 'Folate 400-800mcg', 'Vitamin D'],
  };

  static List<String> supplementsForPhase(String phase) {
    return phaseSupplements[phase.toLowerCase()] ?? [];
  }

  // ── Meal Ideas by Phase ──────────────────────────────────────────────────

  static const Map<String, List<String>> phaseMealIdeas = {
    'menstrual': [
      'Lentil and spinach soup',
      'Ginger turmeric golden milk',
      'Dark chocolate banana smoothie',
      'Beef and vegetable stew',
      'Warm oatmeal with nuts and berries',
    ],
    'follicular': [
      'Avocado and egg toast',
      'Greek yogurt parfait with granola',
      'Chicken and quinoa salad',
      'Kefir smoothie with flaxseed',
      'Chickpea and arugula salad',
    ],
    'ovulation': [
      'Salmon with roasted vegetables',
      'Antioxidant berry smoothie bowl',
      'Pomegranate walnut salad',
      'Grilled salmon tacos with mango salsa',
      'Pumpkin seed and avocado toast',
    ],
    'luteal': [
      'Sweet potato and black bean bowl',
      'Oat and banana energy balls',
      'Tuna and brown rice bowl',
      'Magnesium-rich dark chocolate bark with almonds',
      'Lentil soup with whole grain bread',
    ],
    'pregnancy': [
      'Spinach and feta omelette',
      'Salmon pasta with leafy greens',
      'Greek yogurt with fortified granola',
      'Lentil curry with brown rice',
      'Sweet potato mash with chicken',
    ],
  };

  static List<String> mealIdeasForPhase(String phase) {
    return phaseMealIdeas[phase.toLowerCase()] ?? [];
  }

  // ── Micronutrients by Phase ──────────────────────────────────────────────

  static const Map<String, List<String>> phaseMicronutrients = {
    'menstrual': ['Iron (18mg/day)', 'Magnesium (320mg/day)', 'Vitamin C (to boost iron absorption)'],
    'follicular': ['Folate (400mcg/day)', 'Vitamin D (600 IU/day)', 'Zinc (8mg/day)'],
    'ovulation': ['Zinc (8mg/day)', 'Selenium (55mcg/day)', 'Antioxidants (Vitamins C & E)'],
    'luteal': ['Magnesium (320mg/day)', 'Calcium (1000mg/day)', 'Vitamin B6 (1.3mg/day)'],
    'pregnancy': ['Folate (600mcg/day)', 'Iron (27mg/day)', 'Calcium (1000mg/day)', 'DHA (200mg/day)', 'Iodine (220mcg/day)'],
  };

  static List<String> micronutrientsForPhase(String phase) {
    return phaseMicronutrients[phase.toLowerCase()] ?? [];
  }

  // ── Symptom-based Adjustments ────────────────────────────────────────────

  /// Extra food recommendations when specific symptoms are present.
  static const Map<String, List<String>> symptomFoods = {
    'cramps': ['🫚 Anti-inflammatory foods: ginger, turmeric', '🍫 Magnesium: dark chocolate, nuts', '🐟 Omega-3: salmon, flaxseed'],
    'bloating': ['🚫 Reduce sodium and processed foods', '🫛 Fibre-rich foods: beans, oats', '🍌 Probiotic foods: yogurt, kefir'],
    'headache': ['💧 Hydrate (dehydration is a trigger)', '☕ Small caffeine dose if habitual user', '🌿 Magnesium: leafy greens, nuts'],
    'fatigue': ['🥩 Iron-rich foods if period is heavy', '⚡ Complex carbs for sustained energy', '🥜 Protein: eggs, nuts, legumes'],
    'mood': ['🍫 Serotonin boosters: dark chocolate, bananas', '🥦 B vitamins: whole grains, leafy greens', '🐟 Omega-3: salmon, walnuts'],
  };

  static List<String> foodsForSymptom(String symptom) {
    final lower = symptom.toLowerCase();
    for (final key in symptomFoods.keys) {
      if (lower.contains(key)) return symptomFoods[key]!;
    }
    return [];
  }
}
