import '../../domain/reproductive/reproductive.dart';
import '../data/pregnancy_data.dart';
import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';
import '../engines/pms_engine.dart';
import '../engines/stability_engine.dart';
import '../engines/lifestyle_engine.dart';
import '../engines/insight_engine.dart';
import '../engines/recommendation_engine.dart';
import '../engines/risk_pattern_engine.dart';
import '../engines/nutrition_engine.dart';
import '../engines/health_profile_engine.dart';

/// Builds a serialisable [HealthContext] from all engine outputs.
///
/// This is the foundation for future AI/LLM integration — it packages
/// everything into a single structured object that can be sent to any
/// AI endpoint without exposing raw app state.
class HealthContextBuilder {
  final HealthDataSnapshot snapshot;
  final PMSEngine pmsEngine;
  final StabilityEngine stabilityEngine;
  final LifestyleEngine lifestyleEngine;
  final InsightEngine insightEngine;
  final RecommendationEngine recommendationEngine;
  final RiskPatternEngine riskPatternEngine;
  final NutritionEngine nutritionEngine;
  final HealthProfileEngine profileEngine;

  HealthContextBuilder({
    required this.snapshot,
    required this.pmsEngine,
    required this.stabilityEngine,
    required this.lifestyleEngine,
    required this.insightEngine,
    required this.recommendationEngine,
    required this.riskPatternEngine,
    required this.nutritionEngine,
    required this.profileEngine,
  });

  double _confidenceToDouble(ConfidenceLevel? level) {
    return switch (level) {
      ConfidenceLevel.high => 0.85,
      ConfidenceLevel.moderate => 0.65,
      ConfidenceLevel.low => 0.40,
      ConfidenceLevel.insufficientData || null => 0.25,
    };
  }

  HealthContext build(String currentPhase) {
    final CyclePrediction? cyclePrediction;
    final ssotPredRes = snapshot.ssotPeriodPrediction;
    final ssotPred = ssotPredRes?.value;
    if (snapshot.isPregnant || ssotPredRes == null || ssotPred == null) {
      cyclePrediction = null;
    } else {
      final d = ssotPred.predictedStartDate;
      cyclePrediction = CyclePrediction(
        predictedStartDate: DateTime(d.year, d.month, d.day),
        earliestExpected: DateTime(
          ssotPred.earliestExpectedDate.year,
          ssotPred.earliestExpectedDate.month,
          ssotPred.earliestExpectedDate.day,
        ),
        latestExpected: DateTime(
          ssotPred.latestExpectedDate.year,
          ssotPred.latestExpectedDate.month,
          ssotPred.latestExpectedDate.day,
        ),
        confidence: _confidenceToDouble(ssotPredRes.confidence),
        expectedDelayDays:
            ssotPred.lateStatus.isLate ? ssotPred.lateStatus.daysLate : 0,
        weightedAverageCycleLength:
            (snapshot.ssotStatistics?.value?.effectiveCycleLength ??
                    snapshot.averageCycleLength)
                .toDouble(),
      );
    }

    final OvulationPrediction? ovulationPrediction;
    final ssotOvRes = snapshot.ssotOvulation;
    final ssotOv = ssotOvRes?.value;
    if (snapshot.isPregnant || ssotOvRes == null || ssotOv == null) {
      ovulationPrediction = null;
    } else {
      final d = ssotOv.estimatedOvulationDate;
      final peak = DateTime(d.year, d.month, d.day);
      ovulationPrediction = OvulationPrediction(
        peakDay: peak,
        probabilityByDay: {peak: 1.0},
        confidence: _confidenceToDouble(ssotOvRes.confidence),
      );
    }

    final FertilityScore todayFertility;
    final ssotDay = snapshot.ssotDayState;
    if (ssotDay != null) {
      final band = ssotDay.fertilityBand.value;
      final conf = _confidenceToDouble(ssotDay.fertilityBand.confidence);
      todayFertility = switch (band) {
        FertilityBand.peak =>
          FertilityScore(score: 90, level: FertilityLevel.peak, confidence: conf),
        FertilityBand.high =>
          FertilityScore(score: 75, level: FertilityLevel.high, confidence: conf),
        FertilityBand.moderate => FertilityScore(
            score: 50,
            level: FertilityLevel.medium,
            confidence: conf,
          ),
        FertilityBand.low || null =>
          FertilityScore(score: 10, level: FertilityLevel.low, confidence: conf),
      };
    } else {
      todayFertility = const FertilityScore(
        score: 10,
        level: FertilityLevel.low,
        confidence: 0.25,
      );
    }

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

    final PregnancyInsight? pregnancy;
    final ssotPreg = snapshot.ssotPregnancy?.value;
    if (ssotPreg == null || !ssotPreg.isPregnant) {
      pregnancy = null;
    } else {
      final ga = ssotPreg.gestationalAge;
      final edd = ssotPreg.estimatedDueDate?.value;
      if (ga == null || edd == null) {
        pregnancy = null;
      } else {
        final trimesterNum = switch (ga.trimester) {
          Trimester.first => 1,
          Trimester.second => 2,
          Trimester.third => 3,
        };
        pregnancy = PregnancyData.buildInsight(
          week: ga.displayWeek,
          trimester: trimesterNum,
          dueDate: DateTime(edd.year, edd.month, edd.day),
          daysUntilDue: ga.daysUntilDue,
        );
      }
    }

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
