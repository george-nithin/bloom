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
  /// True when [isPeriodDay] was inferred from an open-ended cycle (`endDate == null`)
  /// rather than explicitly observed by the user. Local metadata only.
  final bool isPeriodDayAssumed;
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

  // ── Health Intelligence Fields ──────────────────────────────────────────
  // These are optional and backward-compatible — older data will have nulls.

  /// Cervical mucus observation: 'dry', 'sticky', 'creamy', 'watery', 'egg_white'.
  final String? cervicalMucus;

  /// Libido level: 'low', 'normal', 'high'.
  final String? libido;

  /// LH (Luteinizing Hormone) test result: 'negative', 'positive', 'peak', 'didnt_take', 'my_method'.
  final String? lhTestResult;

  /// Pregnancy test result: 'didnt_take', 'positive', 'negative', 'faint_line'.
  final String? pregnancyTestResult;

  /// Logged sex and sex drive tags (e.g. 'Protected sex', 'Orgasm', 'High sex drive').
  final List<String> sexActivities;

  /// Travel status: 'none', 'short_trip', 'long_trip', 'timezone_change'.
  final String? travelStatus;

  /// Illness status: 'none', 'mild', 'moderate', 'severe'.
  final String? illnessStatus;

  DailyLog({
    required this.date,
    this.cycleId,
    this.isPeriodDay = false,
    this.isPeriodDayAssumed = false,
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
    this.cervicalMucus,
    this.libido,
    this.lhTestResult,
    this.pregnancyTestResult,
    this.sexActivities = const [],
    this.travelStatus,
    this.illnessStatus,
  });

  Map<String, dynamic> toJson() => {
        'date': date,
        'cycleId': cycleId,
        'isPeriodDay': isPeriodDay,
        'isPeriodDayAssumed': isPeriodDayAssumed,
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
        'cervicalMucus': cervicalMucus,
        'libido': libido,
        'lhTestResult': lhTestResult,
        'pregnancyTestResult': pregnancyTestResult,
        'sexActivities': sexActivities,
        'travelStatus': travelStatus,
        'illnessStatus': illnessStatus,
      };

  /// Core snake_case columns guaranteed to exist on older Supabase `daily_logs` schemas.
  Map<String, dynamic> toCoreSupabaseJson(String userId) {
    final normalizedDate = date.contains('T') ? date.split('T').first : date;
    return {
      'id': '${userId}_$normalizedDate',
      'user_id': userId,
      'date': normalizedDate,
      'cycle_id': cycleId,
      'is_period_day': isPeriodDay,
      'period_day_number': periodDayNumber,
      'flow': flow,
      'clots': clots,
      'pain_level': painLevel,
      'symptoms': symptoms,
      'medicines': medicines,
      'weight': weight,
      'temperature': temperature,
      'mood': mood,
      'water_intake': waterIntake,
      'sleep': sleep,
      'activity': activity,
      'notes': notes.map((n) => n.toJson()).toList(),
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Migrated Supabase `daily_logs` columns (core + columns added in
  /// `20261203000002_add_daily_log_test_and_sex_columns.sql`).
  /// Used as an intermediate fallback before [toCoreSupabaseJson] so supported
  /// migrated columns are never discarded if unmigrated lifestyle columns fail.
  Map<String, dynamic> toMigratedSupabaseJson(String userId) {
    return {
      ...toCoreSupabaseJson(userId),
      'libido': libido,
      'lh_test_result': lhTestResult,
      'pregnancy_test_result': pregnancyTestResult,
      'sex_activities': sexActivities,
    };
  }

  /// Serializes to snake_case columns matching the Supabase `daily_logs` table,
  /// including extended biomarker, test, and lifestyle columns.
  Map<String, dynamic> toSupabaseJson(String userId) {
    return {
      ...toMigratedSupabaseJson(userId),
      'cervical_mucus': cervicalMucus,
      'travel_status': travelStatus,
      'illness_status': illnessStatus,
    };
  }

  factory DailyLog.fromJson(Map<String, dynamic> json) => DailyLog(
        date: json['date'] ?? '',
        cycleId: json['cycleId'] ?? json['cycle_id'],
        isPeriodDay: json['isPeriodDay'] ?? json['is_period_day'] ?? false,
        isPeriodDayAssumed: json['isPeriodDayAssumed'] as bool? ?? false,
        periodDayNumber: json['periodDayNumber'] ?? json['period_day_number'],
        flow: json['flow'],
        clots: json['clots'],
        painLevel: json['painLevel'] ?? json['pain_level'],
        symptoms: List<String>.from(json['symptoms'] ?? []),
        medicines: List<String>.from(json['medicines'] ?? []),
        weight: (json['weight'] as num?)?.toDouble(),
        temperature: (json['temperature'] as num?)?.toDouble(),
        mood: json['mood'],
        waterIntake: json['waterIntake'] ?? json['water_intake'],
        sleep: (json['sleep'] as num?)?.toDouble(),
        activity: json['activity'],
        notes: (json['notes'] as List<dynamic>?)
                ?.map((n) => NoteEntry.fromJson(Map<String, dynamic>.from(n as Map)))
                .toList() ??
            [],
        createdAt: (json['createdAt'] ?? json['created_at'] ?? '').toString(),
        updatedAt: (json['updatedAt'] ?? json['updated_at'] ?? '').toString(),
        cervicalMucus: json['cervicalMucus'] ?? json['cervical_mucus'],
        libido: json['libido'],
        lhTestResult: json['lhTestResult'] ?? json['lh_test_result'],
        pregnancyTestResult:
            json['pregnancyTestResult'] ?? json['pregnancy_test_result'],
        sexActivities: List<String>.from(
          json['sexActivities'] ?? json['sex_activities'] ?? [],
        ),
        travelStatus: json['travelStatus'] ?? json['travel_status'],
        illnessStatus: json['illnessStatus'] ?? json['illness_status'],
      );

  DailyLog copyWith({
    String? date,
    String? cycleId,
    bool? isPeriodDay,
    bool? isPeriodDayAssumed,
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
    String? cervicalMucus,
    String? libido,
    String? lhTestResult,
    String? pregnancyTestResult,
    List<String>? sexActivities,
    String? travelStatus,
    String? illnessStatus,
    bool clearLhTestResult = false,
    bool clearPregnancyTestResult = false,
    bool clearLibido = false,
    bool clearPeriodDayNumber = false,
    bool clearCycleId = false,
  }) {
    return DailyLog(
      date: date ?? this.date,
      cycleId: clearCycleId ? null : (cycleId ?? this.cycleId),
      isPeriodDay: isPeriodDay ?? this.isPeriodDay,
      isPeriodDayAssumed: isPeriodDayAssumed ?? this.isPeriodDayAssumed,
      periodDayNumber: clearPeriodDayNumber
          ? null
          : (periodDayNumber ?? this.periodDayNumber),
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
      cervicalMucus: cervicalMucus ?? this.cervicalMucus,
      libido: clearLibido ? null : (libido ?? this.libido),
      lhTestResult:
          clearLhTestResult ? null : (lhTestResult ?? this.lhTestResult),
      pregnancyTestResult: clearPregnancyTestResult
          ? null
          : (pregnancyTestResult ?? this.pregnancyTestResult),
      sexActivities: sexActivities ?? this.sexActivities,
      travelStatus: travelStatus ?? this.travelStatus,
      illnessStatus: illnessStatus ?? this.illnessStatus,
    );
  }
}
