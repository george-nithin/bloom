class PregnancyOutcome {
  final String? id;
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
    this.id,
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

  PregnancyOutcome copyWith({
    String? id,
    DateTime? startDate,
    DateTime? endDate,
    int? gestationalAgeAtEnd,
    DateTime? expectedDueDate,
    String? actualOutcome,
    String? userSelectedReason,
    String? additionalNotes,
    bool? recoveryJourneyStarted,
    bool? postpartumJourneyStarted,
    DateTime? timestamp,
  }) {
    return PregnancyOutcome(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      gestationalAgeAtEnd: gestationalAgeAtEnd ?? this.gestationalAgeAtEnd,
      expectedDueDate: expectedDueDate ?? this.expectedDueDate,
      actualOutcome: actualOutcome ?? this.actualOutcome,
      userSelectedReason: userSelectedReason ?? this.userSelectedReason,
      additionalNotes: additionalNotes ?? this.additionalNotes,
      recoveryJourneyStarted:
          recoveryJourneyStarted ?? this.recoveryJourneyStarted,
      postpartumJourneyStarted:
          postpartumJourneyStarted ?? this.postpartumJourneyStarted,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null && id!.isNotEmpty) 'id': id,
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

  /// Supabase `pregnancy_outcomes` row payload.
  Map<String, dynamic> toSupabaseJson(String userId) {
    return {
      if (id != null && id!.isNotEmpty) 'id': id,
      'user_id': userId,
      'start_date': startDate.toUtc().toIso8601String(),
      'end_date': endDate.toUtc().toIso8601String(),
      'gestational_age_at_end': gestationalAgeAtEnd,
      'expected_due_date': expectedDueDate?.toUtc().toIso8601String(),
      'actual_outcome': actualOutcome,
      'user_selected_reason': userSelectedReason,
      'additional_notes': additionalNotes,
      'recovery_journey_started': recoveryJourneyStarted,
      'postpartum_journey_started': postpartumJourneyStarted,
      'timestamp': timestamp.toUtc().toIso8601String(),
    };
  }

  factory PregnancyOutcome.fromJson(Map<String, dynamic> json) {
    return PregnancyOutcome(
      id: json['id']?.toString(),
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      gestationalAgeAtEnd: (json['gestational_age_at_end'] as num?)?.toInt() ?? 0,
      expectedDueDate: json['expected_due_date'] != null
          ? DateTime.tryParse(json['expected_due_date'].toString())
          : null,
      actualOutcome: json['actual_outcome'] as String? ?? 'Unknown',
      userSelectedReason: json['user_selected_reason'] as String? ?? 'Unknown',
      additionalNotes: json['additional_notes'] as String?,
      recoveryJourneyStarted: json['recovery_journey_started'] as bool? ?? false,
      postpartumJourneyStarted: json['postpartum_journey_started'] as bool? ?? false,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'].toString())
          : DateTime.now(),
    );
  }
}
