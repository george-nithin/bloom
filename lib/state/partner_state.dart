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
  List<SentPartnerGift> get sentPartnerGifts => List.unmodifiable(_sentPartnerGifts);

  PartnerConnection get partner => _partner;
  bool get isPartnerUser => _isPartnerUser;
  String get partnerNickname =>
      _partner.partnerName?.isNotEmpty == true ? _partner.partnerName! : _partnerNickname;
  QuizAnswer? getQuizAnswer(String quizId) => _partnerQuizAnswers[quizId];

  PartnerStatus get partnerStatus {
    if (_partner.status == PartnerStatus.waitingForPartner && _partner.isCodeExpired) {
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
    if (_partner.status == PartnerStatus.notConnected || partner.status != PartnerStatus.notConnected) {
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
                    } else if (status == 'waiting' && _partner.status != PartnerStatus.connected) {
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
    if (activeCode != null && activeCode.isNotEmpty && activeCode != _subscribedCode) {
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
                  _latestNudge = PartnerNudgeEvent.fromJson(Map<String, dynamic>.from(payload));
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
                  _latestNudge = PartnerNudgeEvent.fromJson(Map<String, dynamic>.from(payload));
                  final extra = payload['extra'] as Map<String, dynamic>?;
                  if (extra != null) {
                    final incomingGift = SentPartnerGift(
                      id: 'g_${DateTime.now().millisecondsSinceEpoch}',
                      giftId: '',
                      giftName: extra['giftName'] as String? ?? 'Gift',
                      price: extra['price'] as String? ?? '',
                      note: extra['note'] as String? ?? '',
                      senderName: payload['senderName'] as String? ?? 'Partner',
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
                    userAnsweredAt: existing?.userAnsweredAt ?? DateTime.now(),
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
      final success = await enterPartnerCode(code, partnerLabel);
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
    final senderName = _bloomState?.name.isNotEmpty == true ? _bloomState!.name : 'Partner';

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
          payload: {
            'senderId': user.id,
            'quizId': quizId,
            'answer': answer,
          },
        );
      } catch (_) {}
    }
  }

  Future<void> sendPartnerGift(PartnerGiftItem gift, String note) async {
    final senderName = _bloomState?.name.isNotEmpty == true ? _bloomState!.name : 'Partner';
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

  Future<bool> enterPartnerCode(String rawCode, String partnerName) async {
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
          _isPartnerUser = true;
          _bloomState?.setPartnerUser(true);
          _bloomState?.completeOnboarding();
          _bloomState?.setPartner(_partner);
          await fetchPartnerData(creatorId);
          matchedInSupabase = true;
          _initRealtimeSubscriptions();
        }
      } catch (e) {
        if (e is Exception &&
            (e.toString().contains("already connected") ||
                e.toString().contains("cannot enter your own code"))) {
          rethrow;
        }
        debugPrint('Supabase pairing lookup info: $e');
      }
    }

    if (!matchedInSupabase) {
      throw Exception("Invalid partner code. Please check the code and try again.");
    }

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
      final privacyRes = await client
          .from('partner_privacy_settings')
          .select()
          .eq('user_id', partnerUserId)
          .maybeSingle();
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
        final periodRes = await client
            .from('period_logs')
            .select()
            .eq('user_id', partnerUserId)
            .order('start_date', ascending: false)
            .limit(1)
            .maybeSingle();
        if (periodRes != null) {
          final lastDate = DateTime.parse((periodRes['start_date'] ?? periodRes['date']) as String);
          cycleDay = DateTime.now().difference(lastDate).inDays + 1;
          if (cycleDay < 6) {
            cyclePhase = 'Period';
          } else if (cycleDay < 12) {
            cyclePhase = 'Follicular';
            ovulationDaysLeft = (14 - cycleDay).clamp(0, 14);
          } else if (cycleDay < 16) {
            cyclePhase = 'Ovulation';
            pregnancyChance = 0.8;
          } else {
            cyclePhase = 'Luteal';
          }
          nextPeriodDate = lastDate.add(const Duration(days: 28)).toIso8601String().split('T')[0];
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
        final cravRes = await client
            .from('partner_shared_cravings')
            .select()
            .eq('user_id', partnerUserId)
            .eq('is_active', true)
            .order('added_at', ascending: false)
            .limit(10);
        cravings = (cravRes as List).map((c) => PartnerCraving.fromJson(Map<String, dynamic>.from(c))).toList();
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
            .map((a) => PartnerAppointment(
                  id: a['id'] as String? ?? '',
                  title: a['title'] as String? ?? a['doctor_name'] as String? ?? 'Appointment',
                  dateTime: DateTime.tryParse(a['appointment_date'] as String? ?? '') ?? DateTime.now(),
                  location: a['hospital_name'] as String?,
                  notes: a['notes'] as String?,
                ))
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
          _partner = const PartnerConnection(status: PartnerStatus.notConnected);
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
