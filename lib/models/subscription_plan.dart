import 'package:flutter/material.dart';

enum BloomPlanTier { free, cycle, pregnancy, postpartum, premium }

class BloomPlan {
  final BloomPlanTier tier;
  final String name;
  final String tagline;
  final String emoji;
  final int monthlyPriceINR;
  final int yearlyPriceINR;
  final Color primaryColor;
  final Color secondaryColor;
  final List<String> features;
  final List<String> restrictions;

  const BloomPlan({
    required this.tier,
    required this.name,
    required this.tagline,
    required this.emoji,
    required this.monthlyPriceINR,
    required this.yearlyPriceINR,
    required this.primaryColor,
    required this.secondaryColor,
    required this.features,
    this.restrictions = const [],
  });

  Gradient get gradient => LinearGradient(
        colors: [primaryColor, secondaryColor],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  String get monthlyLabel => tier == BloomPlanTier.free ? 'Free' : '₹$monthlyPriceINR/mo';
  String get yearlyLabel => tier == BloomPlanTier.free ? 'Free' : '₹$yearlyPriceINR/yr';
  bool get isFree => tier == BloomPlanTier.free;
}

class UserSubscription {
  final BloomPlanTier tier;
  final bool isYearly;
  final DateTime startDate;
  final DateTime renewalDate;
  final String? razorpayPaymentId;
  final String? razorpayOrderId;
  final bool isCancelled;
  final DateTime? cancelledAt;

  const UserSubscription({
    required this.tier,
    required this.isYearly,
    required this.startDate,
    required this.renewalDate,
    this.razorpayPaymentId,
    this.razorpayOrderId,
    this.isCancelled = false,
    this.cancelledAt,
  });

  /// True once the current billing period has ended.
  bool get isExpired => DateTime.now().isAfter(renewalDate);

  UserSubscription copyWith({
    BloomPlanTier? tier,
    bool? isYearly,
    DateTime? startDate,
    DateTime? renewalDate,
    String? razorpayPaymentId,
    String? razorpayOrderId,
    bool? isCancelled,
    DateTime? cancelledAt,
  }) {
    return UserSubscription(
      tier: tier ?? this.tier,
      isYearly: isYearly ?? this.isYearly,
      startDate: startDate ?? this.startDate,
      renewalDate: renewalDate ?? this.renewalDate,
      razorpayPaymentId: razorpayPaymentId ?? this.razorpayPaymentId,
      razorpayOrderId: razorpayOrderId ?? this.razorpayOrderId,
      isCancelled: isCancelled ?? this.isCancelled,
      cancelledAt: cancelledAt ?? this.cancelledAt,
    );
  }

  String get planName => BloomPlans.fromTier(tier).name;
  String get billingText {
    final plan = BloomPlans.fromTier(tier);
    if (plan.isFree) return 'Free forever';
    final price = isYearly ? plan.yearlyPriceINR : plan.monthlyPriceINR;
    final period = isYearly ? 'year' : 'month';
    return '₹$price per $period';
  }

  Map<String, dynamic> toJson() => {
        'tier': tier.index,
        'isYearly': isYearly,
        'startDate': startDate.toIso8601String(),
        'renewalDate': renewalDate.toIso8601String(),
        if (razorpayPaymentId != null) 'razorpayPaymentId': razorpayPaymentId,
        if (razorpayOrderId != null) 'razorpayOrderId': razorpayOrderId,
        'isCancelled': isCancelled,
        if (cancelledAt != null) 'cancelledAt': cancelledAt!.toIso8601String(),
      };

  factory UserSubscription.fromJson(Map<String, dynamic> json) => UserSubscription(
        tier: BloomPlanTier.values[json['tier'] as int],
        isYearly: json['isYearly'] as bool,
        startDate: DateTime.parse(json['startDate'] as String),
        renewalDate: DateTime.parse(json['renewalDate'] as String),
        razorpayPaymentId: json['razorpayPaymentId'] as String?,
        razorpayOrderId: json['razorpayOrderId'] as String?,
        isCancelled: json['isCancelled'] as bool? ?? false,
        cancelledAt: json['cancelledAt'] != null
            ? DateTime.tryParse(json['cancelledAt'] as String)
            : null,
      );
}

/// Central registry of all Bloom plans
abstract class BloomPlans {
  static const BloomPlan free = BloomPlan(
    tier: BloomPlanTier.free,
    name: 'Free',
    tagline: 'Start your wellness journey',
    emoji: '🌸',
    monthlyPriceINR: 0,
    yearlyPriceINR: 0,
    primaryColor: Color(0xFFA89B94),
    secondaryColor: Color(0xFFD0C0BA),
    features: [
      'Basic daily journal',
      'Mood logging',
      'Water tracker',
      'Sleep tracker',
      'Weight tracking',
      'Habit tracker',
      'Basic cycle calendar',
      'Basic insights',
      'Last 30 days history',
      'Basic charts',
      'Emergency contacts',
      'Export image',
    ],
    restrictions: [
      'Ads shown',
      'No AI insights',
      'No Groups',
      'No advanced reports',
      'Limited reminders',
      'Limited themes',
    ],
  );

  static const BloomPlan cycle = BloomPlan(
    tier: BloomPlanTier.cycle,
    name: 'Bloom Cycle+',
    tagline: 'Master your menstrual health',
    emoji: '🌙',
    monthlyPriceINR: 99,
    yearlyPriceINR: 899,
    primaryColor: Color(0xFFFC5C82),
    secondaryColor: Color(0xFFFF9BAB),
    features: [
      'Everything in Free',
      'Unlimited cycle tracking',
      'Ovulation prediction',
      'Fertility window',
      'PMS prediction',
      'Symptoms logging',
      'Pain tracker',
      'Period flow tracking',
      'Cravings & skin changes',
      'Energy level tracking',
      'Custom symptoms',
      'Cycle trends & insights',
      'Missed cycle alerts',
      'Hormonal patterns',
      'Mood vs Cycle graphs',
      'Sleep vs Cycle graphs',
      'Weight vs Cycle graphs',
      'No Ads',
    ],
  );

  static const BloomPlan pregnancy = BloomPlan(
    tier: BloomPlanTier.pregnancy,
    name: 'Bloom Pregnancy+',
    tagline: 'Every moment of your journey',
    emoji: '🤰',
    monthlyPriceINR: 149,
    yearlyPriceINR: 1349,
    primaryColor: Color(0xFFFF7E98),
    secondaryColor: Color(0xFFB07FD4),
    features: [
      'Everything in Free',
      'Week-by-week pregnancy guide',
      'Baby development tracker',
      'Mother body changes',
      'Kick counter',
      'Contraction timer',
      'Weight gain tracker',
      'Blood pressure & sugar logs',
      'Medicine & appointment reminders',
      'Ultrasound storage',
      'Hospital bag checklist',
      'Nutrition & exercise guidance',
      'Baby size comparison',
      'Vaccination schedule',
      'Trimester dashboard',
      'Doctor & partner notes',
      'Photo timeline',
      'Weight gain graph',
      'Baby movement graph',
      'Blood pressure & sugar graphs',
      'No Ads',
    ],
  );

  static const BloomPlan postpartum = BloomPlan(
    tier: BloomPlanTier.postpartum,
    name: 'Bloom Postpartum+',
    tagline: 'Your recovery & baby journey',
    emoji: '👶',
    monthlyPriceINR: 149,
    yearlyPriceINR: 1349,
    primaryColor: Color(0xFF6BCB9B),
    secondaryColor: Color(0xFF3B82F6),
    features: [
      'Everything in Free',
      'Recovery timeline',
      'Body changes tracker',
      'Pain & medication tracking',
      'Lochia tracking',
      'Postpartum depression screening',
      'Breastfeeding timer',
      'Bottle feeding & pumping tracker',
      'Diaper tracker',
      'Baby sleep tracking',
      'Baby growth tracking',
      'Vaccination & doctor visits',
      'Baby weight & sleep graphs',
      'Mother sleep analysis',
      'Feeding frequency charts',
      'Recovery progress graph',
      'No Ads',
    ],
  );

  static const BloomPlan premium = BloomPlan(
    tier: BloomPlanTier.premium,
    name: 'Bloom Premium',
    tagline: 'Everything. Unlimited. Yours.',
    emoji: '✨',
    monthlyPriceINR: 299,
    yearlyPriceINR: 2699,
    primaryColor: Color(0xFFD4AF37), // Gold
    secondaryColor: Color(0xFF1A1A1A), // Luxury Dark
    features: [
      'Everything in Cycle+',
      'Everything in Pregnancy+',
      'Everything in Postpartum+',
      'Private Groups (up to 10 members)',
      'Advanced AI health insights',
      'Weekly & monthly PDF reports',
      'Doctor sharing reports',
      'Family sharing',
      'Unlimited cloud backup',
      'Custom themes & icons',
      'Home screen widgets',
      'Unlimited reminders',
      'No Ads',
      'Priority support',
      'Early access to new features',
    ],
  );

  static const List<BloomPlan> all = [free, cycle, pregnancy, postpartum, premium];

  static BloomPlan fromTier(BloomPlanTier tier) {
    switch (tier) {
      case BloomPlanTier.free: return free;
      case BloomPlanTier.cycle: return cycle;
      case BloomPlanTier.pregnancy: return pregnancy;
      case BloomPlanTier.postpartum: return postpartum;
      case BloomPlanTier.premium: return premium;
    }
  }
}
