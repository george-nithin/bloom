import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';
import '../data/nutrition_data.dart';

/// Phase-based nutrition engine.
///
/// Returns a [NutritionPlan] for the current cycle phase, adjusted
/// for active symptoms.
class NutritionEngine {
  final HealthDataSnapshot snapshot;

  NutritionEngine({required this.snapshot});

  NutritionPlan computeForPhase(String phase) {
    // Base plan for the phase
    final foods = List<String>.from(NutritionData.foodsForPhase(phase));
    final supplements = NutritionData.supplementsForPhase(phase);
    final mealIdeas = NutritionData.mealIdeasForPhase(phase);
    final micronutrients = NutritionData.micronutrientsForPhase(phase);
    final hydration = NutritionData.hydrationGoalForPhase(phase);

    // Add symptom-specific adjustments from today's log
    final todayLog = snapshot.logForDateTime(DateTime.now());
    if (todayLog != null) {
      for (final symptom in todayLog.symptoms) {
        final extra = NutritionData.foodsForSymptom(symptom);
        for (final f in extra) {
          if (!foods.contains(f)) foods.add(f);
        }
      }
    }

    return NutritionPlan(
      phase: phase,
      foods: foods,
      hydrationGoalMl: hydration,
      supplements: supplements,
      mealIdeas: mealIdeas,
      micronutrients: micronutrients,
    );
  }
}
