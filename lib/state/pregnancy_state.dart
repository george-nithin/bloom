import 'package:flutter/foundation.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/pregnancy_models.dart';
import '../models/pregnancy_week_detail.dart';
import '../models/baby_models.dart';
import '../models/pregnancy_outcome.dart';
import 'safe_change_notifier.dart';

/// Manages pregnancy tracking, baby features, and postpartum state.
/// Extracted from [BloomState] to enable selective rebuilds.
class PregnancyState extends ChangeNotifier with SafeChangeNotifier {
  

  bool _isPregnant = false;
  DateTime? _pregnancyStartDate;
  DateTime? _estimatedDueDate;
  bool _isDueDateConfirmed = false;
  DateTime? _pregnancyConfirmationDate;
  String? _pregnancyConfirmationMethod;
  bool _isPostpartum = false;
  DateTime? _postpartumStartDate;
  List<PregnancySymptom> _pregnancySymptoms = [];
  List<PregnancyWeekDetail> _weekDetails = [];
  final Map<int, PregnancyWeekDetail> _weekDetailCache = {};
  List<PregnancyOutcome> _pregnancyOutcomes = [];

  // Baby features
  List<FeedingLog> _feedingLogs = [];
  List<DiaperLog> _diaperLogs = [];
  List<BabySleepLog> _babySleepLogs = [];

  // ── Getters ──────────────────────────────────────────────────────────────
  bool get isPregnant => _isPregnant;
  DateTime? get pregnancyStartDate => _pregnancyStartDate;
  DateTime? get estimatedDueDate => _estimatedDueDate;
  bool get isDueDateConfirmed => _isDueDateConfirmed;
  DateTime? get pregnancyConfirmationDate => _pregnancyConfirmationDate;
  String? get pregnancyConfirmationMethod => _pregnancyConfirmationMethod;
  bool get isPostpartum => _isPostpartum;
  DateTime? get postpartumStartDate => _postpartumStartDate;
  List<PregnancySymptom> get pregnancySymptoms => _pregnancySymptoms;
  List<PregnancyWeekDetail> get weekDetails => _weekDetails;
  List<PregnancyOutcome> get pregnancyOutcomes => _pregnancyOutcomes;
  List<FeedingLog> get feedingLogs => _feedingLogs;
  List<DiaperLog> get diaperLogs => _diaperLogs;
  List<BabySleepLog> get babySleepLogs => _babySleepLogs;

  int get currentPregnancyWeek {
    if (!_isPregnant || _pregnancyStartDate == null) return 0;
    final now = DateTime.now();
    final startUtc = DateTime.utc(
      _pregnancyStartDate!.year,
      _pregnancyStartDate!.month,
      _pregnancyStartDate!.day,
    );
    final nowUtc = DateTime.utc(now.year, now.month, now.day);
    final days = nowUtc.difference(startUtc).inDays;
    if (days < 0) return 1;
    return (days ~/ 7) + 1;
  }

  PregnancyWeekDetail? weekDetail(int week) => _weekDetailCache[week];

  // ── Mutations ─────────────────────────────────────────────────────────────
  Future<void> updatePregnancyState(bool pregnant, DateTime? startDate) async {
    _isPregnant = pregnant;
    _pregnancyStartDate = startDate;
    notifyListeners();
  }

  void setPostpartum(bool val, DateTime? startDate) {
    _isPostpartum = val;
    _postpartumStartDate = startDate;
    notifyListeners();
  }

  void addPregnancySymptom(PregnancySymptom symptom) {
    _pregnancySymptoms.add(symptom);
    notifyListeners();
  }

  void cacheWeekDetail(int week, PregnancyWeekDetail detail) {
    _weekDetailCache[week] = detail;
    notifyListeners();
  }

  // Baby log mutations
  void addFeedingLog(FeedingLog log) { _feedingLogs.insert(0, log); notifyListeners(); }
  void removeFeedingLog(String id) { _feedingLogs.removeWhere((l) => l.id == id); notifyListeners(); }
  void addDiaperLog(DiaperLog log) { _diaperLogs.insert(0, log); notifyListeners(); }
  void removeDiaperLog(String id) { _diaperLogs.removeWhere((l) => l.id == id); notifyListeners(); }
  void addBabySleepLog(BabySleepLog log) { _babySleepLogs.insert(0, log); notifyListeners(); }
  void removeBabySleepLog(String id) { _babySleepLogs.removeWhere((l) => l.id == id); notifyListeners(); }

  // ── Serialisation ─────────────────────────────────────────────────────────
  Map<String, dynamic> toJson() => {
    'isPregnant': _isPregnant,
    'pregnancyStartDate': _pregnancyStartDate?.toIso8601String(),
    'estimatedDueDate': _estimatedDueDate?.toIso8601String(),
    'isDueDateConfirmed': _isDueDateConfirmed,
    'pregnancyConfirmationDate': _pregnancyConfirmationDate?.toIso8601String(),
    'pregnancyConfirmationMethod': _pregnancyConfirmationMethod,
    'isPostpartum': _isPostpartum,
    'postpartumStartDate': _postpartumStartDate?.toIso8601String(),
    'pregnancySymptoms': _pregnancySymptoms.map((s) => s.toJson()).toList(),
    'feedingLogs': _feedingLogs.map((l) => l.toJson()).toList(),
    'diaperLogs': _diaperLogs.map((l) => l.toJson()).toList(),
    'babySleepLogs': _babySleepLogs.map((l) => l.toJson()).toList(),
  };

  void fromJson(Map<String, dynamic> json) {
    _isPregnant = json['isPregnant'] as bool? ?? false;
    final psDate = json['pregnancyStartDate'];
    _pregnancyStartDate = psDate != null ? DateTime.tryParse(psDate) : null;
    final edd = json['estimatedDueDate'];
    _estimatedDueDate = edd != null ? DateTime.tryParse(edd) : null;
    _isDueDateConfirmed = json['isDueDateConfirmed'] as bool? ?? false;
    final confDate = json['pregnancyConfirmationDate'];
    _pregnancyConfirmationDate = confDate != null ? DateTime.tryParse(confDate) : null;
    _pregnancyConfirmationMethod = json['pregnancyConfirmationMethod'] as String?;
    _isPostpartum = json['isPostpartum'] as bool? ?? false;
    final ppDate = json['postpartumStartDate'];
    _postpartumStartDate = ppDate != null ? DateTime.tryParse(ppDate) : null;
    if (json['pregnancySymptoms'] != null) {
      _pregnancySymptoms = (json['pregnancySymptoms'] as List).map((e) => PregnancySymptom.fromJson(e)).toList();
    }
    if (json['feedingLogs'] != null) {
      _feedingLogs = (json['feedingLogs'] as List).map((e) => FeedingLog.fromJson(e)).toList();
    }
    if (json['diaperLogs'] != null) {
      _diaperLogs = (json['diaperLogs'] as List).map((e) => DiaperLog.fromJson(e)).toList();
    }
    if (json['babySleepLogs'] != null) {
      _babySleepLogs = (json['babySleepLogs'] as List).map((e) => BabySleepLog.fromJson(e)).toList();
    }
    notifyListeners();
  }

  void clear() {
    _isPregnant = false;
    _pregnancyStartDate = null;
    _estimatedDueDate = null;
    _isDueDateConfirmed = false;
    _pregnancyConfirmationDate = null;
    _pregnancyConfirmationMethod = null;
    _isPostpartum = false;
    _postpartumStartDate = null;
    _pregnancyOutcomes.clear();
    _pregnancySymptoms.clear();
    _feedingLogs.clear();
    _diaperLogs.clear();
    _babySleepLogs.clear();
    _weekDetailCache.clear();
    notifyListeners();
  }

  // ── Supabase sync ─────────────────────────────────────────────────────────
  Future<void> fetchPregnancyData(String userId) async {
    try {
      final client = Supabase.instance.client;
      final res = await client
          .from('pregnancy_symptoms')
          .select()
          .eq('user_id', userId)
          .order('logged_at', ascending: false);
      _pregnancySymptoms = (res as List).map((e) => PregnancySymptom.fromJson(e)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('PregnancyState.fetchPregnancyData: $e');
    }
  }

  // ── Sync bridge ───────────────────────────────────────────────────────────
  void syncFromBloomState({
    bool? isPregnant,
    DateTime? pregnancyStartDate,
    DateTime? estimatedDueDate,
    bool? isDueDateConfirmed,
    DateTime? pregnancyConfirmationDate,
    String? pregnancyConfirmationMethod,
    bool clearMetadataWhenNotPregnant = true,
    bool? isPostpartum,
    DateTime? postpartumStartDate,
    List<PregnancySymptom>? symptoms,
    List<PregnancySymptom>? pregnancySymptoms,
    List<FeedingLog>? feedingLogs,
    List<DiaperLog>? diaperLogs,
    List<BabySleepLog>? babySleepLogs,
    List<PregnancyOutcome>? pregnancyOutcomes,
  }) {
    if (isPregnant != null) _isPregnant = isPregnant;
    if (pregnancyStartDate != null || isPregnant == false) {
      _pregnancyStartDate = pregnancyStartDate;
    }
    if (estimatedDueDate != null || (isPregnant == false && clearMetadataWhenNotPregnant)) {
      _estimatedDueDate = estimatedDueDate;
    }
    if (isDueDateConfirmed != null) {
      _isDueDateConfirmed = isDueDateConfirmed;
    } else if (isPregnant == false && clearMetadataWhenNotPregnant) {
      _isDueDateConfirmed = false;
    }
    if (pregnancyConfirmationDate != null || (isPregnant == false && clearMetadataWhenNotPregnant)) {
      _pregnancyConfirmationDate = pregnancyConfirmationDate;
    }
    if (pregnancyConfirmationMethod != null || (isPregnant == false && clearMetadataWhenNotPregnant)) {
      _pregnancyConfirmationMethod = pregnancyConfirmationMethod;
    }
    if (isPostpartum != null) _isPostpartum = isPostpartum;
    if (postpartumStartDate != null || isPostpartum == false) {
      _postpartumStartDate = postpartumStartDate;
    }
    final resolvedSymptoms = pregnancySymptoms ?? symptoms;
    if (resolvedSymptoms != null) _pregnancySymptoms = List.from(resolvedSymptoms);
    if (feedingLogs != null) _feedingLogs = List.from(feedingLogs);
    if (diaperLogs != null) _diaperLogs = List.from(diaperLogs);
    if (babySleepLogs != null) _babySleepLogs = List.from(babySleepLogs);
    if (pregnancyOutcomes != null) _pregnancyOutcomes = List.from(pregnancyOutcomes);
    notifyListeners();
  }

  }
