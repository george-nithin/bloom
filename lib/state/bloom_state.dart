import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/bestie.dart';
import '../models/journal_entry.dart';
import '../models/cycle.dart';
import '../models/daily_log.dart';
import '../models/shared_event.dart';
import '../models/reminder.dart';
import '../models/mood_log.dart';
import '../models/self_care_log.dart';
import '../models/pregnancy_models.dart';
import '../models/guide.dart';
import '../models/article.dart';
import '../models/pregnancy_week_detail.dart';
import '../models/baby_models.dart';
import '../models/yoga_models.dart';
import '../models/subscription_plan.dart';
import '../models/partner_model.dart';
import '../models/partner_quiz_model.dart';
import '../features/assessments/models/assessment_result.dart';
import '../models/lab_report.dart';
import '../features/hydration/services/hydration_state.dart';
import '../features/hydration/services/hydration_repository.dart';
import '../models/pregnancy_outcome.dart';


class CareHabit {
  final String id;
  final String name;
  final String icon; // Icon name corresponding to MaterialIcons name
  final String color; // hex string
  final String bg; // hex string
  final String freq;

  const CareHabit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.bg,
    required this.freq,
  });
}

class SkincareProduct {
  final String name;
  final String brand;
  final String description;
  final String suitability;
  final String price;
  final String url;
  final String imagePath; // Material icon key
  final String category;

  const SkincareProduct({
    required this.name,
    required this.brand,
    required this.description,
    required this.suitability,
    required this.price,
    required this.url,
    required this.imagePath,
    required this.category,
  });
}

const List<CareHabit> CARE_HABITS = [
  CareHabit(id: "spa", name: "Spa Day", icon: "spa", color: "#E85D75", bg: "#FFE4EC", freq: "Weekly"),
  CareHabit(id: "hair", name: "Hair Care Day", icon: "auto_awesome", color: "#F4A261", bg: "#FFF0E6", freq: "Bi-weekly"),
  CareHabit(id: "walk", name: "Hot Girl Walk", icon: "directions_walk", color: "#6BCB9B", bg: "#E6F5F0", freq: "Daily"),
  CareHabit(id: "mask", name: "Face Mask Night", icon: "face_retouching_natural", color: "#B07FD4", bg: "#F0E6FF", freq: "Twice a week"),
  CareHabit(id: "nails", name: "Nail Day", icon: "style", color: "#E85D75", bg: "#FFE4EC", freq: "Bi-weekly"),
  CareHabit(id: "sunday", name: "Self-Care Sunday", icon: "weekend", color: "#6B9FD4", bg: "#E8F0F8", freq: "Weekly"),
  CareHabit(id: "skin", name: "Skincare Routine", icon: "soap", color: "#6BCB9B", bg: "#E6F5F0", freq: "Daily"),
  CareHabit(id: "meal", name: "Meal Prep Day", icon: "restaurant", color: "#F4A261", bg: "#FFF0E6", freq: "Weekly"),
  CareHabit(id: "read", name: "Reading Hour", icon: "menu_book", color: "#B07FD4", bg: "#F0E6FF", freq: "Daily"),
  CareHabit(id: "detox", name: "Digital Detox", icon: "phonelink_erase", color: "#A89B94", bg: "#F0ECE8", freq: "Weekly"),
];

class CuratedProduct {
  final String name;
  final String brand;
  final String description;
  final String suitability;
  final String price;
  final String url;
  final String imagePath; // Material icon key
  final String category; // 'skin', 'hair', 'period', 'body'
  final String phase; // 'period', 'follicular', 'ovulation', 'luteal'
  final String whoItIsFor;
  final String skinType;

  const CuratedProduct({
    required this.name,
    required this.brand,
    required this.description,
    required this.suitability,
    required this.price,
    required this.url,
    required this.imagePath,
    required this.category,
    required this.phase,
    required this.whoItIsFor,
    required this.skinType,
  });
}

const List<CuratedProduct> CURATED_PRODUCTS = [
  // Skin Care
  CuratedProduct(
    name: "Calming Centella Moisturizer",
    brand: "Soothe Lab",
    description: "Soothes skin redness and sensitivity during your period phase when estrogen levels drop.",
    suitability: "Best for: Period Era (Days 1-5)",
    price: r"$18.50",
    url: "https://www.sephora.com",
    imagePath: "soap",
    category: "skin",
    phase: "period",
    whoItIsFor: "For girls experiencing dry skin, low energy, and period breakouts.",
    skinType: "Sensitive, Dry, and Irritated Skin",
  ),
  CuratedProduct(
    name: "Glow Vitamin C Serum",
    brand: "Bloom Beauty",
    description: "Hydrates and boosts radiance as estrogen levels rise in your follicular phase.",
    suitability: "Best for: Follicular Phase (Days 6-11)",
    price: r"$22.00",
    url: "https://www.sephora.com",
    imagePath: "auto_awesome",
    category: "skin",
    phase: "follicular",
    whoItIsFor: "For brightening dull, post-menstrual skin as energy levels recover.",
    skinType: "All Skin Types, Dull or Uneven Skin",
  ),
  CuratedProduct(
    name: "Hydrating Hyaluronic Acid Ampoule",
    brand: "Glow Recipe",
    description: "Locks in intense moisture to keep skin plump during your high-estrogen ovulation peak.",
    suitability: "Best for: Ovulation Peak (Days 12-19)",
    price: r"$29.00",
    url: "https://www.sephora.com",
    imagePath: "face_retouching_natural",
    category: "skin",
    phase: "ovulation",
    whoItIsFor: "For locking in moisture and glowing radiance during your peak ovulation days.",
    skinType: "Normal, Combination, and Dehydrated Skin",
  ),
  CuratedProduct(
    name: "Purifying Clay Mask",
    brand: "Slay Clay",
    description: "Deeply cleanses pores and reduces PMS breakouts during your progesterone-rich luteal phase.",
    suitability: "Best for: Luteal Phase (Days 20-28)",
    price: r"$16.00",
    url: "https://www.sephora.com",
    imagePath: "spa",
    category: "skin",
    phase: "luteal",
    whoItIsFor: "For reducing excess oil, grease, and hormonal PMS breakouts before your period.",
    skinType: "Oily, Acne-Prone, and Combination Skin",
  ),
  
  // Hair Care
  CuratedProduct(
    name: "Scalp Soothing Tea Tree Scrub",
    brand: "Spruce & Sage",
    description: "Exfoliates excess sebum and oils on the scalp during Luteal phase PMS hormonal shifts.",
    suitability: "Best for: Luteal Phase (Days 20-28)",
    price: r"$19.00",
    url: "https://www.sephora.com",
    imagePath: "auto_awesome",
    category: "hair",
    phase: "luteal",
    whoItIsFor: "For soothing oily, greasy, and itchy scalps triggered by pre-period progesterone surges.",
    skinType: "Oily and Sensitive Scalps",
  ),
  CuratedProduct(
    name: "Hydrating Honey Shampoo",
    brand: "Glow Locks",
    description: "Provides deep hydration for dull and dry hair during the low-hormone menstrual phase.",
    suitability: "Best for: Menstrual Phase (Days 1-5)",
    price: r"$14.50",
    url: "https://www.sephora.com",
    imagePath: "soap",
    category: "hair",
    phase: "period",
    whoItIsFor: "For restoring bounce, moisture, and life to dull, flat, and dry hair during your period.",
    skinType: "Dry, Damaged, and Flat Hair",
  ),
  CuratedProduct(
    name: "Volumizing Biotins Shampoo",
    brand: "Root Power",
    description: "Boosts hair volume and fullness during your high-estrogen follicular energy peak.",
    suitability: "Best for: Follicular Phase (Days 6-11)",
    price: r"$17.00",
    url: "https://www.sephora.com",
    imagePath: "auto_awesome",
    category: "hair",
    phase: "follicular",
    whoItIsFor: "For girls who want to maximize shine, strength, and bounce during their high-estrogen days.",
    skinType: "Fine, Thin, and Normal Hair Types",
  ),

  // Period Care
  CuratedProduct(
    name: "Organic Bamboo Day Pads (16ct)",
    brand: "Soft & Safe",
    description: "Ultra-thin, breathable organic bamboo sheets for clean and comfortable daily protection.",
    suitability: "Best for: Period Days",
    price: r"$8.99",
    url: "https://www.sephora.com",
    imagePath: "favorite",
    category: "period",
    phase: "period",
    whoItIsFor: "For girls seeking clean, organic, and ultra-comfortable cycle protection on heavy flow days.",
    skinType: "All Skin Types, Hypoallergenic (Very Safe)",
  ),
  CuratedProduct(
    name: "Herbal Cramp Relief Patches",
    brand: "Cramp Relief",
    description: "Air-activated warming patches with menthol and lavender to soothe menstrual cramps.",
    suitability: "Best for: Menstrual Cramps",
    price: r"$12.00",
    url: "https://www.sephora.com",
    imagePath: "favorite",
    category: "period",
    phase: "period",
    whoItIsFor: "For drug-free relief from lower backaches, pelvic cramps, and PMS muscle tension.",
    skinType: "All Skin Types (External application)",
  ),

  // Body & Bath
  CuratedProduct(
    name: "Rose Petal Moisturizing Soap",
    brand: "Nectar Bath",
    description: "Gently cleanses and softens body skin with natural rose extracts and nourishing oils.",
    suitability: "Best for: Daily Pampering",
    price: r"$9.50",
    url: "https://www.sephora.com",
    imagePath: "soap",
    category: "body",
    phase: "ovulation",
    whoItIsFor: "For a refreshing, luxurious, and fragrant pampering bath during your high-vibe days.",
    skinType: "All Skin Types, Dry Body Skin",
  ),
  CuratedProduct(
    name: "Exfoliating Sea Salt Scrub",
    brand: "Salt Breeze",
    description: "Polishes away dead skin cells to restore full body glow during follicular phase energy peaks.",
    suitability: "Best for: Follicular Phase (Days 6-11)",
    price: r"$15.00",
    url: "https://www.sephora.com",
    imagePath: "style",
    category: "body",
    phase: "follicular",
    whoItIsFor: "For exfoliating rough patches and polishing body skin to lock in a smooth, healthy glow.",
    skinType: "Normal, Dry, and Oily Body Skin",
  ),
];

class JournalTheme {
  final String id;
  final String name;
  final String coverColor;
  final String pageColor;
  final String textColor;
  final String accentColor;
  final bool hasGridLines;
  final bool hasPageLines;
  final String fontStyle; // 'caveat' or 'outfit'
  final String defaultBgImage;

  const JournalTheme({
    required this.id,
    required this.name,
    required this.coverColor,
    required this.pageColor,
    required this.textColor,
    required this.accentColor,
    this.hasGridLines = false,
    this.hasPageLines = false,
    required this.fontStyle,
    required this.defaultBgImage,
  });
}

const List<JournalTheme> JOURNAL_THEMES = [
  JournalTheme(
    id: "coquette",
    name: "Coquette Pink",
    coverColor: "#E85D75",
    pageColor: "#FFF0F3",
    textColor: "#4A1521",
    accentColor: "#D03B5A",
    hasPageLines: true,
    fontStyle: "caveat",
    defaultBgImage: "https://images.unsplash.com/photo-1518199266791-5375a83190b7?q=80&w=600",
  ),
  JournalTheme(
    id: "matcha",
    name: "Matcha Sage",
    coverColor: "#8FA89B",
    pageColor: "#F3F6F4",
    textColor: "#1E352F",
    accentColor: "#5D7A68",
    hasGridLines: true,
    fontStyle: "outfit",
    defaultBgImage: "https://images.unsplash.com/photo-1542273917363-3b1817f69a2d?q=80&w=600",
  ),
  JournalTheme(
    id: "midnight",
    name: "Midnight Starry",
    coverColor: "#1D1B26",
    pageColor: "#232130",
    textColor: "#E2E0EE",
    accentColor: "#B09FFF",
    fontStyle: "caveat",
    defaultBgImage: "https://images.unsplash.com/photo-1506318137071-a8e063b4bec0?q=80&w=600",
  ),
  JournalTheme(
    id: "cottagecore",
    name: "Cottage Lavender",
    coverColor: "#9E8FB2",
    pageColor: "#F8F5FC",
    textColor: "#38235C",
    accentColor: "#7A5EA7",
    hasPageLines: true,
    fontStyle: "caveat",
    defaultBgImage: "https://images.unsplash.com/photo-1528183429752-a97d0bf99b5a?q=80&w=600",
  ),
  JournalTheme(
    id: "y2k",
    name: "Pixel Y2K",
    coverColor: "#D946EF",
    pageColor: "#0F172A",
    textColor: "#38BDF8",
    accentColor: "#F472B6",
    hasGridLines: true,
    fontStyle: "outfit",
    defaultBgImage: "https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?q=80&w=600",
  ),
];

class CycleInfoResult {
  final String phase;
  final String status;
  final String sub;
  final int day;

  CycleInfoResult({
    required this.phase,
    required this.status,
    required this.sub,
    required this.day,
  });
}

class BloomState extends ChangeNotifier {
  String _name = "You";
  List<Cycle> _cycles = [];
  Map<String, DailyLog> _dailyLogs = {};
  List<JournalEntry> _journal = [];
  List<Bestie> _friends = [];
  List<SharedEvent> _events = [];
  List<Reminder> _reminders = [];
  List<MoodLog> _moods = [];
  List<SelfCareLog> _selfCareLogs = [];
  Map<String, List<String>> _sc = {};

  // Achievements
  int _totalXp = 4820; // Simulated
  Set<String> _unlockedAchievements = {
    'daily_welcome', 'daily_first', 'daily_week', 'daily_14', 'daily_30',
    'period_first', 'period_explorer', 'period_monthly',
    'yoga_first', 'yoga_morning', 'yoga_10', 'yoga_25',
    'work_first', 'work_7', 'preg_start', 'preg_week1'
  };
  Map<String, int> _achievementProgress = {
    'daily_60': 42,
    'period_predictor': 1,
    'yoga_50': 42,
    'work_25': 18,
    'sec_nightowl': 7,
    'sec_early': 12,
  };

  int get totalXp => _totalXp;
  Set<String> get unlockedAchievements => _unlockedAchievements;
  Map<String, int> get achievementProgress => _achievementProgress;

  void grantAchievementXp(int amount) {
    _totalXp += amount;
    notifyListeners();
  }

  void updateAchievementProgress(String id, int current, int target) {
    if (_unlockedAchievements.contains(id)) return;
    _achievementProgress[id] = current;
    if (current >= target) {
      _unlockedAchievements.add(id);
    }
    notifyListeners();
  }
  int _cyLen = 28;
  int _pLen = 5;
  int _calM = DateTime.now().month - 1; // 0-indexed month
  double? _height;
  double? _weight;
  int _calY = DateTime.now().year;
  String _journalThemeId = 'coquette';
  String? _journalBgImage;
  String? _dob;
  bool _notificationsEnabled = true;

  // Pregnancy features state
  List<PregnancySession> _pregnancySessions = [];
  List<PregnancyChapter> _pregnancyChapters = [];
  List<PregnancySymptom> _pregnancySymptoms = [];
  List<DoctorAppointment> _doctorAppointments = [];
  List<EducationalGuide> _educationalGuides = [];
  List<Article> _articles = [];
  List<YogaSession> _yogaSessions = [];
  List<YogaCategory> _yogaCategories = [];
  List<YogaDailyPlan> _yogaDailyPlans = [];
  List<YogaWeeklyChallenge> _yogaWeeklyChallenges = [];
  List<PregnancyYogaWeek> _pregnancyYogaWeeks = [];
  List<YogaHistoryRecord> _yogaHistory = [];
  List<YogaSavedSession> _yogaSavedSessions = [];
  UserSubscription? _activeSubscription;
  DateTime? _lastPhaseIntroShown;
  List<PregnancyWeekDetail> _weekDetails = [];
  final Map<int, PregnancyWeekDetail> _weekDetailCache = {};

  // Baby features state
  List<FeedingLog> _feedingLogs = [];
  List<DiaperLog> _diaperLogs = [];
  List<BabySleepLog> _babySleepLogs = [];


  int _xp = 0;
  int _level = 1;
  int _gems = 0;
  int _stressLevel = 2;
  bool _isPregnant = false;
  bool _tryingToConceive = true;
  DateTime? _pregnancyStartDate;
  DateTime? _pregnancyConfirmationDate;
  DateTime? _estimatedDueDate;
  String? _pregnancyConfirmationMethod;
  List<PregnancyOutcome> _pregnancyOutcomes = [];
  
  bool _isPostpartum = false;
  DateTime? _postpartumStartDate;

  String? _squadGroupId;
  String? _squadGroupName;
  String? _squadInviteCode;
  List<Map<String, dynamic>> _squadMembers = [];

  // Partner mode
  PartnerConnection _partner = const PartnerConnection();
  RealtimeChannel? _partnerChannel;
  bool _isPartnerUser = false; // true when this account entered via partner code
  String _partnerNickname = 'Babe';
  Map<String, QuizAnswer> _partnerQuizAnswers = {
    'quiz_love_language': QuizAnswer(
      quizId: 'quiz_love_language',
      userAnswer: 'Through actions',
      partnerAnswer: 'All of the above',
      userAnsweredAt: DateTime.now(),
      partnerAnsweredAt: DateTime.now(),
    ),
  };
  List<SentPartnerGift> _sentPartnerGifts = [];

  // Supabase dynamic lists
  List<CuratedProduct> _productsDb = [];
  List<String> _savedProductIds = [];
  List<JournalTheme> _themesDb = [];

  Map<String, List<AssessmentResult>> _assessmentHistory = {};
  List<LabReport> _labReports = [];

  bool _initialized = false;
  bool _hasCompletedOnboarding = false;
  bool _hasCompletedOnboardingDevice = false;

  HydrationState? _hydrationState;
  HydrationState? get hydrationState => _hydrationState;

  BloomState() {
    _initDefaults();
    _loadState();
    _initSupabaseListeners();
  }

  // Getters
  String get name => _name;
  List<Cycle> get cycles => _cycles;
  Map<String, DailyLog> get dailyLogs => _dailyLogs;
  List<JournalEntry> get journal => _journal;
  List<Bestie> get friends => _friends;
  List<SharedEvent> get events => _events;
  List<Reminder> get reminders => _reminders;
  List<MoodLog> get moods => _moods;
  List<FeedingLog> get feedingLogs => _feedingLogs;
  List<PregnancyWeekDetail> get weekDetails => _weekDetails;
  PregnancyWeekDetail? weekDetailFor(int week) => _weekDetailCache[week];
  List<DiaperLog> get diaperLogs => _diaperLogs;
  List<BabySleepLog> get babySleepLogs => _babySleepLogs;
  List<SelfCareLog> get selfCareLogs => _selfCareLogs;
  List<String> get savedProductIds => _savedProductIds;
  int get xp => _xp;
  int get level => _level;
  int get gems => _gems;
  String? get squadGroupId => _squadGroupId;
  String? get squadGroupName => _squadGroupName;
  String? get squadInviteCode => _squadInviteCode;
  List<Map<String, dynamic>> get squadMembers => _squadMembers;
  String get journalThemeId => _journalThemeId;
  String? get journalBgImage => _journalBgImage;
  String? get dob => _dob;

  int? get age {
    if (_dob == null) return null;
    try {
      final birthDate = DateTime.parse(_dob!);
      final today = DateTime.now();
      int currentAge = today.year - birthDate.year;
      if (today.month < birthDate.month || (today.month == birthDate.month && today.day < birthDate.day)) {
        currentAge--;
      }
      return currentAge;
    } catch (_) {
      return null;
    }
  }

  bool get isAdult {
    final userAge = age;
    if (userAge == null) return false;
    return userAge >= 18;
  }
  Map<String, List<AssessmentResult>> get assessmentHistory => _assessmentHistory;
  Map<String, List<String>> get sc => _sc;
  int get cyLen {
    if (_cycles.length >= 2) {
      final sortedCycles = List<Cycle>.from(_cycles)
        ..sort((a, b) => a.startDate.compareTo(b.startDate));
      int totalDays = 0;
      for (int i = 0; i < sortedCycles.length - 1; i++) {
        final d1 = DateTime.parse(sortedCycles[i].startDate);
        final d2 = DateTime.parse(sortedCycles[i+1].startDate);
        totalDays += d2.difference(d1).inDays.abs();
      }
      return totalDays ~/ (sortedCycles.length - 1);
    }
    return _cyLen;
  }
  
  int get pLen {
    if (_cycles.isNotEmpty) {
      int totalDays = 0;
      int count = 0;
      for (var c in _cycles) {
        if (c.endDate != null) {
          final d1 = DateTime.parse(c.startDate);
          final d2 = DateTime.parse(c.endDate!);
          totalDays += d2.difference(d1).inDays.abs() + 1;
          count++;
        }
      }
      if (count > 0) return totalDays ~/ count;
    }
    return _pLen;
  }
  int get calM => _calM;
  double? get height => _height;
  double? get weight => _weight;
  int get calY => _calY;
  int get stressLevel => _stressLevel;
  List<PregnancySession> get pregnancySessions => _pregnancySessions;
  List<PregnancyChapter> get pregnancyChapters => _pregnancyChapters;
  List<PregnancySymptom> get pregnancySymptoms => _pregnancySymptoms;
  List<DoctorAppointment> get doctorAppointments => _doctorAppointments;
  List<EducationalGuide> get educationalGuides => _educationalGuides;
  List<Article> get articles {
    if (isAdult) return _articles;
    return _articles.where((a) => a.category.toLowerCase() != 'sex').toList();
  }
  List<YogaSession> get yogaSessions => _yogaSessions;
  List<YogaCategory> get yogaCategories => _yogaCategories;
  List<YogaDailyPlan> get yogaDailyPlans => _yogaDailyPlans;
  List<YogaWeeklyChallenge> get yogaWeeklyChallenges => _yogaWeeklyChallenges;
  List<PregnancyYogaWeek> get pregnancyYogaWeeks => _pregnancyYogaWeeks;
  List<YogaHistoryRecord> get yogaHistory => _yogaHistory;
  List<YogaSavedSession> get yogaSavedSessions => _yogaSavedSessions;
  UserSubscription? get activeSubscription => _activeSubscription;
  BloomPlanTier get currentTier => _activeSubscription?.tier ?? BloomPlanTier.free;
  bool get isPremium => currentTier == BloomPlanTier.premium;
  bool get hasCyclePlan => currentTier == BloomPlanTier.cycle || isPremium;
  bool get hasPregnancyPlan => currentTier == BloomPlanTier.pregnancy || isPremium;
  bool get hasPostpartumPlan => currentTier == BloomPlanTier.postpartum || isPremium;

  // Partner getters
  PartnerConnection get partner => _partner;
  PartnerStatus get partnerStatus {
    if (_partner.status == PartnerStatus.waitingForPartner && _partner.isCodeExpired) {
      return PartnerStatus.notConnected;
    }
    return _partner.status;
  }
  bool get hasPartner => _partner.status == PartnerStatus.connected;
  bool get isPartnerUser => _isPartnerUser;
  String get partnerNickname => _partner.partnerName?.isNotEmpty == true ? _partner.partnerName! : _partnerNickname;
  QuizQuestion get currentDailyQuiz => kSampleQuizQuestions[0];
  QuizAnswer? getQuizAnswer(String quizId) => _partnerQuizAnswers[quizId];
  List<SentPartnerGift> get sentPartnerGifts => List.unmodifiable(_sentPartnerGifts);

  List<Article> articlesForPhase(String phase) =>
      articles.where((a) => a.isPublished && a.matchesPhase(phase)).toList();
  Map<String, List<Article>> articlesGroupedByCategory(String phase) {
    final filtered = articlesForPhase(phase);
    final Map<String, List<Article>> grouped = {};
    for (final a in filtered) {
      grouped.putIfAbsent(a.category, () => []).add(a);
    }
    return grouped;
  }
  bool get isPregnant => _isPregnant;
  bool get tryingToConceive => _tryingToConceive;
  DateTime? get pregnancyStartDate => _pregnancyStartDate;
  DateTime? get pregnancyConfirmationDate => _pregnancyConfirmationDate;
  DateTime? get estimatedDueDate => _estimatedDueDate;
  String? get pregnancyConfirmationMethod => _pregnancyConfirmationMethod;
  List<PregnancyOutcome> get pregnancyOutcomes => _pregnancyOutcomes;

  void setTryingToConceive(bool val) {
    _tryingToConceive = val;
    _saveState();
    notifyListeners();
  }

  /// Returns the next predicted period start date, or null if no cycles.
  DateTime? getNextPredictedPeriodDate() {
    if (_cycles.isEmpty) return null;
    final sorted = List.from(_cycles)..sort((a, b) => b.startDate.compareTo(a.startDate));
    final lastStart = DateTime.parse(sorted.first.startDate);
    final avgLen = cyLen > 0 ? cyLen : 28;
    final daysSince = DateTime.now().difference(lastStart).inDays;
    DateTime projectedStart = lastStart;
    if (daysSince >= avgLen) {
      final cyclesBetween = daysSince ~/ avgLen;
      projectedStart = lastStart.add(Duration(days: cyclesBetween * avgLen));
    }
    return projectedStart.add(Duration(days: avgLen));
  }

  /// Returns the next predicted ovulation date (14 days before next period).
  DateTime? getNextOvulationDate() {
    final nextPeriod = getNextPredictedPeriodDate();
    if (nextPeriod == null) return null;
    return nextPeriod.subtract(const Duration(days: 14));
  }

  bool get shouldShowPhaseIntro {
    if (_lastPhaseIntroShown == null) return true;
    return DateTime.now().difference(_lastPhaseIntroShown!).inDays >= 7;
  }

  void markPhaseIntroShown() {
    _lastPhaseIntroShown = DateTime.now();
    _saveState();
    notifyListeners();
  }

  bool get isPostpartum => _isPostpartum;
  DateTime? get postpartumStartDate => _postpartumStartDate;
  bool get initialized => _initialized;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get hasCompletedOnboarding {
    if (currentUser != null) {
      return _hasCompletedOnboarding;
    }
    return _hasCompletedOnboarding || _hasCompletedOnboardingDevice;
  }

  List<LabReport> get labReports => List.unmodifiable(_labReports);

  void addLabReport(LabReport report) async {
    _labReports.removeWhere((r) => r.id == report.id);
    _labReports.insert(0, report);
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        final supabase = Supabase.instance.client;
        await supabase.from('lab_report').upsert({
          'id': report.id,
          'user_id': user.id,
          'file_name': report.fileName,
          'report_date': report.reportDate.toIso8601String(),
          'title': report.title,
          'overall_score': report.overallScore,
          'overall_status': report.overallStatus,
          'key_findings': report.keyFindings,
          'diet_recommendations': report.dietRecommendations,
          'supplement_recommendations': report.supplementRecommendations,
          'lifestyle_recommendations': report.lifestyleRecommendations,
          'questions_for_doctor': report.questionsForDoctor,
          'raw_extracted_text': report.rawExtractedText,
          'file_url': report.fileUrl,
          'created_at': report.createdAt.toIso8601String(),
        });
        
        // Also upsert biomarkers
        for (var b in report.biomarkers) {
          await supabase.from('lab_biomarker').upsert({
            'id': b.id,
            'report_id': report.id,
            'user_id': user.id,
            'name': b.name,
            'value': b.value,
            'value_display': b.valueDisplay,
            'unit': b.unit,
            'reference_range': b.referenceRange,
            'status': b.status.name,
            'category': b.category,
            'clinical_insight': b.clinicalInsight,
          });
        }
      } catch (e) {
        debugPrint("Error syncing lab report to supabase: $e");
      }
    }
  }

  void deleteLabReport(String reportId) {
    _labReports.removeWhere((r) => r.id == reportId);
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        Supabase.instance.client.from('lab_report').delete().eq('id', reportId).catchError((e) {
          debugPrint("Error deleting lab report from Supabase: $e");
        });
      } catch (e) {
        debugPrint("Error deleting lab report: $e");
      }
    }
  }

  // Supabase dynamic catalog getters (fall back to local defaults if empty)
  List<CuratedProduct> get productsDb => _productsDb.isEmpty ? CURATED_PRODUCTS : _productsDb;
  List<JournalTheme> get themesDb => _themesDb.isEmpty ? JOURNAL_THEMES : _themesDb;

  User? get currentUser {
    try {
      return Supabase.instance.client.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  void _initDefaults() {
    _name = "You";
    _cycles = [];
    _dailyLogs = {};
    _journal = [];
    _friends = [
      Bestie(id: "f1", name: "Mia", color: "#E85D75", status: "cycle day 2", st: "period", on: true),
      Bestie(id: "f2", name: "Zara", color: "#F4A261", status: "feeling good", st: "good", on: true),
      Bestie(id: "f3", name: "Lily", color: "#6BCB9B", status: "ovulation phase", st: "ovu", on: true)
    ];
    
    // Seed events relative to today
    final today = DateTime.now();
    _events = [
      SharedEvent(
        id: "e1",
        group_id: "group1",
        creator_id: "Zara",
        title: "Squad Spa Day",
        category: "spa",
        event_date: _formatDate(today.add(const Duration(days: 3))),
        event_time: "18:00:00",
        attachment_urls: const [],
        created_at: DateTime.now().toIso8601String(),
        responses: const {},
      ),
      SharedEvent(
        id: "e2",
        group_id: "group1",
        creator_id: "Mia",
        title: "Mia needs good vibes — cycle day 1",
        category: "spa",
        event_date: _formatDate(today),
        event_time: "12:00:00",
        attachment_urls: const [],
        created_at: DateTime.now().toIso8601String(),
        responses: const {},
      ),
      SharedEvent(
        id: "e3",
        group_id: "group1",
        creator_id: "Lily",
        title: "Hot Girl Walk — Central Park",
        category: "outing",
        event_date: _formatDate(today.add(const Duration(days: 1))),
        event_time: "09:30:00",
        attachment_urls: const [],
        created_at: DateTime.now().toIso8601String(),
        responses: const {},
      ),
      SharedEvent(
        id: "e4",
        group_id: "group1",
        creator_id: "Zara",
        title: "Movie Night at Zara's",
        category: "movie",
        event_date: _formatDate(today.add(const Duration(days: 5))),
        event_time: "20:00:00",
        attachment_urls: const [],
        created_at: DateTime.now().toIso8601String(),
        responses: const {},
      ),
      SharedEvent(
        id: "e5",
        group_id: "group1",
        creator_id: "Lily",
        title: "Brunch Date — that new place",
        category: "dinner",
        event_date: _formatDate(today.add(const Duration(days: 7))),
        event_time: "11:00:00",
        attachment_urls: const [],
        created_at: DateTime.now().toIso8601String(),
        responses: const {},
      ),
    ];

    _reminders = [
      Reminder(
        id: "r1",
        title: "Order Period Care Essentials",
        category: "self_care",
        repeat_interval: "once",
        scheduled_time: "08:00:00",
        notifications_enabled: true,
        is_active: true,
        completed_dates: const [],
        skipped_dates: const [],
        missed_dates: const [],
        created_at: DateTime.now().toIso8601String(),
      ),
      Reminder(
        id: "r2",
        title: "Do Pamper Spa Treatment Session",
        category: "self_care",
        repeat_interval: "weekly",
        scheduled_time: "19:00:00",
        notifications_enabled: true,
        is_active: true,
        completed_dates: const [],
        skipped_dates: const [],
        missed_dates: const [],
        created_at: DateTime.now().toIso8601String(),
      ),
      Reminder(
        id: "r3",
        title: "Do Clay Face Mask",
        category: "self_care",
        repeat_interval: "weekly",
        scheduled_time: "21:00:00",
        notifications_enabled: true,
        is_active: true,
        completed_dates: const [],
        skipped_dates: const [],
        missed_dates: const [],
        created_at: DateTime.now().toIso8601String(),
      ),
    ];

    _sc = {};
    for (var habit in CARE_HABITS) {
      if (habit.id == "skin" || habit.id == "walk") {
        _sc[habit.id] = [DateTime.now().toIso8601String().split('T')[0]];
      } else {
        _sc[habit.id] = [];
      }
    }
  }

  // Load from Shared Preferences
  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Initialize HydrationState
    _hydrationState = HydrationState(HydrationRepository(prefs));
    _hydrationState!.addListener(notifyListeners);

    try {
      _hasCompletedOnboardingDevice = prefs.getBool("onboarding_completed_device") ?? false;
      final raw = prefs.getString("bloom_v2");
      if (raw != null) {
        final decoded = json.decode(raw) as Map<String, dynamic>;
        
        if (decoded.containsKey('name')) _name = decoded['name'];
        if (decoded.containsKey('cyLen')) _cyLen = decoded['cyLen'];
        if (decoded.containsKey('pLen')) _pLen = decoded['pLen'];
        if (decoded.containsKey('calM')) _calM = decoded['calM'];
        if (decoded.containsKey('calY')) _calY = decoded['calY'];

        
        if (decoded.containsKey('cycles')) {
          _cycles = (decoded['cycles'] as List)
              .map((p) => Cycle.fromJson(p))
              .toList();
        }
        if (decoded.containsKey('dailyLogs')) {
          final dlMap = decoded['dailyLogs'] as Map<String, dynamic>;
          _dailyLogs = dlMap.map((key, value) => MapEntry(key, DailyLog.fromJson(value)));
        } else if (decoded.containsKey('periods')) {
          // Migration from periods to cycles and dailyLogs
          final legacyPeriods = (decoded['periods'] as List).map((p) => p as Map<String, dynamic>).toList();
          for (var lp in legacyPeriods) {
             final c = Cycle(id: lp['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(), startDate: lp['start_date'] ?? lp['date'], endDate: lp['end_date'], createdAt: DateTime.now().toIso8601String());
             _cycles.add(c);
             final d = DailyLog(date: c.startDate, cycleId: c.id, isPeriodDay: true, periodDayNumber: 1, flow: lp['flow_level'] ?? lp['flow'], painLevel: lp['pain_level'], symptoms: List<String>.from(lp['symptoms'] ?? []), notes: lp['notes'] != null && lp['notes'].isNotEmpty ? [NoteEntry(text: lp['notes'], timestamp: DateTime.now().toIso8601String())] : [], createdAt: DateTime.now().toIso8601String(), updatedAt: DateTime.now().toIso8601String());
             _dailyLogs[c.startDate] = d;
          }
        }

        if (decoded.containsKey('journal')) {
          _journal = (decoded['journal'] as List)
              .map((j) => JournalEntry.fromJson(j))
              .toList();
        }
        if (decoded.containsKey('friends')) {
          _friends = (decoded['friends'] as List)
              .map((f) => Bestie.fromJson(f))
              .toList();
        }
        if (decoded.containsKey('events')) {
          _events = (decoded['events'] as List)
              .map((e) => SharedEvent.fromJson(e))
              .toList();
        }
        
        if (decoded.containsKey('feedingLogs')) {
          _feedingLogs = (decoded['feedingLogs'] as List).map((e) => FeedingLog.fromJson(e)).toList();
        }
        if (decoded.containsKey('diaperLogs')) {
          _diaperLogs = (decoded['diaperLogs'] as List).map((e) => DiaperLog.fromJson(e)).toList();
        }
        if (decoded.containsKey('babySleepLogs')) {
          _babySleepLogs = (decoded['babySleepLogs'] as List).map((e) => BabySleepLog.fromJson(e)).toList();
        }

        if (decoded.containsKey('reminders')) {
          _reminders = (decoded['reminders'] as List)
              .map((r) => Reminder.fromJson(r))
              .toList();
        } else {
          _reminders = [
            Reminder(
              id: "r1",
              title: "Order Period Care Essentials",
              category: "self_care",
              repeat_interval: "once",
              scheduled_time: "08:00:00",
              notifications_enabled: true,
              is_active: true,
              completed_dates: const [],
              skipped_dates: const [],
              missed_dates: const [],
              created_at: DateTime.now().toIso8601String(),
            ),
            Reminder(
              id: "r2",
              title: "Do Pamper Spa Treatment Session",
              category: "self_care",
              repeat_interval: "weekly",
              scheduled_time: "19:00:00",
              notifications_enabled: true,
              is_active: true,
              completed_dates: const [],
              skipped_dates: const [],
              missed_dates: const [],
              created_at: DateTime.now().toIso8601String(),
            ),
            Reminder(
              id: "r3",
              title: "Do Clay Face Mask",
              category: "self_care",
              repeat_interval: "weekly",
              scheduled_time: "21:00:00",
              notifications_enabled: true,
              is_active: true,
              completed_dates: const [],
              skipped_dates: const [],
              missed_dates: const [],
              created_at: DateTime.now().toIso8601String(),
            ),
          ];
        }
        if (decoded.containsKey('moods')) {
          _moods = (decoded['moods'] as List)
              .map((m) => MoodLog.fromJson(m))
              .toList();
        }
        if (decoded.containsKey('selfCareLogs')) {
          _selfCareLogs = (decoded['selfCareLogs'] as List)
              .map((s) => SelfCareLog.fromJson(s))
              .toList();
        }
        if (decoded.containsKey('xp')) _xp = decoded['xp'];
        if (decoded.containsKey('level')) _level = decoded['level'];
        if (decoded.containsKey('gems')) _gems = decoded['gems'];
        if (decoded.containsKey('stressLevel')) _stressLevel = decoded['stressLevel'];
        if (decoded.containsKey('sc')) {
          final scMap = decoded['sc'] as Map<String, dynamic>;
          scMap.forEach((key, value) {
            if (value is bool) {
              _sc[key] = value ? [DateTime.now().toIso8601String().split('T')[0]] : [];
            } else if (value is List) {
              _sc[key] = List<String>.from(value);
            }
          });
        }
        if (decoded.containsKey('journalThemeId')) _journalThemeId = decoded['journalThemeId'];
        if (decoded.containsKey('journalBgImage')) _journalBgImage = decoded['journalBgImage'];
        if (decoded.containsKey('dob')) _dob = decoded['dob'];
        if (decoded.containsKey('height')) _height = (decoded['height'] as num).toDouble();
        if (decoded.containsKey('weight')) _weight = (decoded['weight'] as num).toDouble();
        if (decoded.containsKey('notificationsEnabled')) _notificationsEnabled = decoded['notificationsEnabled'];
        if (decoded.containsKey('hasCompletedOnboarding')) _hasCompletedOnboarding = decoded['hasCompletedOnboarding'];
        if (decoded.containsKey('isPregnant')) _isPregnant = decoded['isPregnant'];
        if (decoded.containsKey('tryingToConceive')) _tryingToConceive = decoded['tryingToConceive'];
        if (decoded.containsKey('pregnancyStartDate') && decoded['pregnancyStartDate'] != null) {
          _pregnancyStartDate = DateTime.tryParse(decoded['pregnancyStartDate']);
        }
        if (decoded.containsKey('pregnancyConfirmationDate') && decoded['pregnancyConfirmationDate'] != null) {
          _pregnancyConfirmationDate = DateTime.tryParse(decoded['pregnancyConfirmationDate']);
        }
        if (decoded.containsKey('estimatedDueDate') && decoded['estimatedDueDate'] != null) {
          _estimatedDueDate = DateTime.tryParse(decoded['estimatedDueDate']);
        }
        if (decoded.containsKey('pregnancyConfirmationMethod')) {
          _pregnancyConfirmationMethod = decoded['pregnancyConfirmationMethod'];
        }
        if (decoded.containsKey('pregnancyOutcomes')) {
          _pregnancyOutcomes = (decoded['pregnancyOutcomes'] as List)
              .map((e) => PregnancyOutcome.fromJson(e))
              .toList();
        }
        
        if (decoded.containsKey('lastPhaseIntroShown') && decoded['lastPhaseIntroShown'] != null) {
          _lastPhaseIntroShown = DateTime.tryParse(decoded['lastPhaseIntroShown']);
        }
        
        if (decoded.containsKey('isPostpartum')) _isPostpartum = decoded['isPostpartum'];
        if (decoded.containsKey('postpartumStartDate') && decoded['postpartumStartDate'] != null) {
          _postpartumStartDate = DateTime.tryParse(decoded['postpartumStartDate']);
        }
        if (decoded.containsKey('savedProductIds')) {
          _savedProductIds = List<String>.from(decoded['savedProductIds']);
        }
        if (decoded.containsKey('activeSubscription') && decoded['activeSubscription'] != null) {
          _activeSubscription = UserSubscription.fromJson(
            Map<String, dynamic>.from(decoded['activeSubscription'] as Map));
        }
        if (decoded.containsKey('partner') && decoded['partner'] != null) {
          _partner = PartnerConnection.fromJson(
            Map<String, dynamic>.from(decoded['partner'] as Map));
        }
        if (decoded.containsKey('isPartnerUser')) {
          _isPartnerUser = decoded['isPartnerUser'] ?? false;
        }
      }
    } catch (e) {
      // Failed to load, fall back to defaults
    } finally {
      try {
        fetchProductsFromSupabase();
        fetchThemesFromSupabase();
        fetchUserDataFromSupabase();
        fetchEducationalGuidesFromSupabase();
        fetchArticlesFromSupabase();
        fetchYogaSessionsFromSupabase();
        fetchYogaExpandedData();
      } catch (e) {
        debugPrint('Error during post-load fetch: $e');
      }
      if (prefs.containsKey('assessmentHistory')) {
        final Map<String, dynamic> raw = jsonDecode(prefs.getString('assessmentHistory')!);
        _assessmentHistory = raw.map((k, v) {
          final list = (v as List).map((r) => AssessmentResult.fromJson(r as Map<String, dynamic>)).toList();
          return MapEntry(k, list);
        });
      }
      if (prefs.containsKey('labReports')) {
          _labReports = (jsonDecode(prefs.getString('labReports')!) as List)
              .map((r) => LabReport.fromJson(r as Map<String, dynamic>))
              .toList();
      }

      _initialized = true;
      _updateHydrationContext();
      notifyListeners();
    }
  }

  void _updateHydrationContext() {
    if (_hydrationState != null) {
      String? phase; // Can add phase logic here if needed
      _hydrationState!.updateContext(
        phase: phase,
        isPregnant: _isPregnant,
        pregnancyWeek: _isPregnant ? _getCurrentPregnancyWeek() : 0,
        exerciseMinutes: 0,
      );
    }
  }

  int _getCurrentPregnancyWeek() {
    if (_pregnancyStartDate == null) return 0;
    return (DateTime.now().difference(_pregnancyStartDate!).inDays / 7).floor() + 1;
  }

  // Save to Shared Preferences
  Future<void> _saveState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {
        'name': _name,
        'cyLen': _cyLen,
        'pLen': _pLen,
        'calM': _calM,
        'calY': _calY,
        'cycles': _cycles.map((p) => p.toJson()).toList(),
        'dailyLogs': _dailyLogs.map((key, value) => MapEntry(key, value.toJson())),
        'journal': _journal.map((j) => j.toJson()).toList(),
        'friends': _friends.map((f) => f.toJson()).toList(),
        'events': _events.map((e) => e.toJson()).toList(),
        'reminders': _reminders.map((r) => r.toJson()).toList(),
        'moods': _moods.map((m) => m.toJson()).toList(),

        'feedingLogs': _feedingLogs.map((e) => e.toJson()).toList(),
        'diaperLogs': _diaperLogs.map((e) => e.toJson()).toList(),
        'babySleepLogs': _babySleepLogs.map((e) => e.toJson()).toList(),

        'selfCareLogs': _selfCareLogs.map((s) => s.toJson()).toList(),
        'xp': _xp,
        'level': _level,
        'gems': _gems,
        'stressLevel': _stressLevel,
        'journalThemeId': _journalThemeId,
        'journalBgImage': _journalBgImage,
        'dob': _dob,
        'notificationsEnabled': _notificationsEnabled,
        'hasCompletedOnboarding': _hasCompletedOnboarding,
        'height': _height,
        'weight': _weight,
        'isPregnant': _isPregnant,
        'tryingToConceive': _tryingToConceive,
        'pregnancyStartDate': _pregnancyStartDate?.toIso8601String(),
        'pregnancyConfirmationDate': _pregnancyConfirmationDate?.toIso8601String(),
        'estimatedDueDate': _estimatedDueDate?.toIso8601String(),
        'pregnancyConfirmationMethod': _pregnancyConfirmationMethod,
        'pregnancyOutcomes': _pregnancyOutcomes.map((e) => e.toJson()).toList(),
        'isPostpartum': _isPostpartum,
        'postpartumStartDate': _postpartumStartDate?.toIso8601String(),
        'sc': _sc,
        'savedProductIds': _savedProductIds,
        'assessmentHistory': _assessmentHistory.map((k, v) => MapEntry(k, v.map((r) => r.toJson()).toList())),
        'labReports': _labReports.map((r) => r.toJson()).toList(),
        'lastPhaseIntroShown': _lastPhaseIntroShown?.toIso8601String(),
        'activeSubscription': _activeSubscription?.toJson(),
        'partner': _partner.toJson(),
        'isPartnerUser': _isPartnerUser,
      };
      await prefs.setString("bloom_v2", json.encode(data));
    } catch (e) {
      // Failed to save
    }
  }

  void gainXP(int amount) {
    _xp += amount;
    final nextLevelThreshold = _level * 100;
    if (_xp >= nextLevelThreshold) {
      _xp -= nextLevelThreshold;
      _level++;
    }
    _saveState();
    notifyListeners();
  }

  void completeOnboarding() {
    _hasCompletedOnboarding = true;
    _hasCompletedOnboardingDevice = true;
    _saveState();
    SharedPreferences.getInstance().then((prefs) {
      prefs.setBool("onboarding_completed_device", true);
    });
    syncProfileToSupabase();
    notifyListeners();
  }

  /// Mock purchase — persists locally. In production, connect to payment provider.
  Future<void> purchasePlan(BloomPlanTier tier, {bool isYearly = false}) async {
    final now = DateTime.now();
    final renewalDate = isYearly
        ? now.add(const Duration(days: 365))
        : now.add(const Duration(days: 30));
    _activeSubscription = UserSubscription(
      tier: tier,
      isYearly: isYearly,
      startDate: now,
      renewalDate: renewalDate,
    );
    await _saveState();
    notifyListeners();
  }

  Future<void> cancelSubscription() async {
    _activeSubscription = null;
    await _saveState();
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Partner Mode Methods
  // ─────────────────────────────────────────────────────────────────────────

  /// Generate a new 6-char alphanumeric pairing code valid for 7 days.
  Future<String> generatePartnerCode() async {
    User? user = currentUser;
    if (user == null) {
      try {
        final authRes = await Supabase.instance.client.auth.signInAnonymously();
        user = authRes.user;
      } catch (e) {
        debugPrint('Anonymous auth error during code generation: $e');
      }
    }

    if (user != null) {
      try {
        final existing = await Supabase.instance.client
            .from('partner_pairings')
            .select()
            .or('creator_id.eq.${user.id},receiver_id.eq.${user.id}')
            .eq('status', 'connected')
            .maybeSingle();
        if (existing != null) {
          throw Exception("You are already connected to a partner. Disconnect first before generating a new code.");
        }
        
        await Supabase.instance.client
            .from('partner_pairings')
            .delete()
            .eq('creator_id', user.id)
            .eq('status', 'waiting');
      } catch (e) {
        if (e.toString().contains("already connected")) rethrow;
        debugPrint('Error deleting waiting codes: $e');
      }
    }

    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rng = DateTime.now().millisecondsSinceEpoch;
    final code = List.generate(6, (i) => chars[(rng + i * 7) % chars.length]).join();
    final expiresAt = DateTime.now().add(const Duration(days: 7));
    
    if (user != null) {
      try {
        await Supabase.instance.client.from('partner_pairings').insert({
          'creator_id': user.id,
          'pairing_code': code,
          'expires_at': expiresAt.toIso8601String(),
          'status': 'waiting'
        });
      } catch (e) {
        debugPrint('Error inserting partner code: $e');
      }
    }

    _partner = _partner.copyWith(
      myCode: code,
      codeExpiresAt: expiresAt,
      status: PartnerStatus.waitingForPartner,
    );
    await _saveState();
    notifyListeners();
    return code;
  }

  /// Update which data this user shares with their partner.
  Future<void> updatePartnerPrivacy(PartnerPrivacySettings settings) async {
    _partner = _partner.copyWith(privacy: settings);
    await _saveState();
    notifyListeners();
    
    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('partner_privacy_settings').upsert({
          'user_id': user.id,
          ...settings.toJson(),
        });
      } catch (e) {
        debugPrint('Error updating privacy settings: $e');
      }
    }
  }

  /// Complete the partner onboarding flow — enter code, mark this as a partner account.
  Future<bool> completePartnerOnboarding(String code, String myName, String partnerLabel) async {
    try {
      _name = myName;
      final success = await enterPartnerCode(code, partnerLabel);
      if (!success) return false;
      _isPartnerUser = true;
      _hasCompletedOnboarding = true;
      _hasCompletedOnboardingDevice = true;
      await _saveState();
      final user = currentUser;
      if (user != null) {
        try {
          await Supabase.instance.client.from('profiles').upsert({
            'id': user.id,
            'full_name': myName,
            'account_type': 'partner',
          });
        } catch (e) {
          debugPrint('Error saving partner account type: $e');
        }
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error completing partner onboarding: $e');
      rethrow;
    }
  }

  /// Send a "hug" / "miss you" / encouragement message to the primary user.
  Future<void> sendPartnerMessage(String message, String type) async {
    final user = currentUser;
    if (user == null || !_isPartnerUser) return;
    try {
      final pairing = await Supabase.instance.client
          .from('partner_pairings')
          .select()
          .or('creator_id.eq.${user.id},receiver_id.eq.${user.id}')
          .eq('status', 'connected')
          .maybeSingle();
      if (pairing == null) return;
      final receiverId = pairing['creator_id'] == user.id
          ? pairing['receiver_id']
          : pairing['creator_id'];
      await Supabase.instance.client.from('partner_messages').insert({
        'sender_id': user.id,
        'receiver_id': receiverId,
        'message': message,
        'message_type': type,
      });
      if (_partner.partnerData != null) {
        _partner = _partner.copyWith(
          partnerData: PartnerData(
            name: _partner.partnerData!.name,
            cyclePhase: _partner.partnerData!.cyclePhase,
            cycleDay: _partner.partnerData!.cycleDay,
            missYouCount: _partner.partnerData!.missYouCount + 1,
          ),
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error sending partner message: $e');
    }
  }

  Future<void> updatePartnerNickname(String nickname) async {
    _partnerNickname = nickname;
    _partner = _partner.copyWith(partnerName: nickname);
    await _saveState();
    notifyListeners();
    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('profiles').upsert({
          'id': user.id,
          'full_name': nickname,
        });
      } catch (e) {
        debugPrint('Error saving partner nickname: $e');
      }
    }
  }

  Future<void> submitPartnerQuizAnswer(String quizId, String answer) async {
    final existing = _partnerQuizAnswers[quizId];
    final updated = QuizAnswer(
      quizId: quizId,
      userAnswer: answer,
      partnerAnswer: existing?.partnerAnswer ?? 'Through actions',
      userAnsweredAt: DateTime.now(),
      partnerAnsweredAt: existing?.partnerAnsweredAt ?? DateTime.now(),
    );
    _partnerQuizAnswers[quizId] = updated;
    await _saveState();
    notifyListeners();
    sendPartnerMessage(jsonEncode({'quizId': quizId, 'answer': answer}), 'quiz_answer');
  }

  Future<void> sendPartnerGift(PartnerGiftItem gift, String note) async {
    final sent = SentPartnerGift(
      id: 'g_${DateTime.now().millisecondsSinceEpoch}',
      giftId: gift.id,
      giftName: gift.name,
      price: gift.price,
      note: note,
      senderName: _name.isEmpty ? 'Partner' : _name,
      sentAt: DateTime.now(),
    );
    _sentPartnerGifts.insert(0, sent);
    await _saveState();
    notifyListeners();
    sendPartnerMessage(jsonEncode({'giftName': gift.name, 'price': gift.price, 'note': note}), 'gift_sent');
  }

  /// Enter a code received from a partner (the receiver flow).
  Future<bool> enterPartnerCode(String rawCode, String partnerName) async {
    final cleanCode = rawCode.trim().toUpperCase();
    if (cleanCode.length != 6) {
      throw Exception("Please enter a valid 6-digit partner code.");
    }

    User? user = currentUser;
    if (user == null) {
      try {
        final authRes = await Supabase.instance.client.auth.signInAnonymously();
        user = authRes.user;
      } catch (e) {
        debugPrint('Anonymous auth error during enterPartnerCode: $e');
      }
    }

    bool matchedInSupabase = false;

    if (user != null) {
      try {
        final myExisting = await Supabase.instance.client
            .from('partner_pairings')
            .select()
            .or('creator_id.eq.${user.id},receiver_id.eq.${user.id}')
            .eq('status', 'connected')
            .maybeSingle();
        if (myExisting != null) {
          throw Exception("You are already connected to a partner.");
        }

        final res = await Supabase.instance.client
            .from('partner_pairings')
            .select()
            .eq('pairing_code', cleanCode)
            .maybeSingle();

        if (res != null) {
          final pairingId = res['id'];
          final creatorId = res['creator_id'] as String;

          if (creatorId == user.id) {
            throw Exception("You cannot enter your own code! Ask your partner to enter this code on their device.");
          }

          final status = res['status'] as String?;
          if (status == 'connected') {
            throw Exception("This code has already been connected to a partner.");
          }

          await Supabase.instance.client.from('partner_pairings').update({
            'receiver_id': user.id,
            'status': 'connected',
          }).eq('id', pairingId);

          _partner = _partner.copyWith(
            partnerCode: cleanCode,
            partnerName: partnerName,
            status: PartnerStatus.connected,
          );
          await fetchPartnerData(creatorId);
          matchedInSupabase = true;
        }
      } catch (e) {
        if (e is Exception && (
            e.toString().contains("already connected") ||
            e.toString().contains("cannot enter your own code")
        )) {
          rethrow;
        }
        debugPrint('Supabase pairing lookup info: $e');
      }
    }

    if (!matchedInSupabase) {
      throw Exception("Invalid partner code. Please check the code and try again.");
    }

    await _saveState();
    notifyListeners();
    return true;
  }

  Future<void> fetchPartnerData(String partnerUserId, {int missYouCount = 0}) async {
    final client = Supabase.instance.client;

    PartnerPrivacySettings privacy = const PartnerPrivacySettings();
    String name = 'Partner';
    String? email;
    bool isPregnant = false;
    String? dueDate;
    int? pregnancyWeek;
    String cyclePhase = 'Unknown';
    int cycleDay = 1;
    String? nextPeriodDate;
    int? ovulationDaysLeft;
    double pregnancyChance = 0.1;
    String? moment;
    String? sexDrive;
    List<String> symptoms = [];
    int waterIntakeMl = 0;
    int waterGoalMl = 2000;
    String? journalSnippet;
    List<String> medications = [];
    List<PartnerCraving> cravings = [];
    List<PartnerAppointment> appointments = [];

    // 1. Privacy settings
    try {
      final privacyRes = await client.from('partner_privacy_settings').select().eq('user_id', partnerUserId).maybeSingle();
      if (privacyRes != null) privacy = PartnerPrivacySettings.fromJson(privacyRes);
    } catch (e) {
      debugPrint('Error fetching privacy: $e');
    }

    // 2. Profile
    try {
      final profileRes = await client.from('profiles').select().eq('id', partnerUserId).maybeSingle();
      if (profileRes != null) {
        name = profileRes['name'] as String? ?? profileRes['full_name'] as String? ?? 'Partner';
        email = profileRes['email'] as String?;
        isPregnant = profileRes['is_pregnant'] as bool? ?? false;
        dueDate = profileRes['due_date'] as String?;
        pregnancyWeek = profileRes['pregnancy_week'] as int?;
      }
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    }

    // 3. Cycle phase
    if (privacy.showCyclePhase) {
      try {
        final periodRes = await client.from('period_logs').select().eq('user_id', partnerUserId).order('start_date', ascending: false).limit(1).maybeSingle();
        if (periodRes != null) {
          final lastDate = DateTime.parse((periodRes['start_date'] ?? periodRes['date']) as String);
          cycleDay = DateTime.now().difference(lastDate).inDays + 1;
          if (cycleDay < 6) { cyclePhase = 'Period'; }
          else if (cycleDay < 12) { cyclePhase = 'Follicular'; ovulationDaysLeft = (14 - cycleDay).clamp(0, 14); }
          else if (cycleDay < 16) { cyclePhase = 'Ovulation'; pregnancyChance = 0.8; }
          else { cyclePhase = 'Luteal'; }
          nextPeriodDate = lastDate.add(const Duration(days: 28)).toIso8601String().split('T')[0];
        }
      } catch (e) {
        debugPrint('Error fetching period: $e');
      }
    }

    // 4. Daily log
    if (privacy.showMoment || privacy.showSexDrive || privacy.showSymptoms ||
        privacy.showWaterIntake || privacy.showJournal || privacy.showMedications) {
      try {
        final today = DateTime.now();
        final dateStr = '${today.year}-${today.month.toString().padLeft(2,'0')}-${today.day.toString().padLeft(2,'0')}';
        final dailyLogRes = await client.from('daily_logs').select().eq('user_id', partnerUserId).eq('date', dateStr).maybeSingle();
        if (dailyLogRes != null) {
          if (privacy.showMoment) moment = dailyLogRes['mood'] as String?;
          if (privacy.showSexDrive) sexDrive = dailyLogRes['sex_drive'] as String?;
          if (privacy.showSymptoms) {
            final s = dailyLogRes['symptoms'];
            if (s is List) symptoms = List<String>.from(s);
          }
          if (privacy.showWaterIntake) {
            waterIntakeMl = dailyLogRes['water_intake_ml'] as int? ?? 0;
            waterGoalMl = dailyLogRes['water_goal_ml'] as int? ?? 2000;
          }
          if (privacy.showJournal) {
            final note = dailyLogRes['notes'] as String?;
            if (note != null && note.isNotEmpty) {
              journalSnippet = note.length > 80 ? '${note.substring(0, 80)}…' : note;
            }
          }
          if (privacy.showMedications) {
            final meds = dailyLogRes['medications'];
            if (meds is List) medications = List<String>.from(meds);
          }
        }
      } catch (e) {
        debugPrint('Error fetching daily log: $e');
      }
    }

    // 5. Cravings
    if (privacy.showCravings) {
      try {
        final cravRes = await client.from('partner_shared_cravings').select().eq('user_id', partnerUserId).eq('is_active', true).order('added_at', ascending: false).limit(10);
        cravings = (cravRes as List).map((c) => PartnerCraving.fromJson(Map<String, dynamic>.from(c))).toList();
      } catch (_) {}
    }

    // 6. Appointments
    if (privacy.showAppointments) {
      try {
        final now = DateTime.now().toIso8601String();
        final apptRes = await client.from('doctor_appointments').select().eq('user_id', partnerUserId).gte('appointment_date', now).order('appointment_date').limit(5);
        appointments = (apptRes as List).map((a) => PartnerAppointment(
          id: a['id'] as String? ?? '',
          title: a['title'] as String? ?? a['doctor_name'] as String? ?? 'Appointment',
          dateTime: DateTime.tryParse(a['appointment_date'] as String? ?? '') ?? DateTime.now(),
          location: a['hospital_name'] as String?,
          notes: a['notes'] as String?,
        )).toList();
      } catch (_) {}
    }

    try {
      _partner = _partner.copyWith(
        status: PartnerStatus.connected,
        partnerName: name,
        partnerData: PartnerData(
          name: name,
          email: email,
          cyclePhase: cyclePhase,
          cycleDay: cycleDay,
          moment: moment,
          sexDrive: sexDrive,
          symptoms: symptoms,
          nextPeriodDate: nextPeriodDate,
          pregnancyChance: pregnancyChance,
          ovulationDaysLeft: ovulationDaysLeft,
          waterIntakeMl: waterIntakeMl,
          waterGoalMl: waterGoalMl,
          medications: medications,
          journalSnippet: journalSnippet,
          cravings: cravings,
          isPregnant: isPregnant,
          pregnancyWeek: pregnancyWeek,
          pregnancyDueDate: dueDate,
          appointments: appointments,
        ),
      );
      await _saveState();
      notifyListeners();
    } catch (e) {
      debugPrint('Error finalizing partner data state: $e');
    }
  }

  /// Fetch fresh partner data manually (e.g. pull to refresh)
  Future<void> refreshPartnerData() async {
    await _syncPartnerConnection();
  }

  /// Simulate partner accepting the code I sent → status becomes connected.
  Future<void> simulatePartnerConnected(String partnerName) async {
    _partner = _partner.copyWith(
      partnerName: partnerName,
      status: PartnerStatus.connected,
      partnerData: PartnerData(
        name: partnerName,
        cyclePhase: 'Follicular',
        cycleDay: 8,
        moment: 'Feeling great',
        sexDrive: 'High',
        symptoms: ['Energetic'],
        pregnancyChance: 0.3,
        ovulationDaysLeft: 6,
      ),
    );
    await _saveState();
    notifyListeners();
  }

  /// Disconnect / unpair from partner.
  Future<void> disconnectPartner() async {
    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client
            .from('partner_pairings')
            .delete()
            .or('creator_id.eq.${user.id},receiver_id.eq.${user.id}');
      } catch (e) {
        debugPrint('Error disconnecting partner: $e');
      }
    }
    
    _partner = const PartnerConnection();
    await _saveState();
    notifyListeners();
  }

  Future<void> updateNotificationsEnabled(bool val) async {
    _notificationsEnabled = val;
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('profiles').update({
          'notifications_enabled': val,
        }).eq('id', user.id);
      } catch (e) {
        debugPrint("Notifications Supabase Sync Error: $e");
      }
    }
  }

  Future<void> createGroup(String groupName) async {
    final user = currentUser;
    final groupId = "group_${DateTime.now().millisecondsSinceEpoch}";
    final inviteCode = "BLOOM-${(1000 + DateTime.now().millisecond % 9000)}";
    
    _squadGroupId = groupId;
    _squadGroupName = groupName;
    _squadInviteCode = inviteCode;
    _squadMembers = [
      {'user_id': user?.id ?? "You", 'role': 'owner', 'name': _name, 'email': user?.email ?? ''}
    ];
    
    _friends = [
      Bestie(id: user?.id ?? "You", name: _name, color: "#E85D75", status: "You (owner)", st: "good", on: true)
    ];
    
    _saveState();
    
    if (user != null) {
      try {
        await Supabase.instance.client.from('groups').insert({
          'id': groupId,
          'name': groupName,
          'invite_code': inviteCode,
          'owner_id': user.id,
        });
        
        await Supabase.instance.client.from('group_members').insert({
          'group_id': groupId,
          'user_id': user.id,
          'role': 'owner',
        });
        
        await fetchUserDataFromSupabase();
      } catch (err) {
        debugPrint("Create Group Sync Error: $err");
      }
    }
    notifyListeners();
  }

  Future<bool> joinGroup(String inviteCode) async {
    final user = currentUser;
    if (user == null) return false;
    
    try {
      final groupRecord = await Supabase.instance.client
          .from('groups')
          .select()
          .eq('invite_code', inviteCode.trim().toUpperCase())
          .maybeSingle();
          
      if (groupRecord == null) return false;
      
      final groupId = groupRecord['id'] as String;
      
      await Supabase.instance.client.from('group_members').upsert({
        'group_id': groupId,
        'user_id': user.id,
        'role': 'member',
      });
      
      await fetchUserDataFromSupabase();
      return true;
    } catch (err) {
      debugPrint("Join Group Error: $err");
      return false;
    }
  }

  void setSquadGroup(String groupId, String groupName, String inviteCode) {
    _squadGroupId = groupId;
    _squadGroupName = groupName;
    _squadInviteCode = inviteCode;
    _squadMembers = [
      {'user_id': currentUser?.id ?? "You", 'role': 'owner', 'name': _name, 'email': currentUser?.email ?? ''}
    ];
    _saveState();
    notifyListeners();
  }

  void clearSquadGroup() {
    _squadGroupId = null;
    _squadGroupName = null;
    _squadInviteCode = null;
    _squadMembers.clear();
    _saveState();
    notifyListeners();
  }

  Future<void> addSharedEvent(SharedEvent event) async {
    _events.add(event);
    _saveState();
    
    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('shared_events').insert({
          'id': event.id,
          'group_id': event.group_id,
          'creator_id': user.id,
          'title': event.title,
          'category': event.category,
          'event_date': event.event_date,
          'event_time': event.event_time,
          'location': event.location,
          'notes': event.notes,
          'attachment_urls': event.attachment_urls,
        });
        
        await Supabase.instance.client.from('event_responses').upsert({
          'event_id': event.id,
          'user_id': user.id,
          'status': 'going',
        });
        
        await fetchUserDataFromSupabase();
      } catch (err) {
        debugPrint("Add Shared Event Sync Error: $err");
      }
    }
    notifyListeners();
  }

  Future<void> respondToEvent(String eventId, String status) async {
    final idx = _events.indexWhere((e) => e.id == eventId);
    if (idx != -1) {
      final ev = _events[idx];
      final user = currentUser;
      final userId = user?.id ?? "You";
      
      Map<String, String> updatedResponses = Map<String, String>.from(ev.responses);
      updatedResponses[userId] = status;
      
      final updatedEvent = SharedEvent(
        id: ev.id,
        group_id: ev.group_id,
        creator_id: ev.creator_id,
        title: ev.title,
        category: ev.category,
        event_date: ev.event_date,
        event_time: ev.event_time,
        location: ev.location,
        notes: ev.notes,
        attachment_urls: ev.attachment_urls,
        created_at: ev.created_at,
        responses: updatedResponses,
      );
      
      _events[idx] = updatedEvent;
      _saveState();
      
      if (user != null) {
        try {
          await Supabase.instance.client.from('event_responses').upsert({
            'event_id': eventId,
            'user_id': user.id,
            'status': status,
          });
          await fetchUserDataFromSupabase();
        } catch (err) {
          debugPrint("Respond To Event Sync Error: $err");
        }
      }
      notifyListeners();
    }
  }

  /* ===== STATE MUTATIONS ===== */

  DailyLog getDailyLog(String date) {
    if (_dailyLogs.containsKey(date)) {
      return _dailyLogs[date]!;
    }
    
    // Check if it's a period day by checking cycles
    bool isPeriodDay = false;
    int? periodDayNumber;
    String? cycleId;
    
    for (var cycle in _cycles) {
      if (cycle.startDate.compareTo(date) <= 0) {
        if (cycle.endDate == null || (cycle.endDate ?? '').compareTo(date) >= 0) {
          isPeriodDay = true;
          periodDayNumber = diffDays(cycle.startDate, date) + 1;
          cycleId = cycle.id;
          break;
        }
      }
    }
    
    return DailyLog(
      date: date,
      cycleId: cycleId,
      isPeriodDay: isPeriodDay,
      periodDayNumber: periodDayNumber,
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
    );
  }

  Future<void> addOrUpdateDailyLog(DailyLog log) async {
    _dailyLogs[log.date] = log;
    _saveState();
    syncProfileToSupabase();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('daily_logs').upsert({
          'id': '${user.id}_${log.date}',
          'user_id': user.id,
          'date': log.date,
          'cycle_id': log.cycleId,
          'is_period_day': log.isPeriodDay,
          'period_day_number': log.periodDayNumber,
          'flow': log.flow,
          'clots': log.clots,
          'pain_level': log.painLevel,
          'symptoms': log.symptoms,
          'medicines': log.medicines,
          'weight': log.weight,
          'temperature': log.temperature,
          'mood': log.mood,
          'water_intake': log.waterIntake,
          'sleep': log.sleep,
          'activity': log.activity,
          'notes': log.notes.map((n) => n.toJson()).toList(),
          'updated_at': DateTime.now().toIso8601String(),
          'cervical_mucus': log.cervicalMucus,
          'libido': log.libido,
          'lh_test_result': log.lhTestResult,
          'travel_status': log.travelStatus,
          'illness_status': log.illnessStatus,
        }, onConflict: 'user_id, date');
      } catch (e) {
        debugPrint("DailyLog Supabase Sync Error: $e");
      }
    }
  }
  
  void addOrUpdateCycle(Cycle cycle) {
    final idx = _cycles.indexWhere((c) => c.id == cycle.id);
    if (idx != -1) {
      _cycles[idx] = cycle;
    } else {
      _cycles.add(cycle);
    }
    _cycles.sort((a, b) => b.startDate.compareTo(a.startDate));
    
    // Auto-generate daily logs for period
    if (cycle.endDate != null) {
      int length = diffDays(cycle.startDate, cycle.endDate!) + 1;
      for (int i = 0; i < length; i++) {
        final d = DateTime.parse("${cycle.startDate}T12:00:00").add(Duration(days: i));
        final dStr = _formatDate(d);
        final dl = getDailyLog(dStr).copyWith(
          isPeriodDay: true,
          periodDayNumber: i + 1,
          cycleId: cycle.id,
        );
        _dailyLogs[dStr] = dl;
      }
    }
    
    _saveState();
    syncProfileToSupabase();
    
    final user = currentUser;
    if (user != null) {
      try {
        final data = {
          'id': cycle.id,
          'user_id': user.id,
          'start_date': cycle.startDate,
          'end_date': cycle.endDate,
          'period_length': cycle.periodLength,
          'cycle_length': cycle.cycleLength,
          'created_at': cycle.createdAt,
        };
        Supabase.instance.client.from('period_logs').upsert(data).catchError((e) {
          debugPrint("Error saving cycle to Supabase: $e");
        });
      } catch (e) {
        debugPrint("Error saving cycle: $e");
      }
    }
    
    notifyListeners();
  }
  
  /// Deletes a cycle by [id].
  /// Returns [false] if deletion was blocked because this is the last cycle
  /// (we always keep at least one cycle as the tracking anchor).
  bool deleteCycle(String id) {
    // ── Guard: never delete the very last cycle ────────────────────────────
    if (_cycles.length <= 1) return false;

    // Find the cycle before removing so we can clear its daily log entries
    final cycle = _cycles.firstWhere((c) => c.id == id, orElse: () => Cycle(id: '', startDate: '', createdAt: ''));
    
    _cycles.removeWhere((c) => c.id == id);
    
    // Clear isPeriodDay from daily logs that belonged to this cycle
    final List<DailyLog> modifiedLogs = [];
    if (cycle.id.isNotEmpty && cycle.startDate.isNotEmpty) {
      final start = DateTime.tryParse(cycle.startDate);
      if (start != null) {
        DateTime end;
        if (cycle.endDate != null && cycle.endDate!.isNotEmpty) {
          end = DateTime.tryParse(cycle.endDate!) ?? start.add(const Duration(days: 5));
        } else {
          end = start.add(Duration(days: (pLen > 0 ? pLen : 5) - 1));
        }
        DateTime cur = start;
        while (!cur.isAfter(end)) {
          final dStr = "${cur.year}-${cur.month.toString().padLeft(2,'0')}-${cur.day.toString().padLeft(2,'0')}";
          if (_dailyLogs.containsKey(dStr)) {
            _dailyLogs[dStr] = _dailyLogs[dStr]!.copyWith(
              isPeriodDay: false,
              periodDayNumber: null,
            );
            modifiedLogs.add(_dailyLogs[dStr]!);
          }
          cur = cur.add(const Duration(days: 1));
        }
      }
    }
    
    _saveState();
    
    final user = currentUser;
    if (user != null) {
      try {
        Supabase.instance.client.from('period_logs').delete().eq('id', id).catchError((e) {
          debugPrint("Error deleting cycle from Supabase: $e");
        });
        
        // Sync modified daily logs back to Supabase
        for (var log in modifiedLogs) {
          Supabase.instance.client.from('daily_logs').upsert({
            'id': '${user.id}_${log.date}',
            'user_id': user.id,
            'date': log.date,
            'cycle_id': log.cycleId,
            'is_period_day': log.isPeriodDay,
            'period_day_number': log.periodDayNumber,
            'flow': log.flow,
            'clots': log.clots,
            'pain_level': log.painLevel,
            'symptoms': log.symptoms,
            'medicines': log.medicines,
            'weight': log.weight,
            'temperature': log.temperature,
            'mood': log.mood,
            'water_intake': log.waterIntake,
            'sleep': log.sleep,
            'activity': log.activity,
            'notes': log.notes?.map((n) => n.toJson()).toList(),
            'updated_at': DateTime.now().toIso8601String(),
          }).catchError((e) {
            debugPrint("Error syncing daily log during cycle delete: $e");
          });
        }
      } catch (e) {
        debugPrint("Error deleting cycle: $e");
      }
    }
    
    notifyListeners();
    return true;
  }


  void updateName(String newName) {
    _name = newName;
    _saveState();
    syncProfileToSupabase();
    notifyListeners();
  }

  void addGems(int amount) {
    if (amount <= 0) return;
    _gems += amount;
    _saveState();
    syncProfileToSupabase();
    notifyListeners();
  }

  bool spendGems(int amount) {
    if (amount <= 0 || _gems < amount) return false;
    _gems -= amount;
    _saveState();
    syncProfileToSupabase();
    notifyListeners();
    return true;
  }

  void updateHeightWeight(double? h, double? w) {
    if (h != null) _height = h;
    if (w != null) _weight = w;
    _saveState();
    syncProfileToSupabase();
    notifyListeners();
  }

  void updateCyclePreferences(int periodLength, {int? cycleLength}) {
    _pLen = periodLength;
    if (cycleLength != null) _cyLen = cycleLength;
    _saveState();
    syncProfileToSupabase();
    notifyListeners();
  }

  Future<void> updatePeriodLength(int newLen) async {
    _pLen = newLen;
    await _saveState();
    syncProfileToSupabase();
    notifyListeners();
  }

  Future<void> updateCycleLength(int newLen) async {
    _cyLen = newLen;
    await _saveState();
    syncProfileToSupabase();
    notifyListeners();
  }

  Future<void> startPregnancy({
    required DateTime startDate,
    required DateTime confirmationDate,
    DateTime? estimatedDueDate,
    String? confirmationMethod,
  }) async {
    _isPregnant = true;
    _pregnancyStartDate = startDate;
    _pregnancyConfirmationDate = confirmationDate;
    _estimatedDueDate = estimatedDueDate;
    _pregnancyConfirmationMethod = confirmationMethod;
    
    _isPostpartum = false;
    _postpartumStartDate = null;
    
    _cycles.removeWhere((c) {
      final dt = DateTime.tryParse(c.startDate);
      return dt != null && !dt.isBefore(startDate);
    });
    _dailyLogs.removeWhere((key, log) {
      final dt = DateTime.tryParse(key);
      return dt != null && !dt.isBefore(startDate) && log.isPeriodDay;
    });

    notifyListeners();
    await _saveState();
  }

  Future<void> endPregnancy(PregnancyOutcome outcome) async {
    _pregnancyOutcomes.add(outcome);
    _isPregnant = false;
    _pregnancyStartDate = null;
    _pregnancyConfirmationDate = null;
    _estimatedDueDate = null;
    _pregnancyConfirmationMethod = null;

    if (outcome.postpartumJourneyStarted) {
      _isPostpartum = true;
      _postpartumStartDate = DateTime.now();
    }

    notifyListeners();
    await _saveState();
    syncProfileToSupabase();
  }

  // Deprecated: Kept for backward compatibility, use startPregnancy / endPregnancy where possible
  Future<void> updatePregnancyState(bool isPregnant, DateTime? startDate) async {
    if (isPregnant) {
      await startPregnancy(
        startDate: startDate ?? DateTime.now(),
        confirmationDate: DateTime.now(),
      );
    } else {
      _isPregnant = false;
      _pregnancyStartDate = null;
      _pregnancyConfirmationDate = null;
      _estimatedDueDate = null;
      _pregnancyConfirmationMethod = null;
      notifyListeners();
      await _saveState();
      syncProfileToSupabase();
    }
  }

  /// Removes any period logs that were entered after pregnancy started.
  void removePeriodLogsDuringPregnancy() {
    if (_isPregnant && _pregnancyStartDate != null) {
      _cycles.removeWhere((c) {
        final dt = DateTime.tryParse(c.startDate);
        return dt != null && !dt.isBefore(_pregnancyStartDate!);
      });
      _dailyLogs.removeWhere((key, log) {
        final dt = DateTime.tryParse(key);
        return dt != null && !dt.isBefore(_pregnancyStartDate!) && log.isPeriodDay;
      });
      notifyListeners();
      _saveState();
    }
  }
  
  Future<void> updatePostpartumState(bool isPostpartum, DateTime? startDate) async {
    _isPostpartum = isPostpartum;
    _postpartumStartDate = startDate;
    if (isPostpartum) {
      _isPregnant = false;
      _pregnancyStartDate = null;
    }
    notifyListeners();
    await _saveState();
    syncProfileToSupabase();
  }

  void updateStressLevel(int stressLevel) {
    _stressLevel = stressLevel;
    _saveState();
    syncProfileToSupabase();
    notifyListeners();
  }

  void updateJournalTheme(String themeId, String? bgImage) {
    _journalThemeId = themeId;
    _journalBgImage = bgImage;
    _saveState();
    notifyListeners();
  }

  void updateDob(String newDob) {
    _dob = newDob;
    _saveState();
    syncProfileToSupabase();
    notifyListeners();
  }

  void addJournalEntry(JournalEntry entry) async {
    _journal.add(entry);
    _journal.sort((a, b) => b.date.compareTo(a.date));
    _saveState();
    syncProfileToSupabase();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('journals').upsert({
          'id': entry.id,
          'user_id': user.id,
          'log_date': entry.date,
          'emotion': entry.mood,
          'title': entry.title,
          'description': entry.desc,
          'photo_urls': entry.photo_urls,
          'voice_note_url': entry.voice_note_url,
          'tags': entry.tags,
          'weather': entry.weather,
          'location': entry.location,
          'created_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        debugPrint("Error syncing journal to supabase: $e");
      }
    }
  }

  void deleteJournalEntry(String id) async {
    _journal.removeWhere((j) => j.id == id);
    _saveState();
    syncProfileToSupabase();
    notifyListeners();

    try {
      await Supabase.instance.client.from('journals').delete().eq('id', id);
    } catch (e) {
      debugPrint("Error deleting journal from supabase: $e");
    }
  }

  void addSelfCareLog(SelfCareLog log) {
    _selfCareLogs.add(log);
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        final payload = log.toJson();
        payload['user_id'] = user.id;
        Supabase.instance.client.from('self_care_logs').upsert(payload).catchError((e) {
          debugPrint("Error syncing self care log: $e");
        });
      } catch (e) {
        debugPrint("Error syncing self care log: $e");
      }
    }
  }

  Future<void> saveAssessmentResult(AssessmentResult result) async {
    if (!_assessmentHistory.containsKey(result.assessmentId)) {
      _assessmentHistory[result.assessmentId] = [];
    }
    _assessmentHistory[result.assessmentId]!.insert(0, result);
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('assessment_results').upsert({
          'id': result.id,
          'user_id': user.id,
          'assessment_id': result.assessmentId,
          'total_score': result.totalScore,
          'max_score': result.maxScore,
          'normalized_score': result.normalizedScore,
          'result_level': result.resultLevel,
          'summary': result.summary,
          'doctor_recommendation': result.doctorRecommendation,
          'disclaimer': result.disclaimer,
          'answers': result.answers.map((a) => a.toJson()).toList(),
          'timestamp': result.completedAt.toIso8601String(),
        });
      } catch (e) {
        debugPrint("AssessmentResult Supabase Sync Error: $e");
      }
    }
  }

  void addBestie(Bestie bestie) {
    _friends.add(bestie);
    _saveState();
    notifyListeners();
  }

  Future<void> toggleSavedProduct(String productId) async {
    if (_savedProductIds.contains(productId)) {
      _savedProductIds.remove(productId);
    } else {
      _savedProductIds.add(productId);
    }
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        if (_savedProductIds.contains(productId)) {
          await Supabase.instance.client.from('saved_products').upsert({
            'user_id': user.id,
            'product_id': productId,
            'created_at': DateTime.now().toIso8601String(),
          }, onConflict: 'user_id, product_id');
        } else {
          await Supabase.instance.client.from('saved_products')
              .delete()
              .eq('user_id', user.id)
              .eq('product_id', productId);
        }
      } catch (e) {
        debugPrint("SavedProduct Supabase Sync Error: $e");
      }
    }
  }

  Future<void> toggleHabit(String id) async {
    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    _sc[id] ??= [];
    if (_sc[id]!.contains(todayStr)) {
      _sc[id]!.remove(todayStr);
    } else {
      _sc[id]!.add(todayStr);
    }
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('care_habits_logs').upsert({
          'id': '${user.id}_$id',
          'user_id': user.id,
          'habit_id': id,
          'completed_dates': _sc[id],
          'updated_at': DateTime.now().toIso8601String(),
        }, onConflict: 'user_id, habit_id');
      } catch (e) {
        debugPrint("Habit Supabase Sync Error: $e");
      }
    }
  }

  int getHabitStreak(String id) {
    final dates = _sc[id] ?? [];
    if (dates.isEmpty) return 0;
    
    final sorted = List<String>.from(dates)..sort((a, b) => b.compareTo(a));
    final today = DateTime.now();
    int streak = 0;
    DateTime currentCheck = today;
    
    final todayStr = today.toIso8601String().split('T')[0];
    final yesterdayStr = today.subtract(const Duration(days: 1)).toIso8601String().split('T')[0];
    
    if (!sorted.contains(todayStr) && !sorted.contains(yesterdayStr)) {
      return 0;
    }
    
    if (sorted.contains(todayStr)) {
      currentCheck = today;
    } else {
      currentCheck = today.subtract(const Duration(days: 1));
    }
    
    while (true) {
      final checkStr = currentCheck.toIso8601String().split('T')[0];
      if (sorted.contains(checkStr)) {
        streak++;
        currentCheck = currentCheck.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  Future<void> addFeedingLog(FeedingLog log) async {
    _feedingLogs.add(log);
    _feedingLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('baby_feeding_logs').upsert({
          'id': log.id,
          'user_id': user.id,
          'timestamp': log.timestamp.toIso8601String(),
          'type': log.type.name,
          'duration_minutes': log.durationMinutes,
          'amount_ml': log.amountMl,
          'notes': log.notes,
        });
      } catch (e) {
        debugPrint("Baby Feeding Supabase Sync Error: $e");
      }
    }
  }

  Future<void> addDiaperLog(DiaperLog log) async {
    _diaperLogs.add(log);
    _diaperLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('baby_diaper_logs').upsert({
          'id': log.id,
          'user_id': user.id,
          'timestamp': log.timestamp.toIso8601String(),
          'type': log.type.name,
        });
      } catch (e) {
        debugPrint("Baby Diaper Supabase Sync Error: $e");
      }
    }
  }

  Future<void> addBabySleepLog(BabySleepLog log) async {
    _babySleepLogs.add(log);
    _babySleepLogs.sort((a, b) => b.startTime.compareTo(a.startTime));
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('baby_sleep_logs').upsert({
          'id': log.id,
          'user_id': user.id,
          'start_time': log.startTime.toIso8601String(),
          'end_time': log.endTime?.toIso8601String(),
        });
      } catch (e) {
        debugPrint("Baby Sleep Supabase Sync Error: $e");
      }
    }
  }

  void addReminder(Reminder reminder) {
    addOrUpdateReminderV2(reminder);
  }

  void toggleReminder(String id) {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx != -1) {
      final r = _reminders[idx];
      final todayStr = DateTime.now().toIso8601String().split('T')[0];
      
      List<String> completedList = List<String>.from(r.completed_dates);
      if (completedList.contains(todayStr)) {
        completedList.remove(todayStr);
      } else {
        completedList.add(todayStr);
      }
      
      final updatedReminder = Reminder(
        id: r.id,
        title: r.title,
        description: r.description,
        category: r.category,
        repeat_interval: r.repeat_interval,
        scheduled_time: r.scheduled_time,
        notifications_enabled: r.notifications_enabled,
        is_active: r.is_active,
        completed_dates: completedList,
        skipped_dates: r.skipped_dates,
        missed_dates: r.missed_dates,
        created_at: r.created_at,
      );
      
      _reminders[idx] = updatedReminder;
      _saveState();
      
      final user = currentUser;
      if (user != null) {
        Supabase.instance.client.from('reminders_v2').upsert({
          'id': r.id,
          'user_id': user.id,
          'title': r.title,
          'description': r.description,
          'category': r.category,
          'repeat_interval': r.repeat_interval,
          'scheduled_time': r.scheduled_time,
          'notifications_enabled': r.notifications_enabled,
          'is_active': r.is_active,
          'completed_dates': completedList,
          'skipped_dates': r.skipped_dates,
          'missed_dates': r.missed_dates,
        }).catchError((err) => debugPrint("Toggle Reminder Sync Error: $err"));
      }
      notifyListeners();
    }
  }

  void deleteReminder(String id) {
    deleteReminderV2(id);
  }

  void changeMonth(int dir) {
    _calM += dir;
    if (_calM > 11) {
      _calM = 0;
      _calY++;
    } else if (_calM < 0) {
      _calM = 11;
      _calY--;
    }
    _saveState();
    notifyListeners();
  }

  /* ===== HELPERS & ALGORITHMS ===== */
  String _formatDate(DateTime d) {
    return d.toIso8601String().split("T")[0];
  }

  int diffDays(String a, String b) {
    try {
      final da = DateTime.parse("${a}T12:00:00");
      final db = DateTime.parse("${b}T12:00:00");
      return db.difference(da).inDays;
    } catch (e) {
      return 0;
    }
  }

  String greetTxt() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "glowing this morning";
    if (hour < 17) return "slaying the afternoon";
    if (hour < 21) return "living your best evening";
    return "unwinding like a queen";
  }

  CycleInfoResult cycInfo() {
    final todayStr = _formatDate(DateTime.now());
    if (_cycles.isEmpty) {
      return CycleInfoResult(
        phase: "NO DATA YET",
        status: "Start Tracking",
        sub: "log your cycle era to get predictions",
        day: 0,
      );
    }
    
    // Sort periods desc
    final sorted = List<Cycle>.from(_cycles)
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    
    final last = sorted.first;
    final ds = diffDays(last.startDate, todayStr);
    
    if (ds < 0) {
      return CycleInfoResult(
        phase: "FUTURE DATE",
        status: "Interesting...",
        sub: "you logged a future date bestie",
        day: 0,
      );
    }
    
    if (ds < _pLen) {
      final d = ds + 1;
      return CycleInfoResult(
        phase: "PERIOD ERA — DAY $d",
        status: "Red Flag Day Energy",
        sub: d == 1 ? "it just started, sending hugs" : "day $d of $_pLen, you got this",
        day: d.clamp(1, 7),
      );
    }
    
    if (ds < _pLen + 4) {
      return CycleInfoResult(
        phase: "FOLLICULAR PHASE",
        status: "Energy Coming Back",
        sub: "highkey feeling more like yourself",
        day: (ds + 1).clamp(1, 7),
      );
    }
    
    if (ds < _cyLen - 14) {
      return CycleInfoResult(
        phase: "BUILDING UP",
        status: "Getting Stronger",
        sub: "that girl energy is rising",
        day: (ds + 1).clamp(1, 7),
      );
    }
    
    if (ds < _cyLen - 7) {
      return CycleInfoResult(
        phase: "OVULATION WEEK",
        status: "Peak Era",
        sub: "main character energy at its max",
        day: (ds + 1).clamp(1, 7),
      );
    }
    
    final left = _cyLen - ds;
    return CycleInfoResult(
      phase: "LUTEAL PHASE",
      status: "$left Days Until Next Cycle",
      sub: left <= 3 ? "PMS alert — be gentle with yourself" : "pre-cycle vibes, stay hydrated bestie",
      day: (ds + 1).clamp(1, 7),
    );
  }

  // --- PREGNANCY HUB METHODS ---
  Set<String> _savedSessionIds = {};
  Set<String> get savedSessionIds => _savedSessionIds;

  Future<void> fetchPregnancyDataFromSupabase() async {
    try {
      final sessionRes = await Supabase.instance.client.from('pregnancy_sessions').select('*');
      _pregnancySessions = (sessionRes as List).map((e) => PregnancySession.fromJson(e)).toList();
      _pregnancySessions.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

      final chapterRes = await Supabase.instance.client.from('pregnancy_chapters').select('*');
      _pregnancyChapters = (chapterRes as List).map((e) => PregnancyChapter.fromJson(e)).toList();
      _pregnancyChapters.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

      if (currentUser != null) {
        final sympRes = await Supabase.instance.client.from('pregnancy_symptoms').select('*').eq('user_id', currentUser!.id);
        _pregnancySymptoms = (sympRes as List).map((e) => PregnancySymptom.fromJson(e)).toList();

        final apptRes = await Supabase.instance.client.from('doctor_appointments').select('*').eq('user_id', currentUser!.id);
        _doctorAppointments = (apptRes as List).map((e) => DoctorAppointment.fromJson(e)).toList();
        _doctorAppointments.sort((a, b) => a.date.compareTo(b.date));

        final savedRes = await Supabase.instance.client.from('saved_pregnancy_sessions').select('session_id').eq('user_id', currentUser!.id);
        _savedSessionIds = (savedRes as List).map((e) => e['session_id'] as String).toSet();
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching pregnancy data: $e");
    }
  }

  Future<PregnancyWeekDetail?> fetchWeekDetail(int week) async {
    try {
      final res = await Supabase.instance.client
          .from('pregnancy_week_details')
          .select()
          .eq('week_number', week)
          .maybeSingle();

      if (res != null) {
        final detail = PregnancyWeekDetail.fromJson(res);
        _weekDetailCache[week] = detail;
        
        // Update list as well if not present
        final idx = _weekDetails.indexWhere((d) => d.weekNumber == week);
        if (idx >= 0) {
          _weekDetails[idx] = detail;
        } else {
          _weekDetails.add(detail);
          _weekDetails.sort((a, b) => a.weekNumber.compareTo(b.weekNumber));
        }
        notifyListeners();
        return detail;
      }
    } catch (e) {
      debugPrint('Error fetching week detail: $e');
    }
    return null;
  }

  Future<bool> updatePregnancyWeekDetail(PregnancyWeekDetail detail) async {
    try {
      final data = detail.toJson();
      data.remove('id'); 
      data.remove('created_at');
      data.remove('updated_at');

      await Supabase.instance.client.from('pregnancy_week_details').upsert(
        data,
        onConflict: 'week_number',
      );
      
      _weekDetailCache[detail.weekNumber] = detail;
      final idx = _weekDetails.indexWhere((d) => d.weekNumber == detail.weekNumber);
      if (idx >= 0) {
        _weekDetails[idx] = detail;
      } else {
        _weekDetails.add(detail);
        _weekDetails.sort((a, b) => a.weekNumber.compareTo(b.weekNumber));
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Error updating pregnancy week details: $e");
      return false;
    }
  }

  Future<void> toggleSaveSession(String sessionId) async {
    if (currentUser == null) return;
    try {
      if (_savedSessionIds.contains(sessionId)) {
        await Supabase.instance.client.from('saved_pregnancy_sessions')
            .delete()
            .eq('user_id', currentUser!.id)
            .eq('session_id', sessionId);
        _savedSessionIds.remove(sessionId);
      } else {
        await Supabase.instance.client.from('saved_pregnancy_sessions').insert({
          'user_id': currentUser!.id,
          'session_id': sessionId,
        });
        _savedSessionIds.add(sessionId);
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Error toggling saved session: $e");
    }
  }

  Future<void> addPregnancySymptom(DateTime date, List<String> symptoms, String? notes) async {
    if (currentUser == null) return;
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final payload = {
        'user_id': currentUser!.id,
        'date': dateStr,
        'symptoms': symptoms,
        'notes': notes,
      };
      await Supabase.instance.client.from('pregnancy_symptoms').upsert(payload, onConflict: 'user_id, date');
      await fetchPregnancyDataFromSupabase();
    } catch (e) {
      debugPrint("Error adding symptom: $e");
    }
  }

  Future<void> addDoctorAppointment(DateTime date, String title, String? doctorName, String? hospitalName, String? notes) async {
    if (currentUser == null) return;
    try {
      final payload = {
        'user_id': currentUser!.id,
        'date': date.toIso8601String(),
        'title': title,
        'doctor_name': doctorName,
        'hospital_name': hospitalName,
        'notes': notes,
        'reminder_set': true,
      };
      await Supabase.instance.client.from('doctor_appointments').insert(payload);
      await fetchPregnancyDataFromSupabase();
    } catch (e) {
      debugPrint("Error adding doctor appointment: $e");
    }
  }

  Future<void> fetchEducationalGuidesFromSupabase() async {
    try {
      final res = await Supabase.instance.client
          .from('educational_guides')
          .select('*')
          .order('created_at', ascending: false);
      _educationalGuides = (res as List)
          .map((data) => EducationalGuide.fromMap(data))
          .toList();
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching educational guides: $e");
    }
  }

  Future<void> fetchArticlesFromSupabase() async {
    try {
      final res = await Supabase.instance.client
          .from('articles')
          .select('*')
          .order('order_index', ascending: true)
          .order('created_at', ascending: false);
      _articles = (res as List).map((data) => Article.fromJson(data)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching articles: $e');
    }
  }

  Future<void> fetchYogaSessionsFromSupabase() async {
    try {
      final response = await Supabase.instance.client
          .from('yoga_sessions')
          .select()
          .order('created_at', ascending: false);

      final List<dynamic> data = response;
      _yogaSessions = data.map((json) => YogaSession.fromJson(json)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching yoga sessions: $e');
    }
  }

  Future<void> fetchYogaExpandedData() async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;

      // 1. Categories
      final catRes = await client.from('yoga_categories').select();
      _yogaCategories = (catRes as List).map((e) => YogaCategory.fromJson(e)).toList();

      // 2. Daily Plans
      final dailyRes = await client.from('yoga_daily_plans').select().order('target_date', ascending: false);
      _yogaDailyPlans = (dailyRes as List).map((e) => YogaDailyPlan.fromJson(e)).toList();

      // 3. Weekly Challenges
      final weeklyRes = await client.from('yoga_weekly_challenges').select().order('week_number').order('day_number');
      _yogaWeeklyChallenges = (weeklyRes as List).map((e) => YogaWeeklyChallenge.fromJson(e)).toList();

      // 4. Pregnancy Weeks
      final pregRes = await client.from('pregnancy_yoga_weeks').select().order('week_number');
      _pregnancyYogaWeeks = (pregRes as List).map((e) => PregnancyYogaWeek.fromJson(e)).toList();

      // User-specific data
      if (user != null) {
        final historyRes = await client.from('yoga_history').select().eq('user_id', user.id).order('completed_at', ascending: false);
        _yogaHistory = (historyRes as List).map((e) => YogaHistoryRecord.fromJson(e)).toList();

        final savedRes = await client.from('yoga_saved_sessions').select().eq('user_id', user.id).order('saved_at', ascending: false);
        _yogaSavedSessions = (savedRes as List).map((e) => YogaSavedSession.fromJson(e)).toList();
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching expanded yoga data: $e');
    }
  }

  Future<void> addYogaSession(YogaSession session) async {
    try {
      await Supabase.instance.client
          .from('yoga_sessions')
          .insert(session.toJson());
      
      // Update local state directly for immediate feedback
      _yogaSessions.insert(0, session);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding yoga session: $e');
    }
  }

  void _initSupabaseListeners() {
    try {
      Supabase.instance.client.auth.onAuthStateChange.listen((data) {
        final session = data.session;
        if (session != null) {
          _name = session.user.userMetadata?['full_name'] ?? _name;
          syncProfileToSupabase();
          fetchUserDataFromSupabase();
          _listenToPartnerChanges();
        } else {
          // Clear local state variables
          _hasCompletedOnboarding = false;
          _cycles.clear();
          _dailyLogs.clear();
          _partnerChannel?.unsubscribe();
          _partnerChannel = null;
          _saveState();
        }
        notifyListeners();
      });
    } catch (e) {
      debugPrint('Supabase listeners initialization failed: $e');
    }
  }

  void _listenToPartnerChanges() {
    final user = currentUser;
    if (user == null) return;

    _partnerChannel?.unsubscribe();
    _partnerChannel = Supabase.instance.client
        .channel('public:partner_pairings')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'partner_pairings',
          callback: (payload) {
            _syncPartnerConnection();
          },
        )
        .subscribe();
        
    _syncPartnerConnection(); // Initial sync
  }

  Future<void> _syncPartnerConnection() async {
    final user = currentUser;
    if (user == null) return;
    
    try {
      // Find active pairing
      final res = await Supabase.instance.client
          .from('partner_pairings')
          .select()
          .or('creator_id.eq.${user.id},receiver_id.eq.${user.id}')
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
          
      if (res == null) {
        if (_partner.status != PartnerStatus.notConnected) {
          _partner = const PartnerConnection(status: PartnerStatus.notConnected);
          _saveState();
          notifyListeners();
        }
        return;
      }
      
      final statusStr = res['status'] as String;
      final creatorId = res['creator_id'] as String;
      final receiverId = res['receiver_id'] as String?;
      final code = res['pairing_code'] as String;
      final missYouCount = (res['miss_you_count'] as num?)?.toInt() ?? 0;
      
      PartnerStatus newStatus = PartnerStatus.notConnected;
      if (statusStr == 'waiting') {
        newStatus = PartnerStatus.waitingForPartner;
      } else if (statusStr == 'connected') {
        newStatus = PartnerStatus.connected;
      }
      
      final isCreator = creatorId == user.id;
      final partnerUserId = isCreator ? receiverId : creatorId;
      
      String? partnerName = _partner.partnerName;
      if (partnerUserId != null && newStatus == PartnerStatus.connected) {
         // Fetch partner name
         try {
           final profileRes = await Supabase.instance.client.from('profiles').select('full_name').eq('id', partnerUserId).maybeSingle();
           if (profileRes != null) partnerName = profileRes['full_name'] as String?;
         } catch (_) {}
      }
      
      _partner = _partner.copyWith(
        status: newStatus,
        myCode: isCreator ? code : null,
        partnerCode: !isCreator ? code : null,
        partnerName: partnerName ?? 'Partner',
        codeExpiresAt: DateTime.parse(res['expires_at'] as String),
      );
      
      if (newStatus == PartnerStatus.connected && partnerUserId != null) {
        await fetchPartnerData(partnerUserId, missYouCount: missYouCount);
        // Guarantee partnerData is never null so the UI doesn't get stuck loading
        if (_partner.partnerData == null) {
          _partner = _partner.copyWith(
            partnerData: PartnerData(
              name: partnerName ?? 'Partner',
              cyclePhase: 'Unknown',
              cycleDay: 1,
            ),
          );
        }
      }
      
      _saveState();
      notifyListeners();
    } catch (e) {
      debugPrint('Error syncing partner connection: $e');
      // Even on error, ensure we don't leave the UI spinning if we know we're connected
      if (_partner.status == PartnerStatus.connected && _partner.partnerData == null) {
        _partner = _partner.copyWith(
          partnerData: PartnerData(
            name: _partner.partnerName ?? 'Partner',
            cyclePhase: 'Unknown',
            cycleDay: 1,
          ),
        );
        notifyListeners();
      }
    }
  }

  Future<void> sendMissYou() async {
    final user = currentUser;
    if (user == null || _partner.status != PartnerStatus.connected) return;

    try {
      // Find active pairing code
      final res = await Supabase.instance.client
          .from('partner_pairings')
          .select('pairing_code, miss_you_count')
          .or('creator_id.eq.${user.id},receiver_id.eq.${user.id}')
          .eq('status', 'connected')
          .limit(1)
          .maybeSingle();

      if (res != null) {
        final code = res['pairing_code'] as String;
        final currentCount = (res['miss_you_count'] as num?)?.toInt() ?? 0;
        
        // Optimistic UI update
        if (_partner.partnerData != null) {
           _partner = _partner.copyWith(
              partnerData: PartnerData(
                name: _partner.partnerData!.name,
                email: _partner.partnerData!.email,
                cyclePhase: _partner.partnerData!.cyclePhase,
                cycleDay: _partner.partnerData!.cycleDay,
                nextPeriodDate: _partner.partnerData!.nextPeriodDate,
                ovulationDaysLeft: _partner.partnerData!.ovulationDaysLeft,
                pregnancyChance: _partner.partnerData!.pregnancyChance,
                moment: _partner.partnerData!.moment,
                sexDrive: _partner.partnerData!.sexDrive,
                symptoms: _partner.partnerData!.symptoms,
                waterIntakeMl: _partner.partnerData!.waterIntakeMl,
                waterGoalMl: _partner.partnerData!.waterGoalMl,
                journalSnippet: _partner.partnerData!.journalSnippet,
                medications: _partner.partnerData!.medications,
                cravings: _partner.partnerData!.cravings,
                isPregnant: _partner.partnerData!.isPregnant,
                pregnancyWeek: _partner.partnerData!.pregnancyWeek,
                pregnancyDueDate: _partner.partnerData!.pregnancyDueDate,
                appointments: _partner.partnerData!.appointments,
                missYouCount: currentCount + 1,
              )
           );
           notifyListeners();
        }
        
        await Supabase.instance.client
            .from('partner_pairings')
            .update({'miss_you_count': currentCount + 1})
            .eq('pairing_code', code);
      }
    } catch (e) {
      debugPrint('Error sending miss you nudge: $e');
    }
  }

  Future<void> fetchProductsFromSupabase() async {
    try {
      final response = await Supabase.instance.client
          .from('products')
          .select();
      final List data = response as List;
      _productsDb = data.map((json) => CuratedProduct(
        name: json['name'] as String,
        brand: json['brand'] as String,
        description: json['description'] as String,
        suitability: "Best for: ${json['phase']}",
        price: json['price'] as String,
        url: json['url'] as String,
        imagePath: json['image_path'] as String,
        category: json['category'] as String,
        phase: json['phase'] as String,
        whoItIsFor: json['who_it_is_for'] as String,
        skinType: json['skin_type'] as String,
      )).toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> fetchThemesFromSupabase() async {
    try {
      final response = await Supabase.instance.client
          .from('journal_themes')
          .select();
      final List data = response as List;
      _themesDb = data.map((json) => JournalTheme(
        id: json['id'] as String,
        name: json['name'] as String,
        coverColor: json['cover_color'] as String,
        pageColor: json['page_color'] as String,
        textColor: json['text_color'] as String,
        accentColor: json['accent_color'] as String,
        fontStyle: 'caveat',
        defaultBgImage: '',
      )).toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> syncProfileToSupabase() async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user != null) {
        final completedCount = _reminders.where((r) => r.completed).length;
        final totalCount = _reminders.length;
        
        await client.from('profiles').upsert({
          'id': user.id,
          'name': _name,
          'email': user.email ?? '',
          'has_completed_onboarding': _hasCompletedOnboarding,
          'dob': _dob,
          'height': _height,
          'weight': _weight,
          'cy_len': _cyLen,
          'p_len': _pLen,
          'cycle_phase': cycInfo().phase,
          'journal_count': _journal.length,
          'reminders_completed': '$completedCount/$totalCount',
          'joined_date': _formatDate(DateTime.now()),
          'is_pregnant': _isPregnant,
          'pregnancy_start_date': _pregnancyStartDate?.toIso8601String(),
          'is_postpartum': _isPostpartum,
          'postpartum_start_date': _postpartumStartDate?.toIso8601String(),
          'trying_to_conceive': _tryingToConceive,
          'stress_level': _stressLevel,
          'xp': _xp,
          'level': _level,
          'total_xp': _totalXp,
          'gems': _gems,
          'unlocked_achievements': _unlockedAchievements.toList(),
          'achievement_progress': _achievementProgress,
          'journal_theme_id': _journalThemeId,
          'journal_bg_image': _journalBgImage,
          'notifications_enabled': _notificationsEnabled,
          'updated_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      debugPrint("syncProfileToSupabase Error: $e");
    }
  }

  Future<bool> signInWithGoogle() async {
    if (kIsWeb) {
      // Web: let Supabase handle the redirect entirely
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
      );
      return true;
    }

    try {
      // Attempt Native Google Sign-In (hides the Supabase URL browser)
      final googleSignIn = GoogleSignIn();
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) return false;

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      if (idToken == null) {
        throw 'No ID Token found from Native Google Sign-In.';
      }

      await Supabase.instance.client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );
      return true;
    } catch (e) {
      debugPrint('[Bloom] Native Google Sign-In failed, falling back to OAuth: $e');
      // Fallback to In-App Browser OAuth
      try {
        final res = await Supabase.instance.client.auth.signInWithOAuth(
          OAuthProvider.google,
          redirectTo: 'io.supabase.bloom://login-callback/',
        );
        return res;
      } catch (e2) {
        debugPrint('[Bloom] Google OAuth error: $e2');
        rethrow;
      }
    }
  }



  // --- SUPABASE SYNCHRONIZATION METHODS ---
  Future<void> fetchUserDataFromSupabase() async {
    final user = currentUser;
    if (user == null) return;

    try {
      // 1. Fetch Profile Data
      final profileRes = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (profileRes != null) {
        if (profileRes['name'] != null && (profileRes['name'] as String).isNotEmpty) {
          _name = profileRes['name'];
        }
        if (profileRes['dob'] != null) _dob = profileRes['dob'];
        if (profileRes['height'] != null) _height = (profileRes['height'] as num).toDouble();
        if (profileRes['weight'] != null) _weight = (profileRes['weight'] as num).toDouble();
        if (profileRes['cy_len'] != null) _cyLen = profileRes['cy_len'];
        if (profileRes['p_len'] != null) _pLen = profileRes['p_len'];
        if (profileRes['is_pregnant'] != null) _isPregnant = profileRes['is_pregnant'];
        if (profileRes['pregnancy_start_date'] != null) {
          _pregnancyStartDate = DateTime.tryParse(profileRes['pregnancy_start_date']);
        }
        if (profileRes['is_postpartum'] != null) _isPostpartum = profileRes['is_postpartum'];
        if (profileRes['postpartum_start_date'] != null) {
          _postpartumStartDate = DateTime.tryParse(profileRes['postpartum_start_date']);
        }
        if (profileRes['trying_to_conceive'] != null) _tryingToConceive = profileRes['trying_to_conceive'];
        if (profileRes['stress_level'] != null) _stressLevel = profileRes['stress_level'];
        if (profileRes['xp'] != null) _xp = profileRes['xp'];
        if (profileRes['level'] != null) _level = profileRes['level'];
        if (profileRes['total_xp'] != null) _totalXp = profileRes['total_xp'];
        if (profileRes['gems'] != null) _gems = profileRes['gems'];
        if (profileRes['unlocked_achievements'] != null) {
          _unlockedAchievements = Set<String>.from(profileRes['unlocked_achievements']);
        }
        if (profileRes['achievement_progress'] != null) {
          _achievementProgress = Map<String, int>.from(profileRes['achievement_progress']);
        }
        if (profileRes['journal_theme_id'] != null) _journalThemeId = profileRes['journal_theme_id'];
        if (profileRes['journal_bg_image'] != null) _journalBgImage = profileRes['journal_bg_image'];
        if (profileRes['notifications_enabled'] != null) _notificationsEnabled = profileRes['notifications_enabled'];
        if (profileRes['has_completed_onboarding'] != null) {
          _hasCompletedOnboarding = profileRes['has_completed_onboarding'] as bool;
        }
      }

      // 2. Fetch Moods
      final moodsResponse = await Supabase.instance.client
          .from('mood_logs')
          .select()
          .eq('user_id', user.id);
      _moods = (moodsResponse as List).map((json) => MoodLog.fromJson(json)).toList();
      _moods.sort((a, b) => b.date.compareTo(a.date));

      // 3. Fetch Period Cycles
      final periodsResponse = await Supabase.instance.client
          .from('period_logs')
          .select()
          .eq('user_id', user.id);
      _cycles = (periodsResponse as List).map((json) => Cycle.fromJson(json)).toList();
      _cycles.sort((a, b) => b.startDate.compareTo(a.startDate));

      if (_cycles.isNotEmpty) {
        _hasCompletedOnboarding = true;
      }

      // 4. Fetch Daily Logs
      try {
        final dailyLogsResponse = await Supabase.instance.client
            .from('daily_logs')
            .select()
            .eq('user_id', user.id);
        final List dailyLogsList = dailyLogsResponse as List;
        for (var item in dailyLogsList) {
          final Map<String, dynamic> jsonMap = {
            'date': item['date'],
            'cycleId': item['cycle_id'],
            'isPeriodDay': item['is_period_day'] ?? false,
            'periodDayNumber': item['period_day_number'],
            'flow': item['flow'],
            'clots': item['clots'],
            'painLevel': item['pain_level'],
            'symptoms': item['symptoms'] != null ? List<String>.from(item['symptoms']) : [],
            'medicines': item['medicines'] != null ? List<String>.from(item['medicines']) : [],
            'weight': item['weight']?.toDouble(),
            'temperature': item['temperature']?.toDouble(),
            'mood': item['mood'],
            'waterIntake': item['water_intake'],
            'sleep': item['sleep']?.toDouble(),
            'activity': item['activity'],
            'notes': item['notes'],
            'createdAt': item['created_at'] ?? DateTime.now().toIso8601String(),
            'updatedAt': item['updated_at'] ?? DateTime.now().toIso8601String(),
          };
          _dailyLogs[item['date']] = DailyLog.fromJson(jsonMap);
        }
      } catch (e) {
        debugPrint("Fetch Daily Logs Error: $e");
      }

      // 5. Fetch Journals
      final journalsResponse = await Supabase.instance.client
          .from('journals')
          .select()
          .eq('user_id', user.id);
      _journal = (journalsResponse as List).map((json) => JournalEntry.fromJson(json)).toList();
      _journal.sort((a, b) => b.date.compareTo(a.date));

      // 5.5 Fetch Lab Reports
      try {
        final labReportsResponse = await Supabase.instance.client
            .from('lab_report')
            .select()
            .eq('user_id', user.id);
            
        final biomarkersResponse = await Supabase.instance.client
            .from('lab_biomarker')
            .select()
            .eq('user_id', user.id);
            
        final List<LabReport> fetchedReports = [];
        for (var json in (labReportsResponse as List)) {
          final reportMap = Map<String, dynamic>.from(json);
          final String reportId = reportMap['id'];
          final matchingBiomarkers = (biomarkersResponse as List)
              .where((b) => b['report_id'] == reportId)
              .map((b) => Map<String, dynamic>.from(b))
              .toList();
          reportMap['biomarkers'] = matchingBiomarkers;
          fetchedReports.add(LabReport.fromJson(reportMap));
        }
        
        _labReports = fetchedReports;
        _labReports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } catch (e) {
        debugPrint("Fetch Lab Reports Error: $e");
      }

      // 6. Fetch Reminders
      final remindersResponse = await Supabase.instance.client
          .from('reminders_v2')
          .select()
          .eq('user_id', user.id);
      _reminders = (remindersResponse as List).map((json) => Reminder.fromJson(json)).toList();

      // 7. Fetch Self Care Logs
      final selfCareResponse = await Supabase.instance.client
          .from('self_care_logs')
          .select()
          .eq('user_id', user.id);
      _selfCareLogs = (selfCareResponse as List).map((json) => SelfCareLog.fromJson(json)).toList();

      // 8. Fetch Care Habits
      try {
        final habitsResponse = await Supabase.instance.client
            .from('care_habits_logs')
            .select()
            .eq('user_id', user.id);
        final List habitsList = habitsResponse as List;
        for (var item in habitsList) {
          final habitId = item['habit_id'] as String;
          final dates = item['completed_dates'] != null ? List<String>.from(item['completed_dates']) : <String>[];
          _sc[habitId] = dates;
        }
      } catch (e) {
        debugPrint("Fetch Care Habits Error: $e");
      }

      // 9. Fetch Saved Products
      try {
        final savedProductsResponse = await Supabase.instance.client
            .from('saved_products')
            .select('product_id')
            .eq('user_id', user.id);
        final List savedList = savedProductsResponse as List;
        _savedProductIds = savedList.map((e) => e['product_id'] as String).toList();
      } catch (e) {
        debugPrint("Fetch Saved Products Error: $e");
      }

      // 10. Fetch Assessment History
      try {
        final assessmentsResponse = await Supabase.instance.client
            .from('assessment_results')
            .select()
            .eq('user_id', user.id)
            .order('timestamp', ascending: false);
        final List assessmentsList = assessmentsResponse as List;
        _assessmentHistory.clear();
        for (var item in assessmentsList) {
          final result = AssessmentResult.fromJson(Map<String, dynamic>.from(item));
          if (!_assessmentHistory.containsKey(result.assessmentId)) {
            _assessmentHistory[result.assessmentId] = [];
          }
          _assessmentHistory[result.assessmentId]!.add(result);
        }
      } catch (e) {
        debugPrint("Fetch Assessment Results Error: $e");
      }

      // 11. Fetch Baby Tracking Logs
      try {
        final feedingResponse = await Supabase.instance.client
            .from('baby_feeding_logs')
            .select()
            .eq('user_id', user.id)
            .order('timestamp', ascending: false);
        _feedingLogs = (feedingResponse as List).map((json) => FeedingLog.fromMap(Map<String, dynamic>.from(json))).toList();

        final diaperResponse = await Supabase.instance.client
            .from('baby_diaper_logs')
            .select()
            .eq('user_id', user.id)
            .order('timestamp', ascending: false);
        _diaperLogs = (diaperResponse as List).map((json) => DiaperLog.fromMap(Map<String, dynamic>.from(json))).toList();

        final babySleepResponse = await Supabase.instance.client
            .from('baby_sleep_logs')
            .select()
            .eq('user_id', user.id)
            .order('start_time', ascending: false);
        _babySleepLogs = (babySleepResponse as List).map((json) => BabySleepLog.fromMap(Map<String, dynamic>.from(json))).toList();
      } catch (e) {
        debugPrint("Fetch Baby Logs Error: $e");
      }

      // 12. Fetch Squad / Group Info
      final memberGroupsResponse = await Supabase.instance.client
          .from('group_members')
          .select('group_id')
          .eq('user_id', user.id);
      final List groupIds = (memberGroupsResponse as List).map((g) => g['group_id']).toList();

      if (groupIds.isNotEmpty) {
        final activeGroupId = groupIds[0].toString();
        _squadGroupId = activeGroupId;

        final groupDetails = await Supabase.instance.client
            .from('groups')
            .select()
            .eq('id', activeGroupId)
            .maybeSingle();

        if (groupDetails != null) {
          _squadGroupName = groupDetails['name'] as String;
          _squadInviteCode = groupDetails['invite_code'] as String;
        }

        final membersResponse = await Supabase.instance.client
            .from('group_members')
            .select('*, profiles(id, name, email)')
            .eq('group_id', activeGroupId);

        final List membersData = membersResponse as List;
        _squadMembers = membersData.map((m) {
          final profile = m['profiles'] as Map<String, dynamic>? ?? {};
          return {
            'user_id': m['user_id'],
            'role': m['role'],
            'name': profile['name'] ?? 'Bestie',
            'email': profile['email'] ?? '',
          };
        }).toList();

        _friends = _squadMembers.map((m) {
          final isMe = m['user_id'] == user.id;
          return Bestie(
            id: m['user_id'],
            name: m['name'],
            color: isMe ? "#E85D75" : "#F4A261",
            status: isMe ? "You (${m['role']})" : m['role'],
            st: "good",
            on: true,
          );
        }).toList();

        final eventsResponse = await Supabase.instance.client
            .from('shared_events')
            .select('*, event_responses(*)')
            .inFilter('group_id', groupIds);
        
        _events = (eventsResponse as List).map((json) {
          Map<String, String> responsesMap = {};
          final List responsesList = json['event_responses'] ?? [];
          for (var resp in responsesList) {
            responsesMap[resp['user_id'].toString()] = resp['status'].toString();
          }
          final Map<String, dynamic> eventJson = Map<String, dynamic>.from(json);
          eventJson['responses'] = responsesMap;
          return SharedEvent.fromJson(eventJson);
        }).toList();
        _events.sort((a, b) => b.date.compareTo(a.date));
      }

      _saveState();
      notifyListeners();
    } catch (e) {
      debugPrint("Fetch User Data Error: $e");
    }
  }

  // --- MUTATION SYNC INTEGRATION ---

  Future<void> logMood({
    required String mood,
    required int energy,
    required int stress,
    required int sleep,
    String? notes,
  }) async {
    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    final id = 'mood_${todayStr}_${currentUser?.id ?? "local"}';
    
    final newLog = MoodLog(
      id: id,
      date: todayStr,
      mood: mood,
      energy: energy,
      stress: stress,
      sleep: sleep,
      notes: notes,
    );

    _moods.removeWhere((m) => m.date == todayStr);
    _moods.add(newLog);
    _moods.sort((a, b) => b.date.compareTo(a.date));
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('mood_logs').upsert({
          'user_id': user.id,
          'log_date': todayStr,
          'mood': mood,
          'energy_level': energy,
          'stress_level': stress,
          'sleep_quality': sleep,
          'notes': notes,
        });
      } catch (e) {
        debugPrint("Mood Log Supabase Sync Error: $e");
      }
    }
  }

  

  

  Future<void> addJournalEntryV2(JournalEntry entry) async {
    final idx = _journal.indexWhere((j) => j.id == entry.id);
    if (idx != -1) {
      _journal[idx] = entry;
    } else {
      _journal.add(entry);
    }
    _journal.sort((a, b) => b.date.compareTo(a.date));
    _saveState();
    syncProfileToSupabase();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('journals').upsert({
          'id': entry.id,
          'user_id': user.id,
          'log_date': entry.date,
          'title': entry.title,
          'description': entry.desc,
          'emotion': entry.mood,
          'photo_urls': entry.photo_urls,
          'voice_note_url': entry.voice_note_url,
          'tags': entry.tags,
          'weather': entry.weather,
          'location': entry.location,
        });
      } catch (e) {
        debugPrint("Journal Supabase Sync Error: $e");
      }
    }
  }

  Future<void> deleteJournalEntryV2(String id) async {
    _journal.removeWhere((j) => j.id == id);
    _saveState();
    syncProfileToSupabase();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('journals').delete().eq('id', id);
      } catch (e) {
        debugPrint("Journal Supabase Delete Error: $e");
      }
    }
  }

  Future<void> addOrUpdateReminderV2(Reminder reminder) async {
    final idx = _reminders.indexWhere((r) => r.id == reminder.id);
    if (idx != -1) {
      _reminders[idx] = reminder;
    } else {
      _reminders.add(reminder);
    }
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('reminders_v2').upsert({
          'id': reminder.id,
          'user_id': user.id,
          'title': reminder.title,
          'description': reminder.description,
          'category': reminder.category,
          'repeat_interval': reminder.repeat_interval,
          'scheduled_time': reminder.scheduled_time,
          'notifications_enabled': reminder.notifications_enabled,
          'is_active': reminder.is_active,
          'completed_dates': reminder.completed_dates,
          'skipped_dates': reminder.skipped_dates,
          'missed_dates': reminder.missed_dates,
        });
      } catch (e) {
        debugPrint("Reminder Supabase Sync Error: $e");
      }
    }
  }

  Future<void> deleteReminderV2(String id) async {
    _reminders.removeWhere((r) => r.id == id);
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('reminders_v2').delete().eq('id', id);
      } catch (e) {
        debugPrint("Reminder Supabase Delete Error: $e");
      }
    }
  }

  Future<void> addOrUpdateSelfCareLog(SelfCareLog activity) async {
    final idx = _selfCareLogs.indexWhere((s) => s.id == activity.id);
    if (idx != -1) {
      _selfCareLogs[idx] = activity;
    } else {
      _selfCareLogs.add(activity);
    }
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('self_care_logs').upsert({
          'id': activity.id,
          'user_id': user.id,
          'activity_name': activity.activityName,
          'category': activity.category,
          'last_done': activity.lastDone,
          'next_due': activity.nextDue,
          'frequency_days': activity.frequencyDays,
          'photo_urls': activity.photoUrls,
          'notes': activity.notes,
        });
      } catch (e) {
        debugPrint("Self Care Supabase Sync Error: $e");
      }
    }
  }

  Future<void> deleteSelfCareLog(String id) async {
    _selfCareLogs.removeWhere((s) => s.id == id);
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('self_care_logs').delete().eq('id', id);
      } catch (e) {
        debugPrint("Self Care Supabase Delete Error: $e");
      }
    }
  }

  Future<void> signOut() async {
    await Supabase.instance.client.auth.signOut();
    
    // Clear local state variables
    _name = "Bestie";
    _cyLen = 28;
    _pLen = 5;
    _cycles.clear();
    _dailyLogs.clear();
    _journal.clear();
    _friends.clear();
    _events.clear();
    _reminders.clear();
    _moods.clear();
    _selfCareLogs.clear();
    _xp = 0;
    _level = 1;
    _hasCompletedOnboarding = false;
    _hasCompletedOnboardingDevice = false;
    _squadGroupId = null;
    _squadGroupName = null;
    _squadInviteCode = null;
    _squadMembers.clear();

    // Clear SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("bloom_v2");
    await prefs.remove("onboarding_completed_device");

    notifyListeners();
  }
}
