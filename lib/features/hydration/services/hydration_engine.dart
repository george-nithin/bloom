import '../models/hydration_models.dart';

class HydrationEngine {
  /// Base hydration for an average person (can be scaled by weight later)
  static const int _baseHydrationMl = 2500;

  /// Adjusts the base hydration based on various health factors
  static DailyHydration calculateRecommendedGoal({
    required DateTime date,
    required HydrationSettings settings,
    List<HydrationEntry> entries = const [],
    String? currentPhase,
    bool isPregnant = false,
    int pregnancyWeek = 0,
    int exerciseMinutes = 0,
    double? temperatureC,
    List<String> symptoms = const [],
  }) {
    int target = _baseHydrationMl;
    List<String> basisList = [];

    // 1. Pregnancy overrides cycle phases
    if (isPregnant) {
      if (pregnancyWeek <= 13) {
        target = 2700;
        basisList.add("First Trimester (+200ml)");
      } else if (pregnancyWeek <= 26) {
        target = 2900;
        basisList.add("Second Trimester (+400ml)");
      } else {
        target = 3000;
        basisList.add("Third Trimester (+500ml)");
      }
    } else if (currentPhase != null) {
      // 2. Menstrual Cycle Phase adjustments
      switch (currentPhase.toLowerCase()) {
        case "menstrual":
        case "menstruation":
        case "period":
          target = 2500;
          basisList.add("Period: Supports cramps & comfort");
          break;
        case "follicular":
          target = 2300;
          basisList.add("Follicular: Baseline energy");
          break;
        case "ovulation":
          target = 2400;
          basisList.add("Ovulation: Stay active");
          break;
        case "luteal":
          target = 2600;
          basisList.add("Luteal: Helps with bloating (+100ml)");
          break;
      }
    }

    // 3. Exercise adjustment
    int activityAdjustment = 0;
    if (exerciseMinutes > 0) {
      // Roughly 100ml per 15 minutes of exercise
      activityAdjustment = (exerciseMinutes / 15).floor() * 100;
      target += activityAdjustment;
      basisList.add("Exercise (${exerciseMinutes}m): +${activityAdjustment}ml");
    }

    // 4. Weather adjustment
    int weatherAdjustment = 0;
    if (temperatureC != null && temperatureC >= 25) {
      weatherAdjustment = 300;
      target += weatherAdjustment;
      basisList.add("Hot Weather: +${weatherAdjustment}ml");
    }

    // 5. Symptoms
    if (symptoms.contains('Fever')) {
      target += 300;
      basisList.add("Fever: +300ml");
    }
    if (symptoms.contains('Diarrhea')) {
      target += 400;
      basisList.add("Diarrhea: +400ml for rehydration");
    }

    return DailyHydration(
      date: date,
      recommendedGoalMl: target,
      personalGoalMl: settings.customGoalMl ?? target,
      entries: entries,
      recommendationBasis: basisList.join("\n"),
      phase: currentPhase,
      pregnancyWeek: isPregnant ? pregnancyWeek : null,
      activityAdjustment: activityAdjustment,
      weatherAdjustment: weatherAdjustment,
    );
  }
}
