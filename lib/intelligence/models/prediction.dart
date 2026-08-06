/// Shared prediction and intelligence types used by all engines.
///
/// Every prediction includes a [confidence] score (0.0–1.0) so the UI
/// and downstream engines can reason about certainty without coupling
/// to a specific engine's internals.

// ─── Generic Prediction Wrapper ──────────────────────────────────────────────

/// A prediction produced by an intelligence engine.
class Prediction<T> {
  final T value;

  /// Confidence in the prediction, 0.0 (no confidence) to 1.0 (certain).
  final double confidence;

  /// Human-readable name of the engine that produced this prediction.
  final String source;

  const Prediction({
    required this.value,
    required this.confidence,
    required this.source,
  });

  @override
  String toString() => 'Prediction($value, confidence: ${(confidence * 100).toStringAsFixed(0)}%, source: $source)';
}

// ─── Cycle Prediction ────────────────────────────────────────────────────────

class CyclePrediction {
  final DateTime predictedStartDate;
  final DateTime earliestExpected;
  final DateTime latestExpected;

  /// 0.0–1.0
  final double confidence;

  /// Positive = expected late, negative = expected early.
  final int expectedDelayDays;

  /// 0–100 stability score for the overall cycle pattern.
  final int cycleStabilityScore;

  /// The weighted average cycle length used by the engine.
  final double weightedAverageCycleLength;

  const CyclePrediction({
    required this.predictedStartDate,
    required this.earliestExpected,
    required this.latestExpected,
    required this.confidence,
    this.expectedDelayDays = 0,
    this.cycleStabilityScore = 50,
    this.weightedAverageCycleLength = 28.0,
  });
}

// ─── Ovulation Prediction ────────────────────────────────────────────────────

class OvulationPrediction {
  /// Probability of ovulation for each date (0.0–1.0).
  final Map<DateTime, double> probabilityByDay;

  /// The single most-likely ovulation date.
  final DateTime peakDay;

  /// Overall confidence in the prediction.
  final double confidence;

  const OvulationPrediction({
    required this.probabilityByDay,
    required this.peakDay,
    required this.confidence,
  });
}

// ─── Fertility Score ─────────────────────────────────────────────────────────

enum FertilityLevel { low, medium, high, peak }

class FertilityScore {
  final FertilityLevel level;

  /// 0–100 score.
  final int score;

  /// 0.0–1.0
  final double confidence;

  const FertilityScore({
    required this.level,
    required this.score,
    required this.confidence,
  });

  String get icon {
    switch (level) {
      case FertilityLevel.low: return '📉';
      case FertilityLevel.medium: return '📈';
      case FertilityLevel.high: return '✨';
      case FertilityLevel.peak: return '🌸';
    }
  }

  String get levelLabel {
    switch (level) {
      case FertilityLevel.low: return 'Low';
      case FertilityLevel.medium: return 'Medium';
      case FertilityLevel.high: return 'High';
      case FertilityLevel.peak: return 'Peak';
    }
  }
}

// ─── PMS / Symptom Prediction ────────────────────────────────────────────────

class SymptomPrediction {
  final String symptom;

  /// How many days before period this symptom typically appears.
  final int daysBefore;

  /// Probability of this symptom occurring (0.0–1.0).
  final double probability;

  const SymptomPrediction({
    required this.symptom,
    required this.daysBefore,
    required this.probability,
  });
}

class PMSPrediction {
  final DateTime windowStart;
  final DateTime windowEnd;
  final List<SymptomPrediction> symptoms;
  final double confidence;

  const PMSPrediction({
    required this.windowStart,
    required this.windowEnd,
    required this.symptoms,
    required this.confidence,
  });
}

// ─── Stability ───────────────────────────────────────────────────────────────

enum StabilityLabel {
  highlyStable,
  stable,
  moderatelyVariable,
  irregular,
  highlyIrregular,
}

class StabilityResult {
  /// 0–100.
  final int score;

  final StabilityLabel label;

  /// Whether stability is improving, declining, or flat.
  final String trend; // 'improving' | 'stable' | 'declining'

  /// Coefficient of variation (%).
  final double coefficientOfVariation;

  const StabilityResult({
    required this.score,
    required this.label,
    required this.trend,
    required this.coefficientOfVariation,
  });

  String get labelText {
    switch (label) {
      case StabilityLabel.highlyStable:
        return 'Highly Stable';
      case StabilityLabel.stable:
        return 'Stable';
      case StabilityLabel.moderatelyVariable:
        return 'Moderately Variable';
      case StabilityLabel.irregular:
        return 'Irregular';
      case StabilityLabel.highlyIrregular:
        return 'Highly Irregular';
    }
  }
}

// ─── Forecast ────────────────────────────────────────────────────────────────

class ForecastedCycle {
  final DateTime predictedStart;
  final DateTime predictedEnd;

  /// Confidence decreases for further-out predictions.
  final double confidence;

  /// 1 = next cycle, 2 = the one after, etc.
  final int cycleNumber;

  const ForecastedCycle({
    required this.predictedStart,
    required this.predictedEnd,
    required this.confidence,
    required this.cycleNumber,
  });
}

// ─── Insights ────────────────────────────────────────────────────────────────

enum InsightCategory { cycle, fertility, pms, lifestyle, health, pregnancy }
enum InsightPriority { low, medium, high }

class InsightItem {
  final String text;
  final InsightCategory category;
  final InsightPriority priority;
  final String icon; // emoji
  final DateTime timestamp;

  const InsightItem({
    required this.text,
    required this.category,
    this.priority = InsightPriority.medium,
    this.icon = '💡',
    required this.timestamp,
  });
}

// ─── Recommendations ─────────────────────────────────────────────────────────

enum RecommendationCategory {
  exercise,
  hydration,
  nutrition,
  doctorVisit,
  rest,
  meditation,
  tracking,
  selfCare,
}

class Recommendation {
  final String text;
  final RecommendationCategory category;
  final InsightPriority priority;
  final String icon; // emoji
  final String? actionLabel; // e.g. "Log now", "Learn more"

  const Recommendation({
    required this.text,
    required this.category,
    this.priority = InsightPriority.medium,
    this.icon = '✨',
    this.actionLabel,
  });
}

// ─── Risk Patterns ───────────────────────────────────────────────────────────

class RiskPattern {
  final String name; // e.g. "Possible PCOS Pattern"
  final double confidence; // 0.0–1.0
  final List<String> matchedFactors;
  final String disclaimer;

  const RiskPattern({
    required this.name,
    required this.confidence,
    required this.matchedFactors,
    this.disclaimer = 'Bloom is not a diagnostic tool. Please consult a healthcare provider.',
  });
}

// ─── Correlations ────────────────────────────────────────────────────────────

enum CorrelationStrength { weak, moderate, strong }

class CorrelationInsight {
  final String factor; // sleep, stress, exercise, weight, travel
  final String effect; // description of the observed correlation
  final CorrelationStrength strength;
  final double confidence;

  const CorrelationInsight({
    required this.factor,
    required this.effect,
    required this.strength,
    required this.confidence,
  });
}

// ─── Nutrition ───────────────────────────────────────────────────────────────

class NutritionPlan {
  final String phase; // menstrual, follicular, ovulation, luteal, pregnancy
  final List<String> foods;
  final int hydrationGoalMl;
  final List<String> supplements;
  final List<String> mealIdeas;
  final List<String> micronutrients;

  const NutritionPlan({
    required this.phase,
    required this.foods,
    required this.hydrationGoalMl,
    required this.supplements,
    required this.mealIdeas,
    required this.micronutrients,
  });
}

// ─── Pregnancy Intelligence ──────────────────────────────────────────────────

class PregnancyInsight {
  final int currentWeek;
  final int currentTrimester;
  final String babySize; // fruit comparison
  final String babyWeight;
  final String babyLength;
  final List<String> developmentalMilestones;
  final List<String> suggestedAppointments;
  final List<String> warningSignsForWeek;
  final List<String> nutritionTips;
  final List<String> exerciseTips;
  final String dailyInsight;
  final DateTime? dueDate;
  final int daysUntilDue;

  const PregnancyInsight({
    required this.currentWeek,
    required this.currentTrimester,
    required this.babySize,
    required this.babyWeight,
    required this.babyLength,
    required this.developmentalMilestones,
    required this.suggestedAppointments,
    required this.warningSignsForWeek,
    required this.nutritionTips,
    required this.exerciseTips,
    required this.dailyInsight,
    this.dueDate,
    this.daysUntilDue = 0,
  });
}

// ─── Smart Notifications ─────────────────────────────────────────────────────

class SmartNotification {
  final String title;
  final String body;
  final DateTime scheduledTime;
  final InsightPriority priority;
  final String? actionRoute; // deep link route

  const SmartNotification({
    required this.title,
    required this.body,
    required this.scheduledTime,
    this.priority = InsightPriority.medium,
    this.actionRoute,
  });
}

// ─── Health Profile ──────────────────────────────────────────────────────────

class HealthProfile {
  final double averageCycleLength;
  final double averagePeriodLength;
  final int cycleStabilityScore;
  final String painSeverityTrend; // improving, stable, worsening
  final String flowTrend;
  final String moodTrend;
  final String sleepTrend;
  final String stressTrend;
  final double predictionAccuracy; // 0.0–1.0
  final double ovulationConfidence;
  final double fertilityConfidence;
  final int totalCyclesTracked;

  const HealthProfile({
    required this.averageCycleLength,
    required this.averagePeriodLength,
    required this.cycleStabilityScore,
    required this.painSeverityTrend,
    required this.flowTrend,
    required this.moodTrend,
    required this.sleepTrend,
    required this.stressTrend,
    required this.predictionAccuracy,
    required this.ovulationConfidence,
    required this.fertilityConfidence,
    required this.totalCyclesTracked,
  });
}

// ─── Timeline ────────────────────────────────────────────────────────────────

enum TimelineEventType {
  periodStart,
  periodEnd,
  ovulation,
  fertileWindow,
  pmsStart,
  symptomLogged,
  moodLogged,
  stressSpike,
  sleepChange,
  weightChange,
  exerciseLogged,
  travelDetected,
  predictionUpdated,
  cycleCompleted,
}

class TimelineEvent {
  final DateTime date;
  final TimelineEventType type;
  final String description;
  final String icon; // emoji
  final List<String> connectedEventIds;

  const TimelineEvent({
    required this.date,
    required this.type,
    required this.description,
    this.icon = '📌',
    this.connectedEventIds = const [],
  });
}

// ─── Lifestyle Assessment ────────────────────────────────────────────────────

class LifestyleAssessment {
  /// 0–100 scores for each factor.
  final int sleepScore;
  final int stressScore;
  final int activityScore;
  final int overallScore;

  /// Adjustments the lifestyle engine recommends to predictions.
  final List<String> adjustments;

  const LifestyleAssessment({
    required this.sleepScore,
    required this.stressScore,
    required this.activityScore,
    required this.overallScore,
    required this.adjustments,
  });
}

// ─── Health Context (for future AI) ──────────────────────────────────────────

class HealthContext {
  final String currentPhase;
  final CyclePrediction? cyclePrediction;
  final OvulationPrediction? ovulationPrediction;
  final FertilityScore? todayFertility;
  final PMSPrediction? pmsPrediction;
  final StabilityResult? stability;
  final HealthProfile? profile;
  final List<InsightItem> insights;
  final List<Recommendation> recommendations;
  final List<RiskPattern> riskPatterns;
  final NutritionPlan? nutritionPlan;
  final LifestyleAssessment? lifestyle;
  final PregnancyInsight? pregnancy;

  const HealthContext({
    required this.currentPhase,
    this.cyclePrediction,
    this.ovulationPrediction,
    this.todayFertility,
    this.pmsPrediction,
    this.stability,
    this.profile,
    this.insights = const [],
    this.recommendations = const [],
    this.riskPatterns = const [],
    this.nutritionPlan,
    this.lifestyle,
    this.pregnancy,
  });

  Map<String, dynamic> toJson() => {
    'currentPhase': currentPhase,
    'cyclePrediction': cyclePrediction != null
        ? {
            'predictedStart': cyclePrediction!.predictedStartDate.toIso8601String(),
            'confidence': cyclePrediction!.confidence,
            'stabilityScore': cyclePrediction!.cycleStabilityScore,
          }
        : null,
    'stability': stability != null
        ? {
            'score': stability!.score,
            'label': stability!.labelText,
            'trend': stability!.trend,
          }
        : null,
    'insights': insights.map((i) => i.text).toList(),
    'recommendations': recommendations.map((r) => r.text).toList(),
    'riskPatterns': riskPatterns.map((r) => {'name': r.name, 'confidence': r.confidence}).toList(),
  };
}
