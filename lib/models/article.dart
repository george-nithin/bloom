class ArticleProduct {
  final String name;
  final String? link;
  final String? imageUrl;

  const ArticleProduct({
    required this.name,
    this.link,
    this.imageUrl,
  });

  factory ArticleProduct.fromJson(Map<String, dynamic> json) {
    return ArticleProduct(
      name: json['name']?.toString() ?? '',
      link: json['link']?.toString(),
      imageUrl: json['image_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'link': link,
    'image_url': imageUrl,
  };
}

class Article {
  final String id;
  final String title;
  final String? description;
  final String? content;
  final String? heroImageUrl;
  final List<String> extraImages;
  final String category;
  final List<String> phase;
  final List<ArticleProduct> products;
  final bool isPublished;
  final int orderIndex;
  final DateTime createdAt;

  const Article({
    required this.id,
    required this.title,
    this.description,
    this.content,
    this.heroImageUrl,
    this.extraImages = const [],
    required this.category,
    this.phase = const ['general'],
    this.products = const [],
    this.isPublished = false,
    this.orderIndex = 0,
    required this.createdAt,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    List<String> _parseStringList(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) return raw.map((e) => e.toString()).toList();
      return [];
    }

    List<ArticleProduct> _parseProducts(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) {
        return raw.map((e) {
          if (e is Map<String, dynamic>) return ArticleProduct.fromJson(e);
          return ArticleProduct(name: e.toString());
        }).toList();
      }
      return [];
    }

    return Article(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      content: json['content']?.toString(),
      heroImageUrl: json['hero_image_url']?.toString(),
      extraImages: _parseStringList(json['extra_images']),
      category: json['category']?.toString() ?? 'General',
      phase: _parseStringList(json['phase']),
      products: _parseProducts(json['products']),
      isPublished: json['is_published'] as bool? ?? false,
      orderIndex: json['order_index'] as int? ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'content': content,
    'hero_image_url': heroImageUrl,
    'extra_images': extraImages,
    'category': category,
    'phase': phase,
    'products': products.map((p) => p.toJson()).toList(),
    'is_published': isPublished,
    'order_index': orderIndex,
  };

  /// Returns true if this article should be shown for the given phase key.
  bool matchesPhase(String phaseKey) {
    return phase.contains('general') || phase.contains(phaseKey);
  }
}
