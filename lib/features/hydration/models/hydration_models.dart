
class HydrationEntry {
  final String id;
  final DateTime timestamp;
  final int amountMl;
  final String source; // 'manual', 'notification', 'widget'
  final String? note;

  HydrationEntry({
    required this.id,
    required this.timestamp,
    required this.amountMl,
    required this.source,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'amountMl': amountMl,
      'source': source,
      'note': note,
    };
  }

  factory HydrationEntry.fromMap(Map<String, dynamic> map) {
    return HydrationEntry(
      id: map['id'],
      timestamp: DateTime.parse(map['timestamp']),
      amountMl: map['amountMl'],
      source: map['source'] ?? 'manual',
      note: map['note'],
    );
  }
}

class DailyHydration {
  final DateTime date;
  final int recommendedGoalMl;
  final int personalGoalMl;
  final List<HydrationEntry> entries;
  
  // Context used to generate this recommendation
  final String? recommendationBasis;
  final String? phase;
  final int? pregnancyWeek;
  final int? activityAdjustment;
  final int? weatherAdjustment;

  DailyHydration({
    required this.date,
    required this.recommendedGoalMl,
    required this.personalGoalMl,
    required this.entries,
    this.recommendationBasis,
    this.phase,
    this.pregnancyWeek,
    this.activityAdjustment,
    this.weatherAdjustment,
  });
  
  int get actualConsumedMl => entries.fold(0, (sum, entry) => sum + entry.amountMl);
  double get completionPercentage => (actualConsumedMl / (personalGoalMl > 0 ? personalGoalMl : 1)).clamp(0.0, 1.0);
  double get recommendedCompletionPercentage => (actualConsumedMl / (recommendedGoalMl > 0 ? recommendedGoalMl : 1)).clamp(0.0, 1.0);

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'recommendedGoalMl': recommendedGoalMl,
      'personalGoalMl': personalGoalMl,
      'entries': entries.map((x) => x.toMap()).toList(),
      'recommendationBasis': recommendationBasis,
      'phase': phase,
      'pregnancyWeek': pregnancyWeek,
      'activityAdjustment': activityAdjustment,
      'weatherAdjustment': weatherAdjustment,
    };
  }

  factory DailyHydration.fromMap(Map<String, dynamic> map) {
    return DailyHydration(
      date: DateTime.parse(map['date']),
      recommendedGoalMl: map['recommendedGoalMl'] ?? 2500,
      personalGoalMl: map['personalGoalMl'] ?? 2500,
      entries: List<HydrationEntry>.from(map['entries']?.map((x) => HydrationEntry.fromMap(x)) ?? []),
      recommendationBasis: map['recommendationBasis'],
      phase: map['phase'],
      pregnancyWeek: map['pregnancyWeek'],
      activityAdjustment: map['activityAdjustment'],
      weatherAdjustment: map['weatherAdjustment'],
    );
  }
}

class HydrationSettings {
  final int? customGoalMl;
  final String unit; // 'ml', 'oz'
  final String mascot; // 'bottle', 'drop', 'whale', 'lotus'
  final int defaultCupSizeMl;
  
  // Reminders
  final bool remindersEnabled;
  final int reminderIntervalMinutes;
  final String wakeTime; // "07:00"
  final String sleepTime; // "23:00"
  
  HydrationSettings({
    this.customGoalMl,
    this.unit = 'ml',
    this.mascot = 'bottle',
    this.defaultCupSizeMl = 250,
    this.remindersEnabled = true,
    this.reminderIntervalMinutes = 90,
    this.wakeTime = "07:00",
    this.sleepTime = "23:00",
  });

  Map<String, dynamic> toMap() {
    return {
      'customGoalMl': customGoalMl,
      'unit': unit,
      'mascot': mascot,
      'defaultCupSizeMl': defaultCupSizeMl,
      'remindersEnabled': remindersEnabled,
      'reminderIntervalMinutes': reminderIntervalMinutes,
      'wakeTime': wakeTime,
      'sleepTime': sleepTime,
    };
  }

  factory HydrationSettings.fromMap(Map<String, dynamic> map) {
    return HydrationSettings(
      customGoalMl: map['customGoalMl'],
      unit: map['unit'] ?? 'ml',
      mascot: map['mascot'] ?? 'bottle',
      defaultCupSizeMl: map['defaultCupSizeMl'] ?? 250,
      remindersEnabled: map['remindersEnabled'] ?? true,
      reminderIntervalMinutes: map['reminderIntervalMinutes'] ?? 90,
      wakeTime: map['wakeTime'] ?? "07:00",
      sleepTime: map['sleepTime'] ?? "23:00",
    );
  }
}
