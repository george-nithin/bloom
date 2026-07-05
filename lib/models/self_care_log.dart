class SelfCareLog {
  final String id;
  final String activityName;
  final String category; // 'hair', 'face', 'nail', 'body', 'workout', 'mental', 'medical', 'custom'
  final String lastDone; // YYYY-MM-DD
  final String nextDue;  // YYYY-MM-DD
  final int frequencyDays;
  final List<String> photoUrls;
  final String? notes;

  SelfCareLog({
    required this.id,
    required this.activityName,
    required this.category,
    required this.lastDone,
    required this.nextDue,
    required this.frequencyDays,
    required this.photoUrls,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'activity_name': activityName,
    'category': category,
    'last_done': lastDone,
    'next_due': nextDue,
    'frequency_days': frequencyDays,
    'photo_urls': photoUrls,
    'notes': notes,
  };

  factory SelfCareLog.fromJson(Map<String, dynamic> json) => SelfCareLog(
    id: json['id'] ?? '',
    activityName: json['activity_name'] ?? '',
    category: json['category'] ?? 'custom',
    lastDone: json['last_done'] ?? '',
    nextDue: json['next_due'] ?? '',
    frequencyDays: json['frequency_days'] ?? 7,
    photoUrls: List<String>.from(json['photo_urls'] ?? []),
    notes: json['notes'],
  );
}
