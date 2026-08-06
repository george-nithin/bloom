import 'models/health_data_snapshot.dart';
import 'models/prediction.dart';
import 'engines/cycle_prediction_engine.dart';
import 'engines/learning_engine.dart';
import 'engines/ovulation_engine.dart';
import 'engines/fertility_engine.dart';
import 'engines/pms_engine.dart';
import 'engines/stability_engine.dart';
import 'engines/forecast_engine.dart';
import 'engines/lifestyle_correlation_engine.dart';
import 'engines/lifestyle_engine.dart';
import 'engines/insight_engine.dart';
import 'engines/recommendation_engine.dart';
import 'engines/risk_pattern_engine.dart';
import 'engines/nutrition_engine.dart';
import 'engines/pregnancy_engine.dart';
import 'engines/health_profile_engine.dart';
import 'engines/notification_intelligence_engine.dart';
import 'engines/timeline_engine.dart';
import 'engines/analytics_engine.dart';
import 'ai/health_context_builder.dart';


/// The central orchestrator for all health intelligence engines.
///
/// Usage:
/// ```dart
/// // Create once and call refresh() whenever BloomState changes.
/// final service = HealthIntelligenceService.fromBloomState(state);
///
/// // Access engine outputs:
/// service.cyclePrediction     // CyclePrediction?
/// service.insights            // List<InsightItem>
/// service.recommendations     // List<Recommendation>
/// service.todayFertility      // FertilityScore
/// service.stability           // StabilityResult
/// service.riskPatterns        // List<RiskPattern>
/// service.forecast(6)         // List<ForecastedCycle>
/// service.healthContext       // HealthContext (for AI)
/// ```
class HealthIntelligenceService {
  final HealthDataSnapshot snapshot;

  // ── Engines ──────────────────────────────────────────────────────────────
  late final CyclePredictionEngine cyclePredictionEngine;
  late final LearningEngine learningEngine;
  late final OvulationEngine ovulationEngine;
  late final FertilityEngine fertilityEngine;
  late final PMSEngine pmsEngine;
  late final StabilityEngine stabilityEngine;
  late final ForecastEngine forecastEngine;
  late final LifestyleCorrelationEngine correlationEngine;
  late final LifestyleEngine lifestyleEngine;
  late final InsightEngine insightEngine;
  late final RecommendationEngine recommendationEngine;
  late final RiskPatternEngine riskPatternEngine;
  late final NutritionEngine nutritionEngine;
  late final PregnancyEngine pregnancyEngine;
  late final HealthProfileEngine profileEngine;
  late final NotificationIntelligenceEngine notificationEngine;
  late final TimelineEngine timelineEngine;
  late final AnalyticsEngine analyticsEngine;
  late final HealthContextBuilder contextBuilder;

  HealthIntelligenceService._({required this.snapshot}) {
    _initEngines();
  }

  /// Factory: create from a [HealthDataSnapshot].
  factory HealthIntelligenceService.fromSnapshot(HealthDataSnapshot snapshot) {
    return HealthIntelligenceService._(snapshot: snapshot);
  }

  void _initEngines() {
    cyclePredictionEngine = CyclePredictionEngine(snapshot: snapshot);
    learningEngine = LearningEngine(snapshot: snapshot);
    ovulationEngine = OvulationEngine(
      snapshot: snapshot,
      learningEngine: learningEngine,
    );
    fertilityEngine = FertilityEngine(ovulationEngine: ovulationEngine);
    pmsEngine = PMSEngine(snapshot: snapshot);
    stabilityEngine = StabilityEngine(snapshot: snapshot);
    forecastEngine = ForecastEngine(
      snapshot: snapshot,
      predictionEngine: cyclePredictionEngine,
      learningEngine: learningEngine,
    );
    correlationEngine = LifestyleCorrelationEngine(snapshot: snapshot);
    lifestyleEngine = LifestyleEngine(snapshot: snapshot);
    riskPatternEngine = RiskPatternEngine(
      snapshot: snapshot,
      learningEngine: learningEngine,
      stabilityEngine: stabilityEngine,
    );
    nutritionEngine = NutritionEngine(snapshot: snapshot);
    pregnancyEngine = PregnancyEngine(snapshot: snapshot);
    profileEngine = HealthProfileEngine(
      snapshot: snapshot,
      predictionEngine: cyclePredictionEngine,
      learningEngine: learningEngine,
      ovulationEngine: ovulationEngine,
      stabilityEngine: stabilityEngine,
    );
    insightEngine = InsightEngine(
      snapshot: snapshot,
      predictionEngine: cyclePredictionEngine,
      learningEngine: learningEngine,
      stabilityEngine: stabilityEngine,
      lifestyleEngine: lifestyleEngine,
      riskPatternEngine: riskPatternEngine,
    );
    recommendationEngine = RecommendationEngine(
      snapshot: snapshot,
      predictionEngine: cyclePredictionEngine,
      ovulationEngine: ovulationEngine,
      fertilityEngine: fertilityEngine,
      pmsEngine: pmsEngine,
      lifestyleEngine: lifestyleEngine,
      riskPatternEngine: riskPatternEngine,
    );
    notificationEngine = NotificationIntelligenceEngine(
      snapshot: snapshot,
      predictionEngine: cyclePredictionEngine,
      ovulationEngine: ovulationEngine,
      fertilityEngine: fertilityEngine,
      pmsEngine: pmsEngine,
    );
    timelineEngine = TimelineEngine(snapshot: snapshot);
    analyticsEngine = AnalyticsEngine(
      snapshot: snapshot,
      learningEngine: learningEngine,
      stabilityEngine: stabilityEngine,
      predictionEngine: cyclePredictionEngine,
    );
    contextBuilder = HealthContextBuilder(
      snapshot: snapshot,
      predictionEngine: cyclePredictionEngine,
      ovulationEngine: ovulationEngine,
      fertilityEngine: fertilityEngine,
      pmsEngine: pmsEngine,
      stabilityEngine: stabilityEngine,
      lifestyleEngine: lifestyleEngine,
      insightEngine: insightEngine,
      recommendationEngine: recommendationEngine,
      riskPatternEngine: riskPatternEngine,
      nutritionEngine: nutritionEngine,
      pregnancyEngine: pregnancyEngine,
      profileEngine: profileEngine,
    );
  }

  // ── Convenience Getters ───────────────────────────────────────────────────

  /// Next predicted period start with confidence.
  CyclePrediction? get cyclePrediction => cyclePredictionEngine.predict();

  /// Most-likely ovulation date with probability map.
  OvulationPrediction? get ovulationPrediction => ovulationEngine.predict();

  /// Today's fertility score.
  FertilityScore get todayFertility =>
      fertilityEngine.scoreForDate(DateTime.now());

  /// Fertile window boundaries.
  ({DateTime start, DateTime end, DateTime peak})? get fertileWindow =>
      fertilityEngine.fertileWindow();

  /// Cycle stability result.
  StabilityResult get stability => stabilityEngine.compute();

  /// Lifestyle assessment.
  LifestyleAssessment get lifestyle => lifestyleEngine.assess();

  /// Lifestyle correlation insights.
  List<CorrelationInsight> get correlations => correlationEngine.compute();

  /// Risk patterns detected.
  List<RiskPattern> get riskPatterns => riskPatternEngine.detect();

  /// Personal health profile.
  HealthProfile get healthProfile => profileEngine.compute();

  /// Pregnancy insight (null if not pregnant).
  PregnancyInsight? get pregnancyInsight => pregnancyEngine.compute();

  /// Today's notifications.
  List<SmartNotification> get todayNotifications =>
      notificationEngine.generateForToday();

  /// Health timeline (last 90 days).
  List<TimelineEvent> get healthTimeline =>
      timelineEngine.buildTimeline(maxDays: 90);

  /// Analytics data for charting.
  AnalyticsEngine get analytics => analyticsEngine;

  /// Insights for a given phase.
  List<InsightItem> insights(String phase) => insightEngine.generate(phase);

  /// Recommendations for a given phase.
  List<Recommendation> recommendations(String phase) =>
      recommendationEngine.generate(phase);

  /// Nutrition plan for a given phase.
  NutritionPlan nutritionPlan(String phase) =>
      nutritionEngine.computeForPhase(phase);

  /// PMS prediction for the next period.
  PMSPrediction? pmsPrediction(DateTime nextPeriodStart) =>
      pmsEngine.predict(nextPeriodStart: nextPeriodStart);

  /// Multi-month forecast.
  List<ForecastedCycle> forecast([int count = 6]) =>
      forecastEngine.forecast(count: count);

  /// Full AI health context (for future LLM integration).
  HealthContext healthContext(String phase) => contextBuilder.build(phase);

  /// Fertility score for any specific date.
  FertilityScore fertilityForDate(DateTime date) =>
      fertilityEngine.scoreForDate(date);

  /// Whether a cycle at [index] is irregular relative to average.
  bool isCycleIrregular(int index) =>
      stabilityEngine.isCycleIrregular(index);
}
