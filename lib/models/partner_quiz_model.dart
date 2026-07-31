import 'package:flutter/material.dart';

class QuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final String category;

  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    this.category = 'Love & Relationship',
  });
}

class QuizAnswer {
  final String quizId;
  final String userAnswer;
  final String? partnerAnswer;
  final DateTime userAnsweredAt;
  final DateTime? partnerAnsweredAt;

  const QuizAnswer({
    required this.quizId,
    required this.userAnswer,
    this.partnerAnswer,
    required this.userAnsweredAt,
    this.partnerAnsweredAt,
  });

  bool get isBothAnswered => partnerAnswer != null && partnerAnswer!.isNotEmpty;
  bool get isMatch => isBothAnswered && userAnswer.trim().toLowerCase() == partnerAnswer!.trim().toLowerCase();

  Map<String, dynamic> toJson() => {
    'quizId': quizId,
    'userAnswer': userAnswer,
    'partnerAnswer': partnerAnswer,
    'userAnsweredAt': userAnsweredAt.toIso8601String(),
    'partnerAnsweredAt': partnerAnsweredAt?.toIso8601String(),
  };

  factory QuizAnswer.fromJson(Map<String, dynamic> j) => QuizAnswer(
    quizId: j['quizId'] ?? 'daily_1',
    userAnswer: j['userAnswer'] ?? '',
    partnerAnswer: j['partnerAnswer'],
    userAnsweredAt: j['userAnsweredAt'] != null ? DateTime.tryParse(j['userAnsweredAt']) ?? DateTime.now() : DateTime.now(),
    partnerAnsweredAt: j['partnerAnsweredAt'] != null ? DateTime.tryParse(j['partnerAnsweredAt']) : null,
  );
}

class PartnerGiftItem {
  final String id;
  final String name;
  final String brand;
  final String price;
  final IconData icon;
  final Color accentColor;
  final Color bgColor;
  final String category;
  final String phaseTag;
  final String description;

  const PartnerGiftItem({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    required this.icon,
    required this.accentColor,
    required this.bgColor,
    required this.category,
    required this.phaseTag,
    required this.description,
  });
}

class SentPartnerGift {
  final String id;
  final String giftId;
  final String giftName;
  final String price;
  final String note;
  final String senderName;
  final DateTime sentAt;

  const SentPartnerGift({
    required this.id,
    required this.giftId,
    required this.giftName,
    required this.price,
    required this.note,
    required this.senderName,
    required this.sentAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'giftId': giftId,
    'giftName': giftName,
    'price': price,
    'note': note,
    'senderName': senderName,
    'sentAt': sentAt.toIso8601String(),
  };

  factory SentPartnerGift.fromJson(Map<String, dynamic> j) => SentPartnerGift(
    id: j['id'] ?? '',
    giftId: j['giftId'] ?? '',
    giftName: j['giftName'] ?? 'Surprise Gift',
    price: j['price'] ?? '\$15.00',
    note: j['note'] ?? 'Thinking of you 💕',
    senderName: j['senderName'] ?? 'Partner',
    sentAt: j['sentAt'] != null ? DateTime.tryParse(j['sentAt']) ?? DateTime.now() : DateTime.now(),
  );
}

// ── Sample Daily Questions ───────────────────────────────────────────────────
final List<QuizQuestion> kSampleQuizQuestions = const [
  QuizQuestion(
    id: 'quiz_love_language',
    question: 'How do you give and receive love?',
    options: [
      'With words',
      'Through actions',
      'With physical touch',
      'All of the above',
    ],
  ),
  QuizQuestion(
    id: 'quiz_perfect_date',
    question: 'What is your ideal cozy date night?',
    options: [
      'Movie & takeaway on couch 🍕',
      'Candlelight dinner out 🍷',
      'Stargazing & late walk 🌌',
      'Cooking a meal together 🍳',
    ],
  ),
  QuizQuestion(
    id: 'quiz_support_style',
    question: 'When feeling stressed, what helps you most?',
    options: [
      'A warm quiet hug 🤗',
      'Space to process alone ☕',
      'Venting while you listen 🗣️',
      'Distraction with funny jokes 🤭',
    ],
  ),
];

// ── Sample Partner Marketplace Gifts ─────────────────────────────────────────
final List<PartnerGiftItem> kPartnerGiftsCatalog = const [
  PartnerGiftItem(
    id: 'g1',
    name: 'Heating Pad & Hug Pillow',
    brand: 'Bloom Care',
    price: '\$24.99',
    icon: Icons.spa_rounded,
    accentColor: Color(0xFFFC5C82),
    bgColor: Color(0xFFFFF0F5),
    category: 'Comfort',
    phaseTag: 'Period Relief',
    description: 'Electric plush heating pad with lavender aroma for fast cramp relief.',
  ),
  PartnerGiftItem(
    id: 'g2',
    name: 'Artisan Dark Chocolate Box',
    brand: 'Cocoa Therapy',
    price: '\$14.50',
    icon: Icons.cake_rounded,
    accentColor: Color(0xFF8B5CF6),
    bgColor: Color(0xFFF3E8FF),
    category: 'Treats',
    phaseTag: 'Luteal Craving',
    description: '70% organic cocoa truffles infused with sea salt & caramel.',
  ),
  PartnerGiftItem(
    id: 'g3',
    name: 'Chamomile & Herbal Relaxation Tea',
    brand: 'Zen Botanicals',
    price: '\$12.00',
    icon: Icons.coffee_rounded,
    accentColor: Color(0xFF10B981),
    bgColor: Color(0xFFECFDF5),
    category: 'Comfort',
    phaseTag: 'Calm & Rest',
    description: 'Organic caffeine-free herbal tea blend with chamomile & honeybush.',
  ),
  PartnerGiftItem(
    id: 'g4',
    name: 'Rosewater & Hydrating Face Mist',
    brand: 'Glow Lab',
    price: '\$18.00',
    icon: Icons.auto_awesome_rounded,
    accentColor: Color(0xFFEC4899),
    bgColor: Color(0xFFFCE7F3),
    category: 'Pamper & Spa',
    phaseTag: 'Follicular Glow',
    description: 'Refreshing facial mist for dewy hydration and stress relief.',
  ),
  PartnerGiftItem(
    id: 'g5',
    name: 'Self-Care Spa Pamper Basket',
    brand: 'Bloom Luxe',
    price: '\$39.99',
    icon: Icons.favorite_rounded,
    accentColor: Color(0xFFF59E0B),
    bgColor: Color(0xFFFEF3C7),
    category: 'Care Packages',
    phaseTag: 'Ultimate Surprise',
    description: 'Includes bath bombs, scented candle, silk eye mask & bath salts.',
  ),
  PartnerGiftItem(
    id: 'g6',
    name: 'Fresh Bloom Bouquet Delivery',
    brand: 'Petal Express',
    price: '\$29.00',
    icon: Icons.local_florist_rounded,
    accentColor: Color(0xFFE11D48),
    bgColor: Color(0xFFFFE4E6),
    category: 'Treats',
    phaseTag: 'Pick-Me-Up',
    description: 'Hand-picked seasonal wildflowers with personalized love note.',
  ),
];
