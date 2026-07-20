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

  factory Cycle.fromJson(Map<String, dynamic> json) => Cycle(
        id: json['id'] ?? '',
        startDate: json['startDate'] ?? json['start_date'] ?? '',
        endDate: json['endDate'] ?? json['end_date'],
        periodLength: json['periodLength'] ?? json['period_length'],
        cycleLength: json['cycleLength'] ?? json['cycle_length'],
        createdAt: json['createdAt'] ?? json['created_at'] ?? DateTime.now().toIso8601String(),
        predictedStartDate: json['predictedStartDate'],
        isIrregular: json['isIrregular'],
        daysDeviation: json['daysDeviation'],
      );
}
