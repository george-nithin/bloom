import 'dart:convert';

class WellnessModification {
  final String status;
  final String modification;

  const WellnessModification({
    required this.status,
    required this.modification,
  });

  factory WellnessModification.fromJson(Map<String, dynamic> json) {
    return WellnessModification(
      status: json['status'] as String? ?? 'recommended',
      modification: json['modification'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'modification': modification,
      };
}

class Exercise {
  final String id;
  final String name;
  final String category;
  final String subcategory;
  final String difficulty;
  final List<int> durationOptionsSeconds;
  final List<String> equipment;
  final bool equipmentRequired;
  final List<String> bodyArea;
  final List<String> goal;
  final String intensity;
  final String workoutType;
  final List<String> location;
  final String impact;
  final List<String> muscleGroups;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final String movementType;
  final String instructions;
  final String benefits;
  final int estimatedCaloriesPerMinute;
  final String precautions;
  final String contraindications;
  final bool beginnerFriendly;
  final List<String> womenWellnessTags;
  final List<String> ageGroups;

  final Map<String, WellnessModification> menstrualCycle;
  final Map<String, WellnessModification> pregnancy;
  final Map<String, WellnessModification> postpartum;
  final Map<String, WellnessModification> menopause;

  final String videoUrl;
  final String imageUrl;
  final String thumbnailUrl;
  final List<String> searchKeywords;
  final String cyclePersonalizationNote;
  final String pregnancySafetyNote;
  final String postpartumSafetyNote;

  const Exercise({
    required this.id,
    required this.name,
    required this.category,
    required this.subcategory,
    required this.difficulty,
    required this.durationOptionsSeconds,
    required this.equipment,
    required this.equipmentRequired,
    required this.bodyArea,
    required this.goal,
    required this.intensity,
    required this.workoutType,
    required this.location,
    required this.impact,
    required this.muscleGroups,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.movementType,
    required this.instructions,
    required this.benefits,
    required this.estimatedCaloriesPerMinute,
    required this.precautions,
    required this.contraindications,
    required this.beginnerFriendly,
    required this.womenWellnessTags,
    required this.ageGroups,
    required this.menstrualCycle,
    required this.pregnancy,
    required this.postpartum,
    required this.menopause,
    required this.videoUrl,
    required this.imageUrl,
    required this.thumbnailUrl,
    required this.searchKeywords,
    this.cyclePersonalizationNote = '',
    this.pregnancySafetyNote = '',
    this.postpartumSafetyNote = '',
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    Map<String, WellnessModification> parseModifications(dynamic jsonMap) {
      if (jsonMap == null || jsonMap is! Map) return {};
      final map = <String, WellnessModification>{};
      for (final key in jsonMap.keys) {
        if (jsonMap[key] is Map<String, dynamic>) {
          map[key.toString()] = WellnessModification.fromJson(jsonMap[key] as Map<String, dynamic>);
        }
      }
      return map;
    }

    List<String> parseStringList(dynamic value) {
      if (value is List) return value.map((e) => e.toString()).toList();
      return [];
    }

    List<int> parseIntList(dynamic value) {
      if (value is List) return value.map((e) => int.tryParse(e.toString()) ?? 0).toList();
      return [];
    }

    return Exercise(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      subcategory: json['subcategory'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? '',
      durationOptionsSeconds: parseIntList(json['duration_options_seconds']),
      equipment: parseStringList(json['equipment']),
      equipmentRequired: json['equipment_required'] as bool? ?? false,
      bodyArea: parseStringList(json['body_area']),
      goal: parseStringList(json['goal']),
      intensity: json['intensity'] as String? ?? '',
      workoutType: json['workout_type'] as String? ?? '',
      location: parseStringList(json['location']),
      impact: json['impact'] as String? ?? '',
      muscleGroups: parseStringList(json['muscle_groups']),
      primaryMuscles: parseStringList(json['primary_muscles']),
      secondaryMuscles: parseStringList(json['secondary_muscles']),
      movementType: json['movement_type'] as String? ?? '',
      instructions: json['instructions'] as String? ?? '',
      benefits: json['benefits'] as String? ?? '',
      estimatedCaloriesPerMinute: json['estimated_calories_per_minute'] as int? ?? 5,
      precautions: json['precautions'] as String? ?? '',
      contraindications: json['contraindications'] as String? ?? '',
      beginnerFriendly: json['beginner_friendly'] as bool? ?? true,
      womenWellnessTags: parseStringList(json['women_wellness_tags']),
      ageGroups: parseStringList(json['age_groups']),
      menstrualCycle: parseModifications(json['menstrual_cycle']),
      pregnancy: parseModifications(json['pregnancy']),
      postpartum: parseModifications(json['postpartum']),
      menopause: parseModifications(json['menopause']),
      videoUrl: json['video_url'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      thumbnailUrl: json['thumbnail_url'] as String? ?? '',
      searchKeywords: parseStringList(json['search_keywords']),
      cyclePersonalizationNote: json['cycle_personalization_note'] as String? ?? '',
      pregnancySafetyNote: json['pregnancy_safety_note'] as String? ?? '',
      postpartumSafetyNote: json['postpartum_safety_note'] as String? ?? '',
    );
  }
}
