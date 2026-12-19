import '../../domain/reproductive/reproductive.dart';
import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';
import 'learning_engine.dart';
import 'stability_engine.dart';
import 'lifestyle_engine.dart';
import 'risk_pattern_engine.dart';

/// Smart insights engine.
///
/// Generates contextual, prioritised insight messages from all
/// engine outputs. Insights range from daily quick-tips to weekly
/// cycle summaries.
class InsightEngine {
  final HealthDataSnapshot snapshot;
  final LearningEngine learningEngine;
  final StabilityEngine stabilityEngine;
  final LifestyleEngine lifestyleEngine;
  final RiskPatternEngine riskPatternEngine;

  InsightEngine({
    required this.snapshot,
    required this.learningEngine,
    required this.stabilityEngine,
    required this.lifestyleEngine,
    required this.riskPatternEngine,
  });

  List<InsightItem> generate(String currentPhase) {
    final insights = <InsightItem>[];
    final now = DateTime.now();

    _addCycleInsights(insights, now);
    _addStabilityInsight(insights);
    _addLifestyleInsights(insights);
    _addSymptomTrendInsights(insights);
    _addFlowPainInsights(insights);
    _addRiskInsights(insights);
    _addPhaseInsights(insights, currentPhase);

    // Sort: high priority first, then by recency
    insights.sort((a, b) {
      final priorityCmp = b.priority.index.compareTo(a.priority.index);
      if (priorityCmp != 0) return priorityCmp;
      return b.timestamp.compareTo(a.timestamp);
    });

    return insights;
  }

  // ── Cycle Prediction Insights ─────────────────────────────────────────────
  void _addCycleInsights(List<InsightItem> out, DateTime now) {
    if (snapshot.isPregnant) return;
    final ssotPredRes = snapshot.ssotPeriodPrediction;
    if (ssotPredRes == null) return;
    final pred = ssotPredRes.value;
    if (pred == null) return; // Suppressed (postpartum or empty history)
    final daysUntil = pred.daysUntilPredictedStart;
    final confVal = switch (ssotPredRes.confidence) {
      ConfidenceLevel.high => 85,
      ConfidenceLevel.moderate => 65,
      ConfidenceLevel.low => 40,
      ConfidenceLevel.insufficientData || null => 25,
    };
    if (daysUntil <= 0) {
      out.add(InsightItem(
        text: pred.isDueToday
            ? 'Your period is expected today. Log your period when it starts.'
            : 'Your period may have started or is overdue. Log your period to keep predictions accurate.',
        category: InsightCategory.cycle,
        priority: InsightPriority.high,
        icon: '🩸',
        timestamp: now,
      ));
    } else if (daysUntil <= 3) {
      out.add(InsightItem(
        text: 'Period expected in $daysUntil day${daysUntil == 1 ? '' : 's'} ($confVal% confidence).',
        category: InsightCategory.cycle,
        priority: InsightPriority.high,
        icon: '📅',
        timestamp: now,
      ));
    } else if (daysUntil <= 7) {
      out.add(InsightItem(
        text: 'Period expected in about $daysUntil days. Plan ahead!',
        category: InsightCategory.cycle,
        priority: InsightPriority.medium,
        icon: '📅',
        timestamp: now,
      ));
    }
  }

  // ── Stability Insight ─────────────────────────────────────────────────────
  void _addStabilityInsight(List<InsightItem> out) {
    final lengths = snapshot.cycleLengths;
    if (lengths.length < 3) return;

    final stability = stabilityEngine.compute();
    final now = DateTime.now();

    if (stability.label == StabilityLabel.highlyIrregular) {
      out.add(InsightItem(
        text: 'Your cycles are highly irregular (stability score: ${stability.score}/100). Consider discussing this with your doctor.',
        category: InsightCategory.health,
        priority: InsightPriority.high,
        icon: '⚠️',
        timestamp: now,
      ));
    } else if (stability.label == StabilityLabel.irregular) {
      out.add(InsightItem(
        text: 'Your cycles show some irregularity. Tracking more data will improve your predictions.',
        category: InsightCategory.cycle,
        priority: InsightPriority.medium,
        icon: '📊',
        timestamp: now,
      ));
    } else if (stability.label == StabilityLabel.highlyStable) {
      out.add(InsightItem(
        text: 'Your cycles are very consistent! Predictions are highly reliable.',
        category: InsightCategory.cycle,
        priority: InsightPriority.low,
        icon: '✅',
        timestamp: now,
      ));
    }

    if (stability.trend == 'improving') {
      out.add(InsightItem(
        text: 'Great news — your cycle regularity has been improving over time.',
        category: InsightCategory.cycle,
        priority: InsightPriority.low,
        icon: '📈',
        timestamp: now,
      ));
    }
  }

  // ── Lifestyle Insights ────────────────────────────────────────────────────
  void _addLifestyleInsights(List<InsightItem> out) {
    final now = DateTime.now();
    final assessment = lifestyleEngine.assess();

    if (assessment.sleepScore < 40) {
      out.add(InsightItem(
        text: 'You\'ve been sleeping less than optimal lately. Poor sleep can affect your cycle timing.',
        category: InsightCategory.lifestyle,
        priority: InsightPriority.medium,
        icon: '😴',
        timestamp: now,
      ));
    }
    if (assessment.stressScore < 35) {
      out.add(InsightItem(
        text: 'High stress detected this week. Stress is a common cause of cycle delays.',
        category: InsightCategory.lifestyle,
        priority: InsightPriority.medium,
        icon: '🧘',
        timestamp: now,
      ));
    }
    if (assessment.activityScore < 25) {
      out.add(InsightItem(
        text: 'You haven\'t logged much activity recently. Gentle movement supports hormonal balance.',
        category: InsightCategory.lifestyle,
        priority: InsightPriority.low,
        icon: '🚶',
        timestamp: now,
      ));
    }
  }

  // ── Symptom Trend Insights ────────────────────────────────────────────────
  void _addSymptomTrendInsights(List<InsightItem> out) {
    final now = DateTime.now();
    final trend = learningEngine.trendDirection;
    final cycleLengths = snapshot.cycleLengths;
    if (cycleLengths.length < 3) return;

    if (trend == 'lengthening') {
      out.add(InsightItem(
        text: 'Your cycles have been getting longer recently. This can be normal but worth noting.',
        category: InsightCategory.cycle,
        priority: InsightPriority.low,
        icon: '📏',
        timestamp: now,
      ));
    }
  }

  // ── Flow & Pain Insights ──────────────────────────────────────────────────
  void _addFlowPainInsights(List<InsightItem> out) {
    final now = DateTime.now();
    final painTrend = learningEngine.painTrend;
    final flowTrend = learningEngine.flowTrend;

    if (painTrend == 'worsening') {
      out.add(InsightItem(
        text: 'Your period pain has been increasing over recent cycles. Consider speaking with your doctor.',
        category: InsightCategory.health,
        priority: InsightPriority.high,
        icon: '😣',
        timestamp: now,
      ));
    } else if (painTrend == 'improving') {
      out.add(InsightItem(
        text: 'Your period pain has been getting better cycle over cycle. Keep it up! 🌟',
        category: InsightCategory.health,
        priority: InsightPriority.low,
        icon: '🌟',
        timestamp: now,
      ));
    }

    if (flowTrend == 'heavier') {
      out.add(InsightItem(
        text: 'Your flow has been heavier in recent cycles. Stay hydrated and replenish iron.',
        category: InsightCategory.health,
        priority: InsightPriority.medium,
        icon: '🩸',
        timestamp: now,
      ));
    }
  }

  // ── Risk Pattern Insights ─────────────────────────────────────────────────
  void _addRiskInsights(List<InsightItem> out) {
    final patterns = riskPatternEngine.detect();
    final now = DateTime.now();

    for (final pattern in patterns.take(2)) {
      // Only surface top 2 patterns
      if (pattern.confidence >= 0.4) {
        out.add(InsightItem(
          text: '${pattern.name} detected (${(pattern.confidence * 100).round()}% confidence). ${pattern.disclaimer}',
          category: InsightCategory.health,
          priority: InsightPriority.high,
          icon: '🔍',
          timestamp: now,
        ));
      }
    }
  }

  // ── Phase Insights ────────────────────────────────────────────────────────
  void _addPhaseInsights(List<InsightItem> out, String phase) {
    final now = DateTime.now();
    final phaseInsights = <String, ({String text, String icon})>{
      'menstrual': (
        text: 'Rest and warmth support your body during menstruation.',
        icon: '🌙'
      ),
      'follicular': (
        text: 'Energy is rising — great time for new projects and workouts.',
        icon: '🌱'
      ),
      'ovulation': (
        text: 'You\'re at peak energy and fertility. Social and creative activities flourish now.',
        icon: '✨'
      ),
      'luteal': (
        text: 'Energy may start to dip. Focus on nourishing foods and self-care.',
        icon: '🍂'
      ),
    };

    final info = phaseInsights[phase.toLowerCase()];
    if (info != null) {
      out.add(InsightItem(
        text: info.text,
        category: InsightCategory.cycle,
        priority: InsightPriority.low,
        icon: info.icon,
        timestamp: now,
      ));
    }
  }
}
