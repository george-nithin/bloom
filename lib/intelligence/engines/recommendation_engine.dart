import '../../domain/reproductive/reproductive.dart';
import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';
import 'pms_engine.dart';
import 'lifestyle_engine.dart';
import 'risk_pattern_engine.dart';

/// Recommendation engine.
///
/// Combines outputs from all engines to generate actionable,
/// phase-aware recommendations the user can act on today.
class RecommendationEngine {
  final HealthDataSnapshot snapshot;
  final PMSEngine pmsEngine;
  final LifestyleEngine lifestyleEngine;
  final RiskPatternEngine riskPatternEngine;

  RecommendationEngine({
    required this.snapshot,
    required this.pmsEngine,
    required this.lifestyleEngine,
    required this.riskPatternEngine,
  });

  List<Recommendation> generate(String currentPhase) {
    final recs = <Recommendation>[];
    final now = DateTime.now();

    _addLoggingRecs(recs, now);
    _addPhaseRecs(recs, currentPhase);
    _addFertilityRecs(recs, now);
    _addPMSRecs(recs, now);
    _addLifestyleRecs(recs);
    _addRiskRecs(recs);

    // Sort by priority
    recs.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    return recs;
  }

  // ── Logging Recommendations ───────────────────────────────────────────────
  void _addLoggingRecs(List<Recommendation> out, DateTime now) {
    // If no log for today, suggest logging
    final todayLog = snapshot.logForDateTime(now);
    if (todayLog == null) {
      out.add(const Recommendation(
        text: 'Log your symptoms, mood, and flow today to improve your predictions',
        category: RecommendationCategory.tracking,
        priority: InsightPriority.high,
        icon: '📝',
        actionLabel: 'Log now',
      ));
    } else {
      // If no temperature logged
      if (todayLog.temperature == null) {
        out.add(const Recommendation(
          text: 'Log your basal body temperature for more accurate ovulation tracking',
          category: RecommendationCategory.tracking,
          priority: InsightPriority.medium,
          icon: '🌡️',
          actionLabel: 'Add temperature',
        ));
      }
    }

    // Check for gaps in logging (3+ days without a log)
    int gapDays = 0;
    for (int d = 1; d <= 5; d++) {
      final log = snapshot.logForDateTime(now.subtract(Duration(days: d)));
      if (log == null) gapDays++;
    }
    if (gapDays >= 3) {
      out.add(Recommendation(
        text: 'You haven\'t logged for $gapDays days. Regular logging gives much better predictions',
        category: RecommendationCategory.tracking,
        priority: InsightPriority.high,
        icon: '📊',
        actionLabel: 'Log now',
      ));
    }
  }

  // ── Phase-Based Recommendations ───────────────────────────────────────────
  void _addPhaseRecs(List<Recommendation> out, String phase) {
    switch (phase.toLowerCase()) {
      case 'menstrual':
        out.addAll([
          const Recommendation(
            text: 'Stay warm and hydrated — your body is working hard',
            category: RecommendationCategory.selfCare,
            priority: InsightPriority.medium,
            icon: '🍵',
          ),
          const Recommendation(
            text: 'Gentle yoga or walking is ideal during menstruation',
            category: RecommendationCategory.exercise,
            priority: InsightPriority.low,
            icon: '🧘‍♀️',
          ),
          const Recommendation(
            text: 'Iron-rich foods help replenish what you lose during your period',
            category: RecommendationCategory.nutrition,
            priority: InsightPriority.medium,
            icon: '🥦',
          ),
        ]);
        break;
      case 'follicular':
        out.addAll([
          const Recommendation(
            text: 'Energy is rising — try a new workout routine this week',
            category: RecommendationCategory.exercise,
            priority: InsightPriority.low,
            icon: '💪',
          ),
          const Recommendation(
            text: 'Eat fermented and protein-rich foods to support your follicles',
            category: RecommendationCategory.nutrition,
            priority: InsightPriority.low,
            icon: '🥗',
          ),
        ]);
        break;
      case 'ovulation':
        out.addAll([
          const Recommendation(
            text: 'Peak energy — great day for exercise and social activities',
            category: RecommendationCategory.exercise,
            priority: InsightPriority.low,
            icon: '✨',
          ),
          const Recommendation(
            text: 'Eat antioxidant-rich foods today to support egg health',
            category: RecommendationCategory.nutrition,
            priority: InsightPriority.low,
            icon: '🫐',
          ),
        ]);
        break;
      case 'luteal':
        out.addAll([
          const Recommendation(
            text: 'Magnesium-rich foods help reduce PMS symptoms',
            category: RecommendationCategory.nutrition,
            priority: InsightPriority.medium,
            icon: '🍫',
          ),
          const Recommendation(
            text: 'Reduce caffeine and salt to ease bloating',
            category: RecommendationCategory.nutrition,
            priority: InsightPriority.medium,
            icon: '🚫',
          ),
          const Recommendation(
            text: 'This is a great time for journaling and reflective practices',
            category: RecommendationCategory.selfCare,
            priority: InsightPriority.low,
            icon: '📔',
          ),
        ]);
        break;
    }
  }

  // ── Fertility Recommendations ─────────────────────────────────────────────
  void _addFertilityRecs(List<Recommendation> out, DateTime now) {
    if (!snapshot.tryingToConceive || snapshot.isPregnant) return;

    final ssotDay = snapshot.ssotDayState;
    if (ssotDay == null) return;
    if (snapshot.ssotPeriodPrediction != null &&
        snapshot.ssotPeriodPrediction!.value == null) {
      return; // Suppressed (postpartum or empty history)
    }
    final band = ssotDay.fertilityBand.value;
    if (band == FertilityBand.peak) {
      out.add(const Recommendation(
        text: 'Today is your peak fertile day! This is the best time to try to conceive.',
        category: RecommendationCategory.tracking,
        priority: InsightPriority.high,
        icon: '💫',
      ));
    } else if (band == FertilityBand.high) {
      out.add(const Recommendation(
        text: 'You\'re in your high-fertility window. Log your BBT and cervical mucus today.',
        category: RecommendationCategory.tracking,
        priority: InsightPriority.high,
        icon: '🌸',
        actionLabel: 'Log now',
      ));
    }
  }

  // ── PMS Recommendations ───────────────────────────────────────────────────
  void _addPMSRecs(List<Recommendation> out, DateTime now) {
    if (snapshot.isPregnant) return;
    final pred = snapshot.ssotPeriodPrediction?.value;
    if (pred == null) return;
    final nextPeriodStart = DateTime(
      pred.predictedStartDate.year,
      pred.predictedStartDate.month,
      pred.predictedStartDate.day,
    );

    final pmsPrediction = pmsEngine.predict(
      nextPeriodStart: nextPeriodStart,
    );
    if (pmsPrediction == null) return;

    if (now.isAfter(pmsPrediction.windowStart) &&
        now.isBefore(pmsPrediction.windowEnd)) {
      out.add(const Recommendation(
        text: 'You\'re in your PMS window — be gentle with yourself today',
        category: RecommendationCategory.selfCare,
        priority: InsightPriority.medium,
        icon: '💙',
      ));
      if (pmsPrediction.symptoms.isNotEmpty) {
        final topSymptom = pmsPrediction.symptoms.first.symptom;
        out.add(Recommendation(
          text: '$topSymptom often appears around this time — plan ahead',
          category: RecommendationCategory.selfCare,
          priority: InsightPriority.medium,
          icon: '🗓️',
        ));
      }
    }
  }

  // ── Lifestyle Recommendations ─────────────────────────────────────────────
  void _addLifestyleRecs(List<Recommendation> out) {
    final assessment = lifestyleEngine.assess();

    if (assessment.sleepScore < 40) {
      out.add(const Recommendation(
        text: 'Aim for 7-9 hours of sleep — it directly affects your hormonal balance',
        category: RecommendationCategory.rest,
        priority: InsightPriority.medium,
        icon: '😴',
      ));
    }
    if (assessment.stressScore < 35) {
      out.add(const Recommendation(
        text: 'Try a 5-minute meditation to help manage stress and support your cycle',
        category: RecommendationCategory.meditation,
        priority: InsightPriority.medium,
        icon: '🧘‍♀️',
        actionLabel: 'Start now',
      ));
    }
    if (assessment.overallScore < snapshot.dailyLogs.values
        .where((l) => l.waterIntake != null)
        .fold(0, (sum, l) => sum + (l.waterIntake ?? 0)) ~/
        snapshot.dailyLogs.length.clamp(1, 1000)) {
      // Simple hydration reminder
      out.add(const Recommendation(
        text: 'Log your water intake — staying hydrated supports your cycle health',
        category: RecommendationCategory.hydration,
        priority: InsightPriority.low,
        icon: '💧',
      ));
    }
  }

  // ── Risk-Based Recommendations ────────────────────────────────────────────
  void _addRiskRecs(List<Recommendation> out) {
    final patterns = riskPatternEngine.detect();
    for (final pattern in patterns) {
      if (pattern.confidence >= 0.5) {
        out.add(Recommendation(
          text: 'A "${pattern.name}" has been detected. Consider discussing this with a healthcare provider.',
          category: RecommendationCategory.doctorVisit,
          priority: InsightPriority.high,
          icon: '🏥',
          actionLabel: 'Learn more',
        ));
        break; // Only one doctor visit rec
      }
    }
  }
}
