import 'package:flutter/foundation.dart';
import 'bloom_state.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:convert';
import '../models/partner_model.dart';
import '../models/partner_quiz_model.dart';

/// Manages partner related state.
/// Extracted from BloomState to enable selective rebuilds.
class PartnerState extends ChangeNotifier {
  BloomState? _bloomState;

  PartnerConnection _partner = const PartnerConnection();
  bool _isPartnerUser = false;
  String _partnerNickname = 'Babe';
  Map<String, QuizAnswer> _partnerQuizAnswers = {};

  PartnerConnection get partner => _partner;
  bool get isPartnerUser => _isPartnerUser;
  String get partnerNickname => _partner.partnerName?.isNotEmpty == true ? _partner.partnerName! : _partnerNickname;
  QuizAnswer? getQuizAnswer(String quizId) => _partnerQuizAnswers[quizId];
  
  PartnerStatus get partnerStatus {
    if (_partner.status == PartnerStatus.waitingForPartner && _partner.isCodeExpired) {
      return PartnerStatus.notConnected;
    }
    return _partner.status;
  }
  
  bool get hasPartner => _partner.status == PartnerStatus.connected;

  void syncFromBloomState(
    BloomState bloomState,
    PartnerConnection partner,
    bool isPartnerUser,
    String partnerNickname,
    Map<String, QuizAnswer> partnerQuizAnswers,
  ) {
    _partner = partner;
    _isPartnerUser = isPartnerUser;
    _partnerNickname = partnerNickname;
    _partnerQuizAnswers = Map.from(partnerQuizAnswers);
    _bloomState = bloomState;
    notifyListeners();
  }

  Future<void> updatePartnerPrivacy(PartnerPrivacySettings settings) async {
    _partner = _partner.copyWith(privacy: settings);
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

Future<bool> completePartnerOnboarding(String code, String myName, String partnerLabel) async {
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
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error completing partner onboarding: $e');
      rethrow;
    }
  }

Future<void> sendPartnerMessage(String message, String type) async {
    final user = Supabase.instance.client.auth.currentUser;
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
    sendPartnerMessage(jsonEncode({'quizId': quizId, 'answer': answer}), 'quiz_answer');
  }

Future<void> sendPartnerGift(PartnerGiftItem gift, String note) async {
    final sent = SentPartnerGift(
      id: 'g_${DateTime.now().millisecondsSinceEpoch}',
      giftId: gift.id,
      giftName: gift.name,
      price: gift.price,
      note: note,
      senderName: _bloomState!.name.isEmpty ? 'Partner' : _bloomState!.name,
      sentAt: DateTime.now(),
    );
    _bloomState!.sentPartnerGifts.insert(0, sent);
    notifyListeners();
    sendPartnerMessage(jsonEncode({'giftName': gift.name, 'price': gift.price, 'note': note}), 'gift_sent');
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
          title: a['title'] as String? ?? a['doctor_bloomState!.name'] as String? ?? 'Appointment',
          dateTime: DateTime.tryParse(a['appointment_date'] as String? ?? '') ?? DateTime.now(),
          location: a['hospital_bloomState!.name'] as String?,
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
    
    _partner = const PartnerConnection();
    notifyListeners();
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


}
