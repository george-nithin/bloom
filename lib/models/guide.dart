class EducationalGuide {
  final String id;
  final String title;
  final String content;
  final String category;
  final DateTime createdAt;

  EducationalGuide({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.createdAt,
  });

  factory EducationalGuide.fromMap(Map<String, dynamic> map) {
    return EducationalGuide(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      category: map['category'] ?? '',
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'category': category,
    };
  }
}
