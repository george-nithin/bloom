import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'bloom_state.dart';
import '../models/partner_model.dart';
import '../models/partner_quiz_model.dart';
import 'safe_change_notifier.dart';

/// Manages partner related state and bidirectional real-time synchronization.
class PartnerState extends ChangeNotifier with SafeChangeNotifier {
  BloomState? _bloomState;

  PartnerConnection _partner = const PartnerConnection();
  bool _isPartnerUser = false;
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
      _partner = partner;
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

  void _handleRemoteDisconnect() {
    _partner = const PartnerConnection();
    _bloomState?.setPartner(_partner);
    _subscribedCode = null;
    _chatBroadcastChannel?.unsubscribe();
    _partnerDataChannel?.unsubscribe();
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Partner Operations
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> updatePartnerPrivacy(PartnerPrivacySettings settings) async {
    _partner = _partner.copyWith(privacy: settings);
    _bloomState?.setPartner(_partner);
    notifyListeners();

    final user = Supabase.instance.client.auth.currentUser;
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

  Future<bool> completePartnerOnboarding(
    String code,
    String myName,
    String partnerLabel,
  ) async {
    try {
      final success = await enterPartnerCode(
        code,
        partnerLabel,
        joiningAsPartner: true,
      );
      if (!success) return false;
      _isPartnerUser = true;

      final user = Supabase.instance.client.auth.currentUser;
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

      // Sync and persist to BloomState so root routing works seamlessly
      if (_bloomState != null) {
        _bloomState!.setPartnerUser(true);
        _bloomState!.completeOnboarding();
        _bloomState!.updateName(myName);
      }

      _initRealtimeSubscriptions();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error completing partner onboarding: $e');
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
    _partnerNickname = nickname;
    _partner = _partner.copyWith(partnerName: nickname);
    _bloomState?.setPartner(_partner);
    notifyListeners();
    final user = Supabase.instance.client.auth.currentUser;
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
    if (cleanCode.length != 6) {
      throw Exception("Please enter a valid 6-digit partner code.");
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

  /// Computes 1-indexed pregnancy week (1..42) and estimated due date label from LMP start date.
  static ({int week, String dueDateLabel}) computePregnancyMetrics(
    DateTime pregnancyStartDate, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final startUtc = DateTime.utc(
      pregnancyStartDate.year,
      pregnancyStartDate.month,
      pregnancyStartDate.day,
    );
    final todayUtc = DateTime.utc(ref.year, ref.month, ref.day);
    final daysElapsed = todayUtc.difference(startUtc).inDays;
    final week = daysElapsed < 0 ? 1 : ((daysElapsed ~/ 7) + 1).clamp(1, 42);
    final dueUtc = startUtc.add(const Duration(days: 280));
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final dueDateLabel = '${months[dueUtc.month - 1]} ${dueUtc.day}, ${dueUtc.year}';
    return (week: week, dueDateLabel: dueDateLabel);
  }

  /// Computes menstrual phase, cycle day, fertility, ovulation countdown, and next period date
  /// using the individual user's actual cycleLength and periodLength.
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
    final ref = now ?? DateTime.now();
    final safeCyLen = cycleLength.clamp(21, 60);
    final safePLen = periodLength.clamp(1, 10);
    final startUtc = DateTime.utc(
      lastPeriodStart.year,
      lastPeriodStart.month,
      lastPeriodStart.day,
    );
    final todayUtc = DateTime.utc(ref.year, ref.month, ref.day);
    final rawDiff = todayUtc.difference(startUtc).inDays;
    final cycleDay = rawDiff < 0 ? 1 : rawDiff + 1;

    final ovulationDay = (safeCyLen - 14).clamp(safePLen + 1, safeCyLen - 1);
    String phase;
    int? ovulationDaysLeft;
    double pregnancyChance = 0.1;

    if (cycleDay <= safePLen) {
      phase = 'Period';
      pregnancyChance = 0.05;
    } else if (cycleDay < ovulationDay - 2) {
      phase = 'Follicular';
      ovulationDaysLeft = (ovulationDay - cycleDay).clamp(0, safeCyLen);
      pregnancyChance = cycleDay >= ovulationDay - 5 ? 0.45 : 0.15;
    } else if (cycleDay <= ovulationDay + 1) {
      phase = 'Ovulation';
      ovulationDaysLeft = (ovulationDay - cycleDay).clamp(0, 2);
      pregnancyChance = 0.85;
    } else {
      phase = 'Luteal';
      pregnancyChance = 0.1;
    }

    // Project next period date cleanly into the future
    DateTime projectedNext = startUtc.add(Duration(days: safeCyLen));
    if (projectedNext.isBefore(todayUtc)) {
      final cyclesPassed = (todayUtc.difference(startUtc).inDays ~/ safeCyLen) + 1;
      projectedNext = startUtc.add(Duration(days: cyclesPassed * safeCyLen));
    }
    final nextPeriodDate =
        '${projectedNext.year}-${projectedNext.month.toString().padLeft(2, '0')}-${projectedNext.day.toString().padLeft(2, '0')}';

    return (
      cycleDay: cycleDay,
      phase: phase,
      ovulationDaysLeft: ovulationDaysLeft,
      pregnancyChance: pregnancyChance,
      nextPeriodDate: nextPeriodDate,
    );
  }

  Future<void> fetchPartnerData(
    String partnerUserId, {
    int missYouCount = 0,
  }) async {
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
    final Map<String, String> recentMoods = {};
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
      final privacyRes = await client
          .from('partner_privacy_settings')
          .select()
          .eq('user_id', partnerUserId)
          .maybeSingle();
      if (privacyRes != null)
        privacy = PartnerPrivacySettings.fromJson(privacyRes);
    } catch (e) {
      debugPrint('Error fetching privacy: $e');
    }

    // 2. Profile (sync pregnancy status, start date, cycle preferences)
    int userCyLen = 28;
    int userPLen = 5;
    DateTime? pregnancyStartDate;
    try {
      final profileRes = await client
          .from('profiles')
          .select()
          .eq('id', partnerUserId)
          .maybeSingle();
      if (profileRes != null) {
        name =
            profileRes['name'] as String? ??
            profileRes['full_name'] as String? ??
            'Partner';
        email = profileRes['email'] as String?;
        isPregnant = profileRes['is_pregnant'] as bool? ?? false;
        userCyLen = (profileRes['cy_len'] as num?)?.toInt() ?? 28;
        userPLen = (profileRes['p_len'] as num?)?.toInt() ?? 5;

        if (profileRes['pregnancy_start_date'] != null) {
          pregnancyStartDate = DateTime.tryParse(
            profileRes['pregnancy_start_date'].toString(),
          );
        }
        dueDate = profileRes['due_date'] as String?;
        pregnancyWeek = (profileRes['pregnancy_week'] as num?)?.toInt();

        // Compute pregnancy week & due date directly from pregnancy_start_date (LMP)
        if (isPregnant) {
          cyclePhase = 'Pregnancy';
          if (pregnancyStartDate != null) {
            final computed = computePregnancyMetrics(pregnancyStartDate);
            pregnancyWeek = computed.week;
            dueDate ??= computed.dueDateLabel;
          } else {
            pregnancyWeek ??= 1;
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    }

    // 3. Menstrual cycle phase (ONLY when NOT pregnant so pregnant users always stay in Pregnancy mode)
    if (!isPregnant && privacy.showCyclePhase) {
      try {
        final periodRes = await client
            .from('period_logs')
            .select()
            .eq('user_id', partnerUserId)
            .order('start_date', ascending: false)
            .limit(1)
            .maybeSingle();
        if (periodRes != null) {
          final rawStart = (periodRes['start_date'] ?? periodRes['date'])
              .toString()
              .split('T')
              .first;
          final lastDate = DateTime.tryParse(rawStart);
          if (lastDate != null) {
            final metrics = computeMenstrualMetrics(
              lastPeriodStart: lastDate,
              cycleLength: userCyLen,
              periodLength: userPLen,
            );
            cycleDay = metrics.cycleDay;
            cyclePhase = metrics.phase;
            ovulationDaysLeft = metrics.ovulationDaysLeft;
            pregnancyChance = metrics.pregnancyChance;
            nextPeriodDate = metrics.nextPeriodDate;
          }
        }
      } catch (e) {
        debugPrint('Error fetching period: $e');
      }
    }

    // 4. Daily log
    if (privacy.showMoment ||
        privacy.showSexDrive ||
        privacy.showSymptoms ||
        privacy.showWaterIntake ||
        privacy.showJournal ||
        privacy.showMedications) {
      try {
        final today = DateTime.now();
        final dateStr =
            '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
        final dailyLogRes = await client
            .from('daily_logs')
            .select()
            .eq('user_id', partnerUserId)
            .eq('date', dateStr)
            .maybeSingle();
        if (dailyLogRes != null) {
          if (privacy.showMoment) moment = dailyLogRes['mood'] as String?;
          if (privacy.showSexDrive) {
            sexDrive = dailyLogRes['sex_drive'] as String?;
          }
          if (privacy.showSymptoms) {
            final s = dailyLogRes['symptoms'];
            if (s is List) symptoms = List<String>.from(s);
          }
          if (privacy.showWaterIntake) {
            waterIntakeMl =
                (dailyLogRes['water_intake'] as num?)?.toInt() ??
                (dailyLogRes['water_intake_ml'] as num?)?.toInt() ??
                0;
            waterGoalMl =
                (dailyLogRes['water_goal_ml'] as num?)?.toInt() ?? 2000;
          }
          if (privacy.showJournal) {
            final rawNotes = dailyLogRes['notes'];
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
          if (privacy.showMedications) {
            final meds = dailyLogRes['medications'];
            if (meds is List) medications = List<String>.from(meds);
          }
        }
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

          // Fallback / supplement from mood_logs table
          try {
            final recentMoodRows = await client
                .from('mood_logs')
                .select('date, mood')
                .eq('user_id', partnerUserId)
                .gte('date', startStr)
                .lte('date', todayStr);
            for (final row in (recentMoodRows as List)) {
              final d = row['date']?.toString().split('T').first;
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

          if (moment != null && moment.trim().isNotEmpty) {
            recentMoods[todayStr] = moment.trim();
          } else if (recentMoods[todayStr] != null) {
            moment = recentMoods[todayStr];
          }
        } catch (e) {
          debugPrint('Error fetching 7-day partner moods: $e');
        }
      }
    }

    // 5. Cravings
    if (privacy.showCravings) {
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

    // 6. Appointments (Fixed column names)
    if (privacy.showAppointments) {
      try {
        final now = DateTime.now().toIso8601String();
        final apptRes = await client
            .from('doctor_appointments')
            .select()
            .eq('user_id', partnerUserId)
            .gte('appointment_date', now)
            .order('appointment_date')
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
                    DateTime.tryParse(a['appointment_date'] as String? ?? '') ??
                    DateTime.now(),
                location: a['hospital_name'] as String?,
                notes: a['notes'] as String?,
              ),
            )
            .toList();
      } catch (_) {}
    }

    // Subscribe to changes on partner's logs for real-time updates
    if (_subscribedPartnerUserId != partnerUserId) {
      _subscribedPartnerUserId = partnerUserId;
      _partnerDataChannel?.unsubscribe();
      try {
        _partnerDataChannel = Supabase.instance.client
            .channel('partner_data_$partnerUserId')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'daily_logs',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'user_id',
                value: partnerUserId,
              ),
              callback: (_) => fetchPartnerData(partnerUserId),
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'period_logs',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'user_id',
                value: partnerUserId,
              ),
              callback: (_) => fetchPartnerData(partnerUserId),
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'mood_logs',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'user_id',
                value: partnerUserId,
              ),
              callback: (_) => fetchPartnerData(partnerUserId),
            )
            .subscribe();
      } catch (e) {
        debugPrint('Error subscribing to partner daily_logs: $e');
      }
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
          cycleLength: userCyLen,
          moment: moment,
          recentMoods: Map<String, String>.from(recentMoods),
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
          missYouCount: missYouCount,
        ),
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
      try {
        await Supabase.instance.client
            .from('partner_pairings')
            .delete()
            .or('creator_id.eq.${user.id},receiver_id.eq.${user.id}');
      } catch (e) {
        debugPrint('Error disconnecting partner: $e');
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
