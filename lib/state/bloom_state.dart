import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'yoga_state.dart';
import 'cycle_state.dart';
import 'pregnancy_state.dart';
import 'partner_state.dart';
import 'journal_state.dart';
import 'assessment_state.dart';
import 'safe_change_notifier.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:uuid/uuid.dart';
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
import '../models/exercise_model.dart';
import '../models/subscription_plan.dart';
import '../models/account_type.dart';
import '../models/partner_model.dart';
import '../models/partner_quiz_model.dart';
import '../models/wellness_profile.dart';
import '../features/assessments/models/assessment_result.dart';
import '../models/lab_report.dart';
import '../features/hydration/services/hydration_state.dart';
import '../features/hydration/services/hydration_repository.dart';
import '../models/pregnancy_outcome.dart';
import '../domain/reproductive/reproductive.dart';
import '../utils/cycle_validator.dart';
import '../utils/sync_merge_helper.dart';
import '../services/local_encryption_service.dart';
import 'reproductive_input_adapter.dart';
import 'reproductive_statistics_cache.dart';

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
  CareHabit(
    id: "spa",
    name: "Spa Day",
    icon: "spa",
    color: "#E85D75",
    bg: "#FFE4EC",
    freq: "Weekly",
  ),
  CareHabit(
    id: "hair",
    name: "Hair Care Day",
    icon: "auto_awesome",
    color: "#F4A261",
    bg: "#FFF0E6",
    freq: "Bi-weekly",
  ),
  CareHabit(
    id: "walk",
    name: "Hot Girl Walk",
    icon: "directions_walk",
    color: "#6BCB9B",
    bg: "#E6F5F0",
    freq: "Daily",
  ),
  CareHabit(
    id: "mask",
    name: "Face Mask Night",
    icon: "face_retouching_natural",
    color: "#B07FD4",
    bg: "#F0E6FF",
    freq: "Twice a week",
  ),
  CareHabit(
    id: "nails",
    name: "Nail Day",
    icon: "style",
    color: "#E85D75",
    bg: "#FFE4EC",
    freq: "Bi-weekly",
  ),
  CareHabit(
    id: "sunday",
    name: "Self-Care Sunday",
    icon: "weekend",
    color: "#6B9FD4",
    bg: "#E8F0F8",
    freq: "Weekly",
  ),
  CareHabit(
    id: "skin",
    name: "Skincare Routine",
    icon: "soap",
    color: "#6BCB9B",
    bg: "#E6F5F0",
    freq: "Daily",
  ),
  CareHabit(
    id: "meal",
    name: "Meal Prep Day",
    icon: "restaurant",
    color: "#F4A261",
    bg: "#FFF0E6",
    freq: "Weekly",
  ),
  CareHabit(
    id: "read",
    name: "Reading Hour",
    icon: "menu_book",
    color: "#B07FD4",
    bg: "#F0E6FF",
    freq: "Daily",
  ),
  CareHabit(
    id: "detox",
    name: "Digital Detox",
    icon: "phonelink_erase",
    color: "#A89B94",
    bg: "#F0ECE8",
    freq: "Weekly",
  ),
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
    name: "Bakuchiol Plumping Serum",
    brand: "Glow & Co",
    description:
        "A plant-based retinol alternative that improves skin elasticity and firmness without irritation.",
    suitability: "Best for: All Phases (Daily Use)",
    price: r"$24.00",
    url:
        "https://www.amazon.in/Bakuchiol-Plumping-Serum-Alternative-Elasticity/dp/B0D8W2W8C2?pd_rd_w=cNkhC&content-id=amzn1.sym.f834d454-55cc-4825-9252-c75a5f644237&pf_rd_p=f834d454-55cc-4825-9252-c75a5f644237&pf_rd_r=0YJ7P7BBC04KGFDBTAHF&pd_rd_wg=GGt9C&pd_rd_r=ca2b3604-b9f8-4f36-8a09-f1879b3af559&pd_rd_i=B0D8W2W8C2&psc=1&linkCode=ll2&tag=nithingeorge-21&linkId=2ba08b9b5a39fec4aa53669685ab101a&ref_=as_li_ss_tl",
    imagePath:
        "/Users/nithin/.gemini/antigravity-ide/brain/ff186c45-428c-410d-919a-c7851649946e/bakuchiol_serum_1789466955845.jpg",
    category: "skin",
    phase: "all",
    whoItIsFor:
        "For anyone seeking an anti-aging, firming serum that is gentle enough for sensitive skin.",
    skinType: "All Skin Types, Sensitive Skin",
  ),
  CuratedProduct(
    name: "Calming Centella Moisturizer",
    brand: "Soothe Lab",
    description:
        "Soothes skin redness and sensitivity during your period phase when estrogen levels drop.",
    suitability: "Best for: Period Era (Days 1-5)",
    price: r"$18.50",
    url: "https://www.sephora.com",
    imagePath: "soap",
    category: "skin",
    phase: "period",
    whoItIsFor:
        "For girls experiencing dry skin, low energy, and period breakouts.",
    skinType: "Sensitive, Dry, and Irritated Skin",
  ),
  CuratedProduct(
    name: "Glow Vitamin C Serum",
    brand: "Bloom Beauty",
    description:
        "Hydrates and boosts radiance as estrogen levels rise in your follicular phase.",
    suitability: "Best for: Follicular Phase (Days 6-11)",
    price: r"$22.00",
    url: "https://www.sephora.com",
    imagePath: "auto_awesome",
    category: "skin",
    phase: "follicular",
    whoItIsFor:
        "For brightening dull, post-menstrual skin as energy levels recover.",
    skinType: "All Skin Types, Dull or Uneven Skin",
  ),
  CuratedProduct(
    name: "Hydrating Hyaluronic Acid Ampoule",
    brand: "Glow Recipe",
    description:
        "Locks in intense moisture to keep skin plump during your high-estrogen ovulation peak.",
    suitability: "Best for: Ovulation Peak (Days 12-19)",
    price: r"$29.00",
    url: "https://www.sephora.com",
    imagePath: "face_retouching_natural",
    category: "skin",
    phase: "ovulation",
    whoItIsFor:
        "For locking in moisture and glowing radiance during your peak ovulation days.",
    skinType: "Normal, Combination, and Dehydrated Skin",
  ),
  CuratedProduct(
    name: "Purifying Clay Mask",
    brand: "Slay Clay",
    description:
        "Deeply cleanses pores and reduces PMS breakouts during your progesterone-rich luteal phase.",
    suitability: "Best for: Luteal Phase (Days 20-28)",
    price: r"$16.00",
    url: "https://www.sephora.com",
    imagePath: "spa",
    category: "skin",
    phase: "luteal",
    whoItIsFor:
        "For reducing excess oil, grease, and hormonal PMS breakouts before your period.",
    skinType: "Oily, Acne-Prone, and Combination Skin",
  ),

  // Hair Care
  CuratedProduct(
    name: "Scalp Soothing Tea Tree Scrub",
    brand: "Spruce & Sage",
    description:
        "Exfoliates excess sebum and oils on the scalp during Luteal phase PMS hormonal shifts.",
    suitability: "Best for: Luteal Phase (Days 20-28)",
    price: r"$19.00",
    url: "https://www.sephora.com",
    imagePath: "auto_awesome",
    category: "hair",
    phase: "luteal",
    whoItIsFor:
        "For soothing oily, greasy, and itchy scalps triggered by pre-period progesterone surges.",
    skinType: "Oily and Sensitive Scalps",
  ),
  CuratedProduct(
    name: "Hydrating Honey Shampoo",
    brand: "Glow Locks",
    description:
        "Provides deep hydration for dull and dry hair during the low-hormone menstrual phase.",
    suitability: "Best for: Menstrual Phase (Days 1-5)",
    price: r"$14.50",
    url: "https://www.sephora.com",
    imagePath: "soap",
    category: "hair",
    phase: "period",
    whoItIsFor:
        "For restoring bounce, moisture, and life to dull, flat, and dry hair during your period.",
    skinType: "Dry, Damaged, and Flat Hair",
  ),
  CuratedProduct(
    name: "Volumizing Biotins Shampoo",
    brand: "Root Power",
    description:
        "Boosts hair volume and fullness during your high-estrogen follicular energy peak.",
    suitability: "Best for: Follicular Phase (Days 6-11)",
    price: r"$17.00",
    url: "https://www.sephora.com",
    imagePath: "auto_awesome",
    category: "hair",
    phase: "follicular",
    whoItIsFor:
        "For girls who want to maximize shine, strength, and bounce during their high-estrogen days.",
    skinType: "Fine, Thin, and Normal Hair Types",
  ),

  // Period Care
  CuratedProduct(
    name: "Organic Bamboo Day Pads (16ct)",
    brand: "Soft & Safe",
    description:
        "Ultra-thin, breathable organic bamboo sheets for clean and comfortable daily protection.",
    suitability: "Best for: Period Days",
    price: r"$8.99",
    url: "https://www.sephora.com",
    imagePath: "favorite",
    category: "period",
    phase: "period",
    whoItIsFor:
        "For girls seeking clean, organic, and ultra-comfortable cycle protection on heavy flow days.",
    skinType: "All Skin Types, Hypoallergenic (Very Safe)",
  ),
  CuratedProduct(
    name: "Herbal Cramp Relief Patches",
    brand: "Cramp Relief",
    description:
        "Air-activated warming patches with menthol and lavender to soothe menstrual cramps.",
    suitability: "Best for: Menstrual Cramps",
    price: r"$12.00",
    url: "https://www.sephora.com",
    imagePath: "favorite",
    category: "period",
    phase: "period",
    whoItIsFor:
        "For drug-free relief from lower backaches, pelvic cramps, and PMS muscle tension.",
    skinType: "All Skin Types (External application)",
  ),

  // Body & Bath
  CuratedProduct(
    name: "Rose Petal Moisturizing Soap",
    brand: "Nectar Bath",
    description:
        "Gently cleanses and softens body skin with natural rose extracts and nourishing oils.",
    suitability: "Best for: Daily Pampering",
    price: r"$9.50",
    url: "https://www.sephora.com",
    imagePath: "soap",
    category: "body",
    phase: "ovulation",
    whoItIsFor:
        "For a refreshing, luxurious, and fragrant pampering bath during your high-vibe days.",
    skinType: "All Skin Types, Dry Body Skin",
  ),
  CuratedProduct(
    name: "Exfoliating Sea Salt Scrub",
    brand: "Salt Breeze",
    description:
        "Polishes away dead skin cells to restore full body glow during follicular phase energy peaks.",
    suitability: "Best for: Follicular Phase (Days 6-11)",
    price: r"$15.00",
    url: "https://www.sephora.com",
    imagePath: "style",
    category: "body",
    phase: "follicular",
    whoItIsFor:
        "For exfoliating rough patches and polishing body skin to lock in a smooth, healthy glow.",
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
    defaultBgImage:
        "https://images.unsplash.com/photo-1518199266791-5375a83190b7?q=80&w=600",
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
    defaultBgImage:
        "https://images.unsplash.com/photo-1542273917363-3b1817f69a2d?q=80&w=600",
  ),
  JournalTheme(
    id: "midnight",
    name: "Midnight Starry",
    coverColor: "#1D1B26",
    pageColor: "#232130",
    textColor: "#E2E0EE",
    accentColor: "#B09FFF",
    fontStyle: "caveat",
    defaultBgImage:
        "https://images.unsplash.com/photo-1506318137071-a8e063b4bec0?q=80&w=600",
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
    defaultBgImage:
        "https://images.unsplash.com/photo-1528183429752-a97d0bf99b5a?q=80&w=600",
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
    defaultBgImage:
        "https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?q=80&w=600",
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

class BloomState extends ChangeNotifier with SafeChangeNotifier {
  // Feature-specific controllers (selective rebuild support)
  YogaState? _yogaController;
  CycleState? _cycleController;
  PregnancyState? _pregnancyController;
  PartnerState? _partnerController;
  JournalState? _journalController;
  AssessmentState? _assessmentController;
  bool _suppressSubControllerNotifications = false;

  void _onSubControllerChanged() {
    if (!_suppressSubControllerNotifications) {
      notifyListeners();
    }
  }

  // Cached cycle state for safe fallback and pre-controller hydration
  List<Cycle> _cachedCycles = [];
  Map<String, DailyLog> _cachedDailyLogs = {};
  List<MoodLog> _cachedMoodLogs = [];
  int _cachedCyLen = 28;
  int _cachedPLen = 5;
  bool _cachedTryingToConceive = false;

  // Offline sync safety: local tombstones for cycles deleted offline and local
  // profile mutation timestamp so stale cloud pulls do not clobber newer offline edits.
  final Set<String> _pendingDeletedCycleIds = {};
  final Set<String> _pendingDeletedReminderIds = {};
  final Set<String> _pendingUpsertReminderIds = {};
  final Set<String> _pendingDeletedSelfCareIds = {};
  final Set<String> _pendingUpsertSelfCareIds = {};
  String? _localProfileUpdatedAt;

  // Monotonically increasing session generation bumped on account switch / sign-out
  // so stale in-flight async fetches and old Realtime callbacks cannot repopulate state.
  int _accountSessionGeneration = 0;

  @visibleForTesting
  int get accountSessionGeneration => _accountSessionGeneration;

  @visibleForTesting
  Set<String> get pendingDeletedCycleIds =>
      Set.unmodifiable(_pendingDeletedCycleIds);

  @visibleForTesting
  String? get localProfileUpdatedAt => _localProfileUpdatedAt;

  /// Single authoritative cloud cycle merge pathway used by startup bootstrap,
  /// full cloud fetch, and [applyCloudSyncMerge].
  ///
  /// Filters out any cycle ID present in [_pendingDeletedCycleIds] before
  /// invoking [SyncMergeHelper.mergeCycles] so offline-deleted cycles can
  /// never resurrect across any restoration path.
  @visibleForTesting
  List<Cycle> filterAndMergeCloudCycles(List<Cycle> cloudCycles) {
    final filteredCloud = _pendingDeletedCycleIds.isEmpty
        ? cloudCycles
        : cloudCycles
              .where((c) => !_pendingDeletedCycleIds.contains(c.id))
              .toList();
    final filteredLocal = _pendingDeletedCycleIds.isEmpty
        ? cycles
        : cycles.where((c) => !_pendingDeletedCycleIds.contains(c.id)).toList();
    return SyncMergeHelper.mergeCycles(filteredLocal, filteredCloud);
  }

  /// Attempts to execute a pending cloud cycle deletion and clears the
  /// tombstone ONLY upon confirmed success (never on failure or offline).
  @visibleForTesting
  Future<bool> flushPendingCycleDeletion(
    String id, {
    Future<void> Function(String cycleId)? deleteExecutor,
  }) async {
    if (!_pendingDeletedCycleIds.contains(id)) return true;
    final gen = _accountSessionGeneration;
    try {
      if (deleteExecutor != null) {
        await deleteExecutor(id);
      } else {
        final user = currentUser;
        if (user == null) return false;
        await Supabase.instance.client
            .from('period_logs')
            .delete()
            .eq('id', id)
            .eq('user_id', user.id);
      }
      if (_accountSessionGeneration != gen) return false;
      if (_pendingDeletedCycleIds.remove(id)) {
        await _saveState();
      }
      return true;
    } catch (e) {
      debugPrint("Error deleting cycle from Supabase (tombstone retained): $e");
      return false;
    }
  }

  /// Retries all pending offline cycle deletions; failed deletions retain
  /// their tombstones cleanly for future sync attempts.
  @visibleForTesting
  Future<void> flushAllPendingCycleDeletions({
    Future<void> Function(String cycleId)? deleteExecutor,
  }) async {
    final ids = _pendingDeletedCycleIds.toList();
    for (final id in ids) {
      await flushPendingCycleDeletion(id, deleteExecutor: deleteExecutor);
    }
  }

  void _touchLocalProfileUpdatedAt() {
    _localProfileUpdatedAt = DateTime.now().toUtc().toIso8601String();
  }

  /// Determines whether an incoming cloud `profiles` row should overwrite local
  /// reproductive profile flags. Uses UTC timestamp comparison against existing
  /// `profiles.updated_at` so newer offline edits are not clobbered by stale cloud state.
  static bool shouldApplyCloudProfile({
    String? localUpdatedAt,
    String? cloudUpdatedAt,
  }) {
    if (localUpdatedAt == null || localUpdatedAt.isEmpty) return true;
    final localDt = DateTime.tryParse(localUpdatedAt)?.toUtc();
    if (localDt == null) return true;
    if (cloudUpdatedAt == null || cloudUpdatedAt.isEmpty) return false;
    final cloudDt = DateTime.tryParse(cloudUpdatedAt)?.toUtc();
    if (cloudDt == null) return false;
    return !cloudDt.isBefore(localDt);
  }

  int _reproductiveDataRevision = 0;
  Clock _reproductiveClock = const SystemClock();
  ReproductiveStatisticsCache _statisticsCache = ReproductiveStatisticsCache();

  /// Monotonically increasing revision incremented only when reproductive
  /// inputs (cycles, dailyLogs, cycle preferences, pregnancy, postpartum)
  /// change — never for unrelated XP, journal, shop, or self-care updates.
  int get reproductiveDataRevision => _reproductiveDataRevision;

  /// Read-only access to the production SSOT statistics & day-resolution cache
  /// (exposes hit/miss/calculation telemetry).
  ReproductiveStatisticsCache get statisticsCache => _statisticsCache;

  /// Allows deterministic tests to inject a [FixedClock] without altering
  /// production behaviour.
  @visibleForTesting
  void setReproductiveClockForTesting(Clock clock) {
    _reproductiveClock = clock;
    _statisticsCache = ReproductiveStatisticsCache(clock: clock);
  }

  void _bumpReproductiveDataRevision() {
    _reproductiveDataRevision++;
  }

  ({NormalizedCycleHistory history, HealthResult<CycleStatistics> statistics})
  _resolveCentralStatistics() {
    return _statisticsCache.resolve(
      revision: _reproductiveDataRevision,
      inputBuilder: () => ReproductiveInputAdapter.fromBloomState(this),
    );
  }

  /// Current date-only calendar day from the central reproductive clock
  /// (injectable via [setReproductiveClockForTesting] for deterministic tests).
  CalendarDate get currentReproductiveDate => _reproductiveClock.today();

  /// Resolves date-aware authoritative SSOT results (normalized history,
  /// cycle statistics, period prediction, and day reproductive state) keyed by
  /// `([reproductiveDataRevision], [asOf])`.
  ({
    NormalizedCycleHistory history,
    HealthResult<CycleStatistics> statistics,
    HealthResult<PeriodPrediction> periodPrediction,
    DayReproductiveState dayState,
  })
  resolveReproductiveDay({CalendarDate? asOf}) {
    final targetDate = asOf ?? _reproductiveClock.today();
    return _statisticsCache.resolveForDate(
      revision: _reproductiveDataRevision,
      asOf: targetDate,
      inputBuilder: () => ReproductiveInputAdapter.fromBloomState(this),
    );
  }

  /// Resolves an arbitrary calendar [date] relative to reference date [asOf]
  /// (defaults to [currentReproductiveDate]), backed by the bounded date-aware
  /// SSOT cache so calendar grids resolve normalization and statistics once per
  /// `(reproductiveDataRevision, asOf)`.
  ({
    NormalizedCycleHistory history,
    HealthResult<CycleStatistics> statistics,
    HealthResult<PeriodPrediction> periodPrediction,
    DayReproductiveState dayState,
  })
  resolveCalendarDate(CalendarDate date, {CalendarDate? asOf}) {
    final refDate = asOf ?? _reproductiveClock.today();
    return _statisticsCache.resolveCalendarDate(
      revision: _reproductiveDataRevision,
      date: date,
      asOf: refDate,
      inputBuilder: () => ReproductiveInputAdapter.fromBloomState(this),
    );
  }

  /// Authoritative SSOT cycle statistics result (with full provenance &
  /// missing-data flags), memoized by [reproductiveDataRevision] and value
  /// fingerprint.
  HealthResult<CycleStatistics> get cycleStatisticsResult =>
      _resolveCentralStatistics().statistics;

  /// Authoritative SSOT [CycleStatistics] value.
  CycleStatistics get cycleStatistics => cycleStatisticsResult.value!;

  /// Authoritative SSOT [NormalizedCycleHistory] preserving all raw records
  /// alongside validated/excluded intervals and quality flags.
  NormalizedCycleHistory get normalizedCycleHistory =>
      _resolveCentralStatistics().history;

  /// Authoritative SSOT next-period prediction result (with provenance,
  /// confidence, due-today/late status, and pregnancy/postpartum suspension).
  HealthResult<PeriodPrediction> get nextPeriodPredictionResult =>
      resolveReproductiveDay().periodPrediction;

  /// Authoritative SSOT [PeriodPrediction] value (null when empty or suspended
  /// during pregnancy/postpartum).
  PeriodPrediction? get nextPeriodPrediction =>
      nextPeriodPredictionResult.value;

  /// Authoritative SSOT [DayReproductiveState] for today (or injected clock).
  DayReproductiveState get currentDayReproductiveState =>
      resolveReproductiveDay().dayState;

  /// Resolves authoritative SSOT ovulation estimate and 6-day fertile window
  /// (`O-5..O`) alongside normalized history, cycle statistics, period
  /// prediction, and day state, backed by the date-aware revision cache.
  ({
    NormalizedCycleHistory history,
    HealthResult<CycleStatistics> statistics,
    HealthResult<PeriodPrediction> periodPrediction,
    HealthResult<OvulationEstimate> ovulation,
    HealthResult<FertilityWindow> fertileWindow,
    DayReproductiveState dayState,
  })
  resolveOvulationAndFertility({CalendarDate? asOf}) {
    final targetDate = asOf ?? _reproductiveClock.today();
    return _statisticsCache.resolveOvulationAndFertility(
      revision: _reproductiveDataRevision,
      asOf: targetDate,
      inputBuilder: () => ReproductiveInputAdapter.fromBloomState(this),
    );
  }

  /// Authoritative SSOT ovulation estimate result (with provenance, confidence,
  /// observed biomarker signals, missing-data, and clinical-review flags).
  HealthResult<OvulationEstimate> get currentOvulationEstimateResult =>
      resolveOvulationAndFertility().ovulation;

  /// Authoritative SSOT [OvulationEstimate] value (null when empty or suspended
  /// during active pregnancy / pre-first-period postpartum).
  OvulationEstimate? get currentOvulationEstimate =>
      currentOvulationEstimateResult.value;

  /// Authoritative SSOT 6-day fertile window result (`O-5..O`, preserving
  /// bleeding-overlap provenance and limitations).
  HealthResult<FertilityWindow> get currentFertileWindowResult =>
      resolveOvulationAndFertility().fertileWindow;

  /// Authoritative SSOT [FertilityWindow] value (null when empty or suspended).
  FertilityWindow? get currentFertileWindow => currentFertileWindowResult.value;

  /// Authoritative qualitative [FertilityBand] result for any [CalendarDate].
  HealthResult<FertilityBand> fertilityBandForDate(
    CalendarDate date, {
    CalendarDate? asOf,
  }) => resolveCalendarDate(date, asOf: asOf).dayState.fertilityBand;

  /// Resolves authoritative SSOT [PregnancyStatus] (gestational age,
  /// completedWeeks, displayWeek, ACOG trimester, confirmed-vs-calculated EDD
  /// precedence, and postpartum day/week), backed by the date-aware cache.
  HealthResult<PregnancyStatus> resolvePregnancyStatus({CalendarDate? asOf}) {
    final targetDate = asOf ?? _reproductiveClock.today();
    return _statisticsCache.resolvePregnancyStatus(
      revision: _reproductiveDataRevision,
      asOf: targetDate,
      inputBuilder: () => ReproductiveInputAdapter.fromBloomState(this),
    );
  }

  /// Authoritative SSOT pregnancy/postpartum status result for today (or
  /// injected clock).
  HealthResult<PregnancyStatus> get currentPregnancyStatusResult =>
      resolvePregnancyStatus();

  /// Authoritative SSOT [PregnancyStatus] value for today (or injected clock).
  PregnancyStatus? get currentPregnancyStatus =>
      currentPregnancyStatusResult.value;

  /// Authoritative SSOT [GestationalAge] when actively pregnant (null otherwise).
  GestationalAge? get currentGestationalAge =>
      currentPregnancyStatus?.gestationalAge;

  /// Effective EDD from SSOT (clinician-confirmed EDD takes precedence over
  /// cycle-adjusted or standard Naegele's estimate).
  CalendarDate? get effectiveEstimatedDueDate =>
      currentPregnancyStatus?.estimatedDueDate?.value;

  /// Authoritative SSOT postpartum elapsed days when in postpartum recovery.
  int? get currentPostpartumDays => currentPregnancyStatus?.postpartumDays;

  /// Authoritative SSOT postpartum completed weeks when in postpartum recovery.
  int? get currentPostpartumWeeks => currentPregnancyStatus?.postpartumWeeks;

  void _onCycleControllerChanged() {
    if (!_suppressSubControllerNotifications) {
      _bumpReproductiveDataRevision();
    }
    _onSubControllerChanged();
  }

  void attachControllers({
    required YogaState yoga,
    required CycleState cycle,
    required PregnancyState pregnancy,
    required PartnerState partner,
    required JournalState journal,
    required AssessmentState assessment,
  }) {
    // Remove previous listeners first so re-attaching never leaks/duplicates them
    _cycleController?.removeListener(_onCycleControllerChanged);
    _partnerController?.removeListener(_onSubControllerChanged);

    _yogaController = yoga;
    _cycleController = cycle;
    _pregnancyController = pregnancy;
    _partnerController = partner;
    _journalController = journal;
    _assessmentController = assessment;

    // Immediately sync loaded/cached cycle state to the cycle controller
    _cycleController?.syncFromBloomState(
      cycles: _cachedCycles.isNotEmpty ? _cachedCycles : null,
      dailyLogs: _cachedDailyLogs.isNotEmpty ? _cachedDailyLogs : null,
      moodLogs: _cachedMoodLogs.isNotEmpty ? _cachedMoodLogs : null,
      cyLen: _cachedCyLen > 0 ? _cachedCyLen : null,
      pLen: _cachedPLen > 0 ? _cachedPLen : null,
      tryingToConceive: _cachedTryingToConceive,
    );

    // Named listener so BloomState consumers re-render reactively and can clean up on dispose
    _cycleController?.addListener(_onCycleControllerChanged);

    _partnerController?.syncFromBloomState(
      this,
      _partner,
      _isPartnerUser,
      _partnerNickname,
      _partnerQuizAnswers,
    );
    _partnerController?.addListener(_onSubControllerChanged);

    // Ensure JournalState and AssessmentState always hold a live back-reference
    // to BloomState immediately upon controller attachment (even for fresh users
    // with no cached bloom_v2 yet).
    _journalController?.syncFromBloomState(
      this,
      _journalController!.journal,
      _journalThemeId,
      _journalBgImage,
    );
    _assessmentController?.syncFromBloomState(this, _assessmentHistory);
  }

  String _name = "You";
  String? _cachedUserId;
  Future<void>? _inFlightUserDataFetch;
  StreamSubscription<AuthState>? _authStateSub;
  List<Bestie> _friends = [];
  List<SharedEvent> _events = [];
  List<Reminder> _reminders = [];
  List<SelfCareLog> _selfCareLogs = [];
  Map<String, List<String>> _sc = {};

  // Achievements (genuine user progress only; starts empty for new users)
  int _totalXp = 0;
  Set<String> _unlockedAchievements = <String>{};
  Map<String, int> _achievementProgress = <String, int>{};

  int get totalXp => _totalXp;
  Set<String> get unlockedAchievements => _unlockedAchievements;
  Map<String, int> get achievementProgress => _achievementProgress;

  void grantAchievementXp(int amount) {
    _totalXp += amount;
    _saveState();
    notifyListeners();
  }

  void updateAchievementProgress(String id, int current, int target) {
    if (_unlockedAchievements.contains(id)) return;
    _achievementProgress[id] = current;
    if (current >= target) {
      _unlockedAchievements.add(id);
    }
    _saveState();
    notifyListeners();
  }

  int _calM = DateTime.now().month - 1; // 0-indexed month
  double? _height;
  double? _weight;
  int _calY = DateTime.now().year;
  String _journalThemeId = 'coquette';
  String? _journalBgImage;
  String? _dob;
  String? _joinedDate;
  bool _notificationsEnabled = true;
  String? _avatarId;
  WellnessProfile _wellnessProfile = const WellnessProfile();

  WellnessProfile get wellnessProfile => _wellnessProfile;

  Future<void> saveWellnessTopicAnswer(
    String topicId,
    List<String> values,
  ) async {
    _wellnessProfile = _wellnessProfile.withTopicAnswer(topicId, values);
    _saveState();
    notifyListeners();
    try {
      final user = currentUser;
      if (user != null) {
        await Supabase.instance.client
            .from('profiles')
            .update({'wellness_profile': _wellnessProfile.toJson()})
            .eq('id', user.id);
      }
    } catch (e) {
      debugPrint('Error syncing wellness_profile to Supabase: $e');
    }
  }

  Future<void> skipWellnessTopic(String topicId) async {
    _wellnessProfile = _wellnessProfile.withTopicSkipped(topicId);
    _saveState();
    notifyListeners();
    try {
      final user = currentUser;
      if (user != null) {
        await Supabase.instance.client
            .from('profiles')
            .update({'wellness_profile': _wellnessProfile.toJson()})
            .eq('id', user.id);
      }
    } catch (e) {
      debugPrint('Error syncing skipped wellness topic to Supabase: $e');
    }
  }

  // Pregnancy features state
  List<PregnancySession> _pregnancySessions = [];
  List<PregnancyChapter> _pregnancyChapters = [];
  List<PregnancySymptom> _pregnancySymptoms = [];
  List<DoctorAppointment> _doctorAppointments = [];
  List<EducationalGuide> _educationalGuides = [];
  List<Article> _articles = [];
  List<YogaHistoryRecord> _yogaSessions = [];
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
  DateTime? _pregnancyStartDate;
  DateTime? _pregnancyConfirmationDate;
  DateTime? _estimatedDueDate;
  bool _isDueDateConfirmed = false;
  String? _pregnancyConfirmationMethod;
  List<PregnancyOutcome> _pregnancyOutcomes = [];

  bool _isPostpartum = false;
  DateTime? _postpartumStartDate;

  String? _squadGroupId;
  String? _squadGroupName;
  String? _squadInviteCode;
  List<Map<String, dynamic>> _squadMembers = [];

  // Authoritative account type (null until explicitly selected or restored from Supabase;
  // NEVER defaulted implicitly).
  AccountType? _accountType;
  bool _isAccountTypeLoading = false;
  String? _profileLoadError;

  /// Optional test seams for deterministic unit verification of cloud profile
  /// persistence, reinstall restoration, immutability, and error recovery.
  @visibleForTesting
  Future<Map<String, dynamic>?> Function(String userId)? profileFetchOverride;

  @visibleForTesting
  Future<void> Function(Map<String, dynamic> payload)? profileInsertOverride;

  @visibleForTesting
  String? testAuthenticatedUserId;

  @visibleForTesting
  String? testAuthenticatedUserEmail;

  // Partner mode
  PartnerConnection _partner = const PartnerConnection();
  RealtimeChannel? _partnerChannel;
  bool _isPartnerUser =
      false; // true when this account entered via partner code
  String _partnerNickname = 'Babe';
  Map<String, QuizAnswer> _partnerQuizAnswers = {};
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
  List<Cycle> get cycles => _cycleController?.cycles ?? _cachedCycles;
  Map<String, DailyLog> get dailyLogs =>
      _cycleController?.dailyLogs ?? _cachedDailyLogs;
  List<JournalEntry> get journal => _journalController?.journal ?? [];
  List<Bestie> get friends => _friends;
  List<SharedEvent> get events => _events;
  List<Reminder> get reminders => _reminders;
  List<MoodLog> get moods => _cycleController?.moodLogs ?? _cachedMoodLogs;
  List<FeedingLog> get feedingLogs => _pregnancyController?.feedingLogs ?? [];
  List<PregnancyWeekDetail> get weekDetails => _weekDetails;
  PregnancyWeekDetail? weekDetailFor(int week) => _weekDetailCache[week];
  List<DiaperLog> get diaperLogs => _pregnancyController?.diaperLogs ?? [];
  List<BabySleepLog> get babySleepLogs =>
      _pregnancyController?.babySleepLogs ?? [];
  List<SelfCareLog> get selfCareLogs => _selfCareLogs;
  List<String> get savedProductIds => _savedProductIds;
  int get xp => _xp;
  int get level => _level;
  int get gems => _gems;
  String? get squadGroupId => _squadGroupId;
  String? get squadGroupName => _squadGroupName;
  String? get squadInviteCode => _squadInviteCode;
  List<Map<String, dynamic>> get squadMembers => _squadMembers;
  String get journalThemeId =>
      _journalController?.journalThemeId ?? _journalThemeId;
  String? get journalBgImage => _journalController != null
      ? _journalController!.journalBgImage
      : _journalBgImage;
  String? get dob => _dob;
  String? get joinedDate => _joinedDate;

  int? get age {
    if (_dob == null) return null;
    try {
      final birthDate = DateTime.parse(_dob!);
      final today = DateTime.now();
      int currentAge = today.year - birthDate.year;
      if (today.month < birthDate.month ||
          (today.month == birthDate.month && today.day < birthDate.day)) {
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

  Map<String, List<AssessmentResult>> get assessmentHistory =>
      _assessmentController?.assessmentHistory ?? _assessmentHistory;
  String get avatarId =>
      (_avatarId != null && _avatarId!.isNotEmpty) ? _avatarId! : 'bloom_rose';
  Map<String, List<String>> get sc => _sc;

  /// Raw user-configured fallback cycle length preference.
  int get preferredCycleLength =>
      _cycleController?.preferredCycleLength ?? _cachedCyLen;

  /// Raw user-configured fallback period length preference.
  int get preferredPeriodLength =>
      _cycleController?.preferredPeriodLength ?? _cachedPLen;

  /// Compatibility getter delegating to the central SSOT [cycleStatistics].
  int get cyLen => cycleStatistics.effectiveCycleLength;

  /// Compatibility getter delegating to the central SSOT [cycleStatistics].
  int get pLen => cycleStatistics.effectivePeriodLength;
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

  List<YogaHistoryRecord> get yogaSessions => _yogaSessions;
  List<YogaCategory> get yogaCategories =>
      _yogaController?.yogaCategories ?? [];
  List<YogaDailyPlan> get yogaDailyPlans =>
      _yogaController?.yogaDailyPlans ?? [];
  List<YogaWeeklyChallenge> get yogaWeeklyChallenges =>
      _yogaController?.yogaWeeklyChallenges ?? [];
  List<PregnancyYogaWeek> get pregnancyYogaWeeks =>
      _yogaController?.pregnancyYogaWeeks ?? [];
  List<Exercise> get exercises => _yogaController?.exercises ?? [];
  List<YogaHistoryRecord> get yogaHistory => _yogaController?.yogaHistory ?? [];
  List<YogaSavedSession> get yogaSavedSessions =>
      _yogaController?.yogaSavedSessions ?? [];
  UserSubscription? get activeSubscription =>
      (_activeSubscription != null && !_activeSubscription!.isExpired)
      ? _activeSubscription
      : null;
  BloomPlanTier get currentTier =>
      activeSubscription?.tier ?? BloomPlanTier.free;
  bool get isPremium => currentTier == BloomPlanTier.premium;
  bool get hasCyclePlan => currentTier == BloomPlanTier.cycle || isPremium;
  bool get hasPregnancyPlan =>
      currentTier == BloomPlanTier.pregnancy || isPremium;
  bool get hasPostpartumPlan =>
      currentTier == BloomPlanTier.postpartum || isPremium;

  // Partner getters
  PartnerConnection get partner => _partnerController?.partner ?? _partner;
  PartnerStatus get partnerStatus {
    final p = _partnerController?.partner ?? _partner;
    if (p.status == PartnerStatus.waitingForPartner && p.isCodeExpired) {
      return PartnerStatus.notConnected;
    }
    return _partnerController?.partnerStatus ?? p.status;
  }

  bool get hasPartner =>
      _partnerController?.hasPartner ??
      (_partner.status == PartnerStatus.connected);
  AccountType? get accountType => _accountType;
  bool get hasAssignedAccountType => _accountType != null;
  bool get isAccountTypeLoading => _isAccountTypeLoading;
  String? get profileLoadError => _profileLoadError;

  bool get isPartnerUser =>
      _accountType == AccountType.partner ||
      (_partnerController?.isPartnerUser ?? _isPartnerUser);
  String get partnerNickname =>
      _partnerController?.partnerNickname ??
      (_partner.partnerName?.isNotEmpty == true
          ? _partner.partnerName!
          : _partnerNickname);
  QuizQuestion get currentDailyQuiz => dailyQuizForDate(DateTime.now());
  QuizAnswer? getQuizAnswer(String quizId) =>
      _partnerController?.getQuizAnswer(quizId) ?? _partnerQuizAnswers[quizId];
  List<SentPartnerGift> get sentPartnerGifts =>
      _partnerController?.sentPartnerGifts ??
      List.unmodifiable(_sentPartnerGifts);

  void addSentPartnerGift(SentPartnerGift gift) {
    _sentPartnerGifts.insert(0, gift);
    _saveState();
    notifyListeners();
  }

  void setPartnerUser(bool isPartner) {
    _isPartnerUser = isPartner;
    if (isPartner && _accountType == null) {
      _accountType = AccountType.partner;
    }
    _saveState();
    notifyListeners();
  }

  /// Explicitly assigns and permanently persists [selected] (`'individual'` or
  /// `'partner'`) against the authenticated Supabase user ID (`auth.users.id`).
  ///
  /// Rules enforced:
  /// - Never assigns a default role implicitly.
  /// - Checks existing cloud profile first: if a role is already assigned,
  ///   returns idempotent success for the same role or rejects a different role.
  /// - Creates the profile with the explicit `account_type` when no profile exists.
  /// - Only updates local state after confirmed persistence; on failure returns
  ///   an error so the user can retry safely.
  Future<AccountTypeAssignmentResult> assignAccountType(
    AccountType selected, {
    String? displayName,
  }) async {
    final user = currentUser;
    final effectiveUserId = user?.id ?? testAuthenticatedUserId;
    final effectiveEmail = user?.email ?? testAuthenticatedUserEmail ?? '';
    final effectiveName = (displayName != null && displayName.trim().isNotEmpty)
        ? displayName.trim()
        : (_name.trim().isNotEmpty && _name != 'You'
              ? _name.trim()
              : (user?.userMetadata?['full_name']?.toString().trim() ??
                    user?.userMetadata?['name']?.toString().trim() ??
                    'You'));

    // Guest/offline mode (no authenticated Supabase session and no test user)
    if (effectiveUserId == null) {
      if (_accountType != null && _accountType != selected) {
        return AccountTypeAssignmentResult.immutableConflict(_accountType!);
      }
      _accountType = selected;
      _isPartnerUser = selected == AccountType.partner;
      if (displayName != null && displayName.trim().isNotEmpty) {
        _name = displayName.trim();
      }
      _partnerController?.syncFromBloomState(
        this,
        _partner,
        _isPartnerUser,
        _partnerNickname,
        _partnerQuizAnswers,
      );
      await _saveState();
      notifyListeners();
      return AccountTypeAssignmentResult.success(selected);
    }

    try {
      // 1. Check whether an authoritative profile already exists for this user ID
      Map<String, dynamic>? existingProfile;
      if (profileFetchOverride != null) {
        existingProfile = await profileFetchOverride!(effectiveUserId);
      } else {
        final res = await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', effectiveUserId)
            .maybeSingle();
        existingProfile = res != null ? Map<String, dynamic>.from(res) : null;
      }

      final existingType = AccountType.fromString(
        existingProfile?['account_type']?.toString(),
      );

      if (existingType != null) {
        // Authoritative role already exists on the server:
        // restore it and NEVER allow changing it to a different role.
        _accountType = existingType;
        _isPartnerUser = existingType == AccountType.partner;
        _profileLoadError = null;
        if (existingProfile?['has_completed_onboarding'] == true) {
          _hasCompletedOnboarding = true;
          _hasCompletedOnboardingDevice = true;
        }
        _partnerController?.syncFromBloomState(
          this,
          _partner,
          _isPartnerUser,
          _partnerNickname,
          _partnerQuizAnswers,
        );
        await _saveState();
        notifyListeners();

        if (existingType == selected) {
          return AccountTypeAssignmentResult.success(existingType);
        }
        return AccountTypeAssignmentResult.immutableConflict(existingType);
      }

      // 2. No profile exists yet (or pre-existing row has no role): persist
      //    explicitly selected account_type and verify success.
      final now = DateTime.now();
      final authCreated = user != null
          ? DateTime.tryParse(user.createdAt)
          : null;
      final initialJoined = _joinedDate ?? _formatDate(authCreated ?? now);
      final initialCyclePhase = selected == AccountType.partner
          ? 'Partner'
          : (cycInfo().phase.isNotEmpty ? cycInfo().phase : 'Follicular');
      final corePayload = <String, dynamic>{
        'id': effectiveUserId,
        'account_type': selected.value,
        'name': effectiveName,
        'email': effectiveEmail,
        'cy_len': preferredCycleLength,
        'p_len': preferredPeriodLength,
        'cycle_phase': initialCyclePhase,
        'journal_count': 0,
        'reminders_completed': '0/0',
        'joined_date': initialJoined,
        'is_pregnant': false,
        'is_postpartum': false,
        'trying_to_conceive': false,
        'stress_level': _stressLevel,
        'xp': _xp,
        'level': _level,
        'total_xp': _totalXp,
        'gems': _gems,
        'unlocked_achievements': _unlockedAchievements.toList(),
        'achievement_progress': _achievementProgress,
        'journal_theme_id': journalThemeId,
        'notifications_enabled': _notificationsEnabled,
        'updated_at': now.toIso8601String(),
      };
      final payload = <String, dynamic>{
        ...corePayload,
        'has_completed_onboarding': false,
      };

      if (profileInsertOverride != null) {
        await profileInsertOverride!(payload);
      } else {
        try {
          await Supabase.instance.client.from('profiles').upsert(payload);
        } on PostgrestException catch (pgErr) {
          // If an optional column (e.g. has_completed_onboarding) is absent
          // in the live schema, retry with the complete core master-schema payload.
          final isMissingColumn =
              pgErr.code == 'PGRST204' || pgErr.code == '42703';
          if (!isMissingColumn) rethrow;
          await Supabase.instance.client.from('profiles').upsert(corePayload);
        }
      }

      // 3. Persistence verified: update local state and cache.
      _cachedUserId = effectiveUserId;
      _accountType = selected;
      _isPartnerUser = selected == AccountType.partner;
      _joinedDate = initialJoined;
      _profileLoadError = null;
      if (effectiveName.isNotEmpty) {
        _name = effectiveName;
      }
      _partnerController?.syncFromBloomState(
        this,
        _partner,
        _isPartnerUser,
        _partnerNickname,
        _partnerQuizAnswers,
      );
      await _saveState();
      notifyListeners();
      return AccountTypeAssignmentResult.success(selected);
    } on PostgrestException catch (e) {
      debugPrint(
        'assignAccountType PostgrestException (${e.code}): ${e.message}',
      );
      if (e.code == '23514' && e.message.contains('immutable')) {
        return const AccountTypeAssignmentResult.failure(
          'Your account type is already permanently set and cannot be changed.',
        );
      }
      return AccountTypeAssignmentResult.failure(
        'Could not save your account type (${e.code ?? "db_error"}: ${e.message}).',
      );
    } catch (e) {
      debugPrint('assignAccountType failed: $e');
      return const AccountTypeAssignmentResult.failure(
        'Could not save your account type. Please check your connection and try again.',
      );
    }
  }

  /// Explicitly reloads the authenticated user's profile and partner status
  /// from Supabase (used on sign-in, reinstall, and error recovery).
  Future<void> refreshAccountProfile() async {
    final userId = currentUser?.id ?? testAuthenticatedUserId;
    if (userId == null) return;
    _isAccountTypeLoading = true;
    _profileLoadError = null;
    notifyListeners();
    try {
      await _fetchEssentialStartupProfile(userId);
      if (currentUser != null) {
        await fetchUserDataFromSupabase();
      }
    } finally {
      _isAccountTypeLoading = false;
      notifyListeners();
    }
  }

  void setPartner(PartnerConnection connection) {
    _partner = connection;
    _saveState();
    notifyListeners();
  }

  /// Persists a custom partner nickname in partner-specific local state
  /// without ever touching the authenticated user's own profile name.
  void setPartnerNickname(
    String nickname, {
    PartnerConnection? updatedConnection,
  }) {
    _partnerNickname = nickname;
    if (updatedConnection != null) {
      _partner = updatedConnection;
    } else {
      _partner = _partner.copyWith(partnerName: nickname);
    }
    _saveState();
    notifyListeners();
  }

  /// Keeps BloomState's cached assessment history synchronized with
  /// [AssessmentState] and persists the authoritative map locally.
  Future<void> updateAssessmentHistoryFromController(
    Map<String, List<AssessmentResult>> history,
  ) async {
    _assessmentHistory = history.map(
      (k, v) => MapEntry(k, List<AssessmentResult>.from(v)),
    );
    await _saveState();
    notifyListeners();
  }

  /// Keeps BloomState's journal theme fields synchronized with [JournalState],
  /// persists locally, and pushes the latest theme to Supabase profiles.
  void updateJournalThemeFromController(String themeId, String? bgImage) {
    _journalThemeId = themeId;
    _journalBgImage = bgImage;
    _saveState();
    syncProfileToSupabase();
    notifyListeners();
  }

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
  bool get tryingToConceive =>
      _cycleController?.tryingToConceive ?? _cachedTryingToConceive;
  DateTime? get pregnancyStartDate => _pregnancyStartDate;
  DateTime? get pregnancyConfirmationDate => _pregnancyConfirmationDate;
  DateTime? get estimatedDueDate => _estimatedDueDate;
  bool get isDueDateConfirmed => _isDueDateConfirmed;
  String? get pregnancyConfirmationMethod => _pregnancyConfirmationMethod;
  List<PregnancyOutcome> get pregnancyOutcomes => _pregnancyOutcomes;

  void setTryingToConceive(bool val) {
    _cachedTryingToConceive = val;
    _suppressSubControllerNotifications = true;
    try {
      _cycleController?.setTryingToConceive(val);
    } finally {
      _suppressSubControllerNotifications = false;
    }
    _bumpReproductiveDataRevision();
    notifyListeners();
    _saveState();
    syncProfileToSupabase();
  }

  /// Compatibility wrapper delegating to the central SSOT
  /// [PeriodPredictionCalculator]. Returns `null` when cycle history is empty
  /// or predictions are suspended during pregnancy/postpartum.
  DateTime? getNextPredictedPeriodDate({DateTime? referenceDate}) {
    final asOf = referenceDate != null
        ? CalendarDate.fromDateTime(referenceDate)
        : null;
    final pred = resolveReproductiveDay(asOf: asOf).periodPrediction.value;
    if (pred == null) return null;
    final d = pred.predictedStartDate;
    return DateTime(d.year, d.month, d.day);
  }

  /// Compatibility wrapper delegating to the central SSOT
  /// [OvulationCalculator]. Returns `null` when cycle history is empty or
  /// ovulation estimation is suspended during pregnancy/postpartum.
  DateTime? getNextOvulationDate({DateTime? referenceDate}) {
    final asOf = referenceDate != null
        ? CalendarDate.fromDateTime(referenceDate)
        : null;
    final ov = resolveOvulationAndFertility(asOf: asOf).ovulation.value;
    if (ov == null) return null;
    final d = ov.estimatedOvulationDate;
    return DateTime(d.year, d.month, d.day);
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
          'file_url': report.resolvedStoragePath ?? report.fileUrl,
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
    String? storagePathToRemove;
    for (final r in _labReports) {
      if (r.id == reportId) {
        storagePathToRemove = r.resolvedStoragePath;
        break;
      }
    }
    _labReports.removeWhere((r) => r.id == reportId);
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        if (storagePathToRemove != null && storagePathToRemove.isNotEmpty) {
          Supabase.instance.client.storage
              .from('lab-report-pdf')
              .remove([storagePathToRemove])
              .catchError((e) {
                debugPrint('Error deleting lab report PDF from storage: $e');
                return <FileObject>[];
              });
        }
        Supabase.instance.client
            .from('lab_report')
            .delete()
            .eq('id', reportId)
            .eq('user_id', user.id)
            .catchError((e) {
              debugPrint("Error deleting lab report from Supabase: $e");
            });
      } catch (e) {
        debugPrint("Error deleting lab report: $e");
      }
    }
  }

  String? _productsLoadError;
  String? get productsLoadError => _productsLoadError;

  // Supabase dynamic catalog getters (never inject fabricated products)
  List<CuratedProduct> get productsDb => List.unmodifiable(_productsDb);
  List<JournalTheme> get themesDb =>
      _themesDb.isEmpty ? JOURNAL_THEMES : _themesDb;

  @visibleForTesting
  void setProductsForTesting(List<CuratedProduct> products, {String? error}) {
    _productsDb = List<CuratedProduct>.from(products);
    _productsLoadError = error;
    notifyListeners();
  }

  Map<String, List<String>> _emptyCareHabitsMap() => {
    for (final habit in CARE_HABITS) habit.id: <String>[],
  };

  User? get currentUser {
    try {
      return Supabase.instance.client.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  void _initDefaults() {
    _name = "You";
    _cycleController?.syncFromBloomState(
      cycles: [],
      dailyLogs: {},
      moodLogs: [],
    );
    _journalController?.syncFromBloomState(this, [], 'coquette', null);
    _friends = [];
    _events = [];
    _reminders = [];
    _sc = _emptyCareHabitsMap();
  }

  // Load from Shared Preferences
  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();

    // Initialize HydrationState
    _hydrationState?.removeListener(_onSubControllerChanged);
    _hydrationState?.dispose();
    _hydrationState = HydrationState(HydrationRepository(prefs));
    _hydrationState!.addListener(_onSubControllerChanged);

    try {
      _hasCompletedOnboardingDevice =
          prefs.getBool("onboarding_completed_device") ?? false;
      final rawStored = prefs.getString("bloom_v2");
      final raw = rawStored != null
          ? await LocalEncryptionService.decrypt(
              rawStored,
              prefs,
            )
          : null;
      if (raw != null) {
        final decoded = json.decode(raw) as Map<String, dynamic>;

        int? parsedCyLen;
        int? parsedPLen;
        List<Cycle>? parsedCycles;
        Map<String, DailyLog>? parsedDailyLogs;

        if (decoded.containsKey('userId'))
          _cachedUserId = decoded['userId'] as String?;
        if (decoded.containsKey('name')) _name = decoded['name'];
        if (decoded.containsKey('preferredCycleLength')) {
          parsedCyLen = (decoded['preferredCycleLength'] as num?)?.toInt();
        } else if (decoded.containsKey('cyLen')) {
          parsedCyLen = (decoded['cyLen'] as num?)?.toInt();
        }
        if (decoded.containsKey('preferredPeriodLength')) {
          parsedPLen = (decoded['preferredPeriodLength'] as num?)?.toInt();
        } else if (decoded.containsKey('pLen')) {
          parsedPLen = (decoded['pLen'] as num?)?.toInt();
        }
        if (decoded['pendingDeletedCycleIds'] is List) {
          _pendingDeletedCycleIds
            ..clear()
            ..addAll(
              (decoded['pendingDeletedCycleIds'] as List).map(
                (e) => e.toString(),
              ),
            );
        }
        if (decoded['pendingDeletedReminderIds'] is List) {
          _pendingDeletedReminderIds
            ..clear()
            ..addAll(
              (decoded['pendingDeletedReminderIds'] as List).map(
                (e) => e.toString(),
              ),
            );
        }
        if (decoded['pendingUpsertReminderIds'] is List) {
          _pendingUpsertReminderIds
            ..clear()
            ..addAll(
              (decoded['pendingUpsertReminderIds'] as List).map(
                (e) => e.toString(),
              ),
            );
        }
        if (decoded['pendingDeletedSelfCareIds'] is List) {
          _pendingDeletedSelfCareIds
            ..clear()
            ..addAll(
              (decoded['pendingDeletedSelfCareIds'] as List).map(
                (e) => e.toString(),
              ),
            );
        }
        if (decoded['pendingUpsertSelfCareIds'] is List) {
          _pendingUpsertSelfCareIds
            ..clear()
            ..addAll(
              (decoded['pendingUpsertSelfCareIds'] as List).map(
                (e) => e.toString(),
              ),
            );
        }
        if (decoded['localProfileUpdatedAt'] is String) {
          _localProfileUpdatedAt = decoded['localProfileUpdatedAt'] as String;
        }
        if (decoded.containsKey('calM')) _calM = decoded['calM'];
        if (decoded.containsKey('calY')) _calY = decoded['calY'];

        if (decoded.containsKey('cycles')) {
          parsedCycles = (decoded['cycles'] as List)
              .map((p) => Cycle.fromJson(p))
              .toList();
        }
        if (decoded.containsKey('dailyLogs')) {
          final dlMap = decoded['dailyLogs'] as Map<String, dynamic>;
          parsedDailyLogs = dlMap.map(
            (key, value) => MapEntry(key, DailyLog.fromJson(value)),
          );
        } else if (decoded.containsKey('periods')) {
          // Migration from periods to cycles and dailyLogs
          final legacyPeriods = (decoded['periods'] as List)
              .map((p) => p as Map<String, dynamic>)
              .toList();
          parsedCycles = [];
          parsedDailyLogs = {};
          for (var lp in legacyPeriods) {
            final c = Cycle(
              id: lp['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
              startDate: lp['start_date'] ?? lp['date'],
              endDate: lp['end_date'],
              createdAt: DateTime.now().toIso8601String(),
            );
            parsedCycles.add(c);
            final d = DailyLog(
              date: c.startDate,
              cycleId: c.id,
              isPeriodDay: true,
              periodDayNumber: 1,
              flow: lp['flow_level'] ?? lp['flow'],
              painLevel: lp['pain_level'],
              symptoms: List<String>.from(lp['symptoms'] ?? []),
              notes: lp['notes'] != null && lp['notes'].isNotEmpty
                  ? [
                      NoteEntry(
                        text: lp['notes'],
                        timestamp: DateTime.now().toIso8601String(),
                      ),
                    ]
                  : [],
              createdAt: DateTime.now().toIso8601String(),
              updatedAt: DateTime.now().toIso8601String(),
            );
            parsedDailyLogs[c.startDate] = d;
          }
        }

        List<JournalEntry>? parsedJournal;
        if (decoded.containsKey('journal')) {
          parsedJournal = (decoded['journal'] as List)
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
          _feedingLogs = (decoded['feedingLogs'] as List)
              .map((e) => FeedingLog.fromJson(e))
              .toList();
        }
        if (decoded.containsKey('diaperLogs')) {
          _diaperLogs = (decoded['diaperLogs'] as List)
              .map((e) => DiaperLog.fromJson(e))
              .toList();
        }
        if (decoded.containsKey('babySleepLogs')) {
          _babySleepLogs = (decoded['babySleepLogs'] as List)
              .map((e) => BabySleepLog.fromJson(e))
              .toList();
        }

        if (decoded.containsKey('reminders')) {
          _reminders = (decoded['reminders'] as List)
              .map((r) => Reminder.fromJson(r))
              .toList();
        } else {
          _reminders = [];
        }
        List<MoodLog>? parsedMoods;
        if (decoded.containsKey('moods')) {
          parsedMoods = (decoded['moods'] as List)
              .map((m) => MoodLog.fromJson(m))
              .toList();
        }
        if (decoded.containsKey('selfCareLogs')) {
          _selfCareLogs = (decoded['selfCareLogs'] as List)
              .map((s) => SelfCareLog.fromJson(s))
              .toList();
        }
        if (decoded.containsKey('xp')) _xp = decoded['xp'];
        if (decoded['totalXp'] is num) {
          _totalXp = (decoded['totalXp'] as num).toInt();
        }
        if (decoded['unlockedAchievements'] is List) {
          _unlockedAchievements = Set<String>.from(
            (decoded['unlockedAchievements'] as List).map((e) => e.toString()),
          );
        }
        if (decoded['achievementProgress'] is Map) {
          _achievementProgress = (decoded['achievementProgress'] as Map).map(
            (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
          );
        }
        if (decoded.containsKey('level')) _level = decoded['level'];
        if (decoded.containsKey('gems')) _gems = decoded['gems'];
        if (decoded.containsKey('stressLevel'))
          _stressLevel = decoded['stressLevel'];
        if (decoded.containsKey('sc')) {
          final scMap = decoded['sc'] as Map<String, dynamic>;
          scMap.forEach((key, value) {
            if (value is bool) {
              _sc[key] = value
                  ? [DateTime.now().toIso8601String().split('T')[0]]
                  : [];
            } else if (value is List) {
              _sc[key] = List<String>.from(value);
            }
          });
        }
        if (decoded.containsKey('journalThemeId'))
          _journalThemeId = decoded['journalThemeId'];
        if (decoded.containsKey('journalBgImage'))
          _journalBgImage = decoded['journalBgImage'];
        if (decoded.containsKey('dob')) _dob = decoded['dob'];
        if (decoded['height'] is num) {
          _height = (decoded['height'] as num).toDouble();
        }
        if (decoded['weight'] is num) {
          _weight = (decoded['weight'] as num).toDouble();
        }
        if (decoded.containsKey('notificationsEnabled'))
          _notificationsEnabled = decoded['notificationsEnabled'];
        if (decoded.containsKey('hasCompletedOnboarding'))
          _hasCompletedOnboarding = decoded['hasCompletedOnboarding'];
        if (decoded.containsKey('isPregnant'))
          _isPregnant = decoded['isPregnant'];
        bool? parsedTryingToConceive;
        if (decoded.containsKey('tryingToConceive'))
          parsedTryingToConceive = decoded['tryingToConceive'];
        if (decoded.containsKey('pregnancyStartDate') &&
            decoded['pregnancyStartDate'] != null) {
          _pregnancyStartDate = DateTime.tryParse(
            decoded['pregnancyStartDate'],
          );
        }
        if (decoded.containsKey('pregnancyConfirmationDate') &&
            decoded['pregnancyConfirmationDate'] != null) {
          _pregnancyConfirmationDate = DateTime.tryParse(
            decoded['pregnancyConfirmationDate'],
          );
        }
        if (decoded.containsKey('estimatedDueDate') &&
            decoded['estimatedDueDate'] != null) {
          _estimatedDueDate = DateTime.tryParse(decoded['estimatedDueDate']);
        }
        if (decoded.containsKey('isDueDateConfirmed') &&
            decoded['isDueDateConfirmed'] is bool) {
          _isDueDateConfirmed = decoded['isDueDateConfirmed'] as bool;
        }
        if (decoded.containsKey('pregnancyConfirmationMethod')) {
          _pregnancyConfirmationMethod = decoded['pregnancyConfirmationMethod'];
        }
        if (decoded.containsKey('pregnancyOutcomes')) {
          _pregnancyOutcomes = (decoded['pregnancyOutcomes'] as List)
              .map((e) => PregnancyOutcome.fromJson(e))
              .toList();
        }

        if (decoded.containsKey('lastPhaseIntroShown') &&
            decoded['lastPhaseIntroShown'] != null) {
          _lastPhaseIntroShown = DateTime.tryParse(
            decoded['lastPhaseIntroShown'],
          );
        }

        if (decoded.containsKey('isPostpartum'))
          _isPostpartum = decoded['isPostpartum'];
        if (decoded.containsKey('postpartumStartDate') &&
            decoded['postpartumStartDate'] != null) {
          _postpartumStartDate = DateTime.tryParse(
            decoded['postpartumStartDate'],
          );
        }
        if (decoded.containsKey('savedProductIds')) {
          _savedProductIds = List<String>.from(decoded['savedProductIds']);
        }
        if (decoded.containsKey('activeSubscription') &&
            decoded['activeSubscription'] != null) {
          _activeSubscription = UserSubscription.fromJson(
            Map<String, dynamic>.from(decoded['activeSubscription'] as Map),
          );
        }
        if (decoded.containsKey('partner') && decoded['partner'] != null) {
          _partner = PartnerConnection.fromJson(
            Map<String, dynamic>.from(decoded['partner'] as Map),
          );
        }
        if (decoded['partnerNickname'] is String &&
            (decoded['partnerNickname'] as String).trim().isNotEmpty) {
          _partnerNickname = (decoded['partnerNickname'] as String).trim();
        }
        if (decoded['joinedDate'] is String &&
            (decoded['joinedDate'] as String).trim().isNotEmpty) {
          _joinedDate = (decoded['joinedDate'] as String).trim();
        }
        if (decoded.containsKey('accountType')) {
          _accountType = AccountType.fromString(
            decoded['accountType']?.toString(),
          );
        }
        if (decoded.containsKey('isPartnerUser')) {
          _isPartnerUser = decoded['isPartnerUser'] ?? false;
          if (_isPartnerUser && _accountType == null) {
            _accountType = AccountType.partner;
          }
        }
        if (decoded['avatarId'] is String &&
            (decoded['avatarId'] as String).isNotEmpty) {
          _avatarId = decoded['avatarId'] as String;
        }
        if (decoded['wellnessProfile'] is Map) {
          _wellnessProfile = WellnessProfile.fromJson(
            Map<String, dynamic>.from(decoded['wellnessProfile'] as Map),
          );
        }
        if (decoded['assessmentHistory'] is Map) {
          try {
            final raw = Map<String, dynamic>.from(
              decoded['assessmentHistory'] as Map,
            );
            _assessmentHistory = raw.map((k, v) {
              final list = (v as List)
                  .map(
                    (r) => AssessmentResult.fromJson(
                      Map<String, dynamic>.from(r as Map),
                    ),
                  )
                  .toList();
              return MapEntry(k, list);
            });
          } catch (e) {
            debugPrint('Error decoding bloom_v2 assessmentHistory: $e');
          }
        }

        if (parsedCycles != null && parsedCycles.isNotEmpty)
          _cachedCycles = parsedCycles;
        if (parsedDailyLogs != null && parsedDailyLogs.isNotEmpty)
          _cachedDailyLogs = parsedDailyLogs;
        if (parsedMoods != null && parsedMoods.isNotEmpty)
          _cachedMoodLogs = parsedMoods;
        if (parsedCyLen != null) _cachedCyLen = parsedCyLen;
        if (parsedPLen != null) _cachedPLen = parsedPLen;
        if (parsedTryingToConceive != null)
          _cachedTryingToConceive = parsedTryingToConceive;

        _cycleController?.syncFromBloomState(
          cycles: _cachedCycles,
          dailyLogs: _cachedDailyLogs,
          moodLogs: _cachedMoodLogs,
          cyLen: _cachedCyLen,
          pLen: _cachedPLen,
          tryingToConceive: _cachedTryingToConceive,
        );
        _bumpReproductiveDataRevision();
        _journalController?.syncFromBloomState(
          this,
          parsedJournal ?? [],
          _journalThemeId,
          _journalBgImage,
        );
        _partnerController?.syncFromBloomState(
          this,
          _partner,
          _isPartnerUser,
          _partnerNickname,
          _partnerQuizAnswers,
        );
        _pregnancyController?.syncFromBloomState(
          isPregnant: _isPregnant,
          pregnancyStartDate: _pregnancyStartDate,
          estimatedDueDate: _estimatedDueDate,
          isDueDateConfirmed: _isDueDateConfirmed,
          pregnancyConfirmationDate: _pregnancyConfirmationDate,
          pregnancyConfirmationMethod: _pregnancyConfirmationMethod,
          isPostpartum: _isPostpartum,
          postpartumStartDate: _postpartumStartDate,
          pregnancySymptoms: _pregnancySymptoms,
          feedingLogs: _feedingLogs,
          diaperLogs: _diaperLogs,
          babySleepLogs: _babySleepLogs,
          pregnancyOutcomes: _pregnancyOutcomes,
        );
      }
    } catch (e) {
      // Failed to load, fall back to defaults
    } finally {
      try {
        if (_assessmentHistory.isEmpty &&
            prefs.containsKey('assessmentHistory')) {
          final rawStr = prefs.getString('assessmentHistory');
          if (rawStr != null && rawStr.isNotEmpty) {
            final Map<String, dynamic> raw = jsonDecode(rawStr);
            _assessmentHistory = raw.map((k, v) {
              final list = (v as List)
                  .map(
                    (r) => AssessmentResult.fromJson(
                      Map<String, dynamic>.from(r as Map),
                    ),
                  )
                  .toList();
              return MapEntry(k, list);
            });
          }
        }
      } catch (e) {
        debugPrint('Error decoding cached assessmentHistory: $e');
      }
      _assessmentController?.syncFromBloomState(this, _assessmentHistory);

      try {
        if (prefs.containsKey('labReports')) {
          final rawStr = prefs.getString('labReports');
          if (rawStr != null && rawStr.isNotEmpty) {
            _labReports = (jsonDecode(rawStr) as List)
                .map(
                  (r) =>
                      LabReport.fromJson(Map<String, dynamic>.from(r as Map)),
                )
                .toList();
          }
        }
      } catch (e) {
        debugPrint('Error decoding cached labReports: $e');
        _labReports = [];
      }

      // Critical path only: if authenticated and local cache does not yet confirm
      // account type / onboarding for this user (e.g. fresh install or reinstall),
      // await the lightweight authoritative profile & pairing check so routing
      // never falls back to local defaults or shows role selection to returning users.
      final user = currentUser;
      final needsBootstrapProfile =
          user != null &&
          (_accountType == null ||
              !_hasCompletedOnboarding ||
              (_cachedUserId != null && _cachedUserId != user.id));
      if (needsBootstrapProfile) {
        await _fetchEssentialStartupProfile(user.id);
      }

      _initialized = true;
      _updateHydrationContext();
      notifyListeners();

      // Schedule all non-essential network & catalog loads in the background
      // AFTER the first meaningful screen has unblocked.
      _scheduleBackgroundStartupSync(user?.id);
    }
  }

  /// Lightweight startup bootstrap (profiles + period_logs + active partner
  /// pairing presence) so authenticated fresh installs, reinstalls, and logins
  /// route accurately using authoritative Supabase state.
  Future<void> _fetchEssentialStartupProfile(String userId) async {
    try {
      isolateCacheForUser(userId);
      final sessionGen = _accountSessionGeneration;

      if (profileFetchOverride != null) {
        final profileRes = await profileFetchOverride!(userId);
        applyStartupProfileSnapshot(
          userId: userId,
          expectedGeneration: sessionGen,
          profileRes: profileRes,
          periodRes: const [],
        );
        return;
      }

      final results = await Future.wait<dynamic>([
        Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', userId)
            .maybeSingle(),
        Supabase.instance.client
            .from('period_logs')
            .select(
              'id, start_date, end_date, period_length, cycle_length, created_at',
            )
            .eq('user_id', userId)
            .order('start_date', ascending: false)
            .limit(12),
        Supabase.instance.client
            .from('partner_pairings')
            .select('id, pairing_code, status, creator_id, receiver_id')
            .eq('status', 'connected')
            .or('creator_id.eq.$userId,receiver_id.eq.$userId')
            .limit(1)
            .maybeSingle()
            .catchError((_) => null),
      ]).timeout(const Duration(seconds: 5));

      final profileRes = results[0] as Map<String, dynamic>?;
      final periodRes = (results[1] as List<dynamic>)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      final activePairingRes = results[2] is Map
          ? Map<String, dynamic>.from(results[2] as Map)
          : null;

      applyStartupProfileSnapshot(
        userId: userId,
        expectedGeneration: sessionGen,
        profileRes: profileRes,
        periodRes: periodRes,
        activePairingRes: activePairingRes,
      );
    } catch (e) {
      debugPrint('[Startup] Essential profile bootstrap failed: $e');
      if (_accountType == null) {
        _profileLoadError =
            'Unable to load your account profile. Please check your connection and retry.';
      }
    }
  }

  /// Applies a fetched startup profile + recent cycles snapshot if and only if
  /// the session generation and active user ID still match (preventing stale
  /// async responses from overwriting a newly authenticated account).
  @visibleForTesting
  bool applyStartupProfileSnapshot({
    required String userId,
    required int expectedGeneration,
    Map<String, dynamic>? profileRes,
    List<Map<String, dynamic>>? periodRes,
    Map<String, dynamic>? activePairingRes,
  }) {
    if (_accountSessionGeneration != expectedGeneration ||
        _cachedUserId != userId) {
      return false;
    }

    _profileLoadError = null;

    if (profileRes != null) {
      final restoredType = AccountType.fromString(
        profileRes['account_type']?.toString(),
      );
      if (restoredType != null) {
        _accountType = restoredType;
        _isPartnerUser = restoredType == AccountType.partner;
      }
      if (profileRes['joined_date'] != null &&
          profileRes['joined_date'].toString().trim().isNotEmpty) {
        _joinedDate = profileRes['joined_date'].toString().trim();
      }
      if (profileRes['name'] != null &&
          (profileRes['name'] as String).isNotEmpty) {
        _name = profileRes['name'];
      }
      if (profileRes['dob'] != null) _dob = profileRes['dob'].toString();
      if (profileRes['height'] != null) {
        _height = (profileRes['height'] as num).toDouble();
      }
      if (profileRes['weight'] != null) {
        _weight = (profileRes['weight'] as num).toDouble();
      }

      final cloudUpdatedAt = profileRes['updated_at']?.toString();
      final applyCloudRepro = shouldApplyCloudProfile(
        localUpdatedAt: _localProfileUpdatedAt,
        cloudUpdatedAt: cloudUpdatedAt,
      );
      if (applyCloudRepro) {
        _suppressSubControllerNotifications = true;
        try {
          if (profileRes['p_len'] != null) {
            _cachedPLen = (profileRes['p_len'] as num).toInt();
            _cycleController?.updatePeriodLength(_cachedPLen);
          }
          if (profileRes['cy_len'] != null) {
            _cachedCyLen = (profileRes['cy_len'] as num).toInt();
            _cycleController?.updateCyclePreferences(
              _cachedPLen,
              cycleLength: _cachedCyLen,
            );
          }
          if (profileRes['is_pregnant'] != null) {
            _isPregnant = profileRes['is_pregnant'] as bool;
          }
          if (profileRes['pregnancy_start_date'] != null) {
            _pregnancyStartDate = DateTime.tryParse(
              profileRes['pregnancy_start_date'].toString(),
            );
          }
          if (profileRes['is_postpartum'] != null) {
            _isPostpartum = profileRes['is_postpartum'] as bool;
          }
          if (profileRes['postpartum_start_date'] != null) {
            _postpartumStartDate = DateTime.tryParse(
              profileRes['postpartum_start_date'].toString(),
            );
          }
          if (profileRes['trying_to_conceive'] != null) {
            _cachedTryingToConceive = profileRes['trying_to_conceive'] as bool;
            _cycleController?.setTryingToConceive(_cachedTryingToConceive);
          }
        } finally {
          _suppressSubControllerNotifications = false;
        }
        if (cloudUpdatedAt != null && cloudUpdatedAt.isNotEmpty) {
          _localProfileUpdatedAt = cloudUpdatedAt;
        }
      }

      if (activePairingRes != null &&
          activePairingRes['status'] == 'connected') {
        final code = activePairingRes['pairing_code']?.toString();
        final creatorId = activePairingRes['creator_id']?.toString();
        final receiverId = activePairingRes['receiver_id']?.toString();
        final partnerUid = creatorId == userId ? receiverId : creatorId;
        _partner = _partner.copyWith(
          status: PartnerStatus.connected,
          myCode: code ?? _partner.myCode,
          partnerUserId: partnerUid ?? _partner.partnerUserId,
        );
      }

      _partnerController?.syncFromBloomState(
        this,
        _partner,
        _isPartnerUser,
        _partnerNickname,
        _partnerQuizAnswers,
      );

      final hasProfileData =
          profileRes['dob'] != null ||
          profileRes['height'] != null ||
          profileRes['weight'] != null ||
          profileRes['cy_len'] != null ||
          profileRes['p_len'] != null ||
          profileRes['has_completed_onboarding'] == true;
      if (hasProfileData) {
        _hasCompletedOnboarding = true;
        _hasCompletedOnboardingDevice = true;
      }
    }

    if (periodRes != null && periodRes.isNotEmpty) {
      final fetchedCycles = periodRes.map(Cycle.fromJson).toList();
      final mergedStartupCycles = filterAndMergeCloudCycles(fetchedCycles);
      _cachedCycles = mergedStartupCycles;
      _suppressSubControllerNotifications = true;
      try {
        _cycleController?.syncFromBloomState(cycles: mergedStartupCycles);
      } finally {
        _suppressSubControllerNotifications = false;
      }
      _hasCompletedOnboarding = true;
      _hasCompletedOnboardingDevice = true;
    }

    _bumpReproductiveDataRevision();
    _suppressSubControllerNotifications = true;
    try {
      _pregnancyController?.syncFromBloomState(
        isPregnant: _isPregnant,
        pregnancyStartDate: _pregnancyStartDate,
        estimatedDueDate: _estimatedDueDate,
        isDueDateConfirmed: _isDueDateConfirmed,
        pregnancyConfirmationDate: _pregnancyConfirmationDate,
        pregnancyConfirmationMethod: _pregnancyConfirmationMethod,
        isPostpartum: _isPostpartum,
        postpartumStartDate: _postpartumStartDate,
        pregnancyOutcomes: _pregnancyOutcomes,
      );
    } finally {
      _suppressSubControllerNotifications = false;
    }
    return true;
  }

  /// Runs non-essential catalog & full background user sync without blocking startup.
  void _scheduleBackgroundStartupSync(String? userId) {
    Future.microtask(() {
      try {
        if (userId != null) {
          fetchUserDataFromSupabase();
        }
        fetchProductsFromSupabase();
        fetchThemesFromSupabase();
        fetchEducationalGuidesFromSupabase();
        fetchArticlesFromSupabase();
        // Single authoritative YogaState init (removed duplicate BloomState.fetchYogaExpandedData)
        _yogaController?.init(userId);
      } catch (e) {
        debugPrint('Error during background startup sync: $e');
      }
    });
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
    if (!_isPregnant) return 0;
    return currentGestationalAge?.displayWeek ?? 0;
  }

  @visibleForTesting
  int get hydrationPregnancyWeekForTesting => _getCurrentPregnancyWeek();

  /// Public wrapper allowing sub-controllers (JournalState, AssessmentState)
  /// to persist mutations to local storage consistently.
  Future<void> persistLocalState() => _saveState();

  // Save to Shared Preferences
  Future<void> _saveState() async {
    final saveGen = _accountSessionGeneration;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_accountSessionGeneration != saveGen) return;
      final ownerUserId = currentUser?.id ?? _cachedUserId;
      final data = {
        'userId': ownerUserId,
        'name': _name,
        'preferredCycleLength': preferredCycleLength,
        'preferredPeriodLength': preferredPeriodLength,
        'cyLen': preferredCycleLength,
        'pLen': preferredPeriodLength,
        'pendingDeletedCycleIds': _pendingDeletedCycleIds.toList(),
        'pendingDeletedReminderIds': _pendingDeletedReminderIds.toList(),
        'pendingUpsertReminderIds': _pendingUpsertReminderIds.toList(),
        'pendingDeletedSelfCareIds': _pendingDeletedSelfCareIds.toList(),
        'pendingUpsertSelfCareIds': _pendingUpsertSelfCareIds.toList(),
        'localProfileUpdatedAt': _localProfileUpdatedAt,
        'calM': _calM,
        'calY': _calY,
        'cycles': cycles.map((p) => p.toJson()).toList(),
        'dailyLogs': dailyLogs.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
        'journal': journal.map((j) => j.toJson()).toList(),
        'friends': _friends.map((f) => f.toJson()).toList(),
        'events': _events.map((e) => e.toJson()).toList(),
        'reminders': _reminders.map((r) => r.toJson()).toList(),
        'moods': moods.map((m) => m.toJson()).toList(),

        'feedingLogs': feedingLogs.map((e) => e.toJson()).toList(),
        'diaperLogs': diaperLogs.map((e) => e.toJson()).toList(),
        'babySleepLogs': babySleepLogs.map((e) => e.toJson()).toList(),

        'selfCareLogs': _selfCareLogs.map((s) => s.toJson()).toList(),
        'xp': _xp,
        'totalXp': _totalXp,
        'unlockedAchievements': _unlockedAchievements.toList(),
        'achievementProgress': _achievementProgress,
        'level': _level,
        'gems': _gems,
        'stressLevel': _stressLevel,
        'journalThemeId': journalThemeId,
        'journalBgImage': journalBgImage,
        'dob': _dob,
        'joinedDate': _joinedDate,
        'notificationsEnabled': _notificationsEnabled,
        'hasCompletedOnboarding': _hasCompletedOnboarding,
        'height': _height,
        'weight': _weight,
        'isPregnant': _isPregnant,
        'tryingToConceive': tryingToConceive,
        'pregnancyStartDate': _pregnancyStartDate?.toIso8601String(),
        'pregnancyConfirmationDate': _pregnancyConfirmationDate
            ?.toIso8601String(),
        'estimatedDueDate': _estimatedDueDate?.toIso8601String(),
        'isDueDateConfirmed': _isDueDateConfirmed,
        'pregnancyConfirmationMethod': _pregnancyConfirmationMethod,
        'pregnancyOutcomes': _pregnancyOutcomes.map((e) => e.toJson()).toList(),
        'isPostpartum': _isPostpartum,
        'postpartumStartDate': _postpartumStartDate?.toIso8601String(),
        'sc': _sc,
        'savedProductIds': _savedProductIds,
        'assessmentHistory': assessmentHistory.map(
          (k, v) => MapEntry(k, v.map((r) => r.toJson()).toList()),
        ),
        'labReports': _labReports.map((r) => r.toJson()).toList(),
        'lastPhaseIntroShown': _lastPhaseIntroShown?.toIso8601String(),
        'activeSubscription': _activeSubscription?.toJson(),
        'partner': _partner.toJson(),
        'partnerNickname': _partnerNickname,
        'accountType': _accountType?.value,
        'isPartnerUser': _isPartnerUser,
        'avatarId': _avatarId,
        'wellnessProfile': _wellnessProfile.toJson(),
      };
      final String jsonStr = json.encode(data);
      final String encrypted = await LocalEncryptionService.encrypt(
        jsonStr,
        prefs,
      );
      if (_accountSessionGeneration != saveGen) return;
      await prefs.setString("bloom_v2", encrypted);
    } catch (e) {
      debugPrint("Error saving state: $e");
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

  /// Persists the user's chosen Bloom avatar character ID.
  Future<void> setAvatarId(String? avatarId) async {
    _avatarId = (avatarId != null && avatarId.trim().isNotEmpty)
        ? avatarId.trim()
        : null;
    notifyListeners();
    await _saveState();
    syncProfileToSupabase();
  }

  /// Activates a subscription plan locally after verified Razorpay payment.
  Future<void> purchasePlan(
    BloomPlanTier tier, {
    bool isYearly = false,
    String? razorpayPaymentId,
    String? razorpayOrderId,
    DateTime? renewalDate,
  }) async {
    final now = DateTime.now();
    final resolvedRenewal =
        renewalDate ??
        (isYearly
            ? now.add(const Duration(days: 365))
            : now.add(const Duration(days: 30)));
    _activeSubscription = UserSubscription(
      tier: tier,
      isYearly: isYearly,
      startDate: now,
      renewalDate: resolvedRenewal,
      razorpayPaymentId: razorpayPaymentId,
      razorpayOrderId: razorpayOrderId,
    );
    await _saveState();
    notifyListeners();
  }

  /// Syncs the latest verified subscription from Supabase `user_subscriptions`.
  /// Includes cancelled subscriptions whose `renewal_date` has not yet passed.
  Future<void> syncSubscriptionFromSupabase() async {
    final user = currentUser;
    if (user == null) return;
    try {
      final row = await Supabase.instance.client
          .from('user_subscriptions')
          .select()
          .eq('user_id', user.id)
          .inFilter('status', ['active', 'cancelled'])
          .order('renewal_date', ascending: false)
          .limit(1)
          .maybeSingle();

      if (row == null) {
        // Server authoritatively reports no active/cancelled entitlement; clear any stale local cache.
        if (_activeSubscription != null) {
          _activeSubscription = null;
          await _saveState();
          notifyListeners();
        }
        return;
      }

      final renewal = DateTime.parse(row['renewal_date'] as String);
      if (renewal.isBefore(DateTime.now())) {
        if (_activeSubscription != null) {
          _activeSubscription = null;
          await _saveState();
          notifyListeners();
        }
        return;
      }

      final tierName = row['tier'] as String;
      final tier = BloomPlanTier.values.firstWhere(
        (t) => t.name == tierName,
        orElse: () => BloomPlanTier.free,
      );
      if (tier == BloomPlanTier.free) return;

      final isCancelled = row['status'] == 'cancelled';
      final updatedAtRaw = row['updated_at'] as String?;

      _activeSubscription = UserSubscription(
        tier: tier,
        isYearly: row['is_yearly'] as bool? ?? false,
        startDate: DateTime.parse(row['start_date'] as String),
        renewalDate: renewal,
        razorpayPaymentId: row['razorpay_payment_id'] as String?,
        razorpayOrderId: row['razorpay_order_id'] as String?,
        isCancelled: isCancelled,
        cancelledAt: isCancelled && updatedAtRaw != null
            ? DateTime.tryParse(updatedAtRaw)
            : null,
      );
      await _saveState();
      notifyListeners();
    } catch (e) {
      debugPrint('syncSubscriptionFromSupabase error: $e');
    }
  }

  /// Cancels auto-renewal while preserving access until `renewalDate`.
  Future<void> cancelSubscription() async {
    final current = _activeSubscription;
    if (current == null) return;

    if (current.isExpired) {
      _activeSubscription = null;
    } else {
      _activeSubscription = current.copyWith(
        isCancelled: true,
        cancelledAt: DateTime.now(),
      );
    }
    await _saveState();
    notifyListeners();

    if (currentUser != null) {
      try {
        await Supabase.instance.client.functions.invoke('cancel-subscription');
      } catch (e) {
        debugPrint('cancelSubscription remote sync error: $e');
      }
    }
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
          throw Exception(
            "You are already connected to a partner. Disconnect first before generating a new code.",
          );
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
    final rng = Random.secure();
    final code = List.generate(
      6,
      (_) => chars[rng.nextInt(chars.length)],
    ).join();
    final expiresAt = DateTime.now().add(const Duration(days: 7));

    if (user != null) {
      final creatorRole = isPartnerUser ? 'partner' : 'individual';
      try {
        await Supabase.instance.client.from('partner_pairings').insert({
          'creator_id': user.id,
          'creator_role': creatorRole,
          'pairing_code': code,
          'expires_at': expiresAt.toIso8601String(),
          'status': 'waiting',
        });
      } catch (e) {
        debugPrint(
          'Error inserting partner code with creator_role (retrying without): $e',
        );
        try {
          await Supabase.instance.client.from('partner_pairings').insert({
            'creator_id': user.id,
            'pairing_code': code,
            'expires_at': expiresAt.toIso8601String(),
            'status': 'waiting',
          });
        } catch (e2) {
          debugPrint('Error inserting partner code: $e2');
        }
      }
    }

    _partner = _partner.copyWith(
      myCode: code,
      codeExpiresAt: expiresAt,
      status: PartnerStatus.waitingForPartner,
    );
    _partnerController?.setPartnerConnection(_partner);
    await _saveState();
    notifyListeners();
    return code;
  }

  /// Update which data this user shares with their partner.

  /// Complete the partner onboarding flow — enter code, mark this as a partner account.

  /// Send a "hug" / "miss you" / encouragement message to the primary user.

  /// Enter a code received from a partner (the receiver flow).

  /// Fetch fresh partner data manually (e.g. pull to refresh)

  /// Simulate partner accepting the code I sent → status becomes connected.

  /// Disconnect / unpair from partner.

  Future<void> updateNotificationsEnabled(bool val) async {
    _notificationsEnabled = val;
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client
            .from('profiles')
            .update({'notifications_enabled': val})
            .eq('id', user.id);
      } catch (e) {
        debugPrint("Notifications Supabase Sync Error: $e");
      }
    }
  }

  String _generateSecureGroupInviteCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rng = Random.secure();
    final suffix = List.generate(
      8,
      (_) => chars[rng.nextInt(chars.length)],
    ).join();
    return 'BLOOM-$suffix';
  }

  Future<void> createGroup(String groupName) async {
    final user = currentUser;
    final groupId = "group_${DateTime.now().millisecondsSinceEpoch}";
    final inviteCode = _generateSecureGroupInviteCode();

    _squadGroupId = groupId;
    _squadGroupName = groupName;
    _squadInviteCode = inviteCode;
    _squadMembers = [
      {
        'user_id': user?.id ?? "You",
        'role': 'owner',
        'name': _name,
      },
    ];

    _friends = [
      Bestie(
        id: user?.id ?? "You",
        name: _name,
        color: "#E85D75",
        status: "You (owner)",
        st: "good",
        on: true,
      ),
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

      // Enforce 10-member cap before joining
      final existingMembers = await Supabase.instance.client
          .from('group_members')
          .select('user_id')
          .eq('group_id', groupId);
      final memberList = existingMembers as List;
      final alreadyMember = memberList.any((m) => m['user_id'] == user.id);
      if (!alreadyMember && memberList.length >= 10) {
        return false;
      }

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
      {
        'user_id': currentUser?.id ?? "You",
        'role': 'owner',
        'name': _name,
        'email': currentUser?.email ?? '',
      },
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

      Map<String, String> updatedResponses = Map<String, String>.from(
        ev.responses,
      );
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

  /// Resolves a bounded effective end date (`YYYY-MM-DD`) for calculation only
  /// without mutating [cycle.endDate].
  ///
  /// Policy:
  /// 1. If [cycle.endDate] is present and valid (`>= startDate`), returns it with
  ///    `isAssumed: false`.
  /// 2. If [cycle.endDate] is null/empty, bounds to [cycle.periodLength] when
  ///    valid (`1..15`), otherwise [fallbackPeriodLength] clamped to `1..15`,
  ///    returning `isAssumed: true`.
  static ({String effectiveEndDate, bool isAssumed})?
  resolveEffectivePeriodEndDate(Cycle cycle, {int fallbackPeriodLength = 5}) {
    final start = DateTime.tryParse(cycle.startDate);
    if (start == null) return null;
    final startUtc = DateTime.utc(start.year, start.month, start.day);

    final rawEnd = cycle.endDate?.trim();
    if (rawEnd != null && rawEnd.isNotEmpty) {
      final parsedEnd = DateTime.tryParse(rawEnd);
      if (parsedEnd != null) {
        final endUtc = DateTime.utc(
          parsedEnd.year,
          parsedEnd.month,
          parsedEnd.day,
        );
        if (!endUtc.isBefore(startUtc)) {
          return (
            effectiveEndDate:
                '${endUtc.year.toString().padLeft(4, '0')}-${endUtc.month.toString().padLeft(2, '0')}-${endUtc.day.toString().padLeft(2, '0')}',
            isAssumed: false,
          );
        }
      }
    }

    final recorded = cycle.periodLength;
    final int boundedLen;
    if (recorded != null && recorded >= 1 && recorded <= 15) {
      boundedLen = recorded;
    } else {
      boundedLen = (fallbackPeriodLength > 0 ? fallbackPeriodLength : 5).clamp(
        1,
        15,
      );
    }
    final assumedEndUtc = startUtc.add(Duration(days: boundedLen - 1));
    return (
      effectiveEndDate:
          '${assumedEndUtc.year.toString().padLeft(4, '0')}-${assumedEndUtc.month.toString().padLeft(2, '0')}-${assumedEndUtc.day.toString().padLeft(2, '0')}',
      isAssumed: true,
    );
  }

  DailyLog getDailyLog(String date) {
    final map = _cycleController?.dailyLogs ?? _cachedDailyLogs;
    if (map.containsKey(date)) {
      return map[date]!;
    }

    // Check if it's a period day using a bounded effective end date so an
    // open-ended cycle (`endDate == null`) never marks all future dates as
    // period days, while preserving the raw `endDate == null` untouched.
    bool isPeriodDay = false;
    bool isPeriodDayAssumed = false;
    int? periodDayNumber;
    String? cycleId;
    final fallbackLen = pLen > 0 ? pLen : 5;

    for (var cycle in cycles) {
      if (cycle.startDate.isEmpty) continue;
      if (cycle.startDate.compareTo(date) <= 0) {
        final resolved = resolveEffectivePeriodEndDate(
          cycle,
          fallbackPeriodLength: fallbackLen,
        );
        if (resolved != null &&
            resolved.effectiveEndDate.compareTo(date) >= 0) {
          isPeriodDay = true;
          isPeriodDayAssumed = resolved.isAssumed;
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
      isPeriodDayAssumed: isPeriodDayAssumed,
      periodDayNumber: periodDayNumber,
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
    );
  }

  /// Normalizes postpartum bleeding labels to canonical lowercase `DailyLog.flow`
  /// values (`'light'`, `'medium'`, `'heavy'`, or `null` for `'None'`).
  static String? _normalizePostpartumFlow(String bleeding) {
    final normalized = bleeding.trim().toLowerCase();
    if (normalized.isEmpty || normalized == 'none') return null;
    return normalized;
  }

  /// Saves a [DailyLog] locally (SharedPreferences) and syncs it to Supabase `daily_logs`.
  /// Persists postpartum recovery log fields through the existing `daily_logs`
  /// pathway. Returns `false` if persistence fails so the UI never claims false success.
  Future<bool> savePostpartumDailyLog({
    required int painLevel,
    required String bleeding,
    required String mood,
  }) async {
    try {
      final now = DateTime.now();
      final todayStr = _formatDate(now);
      final existing =
          _cachedDailyLogs[todayStr] ?? _cycleController?.dailyLogs[todayStr];
      final updatedSymptoms = List<String>.from(existing?.symptoms ?? const []);
      updatedSymptoms.removeWhere((s) => s.startsWith('Postpartum Pain'));
      if (painLevel > 0) {
        updatedSymptoms.add('Postpartum Pain ($painLevel/10)');
      }
      final noteSummary =
          'Postpartum recovery log — Pain: $painLevel/10, Bleeding: $bleeding';
      final updatedNotes = List<NoteEntry>.from(existing?.notes ?? const [])
        ..removeWhere((n) => n.text.startsWith('Postpartum recovery log —'))
        ..add(NoteEntry(text: noteSummary, timestamp: now.toIso8601String()));
      final mappedFlow = _normalizePostpartumFlow(bleeding);
      final log = existing != null
          ? existing.copyWith(
              flow: mappedFlow ?? existing.flow,
              painLevel: painLevel,
              symptoms: updatedSymptoms,
              mood: mood,
              notes: updatedNotes,
              updatedAt: now.toIso8601String(),
            )
          : DailyLog(
              date: todayStr,
              isPeriodDay: false,
              flow: mappedFlow,
              painLevel: painLevel,
              symptoms: updatedSymptoms,
              mood: mood,
              notes: updatedNotes,
              createdAt: now.toIso8601String(),
              updatedAt: now.toIso8601String(),
            );

      final user = currentUser;
      if (user != null) {
        final client = Supabase.instance.client;
        try {
          await client
              .from('daily_logs')
              .upsert(log.toSupabaseJson(user.id), onConflict: 'user_id,date');
        } catch (_) {
          await client
              .from('daily_logs')
              .upsert(
                log.toCoreSupabaseJson(user.id),
                onConflict: 'user_id,date',
              );
        }
      }

      _cachedDailyLogs[todayStr] = log;
      _cycleController?.setDailyLogLocal(todayStr, log);
      _bumpReproductiveDataRevision();
      await _saveState();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Postpartum daily log save failed: $e');
      return false;
    }
  }

  Future<void> saveDailyLog(DailyLog log) async {
    final updated = log.copyWith(updatedAt: DateTime.now().toIso8601String());
    _cachedDailyLogs[updated.date] = updated;
    if (_cycleController != null) {
      _suppressSubControllerNotifications = true;
      try {
        await _cycleController!.addOrUpdateDailyLog(updated, currentUser?.id);
      } finally {
        _suppressSubControllerNotifications = false;
      }
    }
    _bumpReproductiveDataRevision();
    await _saveState();
    try {
      _partnerController?.broadcastHealthDataUpdated().catchError((_) {});
    } catch (_) {}
    notifyListeners();
  }

  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  /// Ensures a cycle ID is a valid UUID compatible with Supabase `period_logs.id` (UUID).
  static String ensureValidCycleUuid(String id) {
    if (_uuidRegex.hasMatch(id)) return id;
    return const Uuid().v4();
  }

  /// Reconstructs missing [Cycle] spans from contiguous `isPeriodDay` entries in [dailyLogs]
  /// that are not already covered by [existingCycles].
  static List<Cycle> reconstructCyclesFromDailyLogs(
    List<Cycle> existingCycles,
    Map<String, DailyLog> dailyLogs,
  ) {
    final Set<String> coveredDates = {};
    for (final c in existingCycles) {
      final start = DateTime.tryParse(c.startDate);
      if (start == null) continue;
      final resolved = resolveEffectivePeriodEndDate(
        c,
        fallbackPeriodLength: 5,
      );
      final end = resolved != null
          ? (DateTime.tryParse(resolved.effectiveEndDate) ?? start)
          : start;
      DateTime cur = DateTime.utc(start.year, start.month, start.day);
      final endUtc = DateTime.utc(end.year, end.month, end.day);
      while (!cur.isAfter(endUtc)) {
        coveredDates.add(
          '${cur.year}-${cur.month.toString().padLeft(2, '0')}-${cur.day.toString().padLeft(2, '0')}',
        );
        cur = cur.add(const Duration(days: 1));
      }
    }

    final orphanDates =
        dailyLogs.entries
            .where(
              (e) =>
                  e.value.isPeriodDay &&
                  !e.value.isPeriodDayAssumed &&
                  !coveredDates.contains(e.key),
            )
            .map((e) => e.key)
            .toList()
          ..sort();

    if (orphanDates.isEmpty) return existingCycles;

    final List<Cycle> reconstructed = [];
    String groupStart = orphanDates.first;
    String groupEnd = orphanDates.first;

    void flushGroup(String startStr, String endStr) {
      final s = DateTime.tryParse(startStr);
      final e = DateTime.tryParse(endStr);
      final len = (s != null && e != null)
          ? DateTime.utc(
                  e.year,
                  e.month,
                  e.day,
                ).difference(DateTime.utc(s.year, s.month, s.day)).inDays +
                1
          : 1;
      reconstructed.add(
        Cycle(
          id: const Uuid().v4(),
          startDate: startStr,
          endDate: endStr,
          periodLength: len,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }

    for (int i = 1; i < orphanDates.length; i++) {
      final prev = DateTime.tryParse(orphanDates[i - 1]);
      final curr = DateTime.tryParse(orphanDates[i]);
      if (prev != null &&
          curr != null &&
          DateTime.utc(curr.year, curr.month, curr.day)
                  .difference(DateTime.utc(prev.year, prev.month, prev.day))
                  .inDays ==
              1) {
        groupEnd = orphanDates[i];
      } else {
        flushGroup(groupStart, groupEnd);
        groupStart = orphanDates[i];
        groupEnd = orphanDates[i];
      }
    }
    flushGroup(groupStart, groupEnd);

    return [...existingCycles, ...reconstructed]
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
  }

  /// Validates a candidate [Cycle] against the current cycle history without
  /// mutating state.
  CycleValidationResult validateCycleCandidate(
    Cycle cycle, {
    bool allowFutureStartDate = false,
    DateTime? referenceDate,
  }) {
    final normalizedId = ensureValidCycleUuid(cycle.id);
    Cycle? existingById;
    for (final c in cycles) {
      if (c.id == cycle.id || c.id == normalizedId) {
        existingById = c;
        break;
      }
    }
    return CycleValidator.validate(
      cycle,
      cycles,
      currentCycleIdToIgnore: existingById?.id ?? cycle.id,
      allowFutureStartDate: allowFutureStartDate,
      referenceDate: referenceDate,
      fallbackPeriodLength: pLen > 0 ? pLen : 5,
    );
  }

  /// Validates and saves a cycle record.
  ///
  /// - Rejects structurally invalid cycles (empty/invalid dates, future start
  ///   date unless [allowFutureStartDate] is true, end date before start date,
  ///   or period duration outside `1..15` days) without mutating state.
  /// - Resolves duplicate normalized UTC start dates (even with a new UUID) to
  ///   the existing cycle ID so repeated submissions are idempotent and never
  ///   create zero-day intervals.
  /// - Detects overlapping intervals using Phase 2.1 bounded effective end
  ///   dates; rejects overlaps unless the caller explicitly sets
  ///   [allowOverlap] to `true`, without ever merging or deleting existing
  ///   historical records.
  CycleWriteResult addOrUpdateCycle(
    Cycle cycle, {
    bool allowFutureStartDate = false,
    bool allowOverlap = false,
    DateTime? referenceDate,
  }) {
    final candidateNormalizedId = ensureValidCycleUuid(cycle.id);
    Cycle? existingById;
    for (final c in cycles) {
      if (c.id == cycle.id || c.id == candidateNormalizedId) {
        existingById = c;
        break;
      }
    }

    final validation = CycleValidator.validate(
      cycle,
      cycles,
      currentCycleIdToIgnore: existingById?.id ?? cycle.id,
      allowFutureStartDate: allowFutureStartDate,
      referenceDate: referenceDate,
      fallbackPeriodLength: pLen > 0 ? pLen : 5,
    );

    if (!validation.isValid) {
      return CycleWriteResult(saved: false, validation: validation);
    }
    if (validation.hasOverlap && !allowOverlap) {
      return CycleWriteResult(saved: false, validation: validation);
    }

    Cycle? existingRecord = existingById;
    bool resolvedDuplicateByStartDate = false;
    if (existingRecord == null && validation.duplicateOfCycleId != null) {
      for (final c in cycles) {
        if (c.id == validation.duplicateOfCycleId) {
          existingRecord = c;
          resolvedDuplicateByStartDate = true;
          break;
        }
      }
    }

    final String resolvedId = existingRecord != null
        ? ensureValidCycleUuid(existingRecord.id)
        : candidateNormalizedId;

    final startUtc = CycleValidator.parseUtcDateOnly(cycle.startDate)!;
    final canonicalStart = CycleValidator.formatUtcDateOnly(startUtc);
    final bool hasExplicitEnd =
        cycle.endDate != null && cycle.endDate!.trim().isNotEmpty;
    final DateTime? endUtc = hasExplicitEnd
        ? CycleValidator.parseUtcDateOnly(cycle.endDate)
        : null;
    final String? canonicalEnd = endUtc != null
        ? CycleValidator.formatUtcDateOnly(endUtc)
        : null;

    final normalizedCycle = Cycle(
      id: resolvedId,
      startDate: canonicalStart,
      endDate: canonicalEnd,
      periodLength: cycle.periodLength ?? existingRecord?.periodLength,
      cycleLength: cycle.cycleLength ?? existingRecord?.cycleLength,
      createdAt: (existingRecord != null && existingRecord.createdAt.isNotEmpty)
          ? existingRecord.createdAt
          : (cycle.createdAt.isNotEmpty
                ? cycle.createdAt
                : DateTime.now().toUtc().toIso8601String()),
      updatedAt: (cycle.updatedAt != null && cycle.updatedAt!.trim().isNotEmpty)
          ? cycle.updatedAt
          : DateTime.now().toUtc().toIso8601String(),
      predictedStartDate:
          cycle.predictedStartDate ?? existingRecord?.predictedStartDate,
      isIrregular: cycle.isIrregular ?? existingRecord?.isIrregular,
      daysDeviation: cycle.daysDeviation ?? existingRecord?.daysDeviation,
    );

    final Map<String, DailyLog> batchedLogs = {};
    _suppressSubControllerNotifications = true;
    try {
      // If updating a legacy non-UUID record, remove its old ID key before
      // writing under the normalized UUID so no duplicate entry remains.
      if (existingRecord != null && existingRecord.id != normalizedCycle.id) {
        _cycleController?.removeCycle(existingRecord.id, notify: false);
        _cachedCycles.removeWhere((c) => c.id == existingRecord!.id);
      }

      _cycleController?.addOrUpdateCycle(normalizedCycle, notify: false);
      final idx = _cachedCycles.indexWhere((c) => c.id == normalizedCycle.id);
      if (idx != -1) {
        _cachedCycles[idx] = normalizedCycle;
      } else {
        _cachedCycles.add(normalizedCycle);
      }
      _cachedCycles.sort((a, b) => b.startDate.compareTo(a.startDate));

      // Auto-generate daily logs ONLY for explicitly observed period dates.
      // When `endDate` is null (open-ended period), only the recorded startDate
      // itself is written as an observed DailyLog — future/assumed days are NOT
      // persisted as synthetic observed records, and `endDate` stays null.
      final int length = endUtc != null
          ? endUtc.difference(startUtc).inDays + 1
          : 1;
      for (int i = 0; i < length; i++) {
        final dUtc = DateTime.utc(
          startUtc.year,
          startUtc.month,
          startUtc.day + i,
        );
        final dStr = CycleValidator.formatUtcDateOnly(dUtc);
        final dl = getDailyLog(dStr).copyWith(
          isPeriodDay: true,
          isPeriodDayAssumed: false,
          periodDayNumber: i + 1,
          cycleId: normalizedCycle.id,
        );
        batchedLogs[dStr] = dl;
        _cachedDailyLogs[dStr] = dl;
      }
      _cycleController?.setDailyLogsBatch(batchedLogs);
    } finally {
      _suppressSubControllerNotifications = false;
    }

    _bumpReproductiveDataRevision();
    _saveState();
    syncProfileToSupabase();

    final user = currentUser;
    if (user != null) {
      try {
        final data = normalizedCycle.toSupabaseJson(user.id);
        Supabase.instance.client.from('period_logs').upsert(data).catchError((
          e,
        ) {
          debugPrint(
            "Error saving cycle to Supabase (retrying core fields): $e",
          );
          final coreData = normalizedCycle.toCoreSupabaseJson(user.id);
          return Supabase.instance.client
              .from('period_logs')
              .upsert(coreData)
              .catchError((e2) {
                debugPrint("Error saving core cycle to Supabase: $e2");
              });
        });

        // Also sync generated period daily logs to Supabase so reinstalls restore full period days
        for (final dl in batchedLogs.values) {
          final payload = dl.toSupabaseJson(user.id);
          Supabase.instance.client
              .from('daily_logs')
              .upsert(payload, onConflict: 'user_id, date')
              .catchError((e) {
                final migratedPayload = dl.toMigratedSupabaseJson(user.id);
                return Supabase.instance.client
                    .from('daily_logs')
                    .upsert(migratedPayload, onConflict: 'user_id, date')
                    .catchError((e2) {
                      final corePayload = dl.toCoreSupabaseJson(user.id);
                      return Supabase.instance.client
                          .from('daily_logs')
                          .upsert(corePayload, onConflict: 'user_id, date')
                          .catchError((e3) {
                            debugPrint(
                              "Error saving period daily_log to Supabase: $e3",
                            );
                          });
                    });
              });
        }
      } catch (e) {
        debugPrint("Error saving cycle: $e");
      }
    }

    try {
      _partnerController?.broadcastHealthDataUpdated().catchError((_) {});
    } catch (_) {}

    notifyListeners();
    return CycleWriteResult(
      saved: true,
      savedCycle: normalizedCycle,
      validation: validation,
      resolvedDuplicateByStartDate: resolvedDuplicateByStartDate,
    );
  }

  /// Deletes a cycle by [id].
  /// Returns [false] if deletion was blocked because this is the last cycle
  /// (we always keep at least one cycle as the tracking anchor).
  bool deleteCycle(String id) {
    // ── Guard: never delete the very last cycle ────────────────────────────
    if (cycles.length <= 1) return false;

    // Reject nonexistent cycle IDs before mutating state,
    // reproductive revisions, or deletion tombstones.
    if (!cycles.any((c) => c.id == id)) return false;

    // Find the cycle before removing so we can clear its daily log entries
    final cycle = cycles.firstWhere(
      (c) => c.id == id,
      orElse: () => Cycle(id: '', startDate: '', createdAt: ''),
    );

    // Clear isPeriodDay from daily logs that belonged to this cycle using UTC
    // date-only iteration (DST-safe) while preserving all unrelated biomarkers.
    final List<DailyLog> modifiedLogs = [];
    _suppressSubControllerNotifications = true;
    try {
      _cycleController?.removeCycle(id, notify: false);
      _cachedCycles.removeWhere((c) => c.id == id);

      if (cycle.id.isNotEmpty && cycle.startDate.isNotEmpty) {
        final start = DateTime.tryParse(cycle.startDate);
        if (start != null) {
          final resolved = resolveEffectivePeriodEndDate(
            cycle,
            fallbackPeriodLength: pLen > 0 ? pLen : 5,
          );
          final parsedEnd = resolved != null
              ? DateTime.tryParse(resolved.effectiveEndDate)
              : null;
          final startUtc = DateTime.utc(start.year, start.month, start.day);
          final endUtc = parsedEnd != null
              ? DateTime.utc(parsedEnd.year, parsedEnd.month, parsedEnd.day)
              : startUtc;

          DateTime cur = startUtc;
          while (!cur.isAfter(endUtc)) {
            final dStr =
                "${cur.year.toString().padLeft(4, '0')}-${cur.month.toString().padLeft(2, '0')}-${cur.day.toString().padLeft(2, '0')}";
            if (dailyLogs.containsKey(dStr)) {
              final existing = dailyLogs[dStr]!;
              if (existing.isPeriodDay &&
                  (existing.cycleId == null || existing.cycleId == id)) {
                final updatedLog = existing.copyWith(
                  isPeriodDay: false,
                  isPeriodDayAssumed: false,
                  clearPeriodDayNumber: true,
                  clearCycleId: true,
                  updatedAt: DateTime.now().toIso8601String(),
                );
                _cycleController?.setDailyLogLocal(
                  dStr,
                  updatedLog,
                  notify: false,
                );
                _cachedDailyLogs[dStr] = updatedLog;
                modifiedLogs.add(updatedLog);
              }
            }
            cur = cur.add(const Duration(days: 1));
          }
        }
      }
    } finally {
      _suppressSubControllerNotifications = false;
    }

    _pendingDeletedCycleIds.add(id);
    _bumpReproductiveDataRevision();
    _saveState();

    final user = currentUser;
    if (user != null) {
      flushPendingCycleDeletion(id);
      try {
        // Sync modified daily logs back to Supabase using canonical serializer
        // with 3-tier schema fallback (full -> migrated -> core).
        for (final log in modifiedLogs) {
          final payload = log.toSupabaseJson(user.id);
          Supabase.instance.client
              .from('daily_logs')
              .upsert(payload, onConflict: 'user_id, date')
              .catchError((_) {
                final migratedPayload = log.toMigratedSupabaseJson(user.id);
                return Supabase.instance.client
                    .from('daily_logs')
                    .upsert(migratedPayload, onConflict: 'user_id, date')
                    .catchError((_) {
                      final corePayload = log.toCoreSupabaseJson(user.id);
                      return Supabase.instance.client
                          .from('daily_logs')
                          .upsert(corePayload, onConflict: 'user_id, date')
                          .catchError((e2) {
                            debugPrint(
                              "Error syncing daily log during cycle delete: $e2",
                            );
                          });
                    });
              });
        }
      } catch (e) {
        debugPrint("Error deleting cycle: $e");
      }
    }

    try {
      _partnerController?.broadcastHealthDataUpdated().catchError((_) {});
    } catch (_) {}

    notifyListeners();
    return true;
  }

  /// Applies timestamp-aware cloud-to-local merge for cycles and daily logs
  /// without overwriting newer local edits, dropping local-only records, or
  /// disturbing pregnancy/LMP history.
  Future<void> applyCloudSyncMerge({
    List<Cycle> cloudCycles = const [],
    Iterable<DailyLog> cloudDailyLogs = const [],
  }) async {
    final mergedDailyLogs = SyncMergeHelper.mergeDailyLogs(
      dailyLogs,
      cloudDailyLogs,
    );
    List<Cycle> mergedCycles = filterAndMergeCloudCycles(cloudCycles);
    mergedCycles = reconstructCyclesFromDailyLogs(
      mergedCycles,
      mergedDailyLogs,
    );

    if (mergedCycles.isNotEmpty ||
        mergedDailyLogs.isNotEmpty ||
        _hasCompletedOnboardingDevice) {
      _hasCompletedOnboarding = true;
      _hasCompletedOnboardingDevice = true;
    }

    _cachedCycles = mergedCycles;
    _cachedDailyLogs = mergedDailyLogs;

    _suppressSubControllerNotifications = true;
    try {
      _cycleController?.syncFromBloomState(
        cycles: mergedCycles,
        dailyLogs: mergedDailyLogs,
        moodLogs: _cachedMoodLogs,
      );
    } finally {
      _suppressSubControllerNotifications = false;
    }
    _bumpReproductiveDataRevision();
    await _saveState();
    notifyListeners();
  }

  void updateName(String newName) {
    _name = newName;
    _saveState();
    syncProfileToSupabase();
    notifyListeners();
  }

  void setName(String newName) => updateName(newName);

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
    _cachedPLen = periodLength;
    if (cycleLength != null) _cachedCyLen = cycleLength;
    _suppressSubControllerNotifications = true;
    try {
      _cycleController?.updateCyclePreferences(
        periodLength,
        cycleLength: cycleLength,
      );
    } finally {
      _suppressSubControllerNotifications = false;
    }
    _touchLocalProfileUpdatedAt();
    _bumpReproductiveDataRevision();
    _saveState();
    syncProfileToSupabase();
    notifyListeners();
  }

  /// Calculates completed gestational weeks between [startDate] (or the
  /// effective LMP derived from [confirmedDueDate] minus 280 days) and
  /// [endDate] (defaults to today) using DST-safe UTC calendar dates.
  static int calculateGestationalAgeWeeks({
    required DateTime startDate,
    DateTime? endDate,
    DateTime? confirmedDueDate,
  }) {
    final asOf = CalendarDate.fromDateTime(endDate ?? DateTime.now());
    final res = const GestationalAgeCalculator().resolve(
      PregnancyInput(
        isPregnant: true,
        lmpDate: CalendarDate.fromDateTime(startDate),
        clinicianConfirmedEdd: confirmedDueDate != null
            ? CalendarDate.fromDateTime(confirmedDueDate)
            : null,
      ),
      asOf: asOf,
    );
    return res.value?.gestationalAge?.completedWeeks ?? 0;
  }

  void _syncPregnancyController() {
    _touchLocalProfileUpdatedAt();
    _bumpReproductiveDataRevision();
    _suppressSubControllerNotifications = true;
    try {
      _pregnancyController?.syncFromBloomState(
        isPregnant: _isPregnant,
        pregnancyStartDate: _pregnancyStartDate,
        estimatedDueDate: _estimatedDueDate,
        isDueDateConfirmed: _isDueDateConfirmed,
        pregnancyConfirmationDate: _pregnancyConfirmationDate,
        pregnancyConfirmationMethod: _pregnancyConfirmationMethod,
        isPostpartum: _isPostpartum,
        postpartumStartDate: _postpartumStartDate,
        pregnancyOutcomes: _pregnancyOutcomes,
      );
    } finally {
      _suppressSubControllerNotifications = false;
    }
  }

  /// Activates pregnancy tracking without deleting the user's original LMP
  /// cycle, historical cycles, or DailyLogs/biomarkers.
  Future<void> startPregnancy({
    required DateTime startDate,
    required DateTime confirmationDate,
    DateTime? estimatedDueDate,
    bool? isDueDateConfirmed,
    String? confirmationMethod,
  }) async {
    final bool wasPregnant = _isPregnant;
    _isPregnant = true;
    _pregnancyStartDate = startDate;
    _pregnancyConfirmationDate = confirmationDate;

    if (estimatedDueDate != null) {
      _estimatedDueDate = estimatedDueDate;
      if (isDueDateConfirmed != null) {
        _isDueDateConfirmed = isDueDateConfirmed;
      }
    } else if (!wasPregnant) {
      _estimatedDueDate = DateTime.utc(
        startDate.year,
        startDate.month,
        startDate.day + 280,
      );
      _isDueDateConfirmed = isDueDateConfirmed ?? false;
    } else if (isDueDateConfirmed != null) {
      _isDueDateConfirmed = isDueDateConfirmed;
    }

    if (confirmationMethod != null) {
      _pregnancyConfirmationMethod = confirmationMethod;
    }

    _isPostpartum = false;
    _postpartumStartDate = null;

    _syncPregnancyController();
    notifyListeners();
    await _saveState();
    syncProfileToSupabase();
  }

  /// Updates specific pregnancy dates/provenance without toggling pregnancy
  /// mode or silently overwriting an explicitly confirmed EDD or existing
  /// confirmation metadata.
  Future<void> updatePregnancyDates({
    DateTime? startDate,
    DateTime? estimatedDueDate,
    bool? isDueDateConfirmed,
    DateTime? confirmationDate,
    String? confirmationMethod,
    bool clearDueDate = false,
  }) async {
    if (startDate != null) {
      _pregnancyStartDate = startDate;
      // Only recalculate an unconfirmed (auto-estimated) EDD when LMP changes;
      // an explicitly confirmed EDD must never be silently overwritten.
      if (!_isDueDateConfirmed && estimatedDueDate == null && !clearDueDate) {
        _estimatedDueDate = DateTime.utc(
          startDate.year,
          startDate.month,
          startDate.day + 280,
        );
      }
    }

    if (clearDueDate) {
      _estimatedDueDate = null;
      _isDueDateConfirmed = false;
    } else if (estimatedDueDate != null) {
      _estimatedDueDate = estimatedDueDate;
      if (isDueDateConfirmed != null) {
        _isDueDateConfirmed = isDueDateConfirmed;
      }
    } else if (isDueDateConfirmed != null) {
      _isDueDateConfirmed = isDueDateConfirmed;
    }

    if (confirmationDate != null) {
      _pregnancyConfirmationDate = confirmationDate;
    }
    if (confirmationMethod != null) {
      _pregnancyConfirmationMethod = confirmationMethod;
    }

    _syncPregnancyController();
    notifyListeners();
    await _saveState();
    syncProfileToSupabase();
  }

  /// Ends active pregnancy tracking, recording [outcome] locally with an
  /// accurately calculated gestational age at end date when not pre-populated.
  Future<void> endPregnancy(PregnancyOutcome outcome) async {
    final int resolvedGestationalWeeks = outcome.gestationalAgeAtEnd > 0
        ? outcome.gestationalAgeAtEnd
        : calculateGestationalAgeWeeks(
            startDate: outcome.startDate,
            endDate: outcome.endDate,
            confirmedDueDate: _isDueDateConfirmed ? _estimatedDueDate : null,
          );
    final resolvedOutcome = PregnancyOutcome(
      id: outcome.id,
      startDate: outcome.startDate,
      endDate: outcome.endDate,
      gestationalAgeAtEnd: resolvedGestationalWeeks,
      expectedDueDate: outcome.expectedDueDate ?? _estimatedDueDate,
      actualOutcome: outcome.actualOutcome,
      userSelectedReason: outcome.userSelectedReason,
      additionalNotes: outcome.additionalNotes,
      recoveryJourneyStarted: outcome.recoveryJourneyStarted,
      postpartumJourneyStarted: outcome.postpartumJourneyStarted,
      timestamp: outcome.timestamp,
    );

    _pregnancyOutcomes.add(resolvedOutcome);
    _isPregnant = false;
    _pregnancyStartDate = null;
    _pregnancyConfirmationDate = null;
    _estimatedDueDate = null;
    _isDueDateConfirmed = false;
    _pregnancyConfirmationMethod = null;

    if (resolvedOutcome.postpartumJourneyStarted) {
      _isPostpartum = true;
      _postpartumStartDate = resolvedOutcome.endDate;
    }

    _syncPregnancyController();
    _bumpReproductiveDataRevision();
    notifyListeners();
    await _saveState();
    syncProfileToSupabase();
    await _syncPregnancyOutcomeToSupabase(resolvedOutcome);
  }

  Future<void> _syncPregnancyOutcomeToSupabase(PregnancyOutcome outcome) async {
    final user = currentUser;
    if (user == null) return;
    try {
      final res = await Supabase.instance.client
          .from('pregnancy_outcomes')
          .upsert(outcome.toSupabaseJson(user.id))
          .select('id')
          .maybeSingle();
      final savedId = res?['id']?.toString();
      if (savedId != null && savedId.isNotEmpty && outcome.id != savedId) {
        final idx = _pregnancyOutcomes.indexOf(outcome);
        if (idx != -1) {
          _pregnancyOutcomes[idx] = outcome.copyWith(id: savedId);
          _syncPregnancyController();
          await _saveState();
        }
      }
    } catch (e) {
      debugPrint('pregnancy_outcomes sync skipped: $e');
    }
  }

  /// Updates an existing pregnancy outcome locally and in Supabase.
  Future<void> updatePregnancyOutcome(PregnancyOutcome updated) async {
    final idx = _pregnancyOutcomes.indexWhere(
      (o) =>
          (updated.id != null &&
              updated.id!.isNotEmpty &&
              o.id == updated.id) ||
          (o.startDate == updated.startDate &&
              o.endDate == updated.endDate &&
              o.timestamp == updated.timestamp),
    );
    if (idx != -1) {
      _pregnancyOutcomes[idx] = updated;
    } else {
      _pregnancyOutcomes.add(updated);
    }
    _syncPregnancyController();
    _bumpReproductiveDataRevision();
    notifyListeners();
    await _saveState();
    await _syncPregnancyOutcomeToSupabase(updated);
  }

  /// Deletes a pregnancy outcome locally and from Supabase (when id is present).
  Future<void> deletePregnancyOutcome(String outcomeId) async {
    _pregnancyOutcomes.removeWhere((o) => o.id == outcomeId);
    _syncPregnancyController();
    _bumpReproductiveDataRevision();
    notifyListeners();
    await _saveState();

    final user = currentUser;
    if (user == null || outcomeId.isEmpty) return;
    try {
      await Supabase.instance.client
          .from('pregnancy_outcomes')
          .delete()
          .eq('id', outcomeId)
          .eq('user_id', user.id);
    } catch (e) {
      debugPrint('pregnancy_outcomes delete skipped: $e');
    }
  }

  /// Deterministically merges cloud and local pregnancy outcomes without duplicates.
  @visibleForTesting
  static List<PregnancyOutcome> mergePregnancyOutcomes({
    required List<PregnancyOutcome> local,
    required List<PregnancyOutcome> cloud,
  }) {
    final byKey = <String, PregnancyOutcome>{};
    String keyFor(PregnancyOutcome o) {
      if (o.id != null && o.id!.isNotEmpty) return 'id:${o.id}';
      return '${o.startDate.toUtc().toIso8601String()}|${o.endDate.toUtc().toIso8601String()}|${o.actualOutcome}';
    }

    for (final o in local) {
      byKey[keyFor(o)] = o;
    }
    for (final o in cloud) {
      final fallbackKey =
          '${o.startDate.toUtc().toIso8601String()}|${o.endDate.toUtc().toIso8601String()}|${o.actualOutcome}';
      byKey.remove(fallbackKey);
      byKey[keyFor(o)] = o;
    }
    final merged = byKey.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return merged;
  }

  // Kept for backward compatibility: toggles pregnancy mode without wiping
  // confirmed EDD or confirmation metadata when pregnancy is already active.
  Future<void> updatePregnancyState(
    bool isPregnant,
    DateTime? startDate,
  ) async {
    if (isPregnant) {
      if (_isPregnant) {
        await updatePregnancyDates(startDate: startDate);
      } else {
        await startPregnancy(
          startDate: startDate ?? _pregnancyStartDate ?? DateTime.now(),
          confirmationDate: _pregnancyConfirmationDate ?? DateTime.now(),
          estimatedDueDate: _estimatedDueDate,
          isDueDateConfirmed: _isDueDateConfirmed,
          confirmationMethod: _pregnancyConfirmationMethod,
        );
      }
    } else {
      _isPregnant = false;
      _pregnancyStartDate = null;
      _pregnancyConfirmationDate = null;
      _estimatedDueDate = null;
      _isDueDateConfirmed = false;
      _pregnancyConfirmationMethod = null;
      _syncPregnancyController();
      notifyListeners();
      await _saveState();
      syncProfileToSupabase();
    }
  }

  /// Preserved as a non-destructive no-op for API compatibility.
  /// Historical LMP cycles and DailyLogs/biomarkers are preserved during
  /// pregnancy; pregnancy mode excludes cycle predictions at calculation time.
  void removePeriodLogsDuringPregnancy() {
    // Intentionally non-destructive (Phase 2.4): do not delete LMP cycles or DailyLogs.
  }

  Future<void> updatePostpartumState(
    bool isPostpartum,
    DateTime? startDate,
  ) async {
    _isPostpartum = isPostpartum;
    _postpartumStartDate = startDate;
    if (isPostpartum) {
      _isPregnant = false;
      _pregnancyStartDate = null;
      _pregnancyConfirmationDate = null;
      _estimatedDueDate = null;
      _isDueDateConfirmed = false;
      _pregnancyConfirmationMethod = null;
    }
    _syncPregnancyController();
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

  void updateDob(String newDob) {
    _dob = newDob;
    _saveState();
    syncProfileToSupabase();
    notifyListeners();
  }

  void addJournalEntry(JournalEntry entry) async {
    _journalController?.addJournalEntryV2(entry);
    _saveState();
    syncProfileToSupabase();
  }

  void updateJournalEntry(JournalEntry entry) async {
    _journalController?.addJournalEntryV2(entry);
    _saveState();
    syncProfileToSupabase();
  }

  void deleteJournalEntry(String id) async {
    _journalController?.deleteJournalEntryV2(id);
    _saveState();
    syncProfileToSupabase();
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
        Supabase.instance.client
            .from('self_care_logs')
            .upsert(payload)
            .catchError((e) {
              debugPrint("Error syncing self care log: $e");
            });
      } catch (e) {
        debugPrint("Error syncing self care log: $e");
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
          await Supabase.instance.client
              .from('saved_products')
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
    final yesterdayStr = today
        .subtract(const Duration(days: 1))
        .toIso8601String()
        .split('T')[0];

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
        Supabase.instance.client
            .from('reminders_v2')
            .upsert({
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
            })
            .catchError(
              (err) => debugPrint("Toggle Reminder Sync Error: $err"),
            );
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
      final da = DateTime.tryParse(a);
      final db = DateTime.tryParse(b);
      if (da == null || db == null) return 0;
      final ua = DateTime.utc(da.year, da.month, da.day);
      final ub = DateTime.utc(db.year, db.month, db.day);
      return ub.difference(ua).inDays;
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

  /// Compatibility wrapper delegating cycle-day, menstrual phase, and
  /// late-period status to the central SSOT [CycleDayPhaseResolver] and
  /// [PeriodPredictionCalculator].
  CycleInfoResult cycInfo({DateTime? referenceDate}) {
    final asOf = referenceDate != null
        ? CalendarDate.fromDateTime(referenceDate)
        : _reproductiveClock.today();
    final resolved = resolveReproductiveDay(asOf: asOf);
    final dayState = resolved.dayState;
    final phase = dayState.phase.value ?? CyclePhase.unknown;
    final stats = resolved.statistics.value!;
    final pred = resolved.periodPrediction.value;
    final history = resolved.history;

    if (phase == CyclePhase.pregnant) {
      final ga = dayState.pregnancyStatus?.value?.gestationalAge;
      final weeks = ga?.completedWeeks ?? 0;
      final days = (ga?.elapsedDays ?? 0).clamp(0, 320);
      return CycleInfoResult(
        phase: "PREGNANCY",
        status: weeks > 0 ? "Week $weeks" : "Pregnancy Active",
        sub: "Cycle predictions paused during pregnancy",
        day: days,
      );
    }

    if (phase == CyclePhase.postpartum) {
      final ppWeeks = dayState.pregnancyStatus?.value?.postpartumWeeks ?? 0;
      return CycleInfoResult(
        phase: "POSTPARTUM",
        status: ppWeeks > 0
            ? "Week $ppWeeks Postpartum"
            : "Postpartum Recovery",
        sub: "Cycle predictions paused during postpartum recovery",
        day: 0,
      );
    }

    if (history.isEmpty) {
      return CycleInfoResult(
        phase: "NO DATA YET",
        status: "Start Tracking",
        sub: "log your cycle era to get predictions",
        day: 0,
      );
    }

    if (dayState.cycleDay.value == null &&
        asOf.isBefore(history.statisticalCyclesAsc.first.startDate)) {
      return CycleInfoResult(
        phase: "FUTURE DATE",
        status: "Interesting...",
        sub: "you logged a future date bestie",
        day: 0,
      );
    }

    final actualDay = dayState.cycleDay.value ?? 0;
    final periodLen = stats.effectivePeriodLength;

    // Due today (SSOT distinguishes isDueToday from lateStatus.isLate;
    // compatibility wrapper preserves legacy "Period Expected Today" copy
    // when bleeding has not yet been logged).
    if (pred != null &&
        pred.isDueToday &&
        asOf == pred.predictedStartDate &&
        !dayState.isObservedPeriodDay &&
        !dayState.isAssumedPeriodDay) {
      return CycleInfoResult(
        phase: "LATE PERIOD",
        status: "Period Expected Today",
        sub: "estimated from your cycle history — log when it starts",
        day: actualDay,
      );
    }

    if (phase == CyclePhase.menstrual) {
      return CycleInfoResult(
        phase: "PERIOD ERA — DAY $actualDay",
        status: "Red Flag Day Energy",
        sub: actualDay == 1
            ? "it just started, sending hugs"
            : "day $actualDay of $periodLen, you got this",
        day: actualDay,
      );
    }

    if (phase == CyclePhase.latePeriod && pred != null) {
      final daysLate = pred.lateStatus.daysLate;
      return CycleInfoResult(
        phase: "LATE PERIOD",
        status: daysLate == 0
            ? "Period Expected Today"
            : "$daysLate ${daysLate == 1 ? 'Day' : 'Days'} Late",
        sub: "estimated from your cycle history — log when it starts",
        day: actualDay,
      );
    }

    if (phase == CyclePhase.follicular) {
      return CycleInfoResult(
        phase: "FOLLICULAR PHASE",
        status: "Energy Coming Back",
        sub: "highkey feeling more like yourself",
        day: actualDay,
      );
    }

    if (phase == CyclePhase.fertileWindow || phase == CyclePhase.ovulation) {
      return CycleInfoResult(
        phase: "OVULATION WEEK",
        status: "Peak Era",
        sub: "estimated fertile window based on your cycle length",
        day: actualDay,
      );
    }

    if (phase == CyclePhase.luteal) {
      final left = pred != null && pred.daysUntilPredictedStart > 0
          ? pred.daysUntilPredictedStart
          : (stats.effectiveCycleLength - actualDay + 1).clamp(1, 90);
      return CycleInfoResult(
        phase: "LUTEAL PHASE",
        status: "$left ${left == 1 ? 'Day' : 'Days'} Until Next Cycle",
        sub: left <= 3
            ? "PMS alert — be gentle with yourself"
            : "pre-cycle vibes, stay hydrated bestie",
        day: actualDay,
      );
    }

    return CycleInfoResult(
      phase: "NO DATA YET",
      status: "Start Tracking",
      sub: "log your cycle era to get predictions",
      day: 0,
    );
  }

  // --- PREGNANCY HUB METHODS ---
  Set<String> _savedSessionIds = {};
  Set<String> get savedSessionIds => _savedSessionIds;

  Future<void> fetchPregnancyDataFromSupabase() async {
    try {
      final sessionRes = await Supabase.instance.client
          .from('pregnancy_sessions')
          .select('*');
      _pregnancySessions = (sessionRes as List)
          .map((e) => PregnancySession.fromJson(e))
          .toList();
      _pregnancySessions.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

      final chapterRes = await Supabase.instance.client
          .from('pregnancy_chapters')
          .select('*');
      _pregnancyChapters = (chapterRes as List)
          .map((e) => PregnancyChapter.fromJson(e))
          .toList();
      _pregnancyChapters.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

      if (currentUser != null) {
        final sympRes = await Supabase.instance.client
            .from('pregnancy_symptoms')
            .select('*')
            .eq('user_id', currentUser!.id);
        _pregnancySymptoms = (sympRes as List)
            .map((e) => PregnancySymptom.fromJson(e))
            .toList();

        final apptRes = await Supabase.instance.client
            .from('doctor_appointments')
            .select('*')
            .eq('user_id', currentUser!.id);
        _doctorAppointments = (apptRes as List)
            .map((e) => DoctorAppointment.fromJson(e))
            .toList();
        _doctorAppointments.sort((a, b) => a.date.compareTo(b.date));

        final savedRes = await Supabase.instance.client
            .from('saved_pregnancy_sessions')
            .select('session_id')
            .eq('user_id', currentUser!.id);
        _savedSessionIds = (savedRes as List)
            .map((e) => e['session_id'] as String)
            .toSet();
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

      await Supabase.instance.client
          .from('pregnancy_week_details')
          .upsert(data, onConflict: 'week_number');

      _weekDetailCache[detail.weekNumber] = detail;
      final idx = _weekDetails.indexWhere(
        (d) => d.weekNumber == detail.weekNumber,
      );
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
        await Supabase.instance.client
            .from('saved_pregnancy_sessions')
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

  Future<void> addPregnancySymptom(
    DateTime date,
    List<String> symptoms,
    String? notes,
  ) async {
    if (currentUser == null) return;
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final payload = {
        'user_id': currentUser!.id,
        'date': dateStr,
        'symptoms': symptoms,
        'notes': notes,
      };
      await Supabase.instance.client
          .from('pregnancy_symptoms')
          .upsert(payload, onConflict: 'user_id, date');
      await fetchPregnancyDataFromSupabase();
    } catch (e) {
      debugPrint("Error adding symptom: $e");
    }
  }

  Future<void> addDoctorAppointment(
    DateTime date,
    String title,
    String? doctorName,
    String? hospitalName,
    String? notes,
  ) async {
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
      await Supabase.instance.client
          .from('doctor_appointments')
          .insert(payload);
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

  Future<void> fetchYogaHistoryRecordsFromSupabase() async {
    try {
      final response = await Supabase.instance.client
          .from('yoga_sessions')
          .select()
          .order('created_at', ascending: false);

      final List<dynamic> data = response;
      _yogaSessions = data
          .map((json) => YogaHistoryRecord.fromJson(json))
          .toList();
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
      _yogaCategories = (catRes as List)
          .map((e) => YogaCategory.fromJson(e))
          .toList();

      // 2. Daily Plans
      final dailyRes = await client
          .from('yoga_daily_plans')
          .select()
          .order('target_date', ascending: false);
      _yogaDailyPlans = (dailyRes as List)
          .map((e) => YogaDailyPlan.fromJson(e))
          .toList();

      // 3. Weekly Challenges
      final weeklyRes = await client
          .from('yoga_weekly_challenges')
          .select()
          .order('week_number')
          .order('day_number');
      _yogaWeeklyChallenges = (weeklyRes as List)
          .map((e) => YogaWeeklyChallenge.fromJson(e))
          .toList();

      // 4. Pregnancy Weeks
      final pregRes = await client
          .from('pregnancy_yoga_weeks')
          .select()
          .order('week_number');
      _pregnancyYogaWeeks = (pregRes as List)
          .map((e) => PregnancyYogaWeek.fromJson(e))
          .toList();

      // User-specific data
      if (user != null) {
        final historyRes = await client
            .from('yoga_history')
            .select()
            .eq('user_id', user.id)
            .order('completed_at', ascending: false);
        _yogaHistory = (historyRes as List)
            .map((e) => YogaHistoryRecord.fromJson(e))
            .toList();

        final savedRes = await client
            .from('yoga_saved_sessions')
            .select()
            .eq('user_id', user.id)
            .order('saved_at', ascending: false);
        _yogaSavedSessions = (savedRes as List)
            .map((e) => YogaSavedSession.fromJson(e))
            .toList();
      }

      notifyListeners();
      // Sync to dedicated YogaState controller for selective rebuilds
      if (_yogaController != null) {
        //_yogaController!.yogaCategories = _yogaCategories;
        //_yogaController!.yogaDailyPlans = _yogaDailyPlans;
        //_yogaController!.yogaWeeklyChallenges = _yogaWeeklyChallenges;
        //_yogaController!.pregnancyYogaWeeks = _pregnancyYogaWeeks;
        //_yogaController!.yogaHistory = _yogaHistory;
        //_yogaController!.yogaSavedSessions = _yogaSavedSessions;
        _yogaController!.notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching expanded yoga data: $e');
    }
  }

  void _initSupabaseListeners() {
    try {
      _authStateSub?.cancel();
      _authStateSub = Supabase.instance.client.auth.onAuthStateChange.listen((
        data,
      ) {
        final event = data.event;
        final session = data.session;
        if (session != null) {
          _name = session.user.userMetadata?['full_name'] ?? _name;

          if (event == AuthChangeEvent.signedIn ||
              event == AuthChangeEvent.initialSession) {
            // Fresh sign-in or session restored on launch.
            // Isolate cache immediately and restore authoritative account_type
            // & pairing state from Supabase before routing.
            isolateCacheForUser(session.user.id);
            _isAccountTypeLoading = true;
            _profileLoadError = null;
            notifyListeners();
            _listenToPartnerChanges();
            _fetchEssentialStartupProfile(session.user.id)
                .then((_) => fetchUserDataFromSupabase())
                .then((_) {
                  // Only sync profile if an explicit account_type is already assigned.
                  if (_accountType != null) {
                    syncProfileToSupabase();
                  }
                })
                .whenComplete(() {
                  _isAccountTypeLoading = false;
                  notifyListeners();
                });
            return;
          }
        } else {
          // Signed out — clear local state
          _accountType = null;
          _isPartnerUser = false;
          _isAccountTypeLoading = false;
          _profileLoadError = null;
          _hasCompletedOnboarding = false;
          _cycleController?.syncFromBloomState(
            cycles: [],
            dailyLogs: {},
            moodLogs: [],
          );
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
    // PartnerState owns the active partner_pairings Realtime subscription.
    // Clean up any legacy channel without creating a duplicate no-op listener.
    _partnerChannel?.unsubscribe();
    _partnerChannel = null;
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
            ),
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
      final response = await Supabase.instance.client.from('products').select();
      final List data = response as List;
      _productsDb = data
          .map(
            (json) => CuratedProduct(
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
            ),
          )
          .toList();
      _productsLoadError = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Fetch Products Error: $e');
      _productsLoadError =
          'Unable to load products right now. Please try again.';
      notifyListeners();
    }
  }

  Future<void> fetchThemesFromSupabase() async {
    try {
      final response = await Supabase.instance.client
          .from('journal_themes')
          .select();
      final List data = response as List;
      _themesDb = data
          .map(
            (json) => JournalTheme(
              id: json['id'] as String,
              name: json['name'] as String,
              coverColor: json['cover_color'] as String,
              pageColor: json['page_color'] as String,
              textColor: json['text_color'] as String,
              accentColor: json['accent_color'] as String,
              fontStyle: 'caveat',
              defaultBgImage: '',
            ),
          )
          .toList();
      _productsLoadError = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Fetch Products Error: $e');
      _productsLoadError =
          'Unable to load products right now. Please try again.';
      notifyListeners();
    }
  }

  /// Builds the Supabase `profiles` upsert payload using authoritative state.
  /// Only includes `joined_date` when a preserved or newly initialized date is
  /// provided — never replaces an existing joined_date with today's date.
  @visibleForTesting
  Map<String, dynamic> buildProfileSyncPayload(
    String userId, {
    String? email,
    String? resolvedJoinedDate,
  }) {
    final completedCount = _reminders.where((r) => r.completed).length;
    final totalCount = _reminders.length;
    final payload = <String, dynamic>{
      'id': userId,
      if (_accountType != null) 'account_type': _accountType!.value,
      'name': _name,
      'email': email ?? '',
      'has_completed_onboarding':
          _hasCompletedOnboarding || _hasCompletedOnboardingDevice,
      'dob': _dob,
      'height': _height,
      'weight': _weight,
      'cy_len': preferredCycleLength,
      'p_len': preferredPeriodLength,
      'cycle_phase': cycInfo().phase,
      'journal_count': _journalController?.journal.length ?? 0,
      'reminders_completed': '$completedCount/$totalCount',
      'is_pregnant': _isPregnant,
      'pregnancy_start_date': _pregnancyStartDate?.toIso8601String(),
      'is_postpartum': _isPostpartum,
      'postpartum_start_date': _postpartumStartDate?.toIso8601String(),
      'trying_to_conceive': _cycleController?.tryingToConceive ?? false,
      'stress_level': _stressLevel,
      'xp': _xp,
      'level': _level,
      'total_xp': _totalXp,
      'gems': _gems,
      'journal_theme_id': journalThemeId,
      'journal_bg_image': journalBgImage,
      'notifications_enabled': _notificationsEnabled,
      'unlocked_achievements': _unlockedAchievements.toList(),
      'achievement_progress': _achievementProgress,
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (resolvedJoinedDate != null && resolvedJoinedDate.trim().isNotEmpty) {
      payload['joined_date'] = resolvedJoinedDate.trim();
    }
    return payload;
  }

  Future<void> syncProfileToSupabase() async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) return;
      // Never create or upsert a profile row before an account_type has been
      // explicitly selected and persisted (profiles.account_type is NOT NULL
      // with no database default).
      if (_accountType == null) return;

      String? joinedDateToWrite = _joinedDate;
      if (joinedDateToWrite == null || joinedDateToWrite.isEmpty) {
        try {
          final existing = await client
              .from('profiles')
              .select('joined_date')
              .eq('id', user.id)
              .maybeSingle();
          final existingJoined = existing?['joined_date']?.toString().trim();
          if (existingJoined != null && existingJoined.isNotEmpty) {
            _joinedDate = existingJoined;
            joinedDateToWrite = existingJoined;
          } else {
            final authCreated = DateTime.tryParse(user.createdAt);
            final initialDate = _formatDate(authCreated ?? DateTime.now());
            _joinedDate = initialDate;
            joinedDateToWrite = initialDate;
          }
          _saveState();
        } catch (e) {
          // If pre-check fails, omit joined_date so we never overwrite an
          // existing database value on retry or offline/partial failure.
          debugPrint('joined_date pre-check skipped: $e');
          joinedDateToWrite = null;
        }
      }

      await client
          .from('profiles')
          .upsert(
            buildProfileSyncPayload(
              user.id,
              email: user.email,
              resolvedJoinedDate: joinedDateToWrite,
            ),
          );

      if (_avatarId != null && _avatarId!.isNotEmpty) {
        try {
          await client
              .from('profiles')
              .update({'avatar_id': _avatarId})
              .eq('id', user.id);
        } catch (avErr) {
          debugPrint('avatar_id sync skipped: $avErr');
        }
      }

      // Sync confirmed EDD & pregnancy confirmation metadata (Stage 2 additive columns)
      try {
        await client
            .from('profiles')
            .update({
              'estimated_due_date': _estimatedDueDate
                  ?.toUtc()
                  .toIso8601String(),
              'is_due_date_confirmed': _isDueDateConfirmed,
              'pregnancy_confirmation_date': _pregnancyConfirmationDate
                  ?.toUtc()
                  .toIso8601String(),
              'pregnancy_confirmation_method': _pregnancyConfirmationMethod,
            })
            .eq('id', user.id);
      } catch (eddErr) {
        debugPrint(
          'EDD metadata sync skipped (pending schema migration): $eddErr',
        );
      }
    } catch (e) {
      debugPrint('syncProfileToSupabase Error: $e');
    }
  }

  Future<bool> signInWithGoogle() async {
    debugPrint("\n========================================");
    debugPrint("[Auth Debug] >>> signInWithGoogle started");
    debugPrint("========================================");

    if (kIsWeb) {
      debugPrint(
        "[Auth Debug] Web platform detected. Triggering signInWithOAuth redirect...",
      );
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'https://bloomaura.app/auth/callback',
      );
      return true;
    }

    try {
      const webClientId =
          '775740539478-id3bk90u8bgrvjvji9lkta7v7ehppee9.apps.googleusercontent.com';
      const iosClientId =
          '775740539478-fmulj5e3bd74bn6gd3om987ja6r9i28k.apps.googleusercontent.com';
      debugPrint(
        "[Auth Debug] Step 1: Initializing GoogleSignIn with serverClientId: $webClientId",
      );

      final googleSignIn = GoogleSignIn(
        clientId: (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS)
            ? iosClientId
            : null,
        serverClientId: webClientId,
        scopes: const ['email', 'profile'],
      );

      debugPrint(
        "[Auth Debug] Step 2: Clearing any prior session (googleSignIn.signOut())...",
      );
      try {
        await googleSignIn.signOut();
        debugPrint("[Auth Debug] Prior session cleared successfully.");
      } catch (signOutErr) {
        debugPrint(
          "[Auth Debug] Note: signOut returned: $signOutErr (safe to ignore)",
        );
      }

      debugPrint(
        "[Auth Debug] Step 3: Prompting Google Sign-In UI (googleSignIn.signIn())...",
      );
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        debugPrint(
          "[Auth Debug] Result: User dismissed or cancelled the Google Sign-In prompt.",
        );
        return false;
      }

      debugPrint(
        "[Auth Debug] Step 4: Account selected: Google account selected successfully",
      );

      debugPrint("[Auth Debug] Step 5: Requesting authentication tokens...");
      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      debugPrint("[Auth Debug] Tokens received:");
      debugPrint("  - ID token available: ${idToken != null}");
      debugPrint("  - Access token available: ${accessToken != null}");

      if (idToken == null) {
        debugPrint(
          "[Auth Debug] ERROR: idToken is NULL! Google Play Services did not return an ID token.",
        );
        throw Exception(
          'Google Sign-In failed: no ID token received. '
          'Please verify serverClientId matches your Web Client ID.',
        );
      }

      debugPrint(
        "[Auth Debug] Step 6: Sending idToken to Supabase (auth.signInWithIdToken)...",
      );
      final authResponse = await Supabase.instance.client.auth
          .signInWithIdToken(provider: OAuthProvider.google, idToken: idToken);

      debugPrint("[Auth Debug] Step 7: Supabase authentication SUCCESS!");
      // User identifier intentionally excluded from logs.
      // User email intentionally excluded from logs.
      debugPrint("  - Session active: ${authResponse.session != null}");
      debugPrint("========================================\n");
      // Proactively trigger cloud data restore immediately upon Google login
      if (authResponse.session == null || authResponse.user == null) {
        throw Exception('Authentication failed: No Supabase session created.');
      }

      await fetchUserDataFromSupabase();

      return true;
    } catch (e, stack) {
      debugPrint("\n!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!");
      debugPrint("[Auth Debug] Google Sign-In failed.");
      debugPrint("[Auth Debug] Error Type: ${e.runtimeType}");
      debugPrint("[Auth Debug] Stack Trace:\n$stack");
      debugPrint("!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!\n");
      rethrow;
    }
  }

  // --- SUPABASE SYNCHRONIZATION METHODS ---
  Future<void> fetchUserDataFromSupabase() {
    if (_inFlightUserDataFetch != null) return _inFlightUserDataFetch!;
    final future = _performFetchUserDataFromSupabase();
    _inFlightUserDataFetch = future;
    future.whenComplete(() {
      if (_inFlightUserDataFetch == future) {
        _inFlightUserDataFetch = null;
      }
    });
    return future;
  }

  /// Ensures cached local data from a different user account is never merged
  /// into the newly authenticated user's state.
  void isolateCacheForUser(String userId) {
    if (_cachedUserId != null && _cachedUserId != userId) {
      _accountSessionGeneration++;
      _inFlightUserDataFetch = null;
      _partnerChannel?.unsubscribe();
      _partnerChannel = null;

      _cachedCycles = [];
      _cachedDailyLogs = {};
      _cachedMoodLogs = [];
      _cachedCyLen = 28;
      _cachedPLen = 5;
      _cachedTryingToConceive = false;
      _pendingDeletedCycleIds.clear();
    _pendingDeletedReminderIds.clear();
    _pendingUpsertReminderIds.clear();
    _pendingDeletedSelfCareIds.clear();
    _pendingUpsertSelfCareIds.clear();
      _localProfileUpdatedAt = null;
      _name = '';
      _dob = null;
      _joinedDate = null;
      _height = null;
      _weight = null;
      _journalThemeId = 'coquette';
      _journalBgImage = null;
      _labReports.clear();
      _assessmentHistory.clear();
      _reminders.clear();
      _selfCareLogs.clear();
      _friends.clear();
      _events.clear();
      _sc = _emptyCareHabitsMap();
      _totalXp = 0;
      _unlockedAchievements.clear();
      _achievementProgress.clear();
      _feedingLogs.clear();
      _diaperLogs.clear();
      _babySleepLogs.clear();
      _pregnancySymptoms.clear();
      _pregnancyOutcomes.clear();
      _doctorAppointments.clear();
      _isPregnant = false;
      _pregnancyStartDate = null;
      _pregnancyConfirmationDate = null;
      _estimatedDueDate = null;
      _isDueDateConfirmed = false;
      _pregnancyConfirmationMethod = null;
      _isPostpartum = false;
      _postpartumStartDate = null;
      _yogaHistory.clear();
      _yogaSavedSessions.clear();
      _partner = const PartnerConnection();
      _accountType = null;
      _isPartnerUser = false;
      _isAccountTypeLoading = false;
      _profileLoadError = null;
      _hasCompletedOnboarding = false;
      _hasCompletedOnboardingDevice = false;
      _partnerNickname = 'Babe';
      _partnerQuizAnswers.clear();
      _activeSubscription = null;
      _wellnessProfile = const WellnessProfile();
      _avatarId = null;
      _suppressSubControllerNotifications = true;
      try {
        _cycleController?.syncFromBloomState(
          cycles: [],
          dailyLogs: {},
          moodLogs: [],
          cyLen: 28,
          pLen: 5,
          tryingToConceive: false,
        );
        _journalController?.syncFromBloomState(this, [], 'coquette', null);
        _pregnancyController?.clear();
        _partnerController?.reset();
        _yogaController?.clear();
        _assessmentController?.syncFromBloomState(this, {});
      } finally {
        _suppressSubControllerNotifications = false;
      }
      _statisticsCache.reset();
      _bumpReproductiveDataRevision();
    }
    _cachedUserId = userId;
  }

  /// Safely restores a fetched Supabase `profiles` row into BloomState and
  /// all dependent sub-controllers (`CycleState`, `PregnancyState`,
  /// `JournalState`, `PartnerState`).
  @visibleForTesting
  void applyCloudProfileSnapshot(
    Map<String, dynamic> profileRes, {
    bool pushNewerLocalProfile = false,
  }) {
    if (profileRes['name'] != null &&
        (profileRes['name'] as String).isNotEmpty) {
      _name = profileRes['name'];
    }
    if (profileRes['dob'] != null) {
      _dob = profileRes['dob'].toString().split('T').first;
    }
    if (profileRes['joined_date'] != null &&
        profileRes['joined_date'].toString().trim().isNotEmpty) {
      _joinedDate = profileRes['joined_date'].toString().trim();
    }
    if (profileRes['height'] != null) {
      _height = (profileRes['height'] as num).toDouble();
    }
    if (profileRes['weight'] != null) {
      _weight = (profileRes['weight'] as num).toDouble();
    }

    final cloudUpdatedAt = profileRes['updated_at']?.toString();
    final applyCloudRepro = shouldApplyCloudProfile(
      localUpdatedAt: _localProfileUpdatedAt,
      cloudUpdatedAt: cloudUpdatedAt,
    );
    if (applyCloudRepro) {
      _suppressSubControllerNotifications = true;
      try {
        if (profileRes['cy_len'] != null) {
          _cachedCyLen = (profileRes['cy_len'] as num).toInt();
          _cycleController?.updateCyclePreferences(
            _cachedPLen,
            cycleLength: _cachedCyLen,
          );
        }
        if (profileRes['p_len'] != null) {
          _cachedPLen = (profileRes['p_len'] as num).toInt();
          _cycleController?.updatePeriodLength(_cachedPLen);
        }
        if (profileRes['is_pregnant'] != null) {
          _isPregnant = profileRes['is_pregnant'] as bool;
        }
        if (profileRes['pregnancy_start_date'] != null) {
          _pregnancyStartDate = DateTime.tryParse(
            profileRes['pregnancy_start_date'].toString(),
          );
        }
        if (profileRes.containsKey('estimated_due_date')) {
          _estimatedDueDate = profileRes['estimated_due_date'] != null
              ? DateTime.tryParse(profileRes['estimated_due_date'].toString())
              : null;
        }
        if (profileRes['is_due_date_confirmed'] != null) {
          _isDueDateConfirmed = profileRes['is_due_date_confirmed'] as bool;
        }
        if (profileRes.containsKey('pregnancy_confirmation_date')) {
          _pregnancyConfirmationDate =
              profileRes['pregnancy_confirmation_date'] != null
              ? DateTime.tryParse(
                  profileRes['pregnancy_confirmation_date'].toString(),
                )
              : null;
        }
        if (profileRes.containsKey('pregnancy_confirmation_method')) {
          _pregnancyConfirmationMethod =
              profileRes['pregnancy_confirmation_method']?.toString();
        }
        if (profileRes['is_postpartum'] != null) {
          _isPostpartum = profileRes['is_postpartum'] as bool;
        }
        if (profileRes['postpartum_start_date'] != null) {
          _postpartumStartDate = DateTime.tryParse(
            profileRes['postpartum_start_date'].toString(),
          );
        }
        if (profileRes['trying_to_conceive'] != null) {
          _cachedTryingToConceive = profileRes['trying_to_conceive'] as bool;
          _cycleController?.setTryingToConceive(_cachedTryingToConceive);
        }
        // Always propagate restored pregnancy/EDD metadata into PregnancyState
        // independently of whether pregnancy_outcomes has any rows.
        _pregnancyController?.syncFromBloomState(
          isPregnant: _isPregnant,
          pregnancyStartDate: _pregnancyStartDate,
          estimatedDueDate: _estimatedDueDate,
          isDueDateConfirmed: _isDueDateConfirmed,
          pregnancyConfirmationDate: _pregnancyConfirmationDate,
          pregnancyConfirmationMethod: _pregnancyConfirmationMethod,
          isPostpartum: _isPostpartum,
          postpartumStartDate: _postpartumStartDate,
          pregnancyOutcomes: _pregnancyOutcomes,
        );
      } finally {
        _suppressSubControllerNotifications = false;
      }
      _bumpReproductiveDataRevision();
      if (cloudUpdatedAt != null && cloudUpdatedAt.isNotEmpty) {
        _localProfileUpdatedAt = cloudUpdatedAt;
      }
    } else if (pushNewerLocalProfile) {
      // Local offline reproductive profile changes are newer than cloud:
      // preserve local state and push it up to Supabase.
      syncProfileToSupabase();
    }

    if (profileRes['stress_level'] != null) {
      _stressLevel = (profileRes['stress_level'] as num).toInt();
    }
    if (profileRes['xp'] != null) {
      _xp = (profileRes['xp'] as num).toInt();
    }
    if (profileRes['level'] != null) {
      _level = (profileRes['level'] as num).toInt();
    }
    if (profileRes['total_xp'] != null) {
      _totalXp = (profileRes['total_xp'] as num).toInt();
    }
    if (profileRes['gems'] != null) {
      _gems = (profileRes['gems'] as num).toInt();
    }
    if (profileRes['unlocked_achievements'] is List) {
      _unlockedAchievements = Set<String>.from(
        (profileRes['unlocked_achievements'] as List).map((e) => e.toString()),
      );
    }
    if (profileRes['achievement_progress'] is Map) {
      _achievementProgress = (profileRes['achievement_progress'] as Map).map(
        (k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0),
      );
    }

    // Safely restore wellness_profile without overwriting valid local data on
    // null, missing, or malformed cloud payloads.
    if (profileRes.containsKey('wellness_profile') &&
        profileRes['wellness_profile'] != null) {
      try {
        final rawWellness = profileRes['wellness_profile'];
        Map<String, dynamic>? wellnessMap;
        if (rawWellness is Map) {
          wellnessMap = Map<String, dynamic>.from(rawWellness);
        } else if (rawWellness is String && rawWellness.trim().isNotEmpty) {
          final decodedWellness = jsonDecode(rawWellness);
          if (decodedWellness is Map) {
            wellnessMap = Map<String, dynamic>.from(decodedWellness);
          }
        }
        if (wellnessMap != null) {
          final parsed = WellnessProfile.fromJson(wellnessMap);
          if (!parsed.isEmpty || parsed.skippedTopics.isNotEmpty) {
            _wellnessProfile = parsed;
          }
        }
      } catch (e) {
        debugPrint('Error decoding cloud wellness_profile: $e');
      }
    }

    bool journalThemeUpdated = false;
    if (profileRes['journal_theme_id'] is String &&
        (profileRes['journal_theme_id'] as String).isNotEmpty) {
      _journalThemeId = profileRes['journal_theme_id'] as String;
      journalThemeUpdated = true;
    }
    if (profileRes.containsKey('journal_bg_image')) {
      final rawBg = profileRes['journal_bg_image'];
      _journalBgImage = rawBg is String && rawBg.isNotEmpty ? rawBg : null;
      journalThemeUpdated = true;
    }
    if (journalThemeUpdated && _journalController != null) {
      _journalController!.syncFromBloomState(
        this,
        _journalController!.journal,
        _journalThemeId,
        _journalBgImage,
      );
    }

    if (profileRes['notifications_enabled'] != null) {
      _notificationsEnabled = profileRes['notifications_enabled'];
    }
    if (profileRes['has_completed_onboarding'] != null) {
      _hasCompletedOnboarding = profileRes['has_completed_onboarding'] as bool;
    }
    if (profileRes['avatar_id'] is String &&
        (profileRes['avatar_id'] as String).isNotEmpty) {
      _avatarId = profileRes['avatar_id'] as String;
    }
    if (profileRes['account_type'] != null) {
      final restoredType = AccountType.fromString(
        profileRes['account_type'].toString(),
      );
      if (restoredType != null) {
        _accountType = restoredType;
        _isPartnerUser = restoredType == AccountType.partner;
        _profileLoadError = null;
      }
      _partnerController?.syncFromBloomState(
        this,
        _partner,
        _isPartnerUser,
        _partnerNickname,
        _partnerQuizAnswers,
      );
    }

    final hasProfileData =
        profileRes['dob'] != null ||
        profileRes['height'] != null ||
        profileRes['weight'] != null ||
        profileRes['cy_len'] != null ||
        profileRes['p_len'] != null ||
        profileRes['has_completed_onboarding'] == true;

    if (hasProfileData) {
      _hasCompletedOnboarding = true;
      _hasCompletedOnboardingDevice = true;
    }
  }

  bool _isSessionStillCurrent(String expectedUserId, int expectedGen) {
    return _accountSessionGeneration == expectedGen &&
        currentUser?.id == expectedUserId;
  }

  Future<void> _performFetchUserDataFromSupabase() async {
    final user = currentUser;
    if (user == null) return;

    final expectedUserId = user.id;
    isolateCacheForUser(expectedUserId);
    final sessionGen = _accountSessionGeneration;

    try {
      // 1. Fetch Profile Data
      try {
        final profileRes = await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', expectedUserId)
            .maybeSingle();
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;

        if (profileRes != null) {
          applyCloudProfileSnapshot(
            Map<String, dynamic>.from(profileRes),
            pushNewerLocalProfile: true,
          );
        }
      } catch (e) {
        debugPrint("Fetch Profile Error: $e");
      }

      // 1a. Sync verified Razorpay subscription from Supabase
      await syncSubscriptionFromSupabase();
      if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;

      // 1b. Fetch Pregnancy Outcomes (Stage 2 cloud persistence)
      try {
        final outcomesRes = await Supabase.instance.client
            .from('pregnancy_outcomes')
            .select()
            .eq('user_id', expectedUserId)
            .order('timestamp', ascending: false);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
        final cloudOutcomes = (outcomesRes as List)
            .map((e) => PregnancyOutcome.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (cloudOutcomes.isNotEmpty) {
          _pregnancyOutcomes = mergePregnancyOutcomes(
            local: _pregnancyOutcomes,
            cloud: cloudOutcomes,
          );
          _syncPregnancyController();
          _bumpReproductiveDataRevision();
        }
      } catch (e) {
        debugPrint('pregnancy_outcomes fetch skipped: $e');
      }

      // 2. Fetch Moods (isolated so errors never block period_logs/daily_logs)
      List<MoodLog> fetchedMoods = [];
      try {
        final moodsResponse = await Supabase.instance.client
            .from('mood_logs')
            .select()
            .eq('user_id', expectedUserId)
            .order('date', ascending: false)
            .limit(180);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
        fetchedMoods = (moodsResponse as List)
            .map((json) => MoodLog.fromJson(json))
            .toList();
        fetchedMoods.sort((a, b) => b.date.compareTo(a.date));
      } catch (e) {
        debugPrint("Fetch Moods Error: $e");
      }

      // 3. Fetch Period Cycles (isolated)
      List<Cycle> fetchedCycles = [];
      try {
        final periodsResponse = await Supabase.instance.client
            .from('period_logs')
            .select(
              'id, start_date, end_date, period_length, cycle_length, created_at, updated_at',
            )
            .eq('user_id', expectedUserId)
            .order('start_date', ascending: false)
            .limit(60);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
        fetchedCycles = (periodsResponse as List)
            .map(
              (json) => Cycle.fromJson(Map<String, dynamic>.from(json as Map)),
            )
            .toList();
        fetchedCycles.sort((a, b) => b.startDate.compareTo(a.startDate));
      } catch (e) {
        debugPrint("Fetch Period Cycles Error: $e");
      }

      // Retry any pending offline deletions before merging cloud cycles.
      if (_pendingDeletedCycleIds.isNotEmpty) {
        await flushAllPendingCycleDeletions();
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
      }

      // Merge with existing local cycles using timestamp-aware conflict
      // resolution while enforcing pending deletion tombstones so deleted
      // cycles can never resurrect.
      List<Cycle> mergedCycles = filterAndMergeCloudCycles(fetchedCycles);

      // 4. Fetch Daily Logs (isolated)
      final List<DailyLog> fetchedDailyLogs = [];
      try {
        final dailyLogsResponse = await Supabase.instance.client
            .from('daily_logs')
            .select(
              'date, cycle_id, is_period_day, period_day_number, flow, clots, pain_level, symptoms, medicines, weight, temperature, mood, water_intake, sleep, activity, notes, libido, lh_test_result, pregnancy_test_result, sex_activities, cervical_mucus, travel_status, illness_status, created_at, updated_at',
            )
            .eq('user_id', expectedUserId)
            .order('date', ascending: false)
            .limit(365);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
        final List dailyLogsList = dailyLogsResponse as List;
        for (var item in dailyLogsList) {
          final rawDate = (item['date'] ?? '').toString();
          final dateKey = SyncMergeHelper.normalizeDateKey(rawDate);
          if (dateKey.isEmpty) continue;
          final Map<String, dynamic> jsonMap = {
            'date': dateKey,
            'cycleId': item['cycle_id']?.toString(),
            'isPeriodDay': item['is_period_day'] ?? false,
            'periodDayNumber': (item['period_day_number'] as num?)?.toInt(),
            'flow': item['flow'],
            'clots': item['clots'],
            'painLevel': (item['pain_level'] as num?)?.toInt(),
            'symptoms': item['symptoms'] != null
                ? List<String>.from(item['symptoms'])
                : [],
            'medicines': item['medicines'] != null
                ? List<String>.from(item['medicines'])
                : [],
            'weight': (item['weight'] as num?)?.toDouble(),
            'temperature': (item['temperature'] as num?)?.toDouble(),
            'mood': item['mood'],
            'waterIntake': (item['water_intake'] as num?)?.toInt(),
            'sleep': (item['sleep'] as num?)?.toDouble(),
            'activity': item['activity'],
            'notes': item['notes'],
            'libido': item['libido'],
            'lhTestResult': item['lh_test_result'],
            'pregnancyTestResult': item['pregnancy_test_result'],
            'sexActivities': item['sex_activities'] != null
                ? List<String>.from(item['sex_activities'])
                : [],
            'cervicalMucus': item['cervical_mucus'],
            'travelStatus': item['travel_status'],
            'illnessStatus': item['illness_status'],
            'createdAt': item['created_at']?.toString() ?? '',
            'updatedAt': item['updated_at']?.toString() ?? '',
          };
          fetchedDailyLogs.add(DailyLog.fromJson(jsonMap));
        }
      } catch (e) {
        debugPrint("Fetch Daily Logs Error: $e");
      }

      // Timestamp-aware DailyLog merge preserving newer local edits,
      // local-only logs, and preventing duplicate user/date entries.
      final Map<String, DailyLog> mergedDailyLogs =
          SyncMergeHelper.mergeDailyLogs(dailyLogs, fetchedDailyLogs);

      // Reconstruct any missing Cycle spans from contiguous `isPeriodDay` daily logs
      mergedCycles = reconstructCyclesFromDailyLogs(
        mergedCycles,
        mergedDailyLogs,
      );

      if (mergedCycles.isNotEmpty ||
          mergedDailyLogs.isNotEmpty ||
          _hasCompletedOnboardingDevice) {
        _hasCompletedOnboarding = true;
        _hasCompletedOnboardingDevice = true;
      }

      _cachedCycles = mergedCycles;
      _cachedDailyLogs = mergedDailyLogs;
      if (fetchedMoods.isNotEmpty) _cachedMoodLogs = fetchedMoods;

      _cycleController?.syncFromBloomState(
        cycles: mergedCycles,
        dailyLogs: mergedDailyLogs,
        moodLogs: _cachedMoodLogs,
      );
      _bumpReproductiveDataRevision();
      _saveState();
      // Notify immediately so Calendar & Home render restored cycle data without waiting for secondary tables
      notifyListeners();

      // 5. Fetch Journals (isolated)
      try {
        final journalsResponse = await Supabase.instance.client
            .from('journals')
            .select()
            .eq('user_id', expectedUserId)
            .limit(200);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
        final fetchedJournal = (journalsResponse as List)
            .map((json) => JournalEntry.fromJson(json))
            .toList();
        fetchedJournal.sort((a, b) => b.date.compareTo(a.date));
        _journalController?.syncFromBloomState(
          this,
          fetchedJournal,
          _journalThemeId,
          _journalBgImage,
        );
      } catch (e) {
        debugPrint("Fetch Journals Error: $e");
      }

      // 5.5 Fetch Lab Reports
      try {
        final labReportsResponse = await Supabase.instance.client
            .from('lab_report')
            .select()
            .eq('user_id', expectedUserId)
            .order('created_at', ascending: false)
            .limit(50);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;

        final biomarkersResponse = await Supabase.instance.client
            .from('lab_biomarker')
            .select()
            .eq('user_id', expectedUserId)
            .limit(500);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;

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

        final Map<String, LabReport> mergedReports = {
          for (final r in _labReports) r.id: r,
        };
        for (final r in fetchedReports) {
          mergedReports[r.id] = r;
        }
        _labReports = mergedReports.values.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } catch (e) {
        debugPrint("Fetch Lab Reports Error: $e");
      }

      // 6. Flush pending reminder outbox & fetch Reminders (isolated)
      try {
        for (final delId in _pendingDeletedReminderIds.toList()) {
          try {
            await Supabase.instance.client
                .from('reminders_v2')
                .delete()
                .eq('id', delId)
                .eq('user_id', expectedUserId);
            _pendingDeletedReminderIds.remove(delId);
          } catch (_) {}
        }
        for (final upId in _pendingUpsertReminderIds.toList()) {
          final match = _reminders.where((r) => r.id == upId).firstOrNull;
          if (match == null) {
            _pendingUpsertReminderIds.remove(upId);
            continue;
          }
          try {
            await Supabase.instance.client.from('reminders_v2').upsert({
              'id': match.id,
              'user_id': expectedUserId,
              'title': match.title,
              'description': match.description,
              'category': match.category,
              'repeat_interval': match.repeat_interval,
              'scheduled_time': match.scheduled_time,
              'notifications_enabled': match.notifications_enabled,
              'is_active': match.is_active,
              'completed_dates': match.completed_dates,
              'skipped_dates': match.skipped_dates,
              'missed_dates': match.missed_dates,
            });
            _pendingUpsertReminderIds.remove(upId);
          } catch (_) {}
        }

        final remindersResponse = await Supabase.instance.client
            .from('reminders_v2')
            .select(
              'id, title, description, category, repeat_interval, scheduled_time, notifications_enabled, is_active, completed_dates, skipped_dates, missed_dates, created_at',
            )
            .eq('user_id', expectedUserId)
            .limit(100);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
        final cloudReminders = (remindersResponse as List)
            .map((json) => Reminder.fromJson(json))
            .where((r) => !_pendingDeletedReminderIds.contains(r.id))
            .toList();
        final mergedReminders = <String, Reminder>{
          for (final r in cloudReminders) r.id: r,
        };
        for (final pendingId in _pendingUpsertReminderIds) {
          final local = _reminders.where((r) => r.id == pendingId).firstOrNull;
          if (local != null) mergedReminders[local.id] = local;
        }
        _reminders = mergedReminders.values.toList();
      } catch (e) {
        debugPrint("Fetch Reminders Error: $e");
      }

      // 7. Flush pending self-care outbox & fetch Self Care Logs (isolated)
      try {
        for (final delId in _pendingDeletedSelfCareIds.toList()) {
          try {
            await Supabase.instance.client
                .from('self_care_logs')
                .delete()
                .eq('id', delId)
                .eq('user_id', expectedUserId);
            _pendingDeletedSelfCareIds.remove(delId);
          } catch (_) {}
        }
        for (final upId in _pendingUpsertSelfCareIds.toList()) {
          final match = _selfCareLogs.where((s) => s.id == upId).firstOrNull;
          if (match == null) {
            _pendingUpsertSelfCareIds.remove(upId);
            continue;
          }
          try {
            await Supabase.instance.client.from('self_care_logs').upsert({
              'id': match.id,
              'user_id': expectedUserId,
              'activity_name': match.activityName,
              'category': match.category,
              'last_done': match.lastDone,
              'next_due': match.nextDue,
              'frequency_days': match.frequencyDays,
              'photo_urls': match.photoUrls,
              'notes': match.notes,
            });
            _pendingUpsertSelfCareIds.remove(upId);
          } catch (_) {}
        }

        final selfCareResponse = await Supabase.instance.client
            .from('self_care_logs')
            .select()
            .eq('user_id', expectedUserId);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
        final cloudSelfCare = (selfCareResponse as List)
            .map((json) => SelfCareLog.fromJson(json))
            .where((s) => !_pendingDeletedSelfCareIds.contains(s.id))
            .toList();
        final mergedSelfCare = <String, SelfCareLog>{
          for (final s in cloudSelfCare) s.id: s,
        };
        for (final pendingId in _pendingUpsertSelfCareIds) {
          final local = _selfCareLogs.where((s) => s.id == pendingId).firstOrNull;
          if (local != null) mergedSelfCare[local.id] = local;
        }
        _selfCareLogs = mergedSelfCare.values.toList();
      } catch (e) {
        debugPrint("Fetch Self Care Logs Error: $e");
      }

      // 8. Fetch Care Habits (replace map on successful fetch so stale/empty habits never leak)
      try {
        final habitsResponse = await Supabase.instance.client
            .from('care_habits_logs')
            .select()
            .eq('user_id', expectedUserId);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
        final List habitsList = habitsResponse as List;
        final restoredSc = _emptyCareHabitsMap();
        for (var item in habitsList) {
          final habitId = item['habit_id'] as String;
          final dates = item['completed_dates'] != null
              ? List<String>.from(item['completed_dates'])
              : <String>[];
          restoredSc[habitId] = dates;
        }
        _sc = restoredSc;
      } catch (e) {
        debugPrint("Fetch Care Habits Error: $e");
      }

      // 9. Fetch Saved Products
      try {
        final savedProductsResponse = await Supabase.instance.client
            .from('saved_products')
            .select('product_id')
            .eq('user_id', expectedUserId);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
        final List savedList = savedProductsResponse as List;
        _savedProductIds = savedList
            .map((e) => e['product_id'] as String)
            .toList();
      } catch (e) {
        debugPrint("Fetch Saved Products Error: $e");
      }

      // 10. Fetch Assessment History
      try {
        final assessmentsResponse = await Supabase.instance.client
            .from('assessment_results')
            .select()
            .eq('user_id', expectedUserId)
            .order('timestamp', ascending: false);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
        final List assessmentsList = assessmentsResponse as List;
        _assessmentHistory.clear();
        for (var item in assessmentsList) {
          final result = AssessmentResult.fromJson(
            Map<String, dynamic>.from(item),
          );
          if (!_assessmentHistory.containsKey(result.assessmentId)) {
            _assessmentHistory[result.assessmentId] = [];
          }
          _assessmentHistory[result.assessmentId]!.add(result);
        }
        _assessmentController?.syncFromBloomState(this, _assessmentHistory);
      } catch (e) {
        debugPrint("Fetch Assessment Results Error: $e");
      }

      // 11. Fetch Baby Tracking Logs
      try {
        final feedingResponse = await Supabase.instance.client
            .from('baby_feeding_logs')
            .select()
            .eq('user_id', expectedUserId)
            .order('timestamp', ascending: false);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
        final fetchedFeeding = (feedingResponse as List)
            .map((json) => FeedingLog.fromMap(Map<String, dynamic>.from(json)))
            .toList();

        final diaperResponse = await Supabase.instance.client
            .from('baby_diaper_logs')
            .select()
            .eq('user_id', expectedUserId)
            .order('timestamp', ascending: false);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
        final fetchedDiaper = (diaperResponse as List)
            .map((json) => DiaperLog.fromMap(Map<String, dynamic>.from(json)))
            .toList();

        final babySleepResponse = await Supabase.instance.client
            .from('baby_sleep_logs')
            .select()
            .eq('user_id', expectedUserId)
            .order('start_time', ascending: false);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
        _feedingLogs = fetchedFeeding;
        _diaperLogs = fetchedDiaper;
        _babySleepLogs = (babySleepResponse as List)
            .map(
              (json) => BabySleepLog.fromMap(Map<String, dynamic>.from(json)),
            )
            .toList();
      } catch (e) {
        debugPrint("Fetch Baby Logs Error: $e");
      }

      // Keep PregnancyState synchronized with fetched profile & baby logs
      _pregnancyController?.syncFromBloomState(
        isPregnant: _isPregnant,
        pregnancyStartDate: _pregnancyStartDate,
        estimatedDueDate: _estimatedDueDate,
        isDueDateConfirmed: _isDueDateConfirmed,
        pregnancyConfirmationDate: _pregnancyConfirmationDate,
        pregnancyConfirmationMethod: _pregnancyConfirmationMethod,
        isPostpartum: _isPostpartum,
        postpartumStartDate: _postpartumStartDate,
        pregnancySymptoms: _pregnancySymptoms,
        feedingLogs: _feedingLogs,
        diaperLogs: _diaperLogs,
        babySleepLogs: _babySleepLogs,
        pregnancyOutcomes: _pregnancyOutcomes,
      );

      // 12. Fetch Squad / Group Info (isolated)
      try {
        final memberGroupsResponse = await Supabase.instance.client
            .from('group_members')
            .select('group_id')
            .eq('user_id', expectedUserId);
        if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;
        final List groupIds = (memberGroupsResponse as List)
            .map((g) => g['group_id'])
            .toList();

        if (groupIds.isNotEmpty) {
          final activeGroupId = groupIds[0].toString();

          final groupDetails = await Supabase.instance.client
              .from('groups')
              .select()
              .eq('id', activeGroupId)
              .maybeSingle();
          if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;

          final membersResponse = await Supabase.instance.client
              .from('group_members')
              .select('*, profiles(id, name)')
              .eq('group_id', activeGroupId);
          if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;

          final eventsResponse = await Supabase.instance.client
              .from('shared_events')
              .select('*, event_responses(*)')
              .inFilter('group_id', groupIds);
          if (!_isSessionStillCurrent(expectedUserId, sessionGen)) return;

          _squadGroupId = activeGroupId;
          if (groupDetails != null) {
            _squadGroupName = groupDetails['name'] as String;
            _squadInviteCode = groupDetails['invite_code'] as String;
          }

          final List membersData = membersResponse as List;
          _squadMembers = membersData.map((m) {
            final profile = m['profiles'] as Map<String, dynamic>? ?? {};
            return {
              'user_id': m['user_id'],
              'role': m['role'],
              'name': profile['name'] ?? 'Bestie',
            };
          }).toList();

          _friends = _squadMembers.map((m) {
            final isMe = m['user_id'] == expectedUserId;
            return Bestie(
              id: m['user_id'],
              name: m['name'],
              color: isMe ? "#E85D75" : "#F4A261",
              status: isMe ? "You (${m['role']})" : m['role'],
              st: "good",
              on: true,
            );
          }).toList();

          _events = (eventsResponse as List).map((json) {
            Map<String, String> responsesMap = {};
            final List responsesList = json['event_responses'] ?? [];
            for (var resp in responsesList) {
              responsesMap[resp['user_id'].toString()] = resp['status']
                  .toString();
            }
            final Map<String, dynamic> eventJson = Map<String, dynamic>.from(
              json,
            );
            eventJson['responses'] = responsesMap;
            return SharedEvent.fromJson(eventJson);
          }).toList();
          _events.sort((a, b) => b.date.compareTo(a.date));
        }
      } catch (e) {
        debugPrint("Fetch Squad Info Error: $e");
      }
    } catch (e) {
      debugPrint("Fetch User Data Error: $e");
    } finally {
      if (_isSessionStillCurrent(expectedUserId, sessionGen)) {
        _saveState();
        notifyListeners();
      }
    }
  }

  // --- MUTATION SYNC INTEGRATION ---

  Future<bool> logMood({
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

    final newMoods = List<MoodLog>.from(
      _cycleController?.moodLogs ?? _cachedMoodLogs,
    );
    newMoods.removeWhere((m) => m.date == todayStr);
    newMoods.add(newLog);
    newMoods.sort((a, b) => b.date.compareTo(a.date));

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client.from('mood_logs').upsert({
          'id': id,
          'user_id': user.id,
          'log_date': todayStr,
          'mood': mood,
          'energy_level': energy,
          'stress_level': stress,
          'sleep_quality': sleep,
          'notes': notes,
        }, onConflict: 'user_id,log_date');
      } catch (e) {
        debugPrint("Mood Log Supabase Sync Error: $e");
        return false;
      }
    }

    _cachedMoodLogs = newMoods;
    _cycleController?.syncFromBloomState(moodLogs: newMoods);
    await _saveState();
    notifyListeners();
    return true;
  }

  Future<void> addOrUpdateReminderV2(Reminder reminder) async {
    final idx = _reminders.indexWhere((r) => r.id == reminder.id);
    if (idx != -1) {
      _reminders[idx] = reminder;
    } else {
      _reminders.add(reminder);
    }
    _pendingDeletedReminderIds.remove(reminder.id);
    _pendingUpsertReminderIds.add(reminder.id);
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
        _pendingUpsertReminderIds.remove(reminder.id);
        _saveState();
      } catch (e) {
        debugPrint("Reminder Supabase Sync Error (queued in outbox): $e");
      }
    }
  }

  Future<void> deleteReminderV2(String id) async {
    _reminders.removeWhere((r) => r.id == id);
    _pendingUpsertReminderIds.remove(id);
    _pendingDeletedReminderIds.add(id);
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client
            .from('reminders_v2')
            .delete()
            .eq('id', id)
            .eq('user_id', user.id);
        _pendingDeletedReminderIds.remove(id);
        _saveState();
      } catch (e) {
        debugPrint("Reminder Supabase Delete Error (queued tombstone): $e");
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
    _pendingDeletedSelfCareIds.remove(activity.id);
    _pendingUpsertSelfCareIds.add(activity.id);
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
        _pendingUpsertSelfCareIds.remove(activity.id);
        _saveState();
      } catch (e) {
        debugPrint("Self Care Supabase Sync Error (queued in outbox): $e");
      }
    }
  }

  Future<void> deleteSelfCareLog(String id) async {
    _selfCareLogs.removeWhere((s) => s.id == id);
    _pendingUpsertSelfCareIds.remove(id);
    _pendingDeletedSelfCareIds.add(id);
    _saveState();
    notifyListeners();

    final user = currentUser;
    if (user != null) {
      try {
        await Supabase.instance.client
            .from('self_care_logs')
            .delete()
            .eq('id', id)
            .eq('user_id', user.id);
        _pendingDeletedSelfCareIds.remove(id);
        _saveState();
      } catch (e) {
        debugPrint("Self Care Supabase Delete Error (queued tombstone): $e");
      }
    }
  }

  Future<void> signOut() async {
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (e) {
      debugPrint("Supabase signOut error (continuing local wipe): $e");
    }

    // Tear down active Realtime channel on BloomState
    _accountSessionGeneration++;
    _inFlightUserDataFetch = null;
    _partnerChannel?.unsubscribe();
    _partnerChannel = null;
    _cachedUserId = null;

    // Reset all attached domain controllers
    _cycleController?.updateCyclePreferences(5, cycleLength: 28);
    _cycleController?.syncFromBloomState(
      cycles: [],
      dailyLogs: {},
      moodLogs: [],
      cyLen: 28,
      pLen: 5,
      tryingToConceive: false,
    );
    _journalController?.syncFromBloomState(this, [], 'coquette', null);
    _pregnancyController?.clear();
    _partnerController?.reset();
    _yogaController?.clear();
    _assessmentController?.syncFromBloomState(this, {});

    // Clear all user-scoped in-memory state on BloomState
    _name = "Bestie";
    _cachedCycles = [];
    _cachedDailyLogs = {};
    _cachedMoodLogs = [];
    _cachedCyLen = 28;
    _cachedPLen = 5;
    _cachedTryingToConceive = false;
    _friends.clear();
    _events.clear();
    _reminders.clear();
    _selfCareLogs.clear();
    _sc = _emptyCareHabitsMap();
    _savedProductIds.clear();
    _labReports.clear();
    _assessmentHistory.clear();
    _activeSubscription = null;
    _lastPhaseIntroShown = null;
    _journalThemeId = 'coquette';
    _journalBgImage = null;
    _dob = null;
    _joinedDate = null;
    _height = null;
    _weight = null;
    _xp = 0;
    _totalXp = 0;
    _unlockedAchievements.clear();
    _achievementProgress.clear();
    _level = 1;
    _gems = 0;
    _isPregnant = false;
    _pregnancyStartDate = null;
    _pregnancyConfirmationDate = null;
    _estimatedDueDate = null;
    _isDueDateConfirmed = false;
    _pregnancyConfirmationMethod = null;
    _pregnancyOutcomes.clear();
    _pregnancySymptoms.clear();
    _doctorAppointments.clear();
    _feedingLogs.clear();
    _diaperLogs.clear();
    _babySleepLogs.clear();
    _isPostpartum = false;
    _postpartumStartDate = null;
    _yogaHistory.clear();
    _yogaSavedSessions.clear();
    _partner = const PartnerConnection();
    _accountType = null;
    _isPartnerUser = false;
    _isAccountTypeLoading = false;
    _profileLoadError = null;
    _avatarId = null;
    _wellnessProfile = const WellnessProfile();
    _partnerNickname = 'Babe';
    _partnerQuizAnswers.clear();
    _hasCompletedOnboarding = false;
    _hasCompletedOnboardingDevice = false;
    _squadGroupId = null;
    _squadGroupName = null;
    _squadInviteCode = null;
    _squadMembers.clear();

    // Explicitly clear all cached SSOT results (including calendar-day cache)
    // and advance reproductive revision so prior-account data cannot survive sign-out.
    _statisticsCache.reset();
    _pendingDeletedCycleIds.clear();
    _pendingDeletedReminderIds.clear();
    _pendingUpsertReminderIds.clear();
    _pendingDeletedSelfCareIds.clear();
    _pendingUpsertSelfCareIds.clear();
    _localProfileUpdatedAt = null;
    _bumpReproductiveDataRevision();

    // Clear all user-scoped SharedPreferences keys
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("bloom_v2");
    await prefs.remove("onboarding_completed_device");
    await prefs.remove("labReports");
    await prefs.remove("assessmentHistory");
    await prefs.remove("doctor_appointments");
    await prefs.remove("bloom_hydration_settings");
    for (final key in prefs.getKeys().toList()) {
      if (key.startsWith("bloom_hydration_daily_") ||
          key.startsWith("assessment_save_") ||
          key.startsWith("pcos_assessment_save") ||
          key.startsWith("read_notification_ids_") ||
          key.startsWith("viewed_story_ids") ||
          key.startsWith("bloom_daily_stories_viewed_ids") ||
          key.startsWith("privacy_consent_")) {
        await prefs.remove(key);
      }
    }

    notifyListeners();
  }

  /// Permanently deletes the authenticated user's cloud data, files, and auth
  /// account via the `delete-account` Edge Function, then wipes local state.
  Future<String?> deleteAccount() async {
    final user = currentUser;
    if (user == null) {
      await signOut();
      return null;
    }

    try {
      final response = await Supabase.instance.client.functions.invoke(
        'delete-account',
      );
      if (response.status != 200) {
        final msg = (response.data is Map && response.data['error'] != null)
            ? response.data['error'].toString()
            : 'Unable to delete account right now. Please try again.';
        return msg;
      }
    } on FunctionException catch (e) {
      final details = e.details;
      return (details is Map && details['error'] != null)
          ? details['error'].toString()
          : 'Unable to delete account (${e.status}).';
    } catch (e) {
      return 'Could not connect to delete your account. Please try again.';
    }

    await signOut();
    return null;
  }

  @override
  void dispose() {
    _authStateSub?.cancel();
    _authStateSub = null;
    _partnerChannel?.unsubscribe();
    _partnerChannel = null;
    _cycleController?.removeListener(_onCycleControllerChanged);
    _partnerController?.removeListener(_onSubControllerChanged);
    _hydrationState?.removeListener(_onSubControllerChanged);
    _hydrationState?.dispose();
    super.dispose();
  }
}
