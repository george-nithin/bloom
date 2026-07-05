class JournalEntry {
  final String id;
  final String date; // YYYY-MM-DD
  final String mood; // happy, sad, anxious, calm, angry, tired, love, confident
  final String title;
  final String desc;
  final List<String> photo_urls;
  final String? voice_note_url;
  final List<String> tags;
  final String? weather;
  final String? location;

  JournalEntry({
    required this.id,
    required this.date,
    required this.mood,
    required this.title,
    required this.desc,
    required this.photo_urls,
    this.voice_note_url,
    required this.tags,
    this.weather,
    this.location,
  });

  // Backward compatibility compatibility layer
  String get emotion => mood;

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date,
    'mood': mood,
    'title': title,
    'desc': desc,
    'photo_urls': photo_urls,
    'voice_note_url': voice_note_url,
    'tags': tags,
    'weather': weather,
    'location': location,
  };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
    id: json['id'] ?? '',
    date: json['date'] ?? json['log_date'] ?? '',
    mood: json['mood'] ?? json['emotion'] ?? 'happy',
    title: json['title'] ?? '',
    desc: json['desc'] ?? json['description'] ?? '',
    photo_urls: List<String>.from(json['photo_urls'] ?? []),
    voice_note_url: json['voice_note_url'],
    tags: List<String>.from(json['tags'] ?? []),
    weather: json['weather'],
    location: json['location'],
  );
}
