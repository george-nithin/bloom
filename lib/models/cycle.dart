class Cycle {
  final String id;
  final String startDate; // YYYY-MM-DD
  final String? endDate; // YYYY-MM-DD
  final int? periodLength;
  final int? cycleLength;
  final String createdAt;
  final String? updatedAt;
  
  // New fields for Irregular Period Tracking
  final String? predictedStartDate; 
  final bool? isIrregular;
  final int? daysDeviation; // negative means early, positive means late

  Cycle({
    required this.id,
    required this.startDate,
    this.endDate,
    this.periodLength,
    this.cycleLength,
    required this.createdAt,
    this.updatedAt,
    this.predictedStartDate,
    this.isIrregular,
    this.daysDeviation,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'startDate': startDate,
        'start_date': startDate,
        'endDate': endDate,
        'end_date': endDate,
        'periodLength': periodLength,
        'period_length': periodLength,
        'cycleLength': cycleLength,
        'cycle_length': cycleLength,
        'createdAt': createdAt,
        'created_at': createdAt,
        'updatedAt': updatedAt,
        'updated_at': updatedAt,
        'predictedStartDate': predictedStartDate,
        'isIrregular': isIrregular,
        'daysDeviation': daysDeviation,
      };

  /// Core Supabase `period_logs` payload guaranteed to exist on older schemas.
  Map<String, dynamic> toCoreSupabaseJson(String userId) {
    final normalizedStart =
        startDate.contains('T') ? startDate.split('T').first : startDate;
    final normalizedEnd = endDate == null || endDate!.trim().isEmpty
        ? null
        : (endDate!.contains('T') ? endDate!.split('T').first : endDate);
    return {
      'id': id,
      'user_id': userId,
      'start_date': normalizedStart,
      'end_date': normalizedEnd,
    };
  }

  /// Full Supabase `period_logs` payload with supported metadata columns.
  Map<String, dynamic> toSupabaseJson(String userId) {
    return {
      ...toCoreSupabaseJson(userId),
      'period_length': periodLength,
      'cycle_length': cycleLength,
      'created_at': createdAt,
      'updated_at': (updatedAt != null && updatedAt!.isNotEmpty)
          ? updatedAt
          : createdAt,
    };
  }

  factory Cycle.fromJson(Map<String, dynamic> json) {
    final rawStart = (json['startDate'] ?? json['start_date'] ?? '').toString();
    final rawEnd = (json['endDate'] ?? json['end_date'])?.toString();
    return Cycle(
      id: (json['id'] ?? '').toString(),
      startDate: rawStart.contains('T') ? rawStart.split('T').first : rawStart,
      endDate: rawEnd == null
          ? null
          : (rawEnd.contains('T') ? rawEnd.split('T').first : rawEnd),
      periodLength: (json['periodLength'] ?? json['period_length'] as num?)?.toInt(),
      cycleLength: (json['cycleLength'] ?? json['cycle_length'] as num?)?.toInt(),
      createdAt: (json['createdAt'] ?? json['created_at'] ?? '').toString(),
      updatedAt: (json['updatedAt'] ?? json['updated_at'])?.toString(),
      predictedStartDate: json['predictedStartDate']?.toString(),
      isIrregular: json['isIrregular'] as bool? ?? json['is_irregular'] as bool?,
      daysDeviation: (json['daysDeviation'] as num?)?.toInt(),
    );
  }
}
