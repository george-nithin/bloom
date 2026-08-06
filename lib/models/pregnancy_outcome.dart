class PregnancyOutcome {
  final DateTime startDate;
  final DateTime endDate;
  final int gestationalAgeAtEnd; // In weeks
  final DateTime? expectedDueDate;
  final String actualOutcome; // e.g., 'Loss', 'Birth', 'Medical Decision', 'Error'
  final String userSelectedReason;
  final String? additionalNotes;
  final bool recoveryJourneyStarted;
  final bool postpartumJourneyStarted;
  final DateTime timestamp;

  PregnancyOutcome({
    required this.startDate,
    required this.endDate,
    required this.gestationalAgeAtEnd,
    this.expectedDueDate,
    required this.actualOutcome,
    required this.userSelectedReason,
    this.additionalNotes,
    this.recoveryJourneyStarted = false,
    this.postpartumJourneyStarted = false,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'gestational_age_at_end': gestationalAgeAtEnd,
      'expected_due_date': expectedDueDate?.toIso8601String(),
      'actual_outcome': actualOutcome,
      'user_selected_reason': userSelectedReason,
      'additional_notes': additionalNotes,
      'recovery_journey_started': recoveryJourneyStarted,
      'postpartum_journey_started': postpartumJourneyStarted,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory PregnancyOutcome.fromJson(Map<String, dynamic> json) {
    return PregnancyOutcome(
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      gestationalAgeAtEnd: json['gestational_age_at_end'] as int? ?? 0,
      expectedDueDate: json['expected_due_date'] != null
          ? DateTime.tryParse(json['expected_due_date'] as String)
          : null,
      actualOutcome: json['actual_outcome'] as String? ?? 'Unknown',
      userSelectedReason: json['user_selected_reason'] as String? ?? 'Unknown',
      additionalNotes: json['additional_notes'] as String?,
      recoveryJourneyStarted: json['recovery_journey_started'] as bool? ?? false,
      postpartumJourneyStarted: json['postpartum_journey_started'] as bool? ?? false,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }
}
