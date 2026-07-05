class NoteEntry {
  final String text;
  final String timestamp;

  NoteEntry({
    required this.text,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'text': text,
        'timestamp': timestamp,
      };

  factory NoteEntry.fromJson(Map<String, dynamic> json) => NoteEntry(
        text: json['text'] ?? '',
        timestamp: json['timestamp'] ?? DateTime.now().toIso8601String(),
      );
}

class DailyLog {
  final String date; // YYYY-MM-DD
  final String? cycleId;
  final bool isPeriodDay;
  final int? periodDayNumber;
  final String? flow;
  final String? clots;
  final int? painLevel;
  final List<String> symptoms;
  final List<String> medicines;
  final double? weight;
  final double? temperature;
  final String? mood;
  final int? waterIntake; // in ml or glasses
  final double? sleep; // in hours
  final String? activity;
  final List<NoteEntry> notes;
  final String createdAt;
  final String updatedAt;

  DailyLog({
    required this.date,
    this.cycleId,
    this.isPeriodDay = false,
    this.periodDayNumber,
    this.flow,
    this.clots,
    this.painLevel,
    this.symptoms = const [],
    this.medicines = const [],
    this.weight,
    this.temperature,
    this.mood,
    this.waterIntake,
    this.sleep,
    this.activity,
    this.notes = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'date': date,
        'cycleId': cycleId,
        'isPeriodDay': isPeriodDay,
        'periodDayNumber': periodDayNumber,
        'flow': flow,
        'clots': clots,
        'painLevel': painLevel,
        'symptoms': symptoms,
        'medicines': medicines,
        'weight': weight,
        'temperature': temperature,
        'mood': mood,
        'waterIntake': waterIntake,
        'sleep': sleep,
        'activity': activity,
        'notes': notes.map((n) => n.toJson()).toList(),
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory DailyLog.fromJson(Map<String, dynamic> json) => DailyLog(
        date: json['date'] ?? '',
        cycleId: json['cycleId'],
        isPeriodDay: json['isPeriodDay'] ?? false,
        periodDayNumber: json['periodDayNumber'],
        flow: json['flow'],
        clots: json['clots'],
        painLevel: json['painLevel'],
        symptoms: List<String>.from(json['symptoms'] ?? []),
        medicines: List<String>.from(json['medicines'] ?? []),
        weight: json['weight']?.toDouble(),
        temperature: json['temperature']?.toDouble(),
        mood: json['mood'],
        waterIntake: json['waterIntake'],
        sleep: json['sleep']?.toDouble(),
        activity: json['activity'],
        notes: (json['notes'] as List<dynamic>?)
                ?.map((n) => NoteEntry.fromJson(n))
                .toList() ??
            [],
        createdAt: json['createdAt'] ?? DateTime.now().toIso8601String(),
        updatedAt: json['updatedAt'] ?? DateTime.now().toIso8601String(),
      );

  DailyLog copyWith({
    String? date,
    String? cycleId,
    bool? isPeriodDay,
    int? periodDayNumber,
    String? flow,
    String? clots,
    int? painLevel,
    List<String>? symptoms,
    List<String>? medicines,
    double? weight,
    double? temperature,
    String? mood,
    int? waterIntake,
    double? sleep,
    String? activity,
    List<NoteEntry>? notes,
    String? createdAt,
    String? updatedAt,
  }) {
    return DailyLog(
      date: date ?? this.date,
      cycleId: cycleId ?? this.cycleId,
      isPeriodDay: isPeriodDay ?? this.isPeriodDay,
      periodDayNumber: periodDayNumber ?? this.periodDayNumber,
      flow: flow ?? this.flow,
      clots: clots ?? this.clots,
      painLevel: painLevel ?? this.painLevel,
      symptoms: symptoms ?? this.symptoms,
      medicines: medicines ?? this.medicines,
      weight: weight ?? this.weight,
      temperature: temperature ?? this.temperature,
      mood: mood ?? this.mood,
      waterIntake: waterIntake ?? this.waterIntake,
      sleep: sleep ?? this.sleep,
      activity: activity ?? this.activity,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
