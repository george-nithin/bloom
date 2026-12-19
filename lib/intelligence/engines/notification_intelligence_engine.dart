import '../../domain/reproductive/reproductive.dart';
import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';
import 'pms_engine.dart';

/// Context-aware notification intelligence engine.
///
/// Replaces static reminder schedules with dynamic, personalised
/// notifications based on what's actually happening in the user's cycle.
class NotificationIntelligenceEngine {
  final HealthDataSnapshot snapshot;
  final PMSEngine pmsEngine;

  NotificationIntelligenceEngine({
    required this.snapshot,
    required this.pmsEngine,
  });

  List<SmartNotification> generateForToday() {
    final refCal = snapshot.referenceDate;
    final now = refCal != null
        ? DateTime(refCal.year, refCal.month, refCal.day)
        : DateTime.now();
    final notifications = <SmartNotification>[];

    final isSuppressed = snapshot.isPregnant ||
        (snapshot.ssotPeriodPrediction != null &&
            snapshot.ssotPeriodPrediction!.value == null);

    if (!isSuppressed) {
      _addPeriodNotifications(notifications, now);
      _addOvulationNotifications(notifications, now);
      _addFertilityNotifications(notifications, now);
      _addPMSNotifications(notifications, now);
    }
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
    final pred = snapshot.ssotPeriodPrediction?.value;
    if (pred == null) return;
    final d = pred.predictedStartDate;
    final predictedDate = DateTime(d.year, d.month, d.day);
    final daysUntil = pred.daysUntilPredictedStart;

    if (daysUntil == 3) {
      out.add(SmartNotification(
        title: 'Period Expected in 3 Days',
        body: 'Based on your cycle history, your period should start around ${_formatDate(predictedDate)}. Be prepared!',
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
    } else if (pred.isDueToday) {
      out.add(SmartNotification(
        title: 'Period Expected Today',
        body: 'Based on your cycle history, your period is expected today. Tap to log when it starts.',
        scheduledTime: _morningTime(now),
        priority: InsightPriority.high,
        actionRoute: '/log',
      ));
    } else if (pred.lateStatus.isLate && pred.lateStatus.daysLate < 5) {
      final late = pred.lateStatus.daysLate;
      out.add(SmartNotification(
        title: 'Period May Have Started',
        body: 'Your period was expected $late day${late > 1 ? 's' : ''} ago. Tap to log.',
        scheduledTime: _morningTime(now),
        priority: InsightPriority.high,
        actionRoute: '/log',
      ));
    }
  }

  // ── Ovulation Notifications ──────────────────────────────────────────────
  void _addOvulationNotifications(List<SmartNotification> out, DateTime now) {
    final ov = snapshot.ssotOvulation?.value;
    if (ov == null) return;
    final refCal = snapshot.referenceDate ?? CalendarDate.fromDateTime(now);
    final daysUntilPeak = ov.estimatedOvulationDate.daysSince(refCal);
    if (daysUntilPeak == 2 || daysUntilPeak == 1) {
      out.add(SmartNotification(
        title: 'Ovulation Approaching',
        body: 'Estimated ovulation is in $daysUntilPeak day${daysUntilPeak > 1 ? 's' : ''}. Log your temperature and cervical mucus for accuracy.',
        scheduledTime: _morningTime(now),
        priority: InsightPriority.medium,
        actionRoute: '/log',
      ));
    } else if (daysUntilPeak == 0) {
      out.add(SmartNotification(
        title: 'Estimated Ovulation Day',
        body: 'Today is your estimated ovulation day. Log your BBT and any symptoms.',
        scheduledTime: _morningTime(now),
        priority: InsightPriority.high,
        actionRoute: '/log',
      ));
    }
  }

  // ── Fertility Notifications ──────────────────────────────────────────────
  void _addFertilityNotifications(List<SmartNotification> out, DateTime now) {
    if (!snapshot.tryingToConceive) return;

    final band = snapshot.ssotDayState?.fertilityBand.value;
    if (band == FertilityBand.peak) {
      out.add(SmartNotification(
        title: '🌸 Peak Fertility Today',
        body: 'You are in the peak timing of your estimated 6-day fertile window.',
        scheduledTime: _morningTime(now),
        priority: InsightPriority.high,
        actionRoute: '/cycle',
      ));
    } else if (band == FertilityBand.high) {
      out.add(SmartNotification(
        title: 'High Fertility Window',
        body: 'You\'re in your estimated high-fertility window. Log cervical mucus and temperature.',
        scheduledTime: _morningTime(now),
        priority: InsightPriority.medium,
        actionRoute: '/log',
      ));
    }
  }

  // ── PMS Notifications ────────────────────────────────────────────────────
  void _addPMSNotifications(List<SmartNotification> out, DateTime now) {
    final ssotPred = snapshot.ssotPeriodPrediction?.value;
    if (ssotPred == null) return;
    final nextPeriodStart = DateTime(
      ssotPred.predictedStartDate.year,
      ssotPred.predictedStartDate.month,
      ssotPred.predictedStartDate.day,
    );

    final pmsPrediction = pmsEngine.predict(
      nextPeriodStart: nextPeriodStart,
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
    final isPregnancyOrPostpartum =
        snapshot.isPregnant || snapshot.isPostpartum;

    // No log today → remind in the evening with state-appropriate copy
    if (todayLog == null) {
      final body = snapshot.isPregnant
          ? 'You haven\'t logged today. Tap to record how you feel and your pregnancy symptoms.'
          : (snapshot.isPostpartum
                ? 'You haven\'t logged today. Tap to record your recovery, mood, and symptoms.'
                : 'You haven\'t logged today. Tap to record your symptoms, mood, and flow.');
      out.add(SmartNotification(
        title: 'Daily Log Reminder',
        body: body,
        scheduledTime: _eveningTime(now),
        priority: InsightPriority.low,
        actionRoute: '/log',
      ));
    }

    // In fertile window: remind to log temperature (suppressed during pregnancy/postpartum)
    final isSuppressed = snapshot.isPregnant ||
        (snapshot.ssotPeriodPrediction != null &&
            snapshot.ssotPeriodPrediction!.value == null);
    if (!isSuppressed && todayLog != null && todayLog.temperature == null) {
      final band = snapshot.ssotDayState?.fertilityBand.value;
      final inFertileWindow = band != null && band != FertilityBand.low;
      if (inFertileWindow) {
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
      final gapBody = isPregnancyOrPostpartum
          ? 'You haven\'t logged for $gapDays days. Come back to track how you\'re feeling.'
          : 'You haven\'t logged for $gapDays days. Come back to keep your predictions accurate.';
      out.add(SmartNotification(
        title: 'You\'ve Been Away! 👋',
        body: gapBody,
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
