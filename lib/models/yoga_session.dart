class YogaSession {
  final String id;
  final String name;
  final String? description;
  final String? mediaUrl;
  final String? audioUrl;
  final int timer;
  final List<String> phases;
  final String? category;
  final DateTime createdAt;

  YogaSession({
    required this.id,
    required this.name,
    this.description,
    this.mediaUrl,
    this.audioUrl,
    required this.timer,
    required this.phases,
    this.category,
    required this.createdAt,
  });

  factory YogaSession.fromJson(Map<String, dynamic> json) {
    return YogaSession(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      mediaUrl: json['media_url'] as String?,
      audioUrl: json['audio_url'] as String?,
      timer: json['timer'] as int? ?? 15,
      phases: (json['phases'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      category: json['category'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'media_url': mediaUrl,
      'audio_url': audioUrl,
      'timer': timer,
      'phases': phases,
      'category': category,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
