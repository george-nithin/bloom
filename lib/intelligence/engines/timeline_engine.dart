import '../models/health_data_snapshot.dart';
import '../models/prediction.dart';

/// AI Health Timeline engine.
///
/// Builds a chronological timeline of connected health events from
/// all daily logs, cycle events, and lifestyle factors.
class TimelineEngine {
  final HealthDataSnapshot snapshot;

  TimelineEngine({required this.snapshot});

  List<TimelineEvent> buildTimeline({int maxDays = 90}) {
    final events = <TimelineEvent>[];
    final cutoff = DateTime.now().subtract(Duration(days: maxDays));

    _addCycleEvents(events, cutoff);
    _addSymptomEvents(events, cutoff);
    _addLifestyleEvents(events, cutoff);
    _addMoodEvents(events, cutoff);

    // Sort chronologically (newest first for display)
    events.sort((a, b) => b.date.compareTo(a.date));
    return events;
  }

  // ── Cycle Events ──────────────────────────────────────────────────────────
  void _addCycleEvents(List<TimelineEvent> out, DateTime cutoff) {
    for (final cycle in snapshot.sortedCyclesDesc) {
      final start = DateTime.tryParse(cycle.startDate);
      if (start == null || start.isBefore(cutoff)) continue;

      out.add(TimelineEvent(
        date: start,
        type: TimelineEventType.periodStart,
        description: 'Period started',
        icon: '🩸',
      ));

      if (cycle.endDate != null && cycle.endDate!.isNotEmpty) {
        final end = DateTime.tryParse(cycle.endDate!);
        if (end != null && end.isAfter(cutoff)) {
          out.add(TimelineEvent(
            date: end,
            type: TimelineEventType.periodEnd,
            description: 'Period ended',
            icon: '✅',
          ));
        }
      }

      // Mark cycle completed
      if (cycle.endDate != null && cycle.endDate!.isNotEmpty) {
        final end = DateTime.tryParse(cycle.endDate!);
        if (end != null && end.isAfter(cutoff)) {
          out.add(TimelineEvent(
            date: end,
            type: TimelineEventType.cycleCompleted,
            description: 'Cycle completed',
            icon: '🔄',
          ));
        }
      }
    }
  }

  // ── Symptom Events ────────────────────────────────────────────────────────
  void _addSymptomEvents(List<TimelineEvent> out, DateTime cutoff) {
    for (final log in snapshot.sortedLogs) {
      final date = DateTime.tryParse(log.date);
      if (date == null || date.isBefore(cutoff)) continue;
      if (log.symptoms.isEmpty && log.painLevel == null) continue;

      final parts = <String>[];

      if (log.painLevel != null && log.painLevel! >= 5) {
        parts.add('Pain ${log.painLevel}/10');
      }
      if (log.symptoms.isNotEmpty) {
        parts.add(log.symptoms.take(3).join(', '));
      }

      if (parts.isEmpty) continue;

      out.add(TimelineEvent(
        date: date,
        type: TimelineEventType.symptomLogged,
        description: parts.join(' · '),
        icon: '⚡',
      ));
    }
  }

  // ── Lifestyle Events ──────────────────────────────────────────────────────
  void _addLifestyleEvents(List<TimelineEvent> out, DateTime cutoff) {
    for (final log in snapshot.sortedLogs) {
      final date = DateTime.tryParse(log.date);
      if (date == null || date.isBefore(cutoff)) continue;

      // Travel
      if (log.travelStatus != null && log.travelStatus != 'none') {
        out.add(TimelineEvent(
          date: date,
          type: TimelineEventType.travelDetected,
          description: 'Travel: ${log.travelStatus!.replaceAll('_', ' ')}',
          icon: '✈️',
        ));
      }

      // Illness
      if (log.illnessStatus != null && log.illnessStatus != 'none') {
        out.add(TimelineEvent(
          date: date,
          type: TimelineEventType.symptomLogged,
          description: 'Illness: ${log.illnessStatus!}',
          icon: '🤒',
        ));
      }

      // Exercise
      if (log.activity != null && log.activity!.isNotEmpty && log.activity != 'none') {
        out.add(TimelineEvent(
          date: date,
          type: TimelineEventType.exerciseLogged,
          description: 'Activity: ${log.activity}',
          icon: '🏃‍♀️',
        ));
      }

      // Significant weight change
      if (log.weight != null) {
        final prevLogs = snapshot.sortedLogs
            .where((l) => l.weight != null && l.date.compareTo(log.date) < 0)
            .take(5)
            .toList();
        if (prevLogs.isNotEmpty) {
          final prevWeight = prevLogs.first.weight!;
          if ((log.weight! - prevWeight).abs() >= 2) {
            out.add(TimelineEvent(
              date: date,
              type: TimelineEventType.weightChange,
              description:
                  'Weight change: ${log.weight!.toStringAsFixed(1)} kg (${log.weight! > prevWeight ? '+' : ''}${(log.weight! - prevWeight).toStringAsFixed(1)} kg)',
              icon: '⚖️',
            ));
          }
        }
      }
    }
  }

  // ── Mood Events ───────────────────────────────────────────────────────────
  void _addMoodEvents(List<TimelineEvent> out, DateTime cutoff) {
    for (final moodLog in snapshot.moodLogs) {
      final date = DateTime.tryParse(moodLog.date);
      if (date == null || date.isBefore(cutoff)) continue;

      // Only notable mood events (high stress or very low energy)
      if (moodLog.stress >= 8) {
        out.add(TimelineEvent(
          date: date,
          type: TimelineEventType.stressSpike,
          description: 'High stress day (${moodLog.stress}/10)',
          icon: '😰',
        ));
      }

      if (moodLog.energy <= 2) {
        out.add(TimelineEvent(
          date: date,
          type: TimelineEventType.moodLogged,
          description: 'Very low energy (${moodLog.energy}/10)',
          icon: '😓',
        ));
      }
    }
  }
}
