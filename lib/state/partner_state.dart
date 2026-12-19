import 'dart:async';
import 'package:flutter/foundation.dart';
import '../domain/reproductive/reproductive.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cycle.dart';
import 'bloom_state.dart';
import '../models/account_type.dart';
import '../models/partner_model.dart';
import '../models/partner_quiz_model.dart';
import 'safe_change_notifier.dart';

/// Manages partner related state and bidirectional real-time synchronization.
class PartnerState extends ChangeNotifier with SafeChangeNotifier {
  BloomState? _bloomState;

  PartnerConnection _partner = const PartnerConnection();
  PartnerPrivacyLoadState _privacyLoadState = PartnerPrivacyLoadState.notLoaded;
  String? _lastPrivacySyncError;
  String? _lastPairingError;
  int _sessionGeneration = 0;

  @visibleForTesting
  Future<Map<String, dynamic>> Function(String code)? acceptPairingRpcOverride;
  final Future<void> Function(Map<String, dynamic> payload)?
      _privacyUpsertOverride;
  bool _isPartnerUser = false;

  PartnerState({
    Future<void> Function(Map<String, dynamic> payload)? privacyUpsertOverride,
  }) : _privacyUpsertOverride = privacyUpsertOverride;
  String _partnerNickname = 'Babe';
  Map<String, QuizAnswer> _partnerQuizAnswers = {};

  PartnerNudgeEvent? _latestNudge;
  PartnerNudgeEvent? get latestNudge => _latestNudge;

  RealtimeChannel? _pairingsChannel;
  RealtimeChannel? _chatBroadcastChannel;
  RealtimeChannel? _partnerDataChannel;
  Timer? _livenessTimer;
  String? _subscribedCode;
  String? _subscribedPartnerUserId;

  final List<SentPartnerGift> _sentPartnerGifts = [];
  List<SentPartnerGift> get sentPartnerGifts =>
      List.unmodifiable(_sentPartnerGifts);

  PartnerConnection get partner => _partner;
  PartnerPrivacyLoadState get privacyLoadState => _privacyLoadState;
  String? get lastPrivacySyncError => _lastPrivacySyncError;
  String? get lastPairingError => _lastPairingError;
  @visibleForTesting
  int get sessionGeneration => _sessionGeneration;
  bool get isPartnerUser => _isPartnerUser;
  String get partnerNickname => _partner.partnerName?.isNotEmpty == true
      ? _partner.partnerName!
      : _partnerNickname;
  QuizAnswer? getQuizAnswer(String quizId) => _partnerQuizAnswers[quizId];

  PartnerStatus get partnerStatus {
    if (_partner.status == PartnerStatus.waitingForPartner &&
        _partner.isCodeExpired) {
      return PartnerStatus.notConnected;
    }
    return _partner.status;
  }

  bool get hasPartner => _partner.status == PartnerStatus.connected;

  void clearLatestNudge() {
    _latestNudge = null;
    notifyListeners();
  }

  void syncFromBloomState(
    BloomState bloomState,
    PartnerConnection partner,
    bool isPartnerUser,
    String partnerNickname,
    Map<String, QuizAnswer> partnerQuizAnswers,
  ) {
    _bloomState = bloomState;
    // Only overwrite local connection if incoming has higher connectivity or we are empty
    if (_partner.status == PartnerStatus.notConnected ||
        partner.status != PartnerStatus.notConnected) {
      final sanitizedData = partner.partnerData != null
          ? applyPrivacyFilter(
              partner.partnerData!,
              partner.privacy,
              loadState: isPartnerUser
                  ? _privacyLoadState
                  : PartnerPrivacyLoadState.loaded,
            )
          : null;
      _partner = partner.copyWith(partnerData: sanitizedData);
    }
    _isPartnerUser = isPartnerUser;
    _partnerNickname = partnerNickname;
    _partnerQuizAnswers = Map.from(partnerQuizAnswers);

    _initRealtimeSubscriptions();
    notifyListeners();
  }

  void setPartnerConnection(PartnerConnection connection) {
    _partner = connection;
    _bloomState?.setPartner(_partner);
    _initRealtimeSubscriptions();
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Realtime & Subscriptions
  // ─────────────────────────────────────────────────────────────────────────

  void _initRealtimeSubscriptions() {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;

      // 1. Listen for partner_pairings table changes (pairing created, accepted, cancelled)
      if (_pairingsChannel == null) {
        try {
          _pairingsChannel = Supabase.instance.client
              .channel('partner_pairings_feed_${user.id}')
              .onPostgresChanges(
                event: PostgresChangeEvent.all,
                schema: 'public',
                table: 'partner_pairings',
                callback: (payload) {
                  final newRecord = payload.newRecord;
                  final oldRecord = payload.oldRecord;

                  if (payload.eventType == PostgresChangeEvent.delete) {
                    final creator = oldRecord['creator_id'] as String?;
                    final receiver = oldRecord['receiver_id'] as String?;
                    if (creator == user.id || receiver == user.id) {
                      _handleRemoteDisconnect();
                    }
                    return;
                  }

                  if (newRecord.isNotEmpty) {
                    final creator = newRecord['creator_id'] as String?;
                    final receiver = newRecord['receiver_id'] as String?;
                    if (creator == user.id || receiver == user.id) {
                      final status = newRecord['status'] as String?;
                      if (status == 'connected') {
                        _syncPartnerConnection();
                      } else if (status == 'waiting' &&
                          _partner.status != PartnerStatus.connected) {
                        _syncPartnerConnection();
                      }
                    }
                  }
                },
              )
              .subscribe();
        } catch (e) {
          debugPrint('Error subscribing to partner_pairings: $e');
        }
      }

      // 2. Setup Broadcast Channel for Chat / Hugs / Quiz / Gifts
      final activeCode = _partner.myCode ?? _partner.partnerCode;
      if (activeCode != null &&
          activeCode.isNotEmpty &&
          activeCode != _subscribedCode) {
        _subscribedCode = activeCode;
        _chatBroadcastChannel?.unsubscribe();
        try {
          _chatBroadcastChannel = Supabase.instance.client
              .channel('partner_room_$activeCode')
              .onBroadcast(
                event: 'partner_nudge',
                callback: (payload) {
                  final senderId = payload['senderId'] as String?;
                  if (senderId != user.id) {
                    _latestNudge = PartnerNudgeEvent.fromJson(
                      Map<String, dynamic>.from(payload),
                    );
                    if (_partner.partnerData != null) {
                      _partner = _partner.copyWith(
                        partnerData: _partner.partnerData!.copyWith(
                          missYouCount: _partner.partnerData!.missYouCount + 1,
                        ),
                      );
                      _bloomState?.setPartner(_partner);
                    }
                    notifyListeners();
                  }
                },
              )
              .onBroadcast(
                event: 'partner_gift',
                callback: (payload) {
                  final senderId = payload['senderId'] as String?;
                  if (senderId != user.id) {
                    _latestNudge = PartnerNudgeEvent.fromJson(
                      Map<String, dynamic>.from(payload),
                    );
                    final extra = payload['extra'] as Map<String, dynamic>?;
                    if (extra != null) {
                      final incomingGift = SentPartnerGift(
                        id: 'g_${DateTime.now().millisecondsSinceEpoch}',
                        giftId: '',
                        giftName: extra['giftName'] as String? ?? 'Gift',
                        price: extra['price'] as String? ?? '',
                        note: extra['note'] as String? ?? '',
                        senderName:
                            payload['senderName'] as String? ?? 'Partner',
                        sentAt: DateTime.now(),
                      );
                      _sentPartnerGifts.insert(0, incomingGift);
                      _bloomState?.addSentPartnerGift(incomingGift);
                    }
                    notifyListeners();
                  }
                },
              )
              .onBroadcast(
                event: 'partner_quiz',
                callback: (payload) {
                  final senderId = payload['senderId'] as String?;
                  final quizId = payload['quizId'] as String?;
                  final answer = payload['answer'] as String?;
                  if (senderId != user.id && quizId != null && answer != null) {
                    final existing = _partnerQuizAnswers[quizId];
                    _partnerQuizAnswers[quizId] = QuizAnswer(
                      quizId: quizId,
                      userAnswer: existing?.userAnswer ?? '',
                      partnerAnswer: answer,
                      userAnsweredAt:
                          existing?.userAnsweredAt ?? DateTime.now(),
                      partnerAnsweredAt: DateTime.now(),
                    );
                    _latestNudge = PartnerNudgeEvent(
                      senderId: senderId ?? '',
                      senderName: _partner.partnerName ?? 'Partner',
                      message: 'Answered today\'s quiz: "$answer"',
                      type: 'quiz',
                      timestamp: DateTime.now(),
                    );
                    notifyListeners();
                  }
                },
              )
              .onBroadcast(
                event: 'partner_health_update',
                callback: (payload) {
                  final senderId = payload['senderId'] as String?;
                  if (senderId != user.id) {
                    final partnerId = _partner.partnerUserId;
                    if (partnerId != null && partnerId.isNotEmpty) {
                      fetchPartnerData(partnerId);
                    }
                  }
                },
              )
              .subscribe();
        } catch (e) {
          debugPrint('Error subscribing to partner broadcast channel: $e');
        }
      }

      // 3. Fallback liveness polling while waiting for partner
      if (_partner.status == PartnerStatus.waitingForPartner) {
        _livenessTimer?.cancel();
        _livenessTimer = Timer.periodic(const Duration(seconds: 3), (_) {
          if (_partner.status == PartnerStatus.waitingForPartner) {
            _syncPartnerConnection();
          } else {
            _livenessTimer?.cancel();
          }
        });
      } else {
        _livenessTimer?.cancel();
      }
    } catch (e) {
      debugPrint('PartnerState._initRealtimeSubscriptions error: $e');
    }
  }

  @visibleForTesting
  void handleRemoteDisconnectForTesting() => _handleRemoteDisconnect();

  void _handleRemoteDisconnect() {
    _sessionGeneration++;
    _privacyLoadState = PartnerPrivacyLoadState.notLoaded;
    _lastPrivacySyncError = null;
    _partner = const PartnerConnection();
    _bloomState?.setPartner(_partner);
    _subscribedCode = null;
    _subscribedPartnerUserId = null;
    _partnerQuizAnswers.clear();
    _sentPartnerGifts.clear();
    _latestNudge = null;
    _chatBroadcastChannel?.unsubscribe();
    _chatBroadcastChannel = null;
    _partnerDataChannel?.unsubscribe();
    _partnerDataChannel = null;
    notifyListeners();
  }

  /// Builds an explicit, minimal column projection for partner `daily_logs`
  /// queries based on [privacy]. Never selects raw biomarkers (`temperature`,
  /// `cervical_mucus`, `lh_test_result`, `pregnancy_test_result`).
  ///
  /// Returns an empty string when no daily-log permission is enabled so the
  /// query is skipped entirely.
  static String buildDailyLogSelectColumns(PartnerPrivacySettings privacy) {
    final cols = <String>[];
    if (privacy.showMoment) cols.add('mood');
    if (privacy.showSexDrive) cols.add('libido');
    if (privacy.showSymptoms) cols.add('symptoms');
    if (privacy.showWaterIntake) cols.add('water_intake');
    if (privacy.showJournal) cols.add('notes');
    if (privacy.showMedications) cols.add('medicines');
    if (cols.isEmpty) return '';
    return ['date', ...cols].join(', ');
  }

  /// Builds an explicit, minimal column projection for partner `profiles`
  /// queries based on [privacy] and [loadState]. Never uses `SELECT *`.
  static String buildProfileSelectColumns(
    PartnerPrivacySettings privacy,
    PartnerPrivacyLoadState loadState,
  ) {
    final cols = <String>['id', 'name'];
    if (loadState != PartnerPrivacyLoadState.loaded) {
      return cols.join(', ');
    }
    if (privacy.showPregnancy || privacy.showCyclePhase) {
      cols.add('is_pregnant');
    }
    if (privacy.showPregnancy) {
      cols.add('pregnancy_start_date');
    }
    if (privacy.showCyclePhase) {
      cols.addAll(['cy_len', 'p_len']);
    }
    return cols.join(', ');
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Partner Operations
  // ─────────────────────────────────────────────────────────────────────────

  /// Resolves remote privacy settings from a Supabase fetch outcome.
  ///
  /// Fails closed (`PartnerPrivacySettings.failClosed()`, `unavailable`) on
  /// errors, RLS denials, null/empty rows, or rows with no recognized keys.
  static ({PartnerPrivacySettings settings, PartnerPrivacyLoadState loadState})
  resolvePrivacyFromFetch({
    Map<String, dynamic>? row,
    Object? error,
  }) {
    if (error != null ||
        row == null ||
        row.isEmpty ||
        !PartnerPrivacySettings.hasRecognizedKeys(row)) {
      return (
        settings: const PartnerPrivacySettings.failClosed(),
        loadState: PartnerPrivacyLoadState.unavailable,
      );
    }
    return (
      settings: PartnerPrivacySettings.fromSupabaseJson(row),
      loadState: PartnerPrivacyLoadState.loaded,
    );
  }

  /// Enforces [privacy] against an existing [PartnerData] snapshot at the
  /// state boundary so cached/refreshed partner data can never retain
  /// restricted reproductive or personal fields after a permission change.
  static PartnerData applyPrivacyFilter(
    PartnerData data,
    PartnerPrivacySettings privacy, {
    PartnerPrivacyLoadState loadState = PartnerPrivacyLoadState.loaded,
  }) {
    final effective = loadState == PartnerPrivacyLoadState.loaded
        ? privacy
        : const PartnerPrivacySettings.failClosed();

    final bool exposePregnancy = effective.showPregnancy && data.isPregnant;
    final bool exposeCycle = effective.showCyclePhase && !data.isPregnant;
    final bool exposeFertility =
        exposeCycle && effective.showPregnancyChance;

    return PartnerData(
      name: data.name,
      email: data.email,
      cyclePhase: exposePregnancy
          ? 'Pregnancy'
          : (exposeCycle ? data.cyclePhase : 'Unknown'),
      cycleDay: exposeCycle ? data.cycleDay : 0,
      cycleLength: exposeCycle ? data.cycleLength : 28,
      nextPeriodDate: exposeCycle ? data.nextPeriodDate : null,
      pregnancyChance: exposeFertility ? data.pregnancyChance : 0.0,
      ovulationDaysLeft: exposeFertility ? data.ovulationDaysLeft : null,
      moment: effective.showMoment ? data.moment : null,
      recentMoods: effective.showMoment ? data.recentMoods : const {},
      sexDrive: effective.showSexDrive ? data.sexDrive : null,
      symptoms: effective.showSymptoms ? data.symptoms : const [],
      waterIntakeMl: effective.showWaterIntake ? data.waterIntakeMl : 0,
      waterGoalMl: effective.showWaterIntake ? data.waterGoalMl : 2000,
      medications: effective.showMedications ? data.medications : const [],
      journalSnippet: effective.showJournal ? data.journalSnippet : null,
      cravings: effective.showCravings ? data.cravings : const [],
      isPregnant: exposePregnancy,
      pregnancyWeek: exposePregnancy ? data.pregnancyWeek : null,
      pregnancyDueDate: exposePregnancy ? data.pregnancyDueDate : null,
      babySizeComparison: exposePregnancy ? data.babySizeComparison : null,
      appointments: effective.showAppointments ? data.appointments : const [],
      missYouCount: data.missYouCount,
    );
  }

  /// Pure, deterministic builder used by [fetchPartnerData] to assemble
  /// partner-facing [PartnerData] from raw profile/period/log sources while
  /// enforcing [privacy] and [loadState] at the data boundary.
  static PartnerData buildPartnerDataFromSources({
    required PartnerPrivacySettings privacy,
    required PartnerPrivacyLoadState loadState,
    Map<String, dynamic>? profileRow,
    Map<String, dynamic>? latestPeriodRow,
    Map<String, dynamic>? dailyLogRow,
    Map<String, String> recentMoods = const {},
    List<PartnerCraving> cravings = const [],
    List<PartnerAppointment> appointments = const [],
    int missYouCount = 0,
    CalendarDate? asOf,
  }) {
    final effective = loadState == PartnerPrivacyLoadState.loaded
        ? privacy
        : const PartnerPrivacySettings.failClosed();

    final String name =
        profileRow?['name'] as String? ??
        profileRow?['full_name'] as String? ??
        'Partner';
    final String? email = profileRow?['email'] as String?;
    final bool rawIsPregnant = profileRow?['is_pregnant'] as bool? ?? false;
    final int userCyLen = (profileRow?['cy_len'] as num?)?.toInt() ?? 28;
    final int userPLen = (profileRow?['p_len'] as num?)?.toInt() ?? 5;

    DateTime? pregnancyStartDate;
    if (profileRow?['pregnancy_start_date'] != null) {
      pregnancyStartDate = DateTime.tryParse(
        profileRow!['pregnancy_start_date'].toString(),
      );
    }

    bool isPregnant = false;
    int? pregnancyWeek;
    String? dueDate;
    String cyclePhase = 'Unknown';
    int cycleDay = 0;
    String? nextPeriodDate;
    int? ovulationDaysLeft;
    double pregnancyChance = 0.0;

    if (rawIsPregnant) {
      if (effective.showPregnancy) {
        isPregnant = true;
        cyclePhase = 'Pregnancy';
        dueDate = profileRow?['due_date'] as String?;
        pregnancyWeek = (profileRow?['pregnancy_week'] as num?)?.toInt();
        if (pregnancyStartDate != null) {
          final computed = computePregnancyMetrics(
            pregnancyStartDate,
            now: asOf != null ? DateTime(asOf.year, asOf.month, asOf.day) : null,
          );
          pregnancyWeek = computed.week;
          dueDate ??= computed.dueDateLabel;
        } else {
          pregnancyWeek ??= 1;
        }
      }
      // When rawIsPregnant is true and showPregnancy is false, keep pregnancy
      // fields hidden and do NOT fabricate menstrual cycle predictions.
    } else if (effective.showCyclePhase && latestPeriodRow != null) {
      final rawStart = (latestPeriodRow['start_date'] ?? latestPeriodRow['date'])
          ?.toString()
          .split('T')
          .first;
      final lastDate = rawStart != null ? DateTime.tryParse(rawStart) : null;
      if (lastDate != null) {
        final metrics = computeMenstrualMetrics(
          lastPeriodStart: lastDate,
          cycleLength: userCyLen,
          periodLength: userPLen,
          now: asOf != null ? DateTime(asOf.year, asOf.month, asOf.day) : null,
        );
        cycleDay = metrics.cycleDay;
        cyclePhase = metrics.phase;
        nextPeriodDate = metrics.nextPeriodDate;
        if (effective.showPregnancyChance) {
          ovulationDaysLeft = metrics.ovulationDaysLeft;
          pregnancyChance = metrics.pregnancyChance;
        }
      }
    }

    String? moment;
    String? sexDrive;
    List<String> symptoms = const [];
    int waterIntakeMl = 0;
    int waterGoalMl = 2000;
    String? journalSnippet;
    List<String> medications = const [];

    if (dailyLogRow != null) {
      if (effective.showMoment) moment = dailyLogRow['mood'] as String?;
      if (effective.showSexDrive) {
        sexDrive =
            dailyLogRow['sex_drive'] as String? ??
            dailyLogRow['libido'] as String?;
      }
      if (effective.showSymptoms && dailyLogRow['symptoms'] is List) {
        symptoms = List<String>.from(dailyLogRow['symptoms'] as List);
      }
      if (effective.showWaterIntake) {
        waterIntakeMl =
            (dailyLogRow['water_intake'] as num?)?.toInt() ??
            (dailyLogRow['water_intake_ml'] as num?)?.toInt() ??
            0;
        waterGoalMl =
            (dailyLogRow['water_goal_ml'] as num?)?.toInt() ?? 2000;
      }
      if (effective.showJournal) {
        final rawNotes = dailyLogRow['notes'];
        String? noteText;
        if (rawNotes is String && rawNotes.isNotEmpty) {
          noteText = rawNotes;
        } else if (rawNotes is List && rawNotes.isNotEmpty) {
          final first = rawNotes.first;
          if (first is Map && first['text'] != null) {
            noteText = first['text'].toString();
          } else {
            noteText = first.toString();
          }
        }
        if (noteText != null && noteText.isNotEmpty) {
          journalSnippet = noteText.length > 80
              ? '${noteText.substring(0, 80)}…'
              : noteText;
        }
      }
      if (effective.showMedications) {
        final rawMeds = dailyLogRow['medications'] ?? dailyLogRow['medicines'];
        if (rawMeds is List) {
          medications = List<String>.from(rawMeds);
        }
      }
    }

    return PartnerData(
      name: name,
      email: email,
      cyclePhase: cyclePhase,
      cycleDay: cycleDay,
      cycleLength: effective.showCyclePhase && !rawIsPregnant ? userCyLen : 28,
      nextPeriodDate: nextPeriodDate,
      pregnancyChance: pregnancyChance,
      ovulationDaysLeft: ovulationDaysLeft,
      moment: moment,
      recentMoods: effective.showMoment
          ? Map<String, String>.from(recentMoods)
          : const {},
      sexDrive: sexDrive,
      symptoms: symptoms,
      waterIntakeMl: waterIntakeMl,
      waterGoalMl: waterGoalMl,
      medications: medications,
      journalSnippet: journalSnippet,
      cravings: effective.showCravings ? cravings : const [],
      isPregnant: isPregnant,
      pregnancyWeek: pregnancyWeek,
      pregnancyDueDate: dueDate,
      appointments: effective.showAppointments ? appointments : const [],
      missYouCount: missYouCount,
    );
  }

  Future<bool> updatePartnerPrivacy(PartnerPrivacySettings settings) async {
    _privacyLoadState = PartnerPrivacyLoadState.loaded;
    _lastPrivacySyncError = null;
    final sanitizedData = _partner.partnerData != null
        ? applyPrivacyFilter(
            _partner.partnerData!,
            settings,
            loadState: PartnerPrivacyLoadState.loaded,
          )
        : null;
    _partner = _partner.copyWith(
      privacy: settings,
      partnerData: sanitizedData,
    );
    _bloomState?.setPartner(_partner);
    notifyListeners();

    if (_privacyUpsertOverride != null) {
      try {
        await _privacyUpsertOverride!({
          'user_id': 'test_user',
          ...settings.toSupabaseJson(),
        });
        return true;
      } catch (e) {
        _lastPrivacySyncError = e.toString();
        debugPrint('Error updating privacy settings (override): $e');
        notifyListeners();
        return false;
      }
    }

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return true;
      await Supabase.instance.client.from('partner_privacy_settings').upsert({
        'user_id': user.id,
        ...settings.toSupabaseJson(),
      });
      return true;
    } catch (e) {
      _lastPrivacySyncError = e.toString();
      debugPrint('Error updating privacy settings (snake_case): $e');
      notifyListeners();
      return false;
    }
  }

  Future<bool> completePartnerOnboarding(
    String code,
    String myName,
    String partnerLabel,
  ) async {
    _lastPairingError = null;
    final cleanCode = code.trim().toUpperCase();
    final cleanMyName = myName.trim();
    final cleanPartnerLabel = partnerLabel.trim();

    if (cleanMyName.isEmpty) {
      _lastPairingError = 'Please enter your name.';
      notifyListeners();
      return false;
    }
    if (cleanPartnerLabel.isEmpty) {
      _lastPairingError = "Please enter your partner's name.";
      notifyListeners();
      return false;
    }
    if (cleanCode.length != 6) {
      _lastPairingError = 'Please enter a valid 6-digit partner code.';
      notifyListeners();
      return false;
    }

    try {
      // 1. Permanently persist account_type = 'partner' (with id, name, account_type)
      //    BEFORE invoking the pairing RPC so accept_partner_pairing() validates
      //    the caller's authoritative server role as 'partner'.
      if (_bloomState == null) {
        _lastPairingError = 'Unable to save your Partner profile right now.';
        notifyListeners();
        return false;
      }

      final assignResult = await _bloomState!.assignAccountType(
        AccountType.partner,
        displayName: cleanMyName,
      );
      if (!assignResult.ok) {
        _lastPairingError =
            assignResult.error ?? 'Could not save your Partner account type.';
        notifyListeners();
        return false;
      }

      // 2. Invoke partner pairing (accept_partner_pairing RPC).
      final success = await enterPartnerCode(
        cleanCode,
        cleanPartnerLabel,
        joiningAsPartner: true,
      );
      if (!success) {
        _lastPairingError ??= 'Invalid or expired pairing code. Please try again.';
        notifyListeners();
        return false;
      }

      _isPartnerUser = true;

      // 3. Only after confirmed pairing, update profile name, nickname, and
      //    mark onboarding complete.
      _bloomState!.setPartnerNickname(
        cleanPartnerLabel,
        updatedConnection: _partner,
      );
      _bloomState!.updateName(cleanMyName);
      _bloomState!.completeOnboarding();

      _initRealtimeSubscriptions();
      notifyListeners();
      return true;
    } catch (e) {
      _lastPairingError = e.toString().replaceFirst('Exception: ', '').trim();
      debugPrint('Error in completePartnerOnboarding: $_lastPairingError');
      notifyListeners();
      rethrow;
    }
  }

  Future<void> sendPartnerMessage(String message, String type) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null || _partner.status != PartnerStatus.connected) return;

    final activeCode = _partner.myCode ?? _partner.partnerCode;
    final senderName = _bloomState?.name.isNotEmpty == true
        ? _bloomState!.name
        : 'Partner';

    // Optimistically bump count
    if (_partner.partnerData != null) {
      _partner = _partner.copyWith(
        partnerData: PartnerData(
          name: _partner.partnerData!.name,
          cyclePhase: _partner.partnerData!.cyclePhase,
          cycleDay: _partner.partnerData!.cycleDay,
          missYouCount: _partner.partnerData!.missYouCount + 1,
        ),
      );
      _bloomState?.setPartner(_partner);
      notifyListeners();
    }

    // 1. Send via Realtime Broadcast Channel (instant sub-100ms sync)
    if (_chatBroadcastChannel != null) {
      try {
        await _chatBroadcastChannel!.sendBroadcastMessage(
          event: 'partner_nudge',
          payload: {
            'senderId': user.id,
            'senderName': senderName,
            'message': message,
            'type': type,
            'timestamp': DateTime.now().toIso8601String(),
          },
        );
      } catch (e) {
        debugPrint('Error sending realtime broadcast nudge: $e');
      }
    }

    // 2. Persist miss_you_count in partner_pairings table
    try {
      if (activeCode != null) {
        final res = await Supabase.instance.client
            .from('partner_pairings')
            .select('miss_you_count')
            .eq('pairing_code', activeCode)
            .maybeSingle();
        final currentCount = (res?['miss_you_count'] as num?)?.toInt() ?? 0;
        await Supabase.instance.client
            .from('partner_pairings')
            .update({'miss_you_count': currentCount + 1})
            .eq('pairing_code', activeCode);
      }
    } catch (e) {
      debugPrint('Error updating miss_you_count in DB: $e');
    }
  }

  Future<void> updatePartnerNickname(String nickname) async {
    final trimmed = nickname.trim();
    if (trimmed.isEmpty) return;
    _partnerNickname = trimmed;
    _partner = _partner.copyWith(partnerName: trimmed);
    // Persist partner nickname in partner-specific state only.
    // Never write partner nickname to profiles.full_name (which is the
    // authenticated user's own profile name).
    _bloomState?.setPartnerNickname(trimmed, updatedConnection: _partner);
    notifyListeners();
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
    notifyListeners();

    final user = Supabase.instance.client.auth.currentUser;
    if (_chatBroadcastChannel != null && user != null) {
      try {
        await _chatBroadcastChannel!.sendBroadcastMessage(
          event: 'partner_quiz',
          payload: {'senderId': user.id, 'quizId': quizId, 'answer': answer},
        );
      } catch (_) {}
    }
  }

  Future<void> sendPartnerGift(PartnerGiftItem gift, String note) async {
    final senderName = _bloomState?.name.isNotEmpty == true
        ? _bloomState!.name
        : 'Partner';
    final sent = SentPartnerGift(
      id: 'g_${DateTime.now().millisecondsSinceEpoch}',
      giftId: gift.id,
      giftName: gift.name,
      price: gift.price,
      note: note,
      senderName: senderName,
      sentAt: DateTime.now(),
    );
    _sentPartnerGifts.insert(0, sent);
    _bloomState?.addSentPartnerGift(sent);
    notifyListeners();

    final user = Supabase.instance.client.auth.currentUser;
    if (_chatBroadcastChannel != null && user != null) {
      try {
        await _chatBroadcastChannel!.sendBroadcastMessage(
          event: 'partner_gift',
          payload: {
            'senderId': user.id,
            'senderName': senderName,
            'message': 'Sent a gift: ${gift.name}',
            'type': 'gift',
            'timestamp': DateTime.now().toIso8601String(),
            'extra': {'giftName': gift.name, 'price': gift.price, 'note': note},
          },
        );
      } catch (_) {}
    }
  }

  Future<void> broadcastHealthDataUpdated() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (_chatBroadcastChannel != null && user != null) {
        await _chatBroadcastChannel!.sendBroadcastMessage(
          event: 'partner_health_update',
          payload: {
            'senderId': user.id,
            'timestamp': DateTime.now().toIso8601String(),
          },
        );
      }
    } catch (_) {}
  }

  /// Strict pairing role guard:
  /// - Individual accounts (`currentUserIsPartner == false`) may ONLY enter a
  ///   Partner account's code (`codeCreatorIsPartner == true`), and NEVER convert
  ///   into a partner account.
  /// - Partner accounts (`currentUserIsPartner == true`) may ONLY enter an
  ///   Individual account's code (`codeCreatorIsPartner == false`).
  ///
  /// Returns `null` when pairing is allowed, or a user-facing error message when rejected.
  static String? validatePairingRoles({
    required bool currentUserIsPartner,
    required bool codeCreatorIsPartner,
  }) {
    if (!currentUserIsPartner && !codeCreatorIsPartner) {
      return "This code belongs to another individual account. You can only enter a partner account's code, or share your own code with your partner.";
    }
    if (currentUserIsPartner && codeCreatorIsPartner) {
      return "This code belongs to another partner account. A partner account can only connect using an individual Bloom user's code.";
    }
    return null;
  }

  /// Connect using a 6-character pairing code while enforcing strict Individual ↔ Partner role separation.
  Future<bool> enterPartnerCode(
    String rawCode,
    String partnerName, {
    bool joiningAsPartner = false,
  }) async {
    final cleanCode = rawCode.trim().toUpperCase();
    _lastPairingError = null;
    if (cleanCode.length != 6) {
      _lastPairingError = "Please enter a valid 6-digit partner code.";
      throw Exception(_lastPairingError);
    }

    if (acceptPairingRpcOverride != null) {
      final rpcMap = await acceptPairingRpcOverride!(cleanCode);
      if (rpcMap['ok'] == true) {
        final creatorId = rpcMap['partner_user_id']?.toString();
        _partner = _partner.copyWith(
          partnerCode: cleanCode,
          partnerName: partnerName,
          partnerUserId: creatorId,
          status: PartnerStatus.connected,
        );
        if (joiningAsPartner || _isPartnerUser || (_bloomState?.isPartnerUser ?? false)) {
          _isPartnerUser = true;
        }
        _bloomState?.setPartner(_partner);
        notifyListeners();
        return true;
      } else {
        _lastPairingError =
            rpcMap['error']?.toString() ?? 'Invalid or expired pairing code';
        notifyListeners();
        throw Exception(_lastPairingError);
      }
    }

    User? user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      try {
        final authRes = await Supabase.instance.client.auth.signInAnonymously();
        user = authRes.user;
      } catch (e) {
        debugPrint('Anonymous auth error during enterPartnerCode: $e');
      }
    }

    final bool effectiveIsPartner =
        joiningAsPartner || _isPartnerUser || (_bloomState?.isPartnerUser ?? false);

    bool matchedInSupabase = false;

    if (user != null) {
      // Prefer server-enforced accept_partner_pairing RPC (Stage 2 Part B).
      // Falls back to legacy direct query ONLY if the RPC is not yet deployed.
      bool rpcHandled = false;
      try {
        final rpcRaw = await Supabase.instance.client.rpc(
          'accept_partner_pairing',
          params: {'p_code': cleanCode},
        );
        if (rpcRaw is Map) {
          rpcHandled = true;
          final rpcMap = Map<String, dynamic>.from(rpcRaw);
          if (rpcMap['ok'] == true) {
            final creatorId = rpcMap['partner_user_id']?.toString();
            _partner = _partner.copyWith(
              partnerCode: cleanCode,
              partnerName: partnerName,
              partnerUserId: creatorId,
              status: PartnerStatus.connected,
            );
            if (effectiveIsPartner) {
              _isPartnerUser = true;
              _bloomState?.setPartnerUser(true);
              _bloomState?.completeOnboarding();
            }
            _bloomState?.setPartner(_partner);
            notifyListeners();
            if (creatorId != null && creatorId.isNotEmpty) {
              await fetchPartnerData(creatorId);
            }
            _initRealtimeSubscriptions();
            return true;
          } else {
            throw Exception(
              rpcMap['error']?.toString() ?? 'Invalid or expired pairing code',
            );
          }
        }
      } catch (rpcErr) {
        final msg = rpcErr.toString();
        final isMissingRpc =
            msg.contains('PGRST202') || msg.contains('accept_partner_pairing');
        if (rpcHandled || !isMissingRpc) {
          rethrow;
        }
        debugPrint(
          'accept_partner_pairing RPC not deployed yet; using legacy flow.',
        );
      }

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
            throw Exception(
              "You cannot enter your own code! Ask your partner to enter this code on their device.",
            );
          }

          final status = res['status'] as String?;
          if (status == 'connected') {
            throw Exception(
              "This code has already been connected to a partner.",
            );
          }

          // Determine the code creator's role (partner vs individual)
          bool codeCreatorIsPartner = false;
          final creatorRole = res['creator_role'] as String?;
          if (creatorRole != null && creatorRole.isNotEmpty) {
            codeCreatorIsPartner = creatorRole == 'partner';
          } else {
            try {
              final creatorProfile = await Supabase.instance.client
                  .from('profiles')
                  .select('account_type')
                  .eq('id', creatorId)
                  .maybeSingle();
              codeCreatorIsPartner =
                  (creatorProfile?['account_type'] as String?) == 'partner';
            } catch (e) {
              debugPrint('Creator role lookup fallback (defaulting to individual): $e');
              codeCreatorIsPartner = false;
            }
          }

          // Enforce strict Individual ↔ Partner role rule
          final roleError = validatePairingRoles(
            currentUserIsPartner: effectiveIsPartner,
            codeCreatorIsPartner: codeCreatorIsPartner,
          );
          if (roleError != null) {
            throw Exception(roleError);
          }

          await Supabase.instance.client
              .from('partner_pairings')
              .update({'receiver_id': user.id, 'status': 'connected'})
              .eq('id', pairingId);

          _partner = _partner.copyWith(
            partnerCode: cleanCode,
            partnerName: partnerName,
            partnerUserId: creatorId,
            status: PartnerStatus.connected,
          );

          // CRITICAL: Never flip an Individual account into a Partner account!
          if (effectiveIsPartner) {
            _isPartnerUser = true;
            _bloomState?.setPartnerUser(true);
            _bloomState?.completeOnboarding();
          }

          _bloomState?.setPartner(_partner);
          await fetchPartnerData(creatorId);
          matchedInSupabase = true;
          _initRealtimeSubscriptions();
        }
      } catch (e) {
        if (e is Exception &&
            (e.toString().contains("already connected") ||
                e.toString().contains("cannot enter your own code") ||
                e.toString().contains("belongs to another individual account") ||
                e.toString().contains("belongs to another partner account"))) {
          rethrow;
        }
        debugPrint('Supabase pairing lookup info: $e');
      }
    }

    if (!matchedInSupabase) {
      throw Exception(
        "Invalid partner code. Please check the code and try again.",
      );
    }

    notifyListeners();
    return true;
  }

  /// Computes 1-indexed pregnancy week (1..42) and estimated due date label
  /// via the central SSOT [GestationalAgeCalculator] (honoring confirmed EDD
  /// precedence when supplied).
  static ({int week, String dueDateLabel}) computePregnancyMetrics(
    DateTime pregnancyStartDate, {
    DateTime? confirmedDueDate,
    DateTime? now,
  }) {
    final asOf = CalendarDate.fromDateTime(now ?? DateTime.now());
    final res = const GestationalAgeCalculator().resolve(
      PregnancyInput(
        isPregnant: true,
        lmpDate: CalendarDate.fromDateTime(pregnancyStartDate),
        clinicianConfirmedEdd: confirmedDueDate != null
            ? CalendarDate.fromDateTime(confirmedDueDate)
            : null,
      ),
      asOf: asOf,
    );
    final status = res.value;
    final week = (status?.gestationalAge?.displayWeek ?? 1).clamp(1, 42);
    final edd = status?.estimatedDueDate?.value ??
        CalendarDate.fromDateTime(pregnancyStartDate).addDays(280);
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final dueDateLabel = '${months[edd.month - 1]} ${edd.day}, ${edd.year}';
    return (week: week, dueDateLabel: dueDateLabel);
  }

  /// Computes menstrual phase, cycle day, fertility, ovulation countdown, and
  /// next period date via the central SSOT [ReproductiveHealthEngine] (O-5..O
  /// fertile window, qualitative FertilityBand, and no phantom rollover).
  static ({
    int cycleDay,
    String phase,
    int? ovulationDaysLeft,
    double pregnancyChance,
    String nextPeriodDate,
  }) computeMenstrualMetrics({
    required DateTime lastPeriodStart,
    int cycleLength = 28,
    int periodLength = 5,
    DateTime? now,
  }) {
    final asOf = CalendarDate.fromDateTime(now ?? DateTime.now());
    final safeCyLen = cycleLength.clamp(15, 90);
    final safePLen = periodLength.clamp(1, 15);
    final startCal = CalendarDate.fromDateTime(lastPeriodStart);
    final endCal = startCal.addDays(safePLen - 1);

    final engine = ReproductiveHealthEngine(
      clock: FixedClock.onDate(asOf.year, asOf.month, asOf.day),
    );
    final history = engine.normalize(
      ReproductiveInput(
        cycles: [
          RawCycleRecord(
            id: 'partner_latest',
            startDateRaw: startCal.toIsoDateString(),
            endDateRaw: endCal.toIsoDateString(),
            recordedPeriodLength: safePLen,
            recordedCycleLength: safeCyLen,
          ),
        ],
        fallbackCycleLength: safeCyLen,
        fallbackPeriodLength: safePLen,
      ),
    );
    final statsRes = engine.computeStatistics(history);
    final predRes = engine.predictNextPeriod(
      history,
      statisticsResult: statsRes,
      asOf: asOf,
    );
    final ovRes = engine.estimateCurrentOvulation(
      history,
      statisticsResult: statsRes,
    );
    final dayState = engine.resolveDay(
      history,
      asOf,
      statisticsResult: statsRes,
      periodPrediction: predRes,
      asOf: asOf,
    );

    final cycleDay = dayState.cycleDay.value ?? 1;
    final ssotPhase = dayState.phase.value;
    final phase = switch (ssotPhase) {
      CyclePhase.menstrual => 'Period',
      CyclePhase.follicular => 'Follicular',
      CyclePhase.fertileWindow || CyclePhase.ovulation => 'Ovulation',
      CyclePhase.luteal || CyclePhase.latePeriod => 'Luteal',
      CyclePhase.pregnant => 'Pregnancy',
      CyclePhase.postpartum => 'Postpartum',
      CyclePhase.unknown || null => 'Follicular',
    };

    final ovDate = ovRes.value?.estimatedOvulationDate;
    final rawOvDelta = ovDate?.daysSince(asOf);
    final int? ovulationDaysLeft =
        rawOvDelta != null && rawOvDelta >= 0 ? rawOvDelta : null;

    // Preserve PartnerData.pregnancyChance numeric indicator range without
    // inventing a separate formula — mapped monotonically from SSOT FertilityBand.
    final pregnancyChance = switch (dayState.fertilityBand.value) {
      FertilityBand.peak => 0.85,
      FertilityBand.high => 0.65,
      FertilityBand.moderate => 0.45,
      FertilityBand.low || null => ssotPhase == CyclePhase.menstrual ? 0.05 : 0.10,
    };

    final nextPred = predRes.value?.predictedStartDate ??
        startCal.addDays(safeCyLen);
    return (
      cycleDay: cycleDay,
      phase: phase,
      ovulationDaysLeft: ovulationDaysLeft,
      pregnancyChance: pregnancyChance,
      nextPeriodDate: nextPred.toIsoDateString(),
    );
  }

  /// Parses the server-enforced `get_partner_shared_snapshot()` RPC response
  /// into sanitized, SSOT-compatible partner fields while failing closed when
  /// disconnected or when privacy settings are unloaded.
  @visibleForTesting
  static ({
    bool connected,
    PartnerPrivacyLoadState loadState,
    PartnerPrivacySettings privacy,
    Map<String, dynamic>? profile,
    List<Cycle> cycles,
    List<Map<String, dynamic>> dailyLogs,
    Map<String, String> recentMoods,
    List<PartnerAppointment> appointments,
  }) parsePartnerSnapshotRpc(Map<String, dynamic> rpcPayload) {
    final connected = rpcPayload['connected'] == true;
    if (!connected) {
      return (
        connected: false,
        loadState: PartnerPrivacyLoadState.unavailable,
        privacy: const PartnerPrivacySettings.failClosed(),
        profile: null,
        cycles: const [],
        dailyLogs: const [],
        recentMoods: const {},
        appointments: const [],
      );
    }

    final privacyLoaded = rpcPayload['privacy_loaded'] == true;
    final rawPrivacy = rpcPayload['privacy'] is Map
        ? Map<String, dynamic>.from(rpcPayload['privacy'] as Map)
        : null;
    final privacy = (privacyLoaded && rawPrivacy != null)
        ? PartnerPrivacySettings.fromSupabaseJson(rawPrivacy)
        : const PartnerPrivacySettings.failClosed();
    final loadState = (privacyLoaded && rawPrivacy != null)
        ? PartnerPrivacyLoadState.loaded
        : PartnerPrivacyLoadState.unavailable;

    final profile = rpcPayload['profile'] is Map
        ? Map<String, dynamic>.from(rpcPayload['profile'] as Map)
        : null;

    final cycles = (rpcPayload['period_logs'] is List)
        ? (rpcPayload['period_logs'] as List)
            .whereType<Map>()
            .map((e) => Cycle.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <Cycle>[];

    final dailyLogs = (rpcPayload['daily_logs'] is List)
        ? (rpcPayload['daily_logs'] as List)
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
        : <Map<String, dynamic>>[];

    final recentMoods = <String, String>{};
    if (loadState == PartnerPrivacyLoadState.loaded && privacy.showMoment) {
      for (final row in dailyLogs) {
        final d = (row['date'] ?? row['log_date'])?.toString().split('T').first;
        final m = row['mood']?.toString().trim();
        if (d != null && d.isNotEmpty && m != null && m.isNotEmpty) {
          recentMoods[d] = m;
        }
      }
      if (rpcPayload['mood_logs'] is List) {
        for (final raw in (rpcPayload['mood_logs'] as List).whereType<Map>()) {
          final d = (raw['log_date'] ?? raw['date'])?.toString().split('T').first;
          final m = raw['mood']?.toString().trim();
          if (d != null &&
              d.isNotEmpty &&
              m != null &&
              m.isNotEmpty &&
              !recentMoods.containsKey(d)) {
            recentMoods[d] = m;
          }
        }
      }
    }

    final appointments = <PartnerAppointment>[];
    if (loadState == PartnerPrivacyLoadState.loaded && privacy.showAppointments && rpcPayload['doctor_appointments'] is List) {
      for (final raw in (rpcPayload['doctor_appointments'] as List).whereType<Map>()) {
        final a = Map<String, dynamic>.from(raw);
        appointments.add(
          PartnerAppointment(
            id: a['id'] as String? ?? '',
            title: a['title'] as String? ?? 'Appointment',
            dateTime: DateTime.tryParse(a['date']?.toString() ?? '') ?? DateTime.now(),
            location: a['hospital_name'] as String?,
            notes: a['notes'] as String?,
          ),
        );
      }
    }

    return (
      connected: true,
      loadState: loadState,
      privacy: privacy,
      profile: profile,
      cycles: cycles,
      dailyLogs: dailyLogs,
      recentMoods: recentMoods,
      appointments: appointments,
    );
  }

  Future<void> fetchPartnerData(
    String partnerUserId, {
    int missYouCount = 0,
  }) async {
    final fetchGen = _sessionGeneration;
    final client = Supabase.instance.client;

    // 0. Prefer server-enforced get_partner_shared_snapshot() RPC (Stage 2 Part B)
    try {
      final rpcRaw = await client.rpc('get_partner_shared_snapshot');
      if (_sessionGeneration != fetchGen) return;
      if (rpcRaw is Map) {
        final parsed = parsePartnerSnapshotRpc(Map<String, dynamic>.from(rpcRaw));
        if (!parsed.connected) {
          _handleRemoteDisconnect();
          return;
        }
        _privacyLoadState = parsed.loadState;
        final privacy = parsed.privacy;
        final profile = parsed.profile;
        final isPregnant = parsed.loadState == PartnerPrivacyLoadState.loaded &&
            privacy.showPregnancy &&
            (profile?['is_pregnant'] == true);
        final prefCyLen = (profile?['cy_len'] as num?)?.toInt() ?? 28;
        final prefPLen = (profile?['p_len'] as num?)?.toInt() ?? 5;
        final latestStart = parsed.cycles.isNotEmpty
            ? DateTime.tryParse(parsed.cycles.first.startDate)
            : null;
        final repro = (parsed.loadState == PartnerPrivacyLoadState.loaded &&
                !isPregnant &&
                latestStart != null &&
                (privacy.showCyclePhase || privacy.showPregnancyChance))
            ? computeMenstrualMetrics(
                lastPeriodStart: latestStart,
                cycleLength: prefCyLen,
                periodLength: prefPLen,
              )
            : null;

        final todayStr = DateTime.now().toIso8601String().split('T').first;
        Map<String, dynamic>? todayLog;
        for (final row in parsed.dailyLogs) {
          if ((row['date'] ?? row['log_date'])?.toString().split('T').first == todayStr) {
            todayLog = row;
            break;
          }
        }

        final symptoms = (parsed.loadState == PartnerPrivacyLoadState.loaded &&
                privacy.showSymptoms &&
                todayLog?['symptoms'] is List)
            ? List<String>.from((todayLog!['symptoms'] as List).map((e) => e.toString()))
            : <String>[];
        final rawData = PartnerData(
          name: (profile?['name'] as String?)?.isNotEmpty == true
              ? profile!['name'] as String
              : (_partner.partnerName ?? 'Partner'),
          cyclePhase: isPregnant ? 'Pregnancy' : (repro?.phase ?? 'Unknown'),
          cycleDay: repro?.cycleDay ?? 1,
          moment: (parsed.loadState == PartnerPrivacyLoadState.loaded && privacy.showMoment)
              ? (todayLog?['mood']?.toString() ?? 'Neutral')
              : 'Private',
          sexDrive: 'Private',
          symptoms: symptoms,
          pregnancyChance: repro?.pregnancyChance ?? 0.0,
          ovulationDaysLeft: repro?.ovulationDaysLeft ?? 0,
          isPregnant: isPregnant,
          nextPeriodDate: repro?.nextPeriodDate,
          missYouCount: missYouCount,
          recentMoods: parsed.recentMoods,
          appointments: parsed.appointments,
        );
        final sanitized = applyPrivacyFilter(
          rawData,
          privacy,
          loadState: parsed.loadState,
        );
        _partner = _partner.copyWith(
          partnerData: sanitized,
        );
        _bloomState?.setPartner(_partner);
        notifyListeners();
        return;
      }
    } catch (rpcErr) {
      final msg = rpcErr.toString();
      if (!msg.contains('PGRST202') && !msg.contains('get_partner_shared_snapshot')) {
        debugPrint('get_partner_shared_snapshot RPC error (falling back): $rpcErr');
      }
    }

    // 1. Privacy settings (strictly fail-closed on missing row, RLS denial, or error)
    PartnerPrivacySettings privacy = const PartnerPrivacySettings.failClosed();
    PartnerPrivacyLoadState loadState = PartnerPrivacyLoadState.unavailable;
    try {
      final privacyRes = await client
          .from('partner_privacy_settings')
          .select()
          .eq('user_id', partnerUserId)
          .maybeSingle();
      if (_sessionGeneration != fetchGen) return;
      final resolved = resolvePrivacyFromFetch(row: privacyRes);
      privacy = resolved.settings;
      loadState = resolved.loadState;
    } catch (e) {
      if (_sessionGeneration != fetchGen) return;
      debugPrint('Error fetching privacy (failing closed): $e');
      final resolved = resolvePrivacyFromFetch(error: e);
      privacy = resolved.settings;
      loadState = resolved.loadState;
    }
    _privacyLoadState = loadState;

    // 2. Profile (minimal column projection based on loaded privacy settings)
    Map<String, dynamic>? profileRes;
    try {
      final profileCols = buildProfileSelectColumns(privacy, loadState);
      profileRes = await client
          .from('profiles')
          .select(profileCols)
          .eq('id', partnerUserId)
          .maybeSingle();
      if (_sessionGeneration != fetchGen) return;
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    }

    final bool rawIsPregnant = profileRes?['is_pregnant'] as bool? ?? false;

    // 3. Menstrual cycle phase (ONLY when NOT pregnant and privacy loaded + showCyclePhase enabled)
    Map<String, dynamic>? periodRes;
    if (loadState == PartnerPrivacyLoadState.loaded &&
        !rawIsPregnant &&
        privacy.showCyclePhase) {
      try {
        periodRes = await client
            .from('period_logs')
            .select('start_date, end_date')
            .eq('user_id', partnerUserId)
            .order('start_date', ascending: false)
            .limit(1)
            .maybeSingle();
        if (_sessionGeneration != fetchGen) return;
      } catch (e) {
        debugPrint('Error fetching period: $e');
      }
    }

    // 4. Daily log (explicit minimal column projection; never fetches raw biomarkers)
    final Map<String, String> recentMoods = {};
    List<PartnerCraving> cravings = [];
    List<PartnerAppointment> appointments = [];
    Map<String, dynamic>? dailyLogRes;
    final dailyCols = buildDailyLogSelectColumns(privacy);
    if (loadState == PartnerPrivacyLoadState.loaded && dailyCols.isNotEmpty) {
      try {
        final today = DateTime.now();
        final dateStr =
            '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
        dailyLogRes = await client
            .from('daily_logs')
            .select(dailyCols)
            .eq('user_id', partnerUserId)
            .eq('date', dateStr)
            .maybeSingle();
        if (_sessionGeneration != fetchGen) return;
      } catch (e) {
        debugPrint('Error fetching daily log: $e');
      }

      // Fetch last 7 days of moods for Partner Mood Widget (daily_logs + mood_logs)
      if (privacy.showMoment) {
        try {
          final today = DateTime.now();
          final todayStr =
              '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
          final startDay = today.subtract(const Duration(days: 6));
          final startStr =
              '${startDay.year}-${startDay.month.toString().padLeft(2, '0')}-${startDay.day.toString().padLeft(2, '0')}';

          final recentDailyLogs = await client
              .from('daily_logs')
              .select('date, mood')
              .eq('user_id', partnerUserId)
              .gte('date', startStr)
              .lte('date', todayStr);
          for (final row in (recentDailyLogs as List)) {
            final d = row['date']?.toString().split('T').first;
            final m = row['mood']?.toString().trim();
            if (d != null && d.isNotEmpty && m != null && m.isNotEmpty) {
              recentMoods[d] = m;
            }
          }

          // Fallback / supplement from mood_logs table (canonical column: log_date)
          try {
            final recentMoodRows = await client
                .from('mood_logs')
                .select('log_date, mood')
                .eq('user_id', partnerUserId)
                .gte('log_date', startStr)
                .lte('log_date', todayStr);
            for (final row in (recentMoodRows as List)) {
              final d = (row['log_date'] ?? row['date'])?.toString().split('T').first;
              final m = row['mood']?.toString().trim();
              if (d != null &&
                  d.isNotEmpty &&
                  m != null &&
                  m.isNotEmpty &&
                  !recentMoods.containsKey(d)) {
                recentMoods[d] = m;
              }
            }
          } catch (_) {}
        } catch (e) {
          debugPrint('Error fetching 7-day partner moods: $e');
        }
      }
    }

    // 5. Cravings
    if (loadState == PartnerPrivacyLoadState.loaded && privacy.showCravings) {
      try {
        final cravRes = await client
            .from('partner_shared_cravings')
            .select()
            .eq('user_id', partnerUserId)
            .eq('is_active', true)
            .order('added_at', ascending: false)
            .limit(10);
        cravings = (cravRes as List)
            .map((c) => PartnerCraving.fromJson(Map<String, dynamic>.from(c)))
            .toList();
      } catch (_) {}
    }

    // 6. Appointments (Canonical live column: date)
    if (loadState == PartnerPrivacyLoadState.loaded &&
        privacy.showAppointments) {
      try {
        final now = DateTime.now().toIso8601String();
        final apptRes = await client
            .from('doctor_appointments')
            .select()
            .eq('user_id', partnerUserId)
            .gte('date', now)
            .order('date')
            .limit(5);
        appointments = (apptRes as List)
            .map(
              (a) => PartnerAppointment(
                id: a['id'] as String? ?? '',
                title:
                    a['title'] as String? ??
                    a['doctor_name'] as String? ??
                    'Appointment',
                dateTime:
                    DateTime.tryParse(
                      (a['date'] ?? a['appointment_date']) as String? ?? '',
                    ) ??
                    DateTime.now(),
                location: a['hospital_name'] as String?,
                notes: a['notes'] as String?,
              ),
            )
            .toList();
      } catch (_) {}
    }

    if (_sessionGeneration != fetchGen) return;

    // Subscribe to changes on partner's logs and privacy settings for real-time updates
    if (_subscribedPartnerUserId != partnerUserId) {
      _subscribedPartnerUserId = partnerUserId;
      _partnerDataChannel?.unsubscribe();
      try {
        var channel = Supabase.instance.client
            .channel('partner_data_$partnerUserId')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'partner_privacy_settings',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'user_id',
                value: partnerUserId,
              ),
              callback: (_) {
                if (_sessionGeneration == fetchGen) {
                  fetchPartnerData(partnerUserId);
                }
              },
            );
        if (loadState == PartnerPrivacyLoadState.loaded && dailyCols.isNotEmpty) {
          channel = channel.onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'daily_logs',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'user_id',
              value: partnerUserId,
            ),
            callback: (_) {
              if (_sessionGeneration == fetchGen) {
                fetchPartnerData(partnerUserId);
              }
            },
          );
        }
        if (loadState == PartnerPrivacyLoadState.loaded &&
            privacy.showCyclePhase) {
          channel = channel.onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'period_logs',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'user_id',
              value: partnerUserId,
            ),
            callback: (_) {
              if (_sessionGeneration == fetchGen) {
                fetchPartnerData(partnerUserId);
              }
            },
          );
        }
        if (loadState == PartnerPrivacyLoadState.loaded && privacy.showMoment) {
          channel = channel.onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'mood_logs',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'user_id',
              value: partnerUserId,
            ),
            callback: (_) {
              if (_sessionGeneration == fetchGen) {
                fetchPartnerData(partnerUserId);
              }
            },
          );
        }
        _partnerDataChannel = channel.subscribe();
      } catch (e) {
        debugPrint('Error subscribing to partner daily_logs: $e');
      }
    }

    if (_sessionGeneration != fetchGen) return;

    try {
      final partnerData = buildPartnerDataFromSources(
        privacy: privacy,
        loadState: loadState,
        profileRow: profileRes,
        latestPeriodRow: periodRes,
        dailyLogRow: dailyLogRes,
        recentMoods: recentMoods,
        cravings: cravings,
        appointments: appointments,
        missYouCount: missYouCount,
      );
      _partner = _partner.copyWith(
        status: PartnerStatus.connected,
        partnerName: partnerData.name,
        privacy: privacy,
        partnerData: partnerData,
      );
      _bloomState?.setPartner(_partner);
      notifyListeners();
    } catch (e) {
      debugPrint('Error finalizing partner data state: $e');
    }
  }

  Future<void> refreshPartnerData() async {
    await _syncPartnerConnection();
  }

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
    _bloomState?.setPartner(_partner);
    notifyListeners();
  }

  Future<void> disconnectPartner() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      bool rpcDisconnected = false;
      try {
        await Supabase.instance.client.rpc('disconnect_partner_pairing');
        rpcDisconnected = true;
      } catch (rpcErr) {
        debugPrint('disconnect_partner_pairing RPC fallback: $rpcErr');
      }
      if (!rpcDisconnected) {
        try {
          await Supabase.instance.client
              .from('partner_pairings')
              .delete()
              .or('creator_id.eq.${user.id},receiver_id.eq.${user.id}');
        } catch (e) {
          debugPrint('Error disconnecting partner: $e');
        }
      }
    }

    _handleRemoteDisconnect();
  }

  Future<void> _syncPartnerConnection() async {
    final user = Supabase.instance.client.auth.currentUser;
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
          _partner = const PartnerConnection(
            status: PartnerStatus.notConnected,
          );
          _bloomState?.setPartner(_partner);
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
        try {
          final profileRes = await Supabase.instance.client
              .from('profiles')
              .select('full_name')
              .eq('id', partnerUserId)
              .maybeSingle();
          if (profileRes != null)
            partnerName = profileRes['full_name'] as String?;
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
      }

      _bloomState?.setPartner(_partner);
      _initRealtimeSubscriptions();
      notifyListeners();
    } catch (e) {
      debugPrint('Error syncing partner connection: $e');
    }
  }

  /// Resets all partner state and tears down active Realtime channels & timers.
  /// Must be called on sign-out to prevent cross-account data leaks.
  void reset() {
    _sessionGeneration++;
    _privacyLoadState = PartnerPrivacyLoadState.notLoaded;
    _lastPrivacySyncError = null;
    _livenessTimer?.cancel();
    _livenessTimer = null;
    _pairingsChannel?.unsubscribe();
    _pairingsChannel = null;
    _chatBroadcastChannel?.unsubscribe();
    _chatBroadcastChannel = null;
    _partnerDataChannel?.unsubscribe();
    _partnerDataChannel = null;
    _subscribedCode = null;
    _subscribedPartnerUserId = null;
    _partner = const PartnerConnection();
    _isPartnerUser = false;
    _partnerNickname = 'Babe';
    _partnerQuizAnswers.clear();
    _sentPartnerGifts.clear();
    _latestNudge = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _livenessTimer?.cancel();
    _pairingsChannel?.unsubscribe();
    _chatBroadcastChannel?.unsubscribe();
    _partnerDataChannel?.unsubscribe();
    super.dispose();
  }
}
