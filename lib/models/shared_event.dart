class SharedEvent {
  final String id;
  final String group_id;
  final String creator_id;
  final String title;
  final String category; // 'movie', 'dinner', 'outing', 'shopping', 'spa', 'salon', 'vacation', 'doctor', 'birthday', 'custom'
  final String event_date; // YYYY-MM-DD
  final String event_time; // HH:MM:SS
  final String? location;
  final String? notes;
  final List<String> attachment_urls;
  final String created_at;
  final Map<String, String> responses; // Map<user_id, status>

  SharedEvent({
    required this.id,
    required this.group_id,
    required this.creator_id,
    required this.title,
    required this.category,
    required this.event_date,
    required this.event_time,
    this.location,
    this.notes,
    required this.attachment_urls,
    required this.created_at,
    required this.responses,
  });

  // Backward compatibility compatibility layer
  String get date => event_date;
  String get by => creator_id;
  String get icon {
    switch (category) {
      case 'movie': return 'movie';
      case 'dinner': return 'restaurant';
      case 'spa': return 'spa';
      case 'shopping': return 'shopping_bag';
      case 'doctor': return 'local_hospital';
      default: return 'event';
    }
  }
  String get color {
    switch (category) {
      case 'spa': return '#E85D75';
      case 'movie': return '#6B9FD4';
      case 'dinner': return '#F4A261';
      default: return '#6BCB9B';
    }
  }
  String get bg {
    switch (category) {
      case 'spa': return '#FFE4EC';
      case 'movie': return '#E8F0F8';
      case 'dinner': return '#FFF0E6';
      default: return '#E6F5F0';
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'group_id': group_id,
    'creator_id': creator_id,
    'title': title,
    'category': category,
    'event_date': event_date,
    'event_time': event_time,
    'location': location,
    'notes': notes,
    'attachment_urls': attachment_urls,
    'created_at': created_at,
    'responses': responses,
  };

  factory SharedEvent.fromJson(Map<String, dynamic> json) {
    Map<String, String> resMap = {};
    if (json['responses'] != null) {
      final decoded = json['responses'] as Map;
      decoded.forEach((key, val) {
        resMap[key.toString()] = val.toString();
      });
    }
    return SharedEvent(
      id: json['id'] ?? '',
      group_id: json['group_id'] ?? '',
      creator_id: json['creator_id'] ?? json['by'] ?? '',
      title: json['title'] ?? '',
      category: json['category'] ?? 'custom',
      event_date: json['event_date'] ?? json['date'] ?? '',
      event_time: json['event_time'] ?? '18:00:00',
      location: json['location'],
      notes: json['notes'],
      attachment_urls: List<String>.from(json['attachment_urls'] ?? []),
      created_at: json['created_at'] ?? DateTime.now().toIso8601String(),
      responses: resMap,
    );
  }
}
