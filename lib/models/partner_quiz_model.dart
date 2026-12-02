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
    note: j['note'] ?? 'Thinking of you',
    senderName: j['senderName'] ?? 'Partner',
    sentAt: j['sentAt'] != null ? DateTime.tryParse(j['sentAt']) ?? DateTime.now() : DateTime.now(),
  );
}

/// Deterministically selects one fresh daily couple question for [date] using a
/// hash-based daily permutation so it feels randomly curated each day while
/// guaranteeing both connected partners receive the exact same question on the same day.
QuizQuestion dailyQuizForDate(DateTime date) {
  final daySeed = DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  // Knuth multiplicative hash for pseudo-random daily order without consecutive repeats
  final mixed = ((daySeed * 2654435761) & 0x7FFFFFFF) % kSampleQuizQuestions.length;
  return kSampleQuizQuestions[mixed];
}

// ── Curated Daily Couple Questions (1 fresh question every day) ──────────────
final List<QuizQuestion> kSampleQuizQuestions = const [
  QuizQuestion(
    id: 'quiz_love_language',
    category: 'Love & Connection',
    question: 'How do you most love giving and receiving affection?',
    options: [
      'Thoughtful words & reassurance',
      'Helpful acts of care',
      'Warm hugs & physical closeness',
      'Undivided quality time together',
    ],
  ),
  QuizQuestion(
    id: 'quiz_perfect_date',
    category: 'Quality Time',
    question: 'What is your ideal cozy evening together?',
    options: [
      'Movie night & favorite comfort food at home',
      'Quiet candlelit dinner out',
      'Evening walk & deep conversation',
      'Cooking a new recipe together',
    ],
  ),
  QuizQuestion(
    id: 'quiz_support_style',
    category: 'Care & Empathy',
    question: 'When feeling overwhelmed, what helps you most?',
    options: [
      'A long quiet hug with no advice needed',
      'A little peaceful space to recharge',
      'Someone who simply listens while I vent',
      'A lighthearted distraction to make me laugh',
    ],
  ),
  QuizQuestion(
    id: 'quiz_morning_ritual',
    category: 'Daily Rituals',
    question: 'What small morning gesture makes your whole day brighter?',
    options: [
      'Warm coffee or tea brought to bed',
      'A sweet good-morning text',
      'Five extra minutes of cuddles',
      'Breakfast prepared together',
    ],
  ),
  QuizQuestion(
    id: 'quiz_comfort_care',
    category: 'Care & Empathy',
    question: 'On low-energy days, which comfort care means the most?',
    options: [
      'A warm heating pad and soft blanket',
      'My favorite snack or dessert',
      'Taking over chores without being asked',
      'A gentle shoulder or foot massage',
    ],
  ),
  QuizQuestion(
    id: 'quiz_weekend_escape',
    category: 'Adventures',
    question: 'If we had a spontaneous free weekend, where would you pick?',
    options: [
      'A quiet cabin in the hills',
      'A relaxing beach getaway',
      'Exploring a new city and cafes',
      'A restful staycation right at home',
    ],
  ),
  QuizQuestion(
    id: 'quiz_appreciation',
    category: 'Love & Connection',
    question: 'What makes you feel most appreciated by your partner?',
    options: [
      'Noticing the little things I do',
      'Planning a surprise for us',
      'Checking in on how I am really feeling',
      'Celebrating my small wins together',
    ],
  ),
  QuizQuestion(
    id: 'quiz_conflict_style',
    category: 'Communication',
    question: 'After a small disagreement, how do you prefer to reconnect?',
    options: [
      'Talk it through calmly right away',
      'Take 20 minutes to cool down first',
      'A sincere hug before talking',
      'A heartfelt note or message',
    ],
  ),
  QuizQuestion(
    id: 'quiz_dream_tradition',
    category: 'Rituals',
    question: 'Which weekly couple tradition would you love to start?',
    options: [
      'Phone-free Sunday morning coffee',
      'Friday night homemade dinner',
      'Evening sunset walk together',
      'Monthly mini adventure somewhere new',
    ],
  ),
  QuizQuestion(
    id: 'quiz_surprise_gift',
    category: 'Thoughtful Gestures',
    question: 'Which unexpected surprise would make you smile instantly?',
    options: [
      'Fresh flowers just because',
      'A handwritten note tucked in my bag',
      'My favorite treat waiting at home',
      'A planned evening where I decide nothing',
    ],
  ),
  QuizQuestion(
    id: 'quiz_relax_together',
    category: 'Quality Time',
    question: 'How do you best unwind together after a long week?',
    options: [
      'Watching a favorite series in pajamas',
      'Listening to music and talking',
      'Going out for dessert or late dinner',
      'An early night with herbal tea',
    ],
  ),
  QuizQuestion(
    id: 'quiz_feel_understood',
    category: 'Communication',
    question: 'When do you feel most deeply understood by me?',
    options: [
      'When you remember small details I shared',
      'When you stay calm during my hard days',
      'When we laugh over inside jokes',
      'When you ask how you can support me',
    ],
  ),
  QuizQuestion(
    id: 'quiz_craving_pick',
    category: 'Comfort & Treats',
    question: 'If a late-night craving hits, what is your go-to?',
    options: [
      'Rich dark chocolate or brownies',
      'Warm savory noodles or pizza',
      'Fresh fruit or ice cream',
      'Warm herbal tea and cookies',
    ],
  ),
  QuizQuestion(
    id: 'quiz_energy_recharge',
    category: 'Wellness',
    question: 'What recharges your energy fastest on a tiring day?',
    options: [
      'A long warm shower or bath',
      'A peaceful nap with zero alarms',
      'Fresh air and a gentle stretch',
      'Quiet company with my favorite person',
    ],
  ),
  QuizQuestion(
    id: 'quiz_memory_favorite',
    category: 'Love & Connection',
    question: 'What kind of memories together mean the most to you?',
    options: [
      'Big trips and new places',
      'Ordinary quiet mornings at home',
      'Milestones we celebrated side by side',
      'Unplanned moments that made us laugh',
    ],
  ),
  QuizQuestion(
    id: 'quiz_future_goal',
    category: 'Dreams',
    question: 'What are you most excited for us to experience next year?',
    options: [
      'Traveling somewhere on our bucket list',
      'Building healthier daily habits together',
      'Creating a cozier home space',
      'Making more time for slow weekends',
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
    accentColor: Color(0xFFE85D8A),
    bgColor: Color(0xFFFFF0F5),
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
