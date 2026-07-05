class Reminder {
  final String id;
  final String title;
  final String? description;
  final String category; // 'water', 'medicine', 'doctor', 'exercise', 'journal', 'meditation', 'self_care', 'custom'
  final String repeat_interval; // 'once', 'daily', 'weekly', 'monthly', 'yearly'
  final String scheduled_time; // HH:MM:SS
  final bool notifications_enabled;
  final bool is_active;
  final List<String> completed_dates;
  final List<String> skipped_dates;
  final List<String> missed_dates;
  final String created_at;

  Reminder({
    required this.id,
    required this.title,
    this.description,
    required this.category,
    required this.repeat_interval,
    required this.scheduled_time,
    this.notifications_enabled = true,
    this.is_active = true,
    required this.completed_dates,
    required this.skipped_dates,
    required this.missed_dates,
    required this.created_at,
  });

  // Backward compatibility compatibility layer
  String get name => title;
  String get date => created_at.split('T')[0];
  bool get completed {
    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    return completed_dates.contains(todayStr);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'repeat_interval': repeat_interval,
    'scheduled_time': scheduled_time,
    'notifications_enabled': notifications_enabled,
    'is_active': is_active,
    'completed_dates': completed_dates,
    'skipped_dates': skipped_dates,
    'missed_dates': missed_dates,
    'created_at': created_at,
  };

  factory Reminder.fromJson(Map<String, dynamic> json) => Reminder(
    id: json['id'] ?? '',
    title: json['title'] ?? json['name'] ?? '',
    description: json['description'],
    category: json['category'] ?? 'custom',
    repeat_interval: json['repeat_interval'] ?? 'daily',
    scheduled_time: json['scheduled_time'] ?? '08:00:00',
    notifications_enabled: json['notifications_enabled'] ?? true,
    is_active: json['is_active'] ?? true,
    completed_dates: List<String>.from(json['completed_dates'] ?? []),
    skipped_dates: List<String>.from(json['skipped_dates'] ?? []),
    missed_dates: List<String>.from(json['missed_dates'] ?? []),
    created_at: json['created_at'] ?? DateTime.now().toIso8601String(),
  );
}
