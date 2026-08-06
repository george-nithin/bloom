import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';
import '../engines/cycle_prediction_engine.dart';
import '../engines/ovulation_engine.dart';
import '../engines/fertility_engine.dart';
import '../engines/pms_engine.dart';
import '../engines/stability_engine.dart';
import '../engines/lifestyle_engine.dart';
import '../engines/insight_engine.dart';
import '../engines/recommendation_engine.dart';
import '../engines/risk_pattern_engine.dart';
import '../engines/nutrition_engine.dart';
import '../engines/pregnancy_engine.dart';
import '../engines/health_profile_engine.dart';

/// Builds a serialisable [HealthContext] from all engine outputs.
///
/// This is the foundation for future AI/LLM integration — it packages
/// everything into a single structured object that can be sent to any
/// AI endpoint without exposing raw app state.
class HealthContextBuilder {
  final HealthDataSnapshot snapshot;
  final CyclePredictionEngine predictionEngine;
  final OvulationEngine ovulationEngine;
  final FertilityEngine fertilityEngine;
  final PMSEngine pmsEngine;
  final StabilityEngine stabilityEngine;
  final LifestyleEngine lifestyleEngine;
  final InsightEngine insightEngine;
  final RecommendationEngine recommendationEngine;
  final RiskPatternEngine riskPatternEngine;
  final NutritionEngine nutritionEngine;
  final PregnancyEngine pregnancyEngine;
  final HealthProfileEngine profileEngine;

  HealthContextBuilder({
    required this.snapshot,
    required this.predictionEngine,
    required this.ovulationEngine,
    required this.fertilityEngine,
    required this.pmsEngine,
    required this.stabilityEngine,
    required this.lifestyleEngine,
    required this.insightEngine,
    required this.recommendationEngine,
    required this.riskPatternEngine,
    required this.nutritionEngine,
    required this.pregnancyEngine,
    required this.profileEngine,
  });

  HealthContext build(String currentPhase) {
    final cyclePrediction = predictionEngine.predict();
    final ovulationPrediction = ovulationEngine.predict();
    final todayFertility = fertilityEngine.scoreForDate(DateTime.now());
    final pmsPrediction = cyclePrediction != null
        ? pmsEngine.predict(nextPeriodStart: cyclePrediction.predictedStartDate)
        : null;
    final stability = stabilityEngine.compute();
    final profile = profileEngine.compute();
    final insights = insightEngine.generate(currentPhase);
    final recommendations = recommendationEngine.generate(currentPhase);
    final riskPatterns = riskPatternEngine.detect();
    final nutritionPlan = nutritionEngine.computeForPhase(currentPhase);
    final lifestyle = lifestyleEngine.assess();
    final pregnancy = pregnancyEngine.compute();

    return HealthContext(
      currentPhase: currentPhase,
      cyclePrediction: cyclePrediction,
      ovulationPrediction: ovulationPrediction,
      todayFertility: todayFertility,
      pmsPrediction: pmsPrediction,
      stability: stability,
      profile: profile,
      insights: insights,
      recommendations: recommendations,
      riskPatterns: riskPatterns,
      nutritionPlan: nutritionPlan,
      lifestyle: lifestyle,
      pregnancy: pregnancy,
    );
  }
}
