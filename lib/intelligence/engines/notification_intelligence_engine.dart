import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';
import 'cycle_prediction_engine.dart';
import 'ovulation_engine.dart';
import 'fertility_engine.dart';
import 'pms_engine.dart';

/// Context-aware notification intelligence engine.
///
/// Replaces static reminder schedules with dynamic, personalised
/// notifications based on what's actually happening in the user's cycle.
class NotificationIntelligenceEngine {
  final HealthDataSnapshot snapshot;
  final CyclePredictionEngine predictionEngine;
  final OvulationEngine ovulationEngine;
  final FertilityEngine fertilityEngine;
  final PMSEngine pmsEngine;

  NotificationIntelligenceEngine({
    required this.snapshot,
    required this.predictionEngine,
    required this.ovulationEngine,
    required this.fertilityEngine,
    required this.pmsEngine,
  });

  List<SmartNotification> generateForToday() {
    final now = DateTime.now();
    final notifications = <SmartNotification>[];

    _addPeriodNotifications(notifications, now);
    _addOvulationNotifications(notifications, now);
    _addFertilityNotifications(notifications, now);
    _addPMSNotifications(notifications, now);
    _addLoggingReminders(notifications, now);

    // Sort by priority then scheduled time
    notifications.sort((a, b) {
      final p = b.priority.index.compareTo(a.priority.index);
      if (p != 0) return p;
      return a.scheduledTime.compareTo(b.scheduledTime);
    });

    return notifications;
  }

  // ── Period Approach Notifications ────────────────────────────────────────
  void _addPeriodNotifications(List<SmartNotification> out, DateTime now) {
    final prediction = predictionEngine.predict();
    if (prediction == null) return;

    final daysUntil = prediction.predictedStartDate.difference(now).inDays;

    if (daysUntil == 3) {
      out.add(SmartNotification(
        title: 'Period Expected in 3 Days',
        body: 'Based on your cycle history, your period should start around ${_formatDate(prediction.predictedStartDate)}. Be prepared!',
        scheduledTime: _morningTime(now),
        priority: InsightPriority.medium,
        actionRoute: '/cycle',
      ));
    } else if (daysUntil == 1) {
      out.add(SmartNotification(
        title: 'Period Expected Tomorrow',
        body: 'Your period is predicted for tomorrow. Consider having supplies ready.',
        scheduledTime: _eveningTime(now),
        priority: InsightPriority.high,
        actionRoute: '/cycle',
      ));
    } else if (daysUntil < 0 && daysUntil > -5) {
      out.add(SmartNotification(
        title: 'Period May Have Started',
        body: 'Your period was expected ${-daysUntil} day${(-daysUntil) > 1 ? 's' : ''} ago. Tap to log.',
        scheduledTime: _morningTime(now),
        priority: InsightPriority.high,
        actionRoute: '/log',
      ));
    }
  }

  // ── Ovulation Notifications ──────────────────────────────────────────────
  void _addOvulationNotifications(List<SmartNotification> out, DateTime now) {
    final ovulation = ovulationEngine.predict();
    if (ovulation == null) return;

    final daysUntilPeak = ovulation.peakDay.difference(now).inDays;

    if (daysUntilPeak == 2 || daysUntilPeak == 1) {
      out.add(SmartNotification(
        title: 'Ovulation Approaching',
        body: 'Ovulation is predicted in $daysUntilPeak day${daysUntilPeak > 1 ? 's' : ''}. Log your temperature and cervical mucus for accuracy.',
        scheduledTime: _morningTime(now),
        priority: InsightPriority.medium,
        actionRoute: '/log',
      ));
    } else if (daysUntilPeak == 0) {
      out.add(SmartNotification(
        title: 'Ovulation Day',
        body: 'Today is your predicted ovulation day! Log your BBT and any symptoms.',
        scheduledTime: _morningTime(now),
        priority: InsightPriority.high,
        actionRoute: '/log',
      ));
    }
  }

  // ── Fertility Notifications ──────────────────────────────────────────────
  void _addFertilityNotifications(List<SmartNotification> out, DateTime now) {
    if (!snapshot.tryingToConceive) return;

    final fertility = fertilityEngine.scoreForDate(now);

    if (fertility.level == FertilityLevel.peak) {
      out.add(SmartNotification(
        title: '🌸 Peak Fertility Today',
        body: 'This is your most fertile day of the cycle.',
        scheduledTime: _morningTime(now),
        priority: InsightPriority.high,
        actionRoute: '/cycle',
      ));
    } else if (fertility.level == FertilityLevel.high) {
      out.add(SmartNotification(
        title: 'High Fertility Window',
        body: 'You\'re in your high-fertility window. Log cervical mucus and temperature.',
        scheduledTime: _morningTime(now),
        priority: InsightPriority.medium,
        actionRoute: '/log',
      ));
    }
  }

  // ── PMS Notifications ────────────────────────────────────────────────────
  void _addPMSNotifications(List<SmartNotification> out, DateTime now) {
    final prediction = predictionEngine.predict();
    if (prediction == null) return;

    final pmsPrediction = pmsEngine.predict(
      nextPeriodStart: prediction.predictedStartDate,
    );
    if (pmsPrediction == null) return;

    // Notify at start of PMS window
    final pmsStartDiff = pmsPrediction.windowStart.difference(now).inDays;
    if (pmsStartDiff == 0 || pmsStartDiff == -1) {
      out.add(SmartNotification(
        title: 'PMS Window Beginning',
        body: pmsPrediction.symptoms.isNotEmpty
            ? 'Based on your history, ${pmsPrediction.symptoms.first.symptom} may occur around now. Take care of yourself 💙'
            : 'You may start experiencing pre-menstrual symptoms. Be gentle with yourself.',
        scheduledTime: _morningTime(now),
        priority: InsightPriority.medium,
        actionRoute: '/cycle',
      ));
    }
  }

  // ── Logging Reminders ────────────────────────────────────────────────────
  void _addLoggingReminders(List<SmartNotification> out, DateTime now) {
    final todayLog = snapshot.logForDateTime(now);

    // No log today → remind in the evening
    if (todayLog == null) {
      out.add(SmartNotification(
        title: 'Daily Log Reminder',
        body: 'You haven\'t logged today. Tap to record your symptoms, mood, and flow.',
        scheduledTime: _eveningTime(now),
        priority: InsightPriority.low,
        actionRoute: '/log',
      ));
    }

    // In fertile window: remind to log temperature
    if (todayLog != null && todayLog.temperature == null) {
      final fertility = fertilityEngine.scoreForDate(now);
      if (fertility.level != FertilityLevel.low) {
        out.add(SmartNotification(
          title: 'Log Your Temperature',
          body: 'Basal body temperature tracking is most useful during your fertile window.',
          scheduledTime: _morningTime(now),
          priority: InsightPriority.low,
          actionRoute: '/log',
        ));
      }
    }

    // 3+ day gap check
    int gapDays = 0;
    for (int d = 1; d <= 4; d++) {
      if (snapshot.logForDateTime(now.subtract(Duration(days: d))) == null) {
        gapDays++;
      }
    }
    if (gapDays >= 3) {
      out.add(SmartNotification(
        title: 'You\'ve Been Away! 👋',
        body: 'You haven\'t logged for $gapDays days. Come back to keep your predictions accurate.',
        scheduledTime: _eveningTime(now),
        priority: InsightPriority.medium,
        actionRoute: '/log',
      ));
    }
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  DateTime _morningTime(DateTime now) =>
      DateTime(now.year, now.month, now.day, 8, 0);

  DateTime _eveningTime(DateTime now) =>
      DateTime(now.year, now.month, now.day, 20, 0);

  String _formatDate(DateTime date) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month]} ${date.day}';
  }
}
