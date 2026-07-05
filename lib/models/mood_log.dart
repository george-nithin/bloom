class MoodLog {
  final String id;
  final String date; // YYYY-MM-DD
  final String mood; // 'happy', 'calm', 'neutral', 'sad', 'angry', 'stressed', 'tired', 'sick', 'loved', 'excited'
  final int energy;  // 1-10
  final int stress;  // 1-10
  final int sleep;   // 1-10
  final String? notes;

  MoodLog({
    required this.id,
    required this.date,
    required this.mood,
    required this.energy,
    required this.stress,
    required this.sleep,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'log_date': date,
    'mood': mood,
    'energy_level': energy,
    'stress_level': stress,
    'sleep_quality': sleep,
    'notes': notes,
  };

  factory MoodLog.fromJson(Map<String, dynamic> json) => MoodLog(
    id: json['id'] ?? '',
    date: json['log_date'] ?? json['date'] ?? '',
    mood: json['mood'] ?? 'neutral',
    energy: json['energy_level'] ?? json['energy'] ?? 5,
    stress: json['stress_level'] ?? json['stress'] ?? 5,
    sleep: json['sleep_quality'] ?? json['sleep'] ?? 5,
    notes: json['notes'],
  );
}
