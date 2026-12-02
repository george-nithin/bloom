class Cycle {
  final String id;
  final String startDate; // YYYY-MM-DD
  final String? endDate; // YYYY-MM-DD
  final int? periodLength;
  final int? cycleLength;
  final String createdAt;
  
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
        'predictedStartDate': predictedStartDate,
        'isIrregular': isIrregular,
        'daysDeviation': daysDeviation,
      };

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
      createdAt: (json['createdAt'] ?? json['created_at'] ?? DateTime.now().toIso8601String()).toString(),
      predictedStartDate: json['predictedStartDate']?.toString(),
      isIrregular: json['isIrregular'] as bool? ?? json['is_irregular'] as bool?,
      daysDeviation: (json['daysDeviation'] as num?)?.toInt(),
    );
  }
}
