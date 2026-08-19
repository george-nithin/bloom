class DailyStory {
  final String id;
  final String title;
  final String? coverImageUrl;
  final List<String> images;
  final String? category;
  final String? place;
  final List<String> phases;
  final DateTime? createdAt;

  DailyStory({
    required this.id,
    required this.title,
    this.coverImageUrl,
    required this.images,
    this.category,
    this.place,
    required this.phases,
    this.createdAt,
  });

  factory DailyStory.fromJson(Map<String, dynamic> json) {
    return DailyStory(
      id: json['id'] as String,
      title: json['title'] as String,
      coverImageUrl: json['cover_image_url'] as String?,
      images: List<String>.from(json['images'] ?? []),
      category: json['category'] as String?,
      place: json['place'] as String?,
      phases: List<String>.from(json['phases'] ?? []),
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'cover_image_url': coverImageUrl,
      'images': images,
      'category': category,
      'place': place,
      'phases': phases,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }
}
