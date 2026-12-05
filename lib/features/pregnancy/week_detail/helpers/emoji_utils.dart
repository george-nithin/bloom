import 'package:flutter/material.dart';

/// Maps pregnancy topics, symptoms, nutrition, body changes, and hormones
/// to crisp Material rounded icons (zero emojis).
class EmojiUtils {
  static const Map<String, IconData> _symptomIconMap = {
    'nausea': Icons.sick_outlined,
    'vomit': Icons.sick_rounded,
    'tired': Icons.bedtime_outlined,
    'fatigue': Icons.battery_2_bar_rounded,
    'sleep': Icons.bedtime_rounded,
    'cramp': Icons.waves_rounded,
    'back': Icons.accessibility_new_rounded,
    'headache': Icons.psychology_outlined,
    'heartburn': Icons.local_fire_department_rounded,
    'bloat': Icons.bubble_chart_outlined,
    'swell': Icons.water_drop_outlined,
    'craving': Icons.cookie_outlined,
    'mood': Icons.mood_rounded,
    'breast': Icons.favorite_border_rounded,
    'dizzy': Icons.blur_circular_rounded,
    'constipat': Icons.healing_rounded,
    'spotting': Icons.water_drop_rounded,
    'appetite': Icons.restaurant_rounded,
    'smell': Icons.air_rounded,
    'skin': Icons.auto_awesome_rounded,
  };

  static const Map<String, IconData> _nutritionIconMap = {
    'protein': Icons.set_meal_rounded,
    'iron': Icons.eco_rounded,
    'calcium': Icons.local_drink_rounded,
    'water': Icons.water_drop_rounded,
    'hydrat': Icons.water_drop_rounded,
    'folate': Icons.spa_rounded,
    'folic': Icons.spa_rounded,
    'fiber': Icons.grass_rounded,
    'vitamin': Icons.medication_rounded,
    'fruit': Icons.apple_rounded,
    'vegetable': Icons.eco_outlined,
    'omega': Icons.set_meal_outlined,
    'dairy': Icons.local_cafe_outlined,
    'whole grain': Icons.bakery_dining_rounded,
    'sugar': Icons.cake_outlined,
    'caffeine': Icons.coffee_rounded,
    'fat': Icons.egg_alt_rounded,
  };

  static const Map<String, IconData> _bodyPartIconMap = {
    'belly': Icons.pregnant_woman_rounded,
    'uterus': Icons.pregnant_woman_rounded,
    'bump': Icons.pregnant_woman_rounded,
    'breast': Icons.favorite_border_rounded,
    'chest': Icons.favorite_border_rounded,
    'back': Icons.accessibility_new_rounded,
    'hip': Icons.accessibility_rounded,
    'joint': Icons.accessibility_rounded,
    'leg': Icons.directions_walk_rounded,
    'ankle': Icons.directions_walk_rounded,
    'foot': Icons.directions_walk_rounded,
    'feet': Icons.directions_walk_rounded,
    'skin': Icons.auto_awesome_rounded,
    'hair': Icons.face_retouching_natural_rounded,
    'nail': Icons.back_hand_outlined,
    'blood': Icons.water_drop_rounded,
    'heart': Icons.favorite_rounded,
    'lung': Icons.air_rounded,
    'breath': Icons.air_rounded,
    'stomach': Icons.restaurant_outlined,
    'digest': Icons.restaurant_outlined,
  };

  static const List<IconData> _hormoneIcons = [
    Icons.biotech_rounded,
    Icons.science_outlined,
    Icons.bubble_chart_rounded,
    Icons.medication_liquid_rounded,
    Icons.auto_graph_rounded,
  ];

  static IconData forKeyword(
    String text,
    Map<String, IconData> map,
    IconData fallback,
  ) {
    final lower = text.toLowerCase();
    for (final e in map.entries) {
      if (lower.contains(e.key)) return e.value;
    }
    return fallback;
  }

  static IconData symptom(String text) =>
      forKeyword(text, _symptomIconMap, Icons.auto_awesome_rounded);

  static IconData nutrition(String text) =>
      forKeyword(text, _nutritionIconMap, Icons.restaurant_rounded);

  static IconData bodyPart(String text) =>
      forKeyword(text, _bodyPartIconMap, Icons.spa_rounded);

  static IconData hormone(int index) =>
      _hormoneIcons[index % _hormoneIcons.length];
}
