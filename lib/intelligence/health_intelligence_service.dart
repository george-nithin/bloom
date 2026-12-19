import '../../domain/reproductive/reproductive.dart';
import 'models/health_data_snapshot.dart';
import 'models/prediction.dart';
import 'data/pregnancy_data.dart';
import 'engines/learning_engine.dart';
import 'engines/pms_engine.dart';
import 'engines/stability_engine.dart';
import 'engines/forecast_engine.dart';
import 'engines/lifestyle_correlation_engine.dart';
import 'engines/lifestyle_engine.dart';
import 'engines/insight_engine.dart';
import 'engines/recommendation_engine.dart';
import 'engines/risk_pattern_engine.dart';
import 'engines/nutrition_engine.dart';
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
  late final LearningEngine learningEngine;
  late final PMSEngine pmsEngine;
  late final StabilityEngine stabilityEngine;
  late final ForecastEngine forecastEngine;
  late final LifestyleCorrelationEngine correlationEngine;
  late final LifestyleEngine lifestyleEngine;
  late final InsightEngine insightEngine;
  late final RecommendationEngine recommendationEngine;
  late final RiskPatternEngine riskPatternEngine;
  late final NutritionEngine nutritionEngine;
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
    learningEngine = LearningEngine(snapshot: snapshot);
    pmsEngine = PMSEngine(snapshot: snapshot);
    stabilityEngine = StabilityEngine(snapshot: snapshot);
    forecastEngine = ForecastEngine(
      snapshot: snapshot,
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
    profileEngine = HealthProfileEngine(
      snapshot: snapshot,
      learningEngine: learningEngine,
      stabilityEngine: stabilityEngine,
    );
    insightEngine = InsightEngine(
      snapshot: snapshot,
      learningEngine: learningEngine,
      stabilityEngine: stabilityEngine,
      lifestyleEngine: lifestyleEngine,
      riskPatternEngine: riskPatternEngine,
    );
    recommendationEngine = RecommendationEngine(
      snapshot: snapshot,
      pmsEngine: pmsEngine,
      lifestyleEngine: lifestyleEngine,
      riskPatternEngine: riskPatternEngine,
    );
    notificationEngine = NotificationIntelligenceEngine(
      snapshot: snapshot,
      pmsEngine: pmsEngine,
    );
    timelineEngine = TimelineEngine(snapshot: snapshot);
    analyticsEngine = AnalyticsEngine(
      snapshot: snapshot,
      learningEngine: learningEngine,
      stabilityEngine: stabilityEngine,
    );
    contextBuilder = HealthContextBuilder(
      snapshot: snapshot,
      pmsEngine: pmsEngine,
      stabilityEngine: stabilityEngine,
      lifestyleEngine: lifestyleEngine,
      insightEngine: insightEngine,
      recommendationEngine: recommendationEngine,
      riskPatternEngine: riskPatternEngine,
      nutritionEngine: nutritionEngine,
      profileEngine: profileEngine,
    );
  }

  // ── Convenience Getters ───────────────────────────────────────────────────

  double _confidenceToDouble(ConfidenceLevel? level) {
    return switch (level) {
      ConfidenceLevel.high => 0.85,
      ConfidenceLevel.moderate => 0.65,
      ConfidenceLevel.low => 0.40,
      ConfidenceLevel.insufficientData || null => 0.25,
    };
  }

  /// Next predicted period start with confidence (exclusively from SSOT on
  /// [snapshot]; suppressed during pregnancy & pre-first-period postpartum).
  CyclePrediction? get cyclePrediction {
    if (snapshot.isPregnant) return null;
    final ssotPredRes = snapshot.ssotPeriodPrediction;
    final pred = ssotPredRes?.value;
    if (ssotPredRes == null || pred == null) return null;
    final d = pred.predictedStartDate;
    final start = DateTime(d.year, d.month, d.day);
    final stats = snapshot.ssotStatistics?.value;
    final avgLen = (stats?.effectiveCycleLength ?? snapshot.averageCycleLength)
        .toDouble();
    return CyclePrediction(
      predictedStartDate: start,
      earliestExpected: DateTime(
        pred.earliestExpectedDate.year,
        pred.earliestExpectedDate.month,
        pred.earliestExpectedDate.day,
      ),
      latestExpected: DateTime(
        pred.latestExpectedDate.year,
        pred.latestExpectedDate.month,
        pred.latestExpectedDate.day,
      ),
      confidence: _confidenceToDouble(ssotPredRes.confidence),
      expectedDelayDays: pred.lateStatus.isLate ? pred.lateStatus.daysLate : 0,
      weightedAverageCycleLength: avgLen,
    );
  }

  /// Most-likely ovulation date (exclusively from SSOT on [snapshot];
  /// no single-LH shifting; suppressed during pregnancy & postpartum).
  OvulationPrediction? get ovulationPrediction {
    if (snapshot.isPregnant) return null;
    final ssotOvRes = snapshot.ssotOvulation;
    final ov = ssotOvRes?.value;
    if (ssotOvRes == null || ov == null) return null;
    final d = ov.estimatedOvulationDate;
    final peakDay = DateTime(d.year, d.month, d.day);
    return OvulationPrediction(
      peakDay: peakDay,
      probabilityByDay: {peakDay: 1.0},
      confidence: _confidenceToDouble(ssotOvRes.confidence),
    );
  }

  /// Today's fertility classification (exclusively from SSOT qualitative
  /// [FertilityBand] on [snapshot]; never invents probabilities).
  FertilityScore get todayFertility {
    final dayState = snapshot.ssotDayState;
    if (dayState == null) {
      return const FertilityScore(
        score: 10,
        level: FertilityLevel.low,
        confidence: 0.25,
      );
    }
    final band = dayState.fertilityBand.value;
    final conf = _confidenceToDouble(dayState.fertilityBand.confidence);
    return switch (band) {
      FertilityBand.peak => FertilityScore(
          score: 90,
          level: FertilityLevel.peak,
          confidence: conf,
        ),
      FertilityBand.high => FertilityScore(
          score: 75,
          level: FertilityLevel.high,
          confidence: conf,
        ),
      FertilityBand.moderate => FertilityScore(
          score: 50,
          level: FertilityLevel.medium,
          confidence: conf,
        ),
      FertilityBand.low || null => FertilityScore(
          score: 10,
          level: FertilityLevel.low,
          confidence: conf,
        ),
    };
  }

  /// Fertile window boundaries (`O-5..O` exclusively from SSOT on [snapshot];
  /// suppressed during pregnancy & pre-first-period postpartum).
  ({DateTime start, DateTime end, DateTime peak})? get fertileWindow {
    if (snapshot.isPregnant) return null;
    final win = snapshot.ssotFertileWindow?.value;
    if (win == null) return null;
    return (
      start: DateTime(win.start.year, win.start.month, win.start.day),
      end: DateTime(win.end.year, win.end.month, win.end.day),
      peak: DateTime(
        win.estimatedOvulationDate.year,
        win.estimatedOvulationDate.month,
        win.estimatedOvulationDate.day,
      ),
    );
  }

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

  /// Pregnancy insight (null if not pregnant or SSOT pregnancy data is absent;
  /// anchored exclusively to SSOT gestational age, ACOG trimester, and
  /// confirmed-EDD precedence, enriched with static copy from [PregnancyData]).
  PregnancyInsight? get pregnancyInsight {
    final ssotPreg = snapshot.ssotPregnancy?.value;
    if (ssotPreg == null || !ssotPreg.isPregnant) return null;
    final ga = ssotPreg.gestationalAge;
    final edd = ssotPreg.estimatedDueDate?.value;
    if (ga == null || edd == null) return null;
    final trimesterNum = switch (ga.trimester) {
      Trimester.first => 1,
      Trimester.second => 2,
      Trimester.third => 3,
    };
    return PregnancyData.buildInsight(
      week: ga.displayWeek,
      trimester: trimesterNum,
      dueDate: DateTime(edd.year, edd.month, edd.day),
      daysUntilDue: ga.daysUntilDue,
    );
  }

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

  /// Fertility classification for any specific date (exclusively from SSOT
  /// 6-day `O-5..O` [FertilityWindowCalculator] on [snapshot]; suppressed
  /// during pregnancy & pre-first-period postpartum).
  FertilityScore fertilityForDate(DateTime date) {
    final ssotWin = snapshot.ssotFertileWindow;
    if (snapshot.isPregnant || ssotWin == null || ssotWin.value == null) {
      return const FertilityScore(
        score: 10,
        level: FertilityLevel.low,
        confidence: 0.25,
      );
    }
    final bandRes = const FertilityWindowCalculator().bandForDate(
      date: CalendarDate.fromDateTime(date),
      windowResult: ssotWin,
      isBleedingDay: false,
    );
    final conf = _confidenceToDouble(bandRes.confidence);
    return switch (bandRes.value) {
      FertilityBand.peak => FertilityScore(
          score: 90,
          level: FertilityLevel.peak,
          confidence: conf,
        ),
      FertilityBand.high => FertilityScore(
          score: 75,
          level: FertilityLevel.high,
          confidence: conf,
        ),
      FertilityBand.moderate => FertilityScore(
          score: 50,
          level: FertilityLevel.medium,
          confidence: conf,
        ),
      FertilityBand.low || null => FertilityScore(
          score: 10,
          level: FertilityLevel.low,
          confidence: conf,
        ),
    };
  }

  /// Whether a cycle at [index] is irregular relative to average.
  bool isCycleIrregular(int index) =>
      stabilityEngine.isCycleIrregular(index);
}
