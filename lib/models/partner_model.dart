/// Partner Mode — data model & state enum

enum PartnerStatus {
  notConnected,
  waitingForPartner,
  pendingAccept,
  connected,
}

// ── Privacy settings ─────────────────────────────────────────────────────────

class PartnerPrivacySettings {
  final bool showCyclePhase;
  final bool showPregnancyChance;
  final bool showMoment;
  final bool showSexDrive;
  final bool showSymptoms;
  final bool showWaterIntake;
  final bool showMedications;
  final bool showJournal;
  final bool showCravings;
  final bool showPregnancy;
  final bool showAppointments;
  final bool showNotifications;
  final bool showSavedProducts;

  const PartnerPrivacySettings({
    this.showCyclePhase = true,
    this.showPregnancyChance = true,
    this.showMoment = true,
    this.showSexDrive = true,
    this.showSymptoms = true,
    this.showWaterIntake = true,
    this.showMedications = true,
    this.showJournal = true,
    this.showCravings = true,
    this.showPregnancy = true,
    this.showAppointments = true,
    this.showNotifications = true,
    this.showSavedProducts = true,
  });

  PartnerPrivacySettings copyWith({
    bool? showCyclePhase,
    bool? showPregnancyChance,
    bool? showMoment,
    bool? showSexDrive,
    bool? showSymptoms,
    bool? showWaterIntake,
    bool? showMedications,
    bool? showJournal,
    bool? showCravings,
    bool? showPregnancy,
    bool? showAppointments,
    bool? showNotifications,
    bool? showSavedProducts,
  }) => PartnerPrivacySettings(
    showCyclePhase: showCyclePhase ?? this.showCyclePhase,
    showPregnancyChance: showPregnancyChance ?? this.showPregnancyChance,
    showMoment: showMoment ?? this.showMoment,
    showSexDrive: showSexDrive ?? this.showSexDrive,
    showSymptoms: showSymptoms ?? this.showSymptoms,
    showWaterIntake: showWaterIntake ?? this.showWaterIntake,
    showMedications: showMedications ?? this.showMedications,
    showJournal: showJournal ?? this.showJournal,
    showCravings: showCravings ?? this.showCravings,
    showPregnancy: showPregnancy ?? this.showPregnancy,
    showAppointments: showAppointments ?? this.showAppointments,
    showNotifications: showNotifications ?? this.showNotifications,
    showSavedProducts: showSavedProducts ?? this.showSavedProducts,
  );

  Map<String, dynamic> toJson() => {
    'showCyclePhase': showCyclePhase,
    'showPregnancyChance': showPregnancyChance,
    'showMoment': showMoment,
    'showSexDrive': showSexDrive,
    'showSymptoms': showSymptoms,
    'showWaterIntake': showWaterIntake,
    'showMedications': showMedications,
    'showJournal': showJournal,
    'showCravings': showCravings,
    'showPregnancy': showPregnancy,
    'showAppointments': showAppointments,
    'showNotifications': showNotifications,
    'showSavedProducts': showSavedProducts,
  };

  factory PartnerPrivacySettings.fromJson(Map<String, dynamic> j) =>
      PartnerPrivacySettings(
        showCyclePhase: j['showCyclePhase'] ?? j['show_cycle_phase'] ?? true,
        showPregnancyChance: j['showPregnancyChance'] ?? j['show_pregnancy_chance'] ?? true,
        showMoment: j['showMoment'] ?? j['show_moment'] ?? true,
        showSexDrive: j['showSexDrive'] ?? j['show_sex_drive'] ?? true,
        showSymptoms: j['showSymptoms'] ?? j['show_symptoms'] ?? true,
        showWaterIntake: j['showWaterIntake'] ?? j['show_water_intake'] ?? true,
        showMedications: j['showMedications'] ?? j['show_medications'] ?? true,
        showJournal: j['showJournal'] ?? j['show_journal'] ?? true,
        showCravings: j['showCravings'] ?? j['show_cravings'] ?? true,
        showPregnancy: j['showPregnancy'] ?? j['show_pregnancy'] ?? true,
        showAppointments: j['showAppointments'] ?? j['show_appointments'] ?? true,
        showNotifications: j['showNotifications'] ?? j['show_notifications'] ?? true,
        showSavedProducts: j['showSavedProducts'] ?? j['show_saved_products'] ?? true,
      );
}

// ── Supporting models ─────────────────────────────────────────────────────────

class PartnerCraving {
  final String id;
  final String foodName;
  final String? foodEmoji;
  final DateTime addedAt;

  const PartnerCraving({required this.id, required this.foodName, this.foodEmoji, required this.addedAt});

  factory PartnerCraving.fromJson(Map<String, dynamic> j) => PartnerCraving(
    id: j['id'] as String? ?? '',
    foodName: j['food_name'] as String? ?? '',
    foodEmoji: j['food_emoji'] as String?,
    addedAt: j['added_at'] != null ? DateTime.tryParse(j['added_at'] as String) ?? DateTime.now() : DateTime.now(),
  );

  Map<String, dynamic> toJson() => {'id': id, 'food_name': foodName, 'food_emoji': foodEmoji, 'added_at': addedAt.toIso8601String()};
}

class PartnerAppointment {
  final String id;
  final String title;
  final DateTime dateTime;
  final String? location;
  final String? notes;

  const PartnerAppointment({required this.id, required this.title, required this.dateTime, this.location, this.notes});

  factory PartnerAppointment.fromJson(Map<String, dynamic> j) => PartnerAppointment(
    id: j['id'] as String? ?? '',
    title: j['title'] as String? ?? '',
    dateTime: j['date_time'] != null ? DateTime.tryParse(j['date_time'] as String) ?? DateTime.now() : DateTime.now(),
    location: j['location'] as String?,
    notes: j['notes'] as String?,
  );

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'date_time': dateTime.toIso8601String(), 'location': location, 'notes': notes};
}

// ── Partner data snapshot ─────────────────────────────────────────────────────

class PartnerData {
  final String name;
  final String? email;
  final String cyclePhase;
  final int cycleDay;
  final int cycleLength;
  final String? nextPeriodDate;
  final double pregnancyChance;
  final int? ovulationDaysLeft;
  final String? moment;
  final Map<String, String> recentMoods;
  final String? sexDrive;
  final List<String> symptoms;
  final int waterIntakeMl;
  final int waterGoalMl;
  final List<String> medications;
  final String? journalSnippet;
  final List<PartnerCraving> cravings;
  final bool isPregnant;
  final int? pregnancyWeek;
  final String? pregnancyDueDate;
  final String? babySizeComparison;
  final List<PartnerAppointment> appointments;
  final int missYouCount;

  const PartnerData({
    required this.name,
    this.email,
    required this.cyclePhase,
    required this.cycleDay,
    this.cycleLength = 28,
    this.nextPeriodDate,
    this.pregnancyChance = 0.0,
    this.ovulationDaysLeft,
    this.moment,
    this.recentMoods = const {},
    this.sexDrive,
    this.symptoms = const [],
    this.waterIntakeMl = 0,
    this.waterGoalMl = 2000,
    this.medications = const [],
    this.journalSnippet,
    this.cravings = const [],
    this.isPregnant = false,
    this.pregnancyWeek,
    this.pregnancyDueDate,
    this.babySizeComparison,
    this.appointments = const [],
    this.missYouCount = 0,
  });

  Map<String, dynamic> toJson() => {
    'name': name, 'email': email, 'cyclePhase': cyclePhase, 'cycleDay': cycleDay,
    'cycleLength': cycleLength,
    'nextPeriodDate': nextPeriodDate, 'pregnancyChance': pregnancyChance,
    'ovulationDaysLeft': ovulationDaysLeft, 'moment': moment,
    'recentMoods': recentMoods, 'sexDrive': sexDrive,
    'symptoms': symptoms, 'waterIntakeMl': waterIntakeMl, 'waterGoalMl': waterGoalMl,
    'medications': medications, 'journalSnippet': journalSnippet,
    'cravings': cravings.map((c) => c.toJson()).toList(),
    'isPregnant': isPregnant, 'pregnancyWeek': pregnancyWeek,
    'pregnancyDueDate': pregnancyDueDate, 'babySizeComparison': babySizeComparison,
    'appointments': appointments.map((a) => a.toJson()).toList(),
    'missYouCount': missYouCount,
  };

  factory PartnerData.fromJson(Map<String, dynamic> j) => PartnerData(
    name: j['name'] ?? 'Partner',
    email: j['email'],
    cyclePhase: j['cyclePhase'] ?? 'Unknown',
    cycleDay: j['cycleDay'] ?? 1,
    cycleLength: (j['cycleLength'] as num?)?.toInt() ?? 28,
    nextPeriodDate: j['nextPeriodDate'],
    pregnancyChance: (j['pregnancyChance'] ?? 0.0).toDouble(),
    ovulationDaysLeft: j['ovulationDaysLeft'],
    moment: j['moment'],
    recentMoods: j['recentMoods'] is Map
        ? (j['recentMoods'] as Map).map((k, v) => MapEntry(k.toString(), v.toString()))
        : const {},
    sexDrive: j['sexDrive'],
    symptoms: List<String>.from(j['symptoms'] ?? []),
    waterIntakeMl: j['waterIntakeMl'] ?? 0,
    waterGoalMl: j['waterGoalMl'] ?? 2000,
    medications: List<String>.from(j['medications'] ?? []),
    journalSnippet: j['journalSnippet'],
    cravings: (j['cravings'] as List<dynamic>? ?? []).map((c) => PartnerCraving.fromJson(Map<String, dynamic>.from(c))).toList(),
    isPregnant: j['isPregnant'] ?? false,
    pregnancyWeek: j['pregnancyWeek'],
    pregnancyDueDate: j['pregnancyDueDate'],
    babySizeComparison: j['babySizeComparison'],
    appointments: (j['appointments'] as List<dynamic>? ?? []).map((a) => PartnerAppointment.fromJson(Map<String, dynamic>.from(a))).toList(),
    missYouCount: j['missYouCount'] ?? 0,
  );

  PartnerData copyWith({
    String? name,
    String? email,
    String? cyclePhase,
    int? cycleDay,
    int? cycleLength,
    String? nextPeriodDate,
    double? pregnancyChance,
    int? ovulationDaysLeft,
    String? moment,
    Map<String, String>? recentMoods,
    String? sexDrive,
    List<String>? symptoms,
    int? waterIntakeMl,
    int? waterGoalMl,
    List<String>? medications,
    String? journalSnippet,
    List<PartnerCraving>? cravings,
    bool? isPregnant,
    int? pregnancyWeek,
    String? pregnancyDueDate,
    String? babySizeComparison,
    List<PartnerAppointment>? appointments,
    int? missYouCount,
  }) =>
      PartnerData(
        name: name ?? this.name,
        email: email ?? this.email,
        cyclePhase: cyclePhase ?? this.cyclePhase,
        cycleDay: cycleDay ?? this.cycleDay,
        cycleLength: cycleLength ?? this.cycleLength,
        nextPeriodDate: nextPeriodDate ?? this.nextPeriodDate,
        pregnancyChance: pregnancyChance ?? this.pregnancyChance,
        ovulationDaysLeft: ovulationDaysLeft ?? this.ovulationDaysLeft,
        moment: moment ?? this.moment,
        recentMoods: recentMoods ?? this.recentMoods,
        sexDrive: sexDrive ?? this.sexDrive,
        symptoms: symptoms ?? this.symptoms,
        waterIntakeMl: waterIntakeMl ?? this.waterIntakeMl,
        waterGoalMl: waterGoalMl ?? this.waterGoalMl,
        medications: medications ?? this.medications,
        journalSnippet: journalSnippet ?? this.journalSnippet,
        cravings: cravings ?? this.cravings,
        isPregnant: isPregnant ?? this.isPregnant,
        pregnancyWeek: pregnancyWeek ?? this.pregnancyWeek,
        pregnancyDueDate: pregnancyDueDate ?? this.pregnancyDueDate,
        babySizeComparison: babySizeComparison ?? this.babySizeComparison,
        appointments: appointments ?? this.appointments,
        missYouCount: missYouCount ?? this.missYouCount,
      );
}

// ── Full connection state ─────────────────────────────────────────────────────

class PartnerConnection {
  final PartnerStatus status;
  final String? myCode;
  final DateTime? codeExpiresAt;
  final String? partnerCode;
  final String? partnerName;
  final String? partnerUserId;
  final PartnerPrivacySettings privacy;
  final PartnerData? partnerData;

  const PartnerConnection({
    this.status = PartnerStatus.notConnected,
    this.myCode,
    this.codeExpiresAt,
    this.partnerCode,
    this.partnerName,
    this.partnerUserId,
    this.privacy = const PartnerPrivacySettings(),
    this.partnerData,
  });

  bool get isCodeExpired => codeExpiresAt == null || DateTime.now().isAfter(codeExpiresAt!);
  int get codeExpiryDaysLeft {
    if (codeExpiresAt == null) return 0;
    final d = codeExpiresAt!.difference(DateTime.now()).inDays;
    return d < 0 ? 0 : d;
  }

  PartnerConnection copyWith({
    PartnerStatus? status, String? myCode, DateTime? codeExpiresAt,
    String? partnerCode, String? partnerName, String? partnerUserId, PartnerPrivacySettings? privacy,
    PartnerData? partnerData, bool clearPartnerData = false, bool clearMyCode = false,
  }) => PartnerConnection(
    status: status ?? this.status,
    myCode: clearMyCode ? null : (myCode ?? this.myCode),
    codeExpiresAt: clearMyCode ? null : (codeExpiresAt ?? this.codeExpiresAt),
    partnerCode: partnerCode ?? this.partnerCode,
    partnerName: partnerName ?? this.partnerName,
    partnerUserId: partnerUserId ?? this.partnerUserId,
    privacy: privacy ?? this.privacy,
    partnerData: clearPartnerData ? null : (partnerData ?? this.partnerData),
  );

  Map<String, dynamic> toJson() => {
    'status': status.index, 'myCode': myCode,
    'codeExpiresAt': codeExpiresAt?.toIso8601String(),
    'partnerCode': partnerCode, 'partnerName': partnerName,
    'partnerUserId': partnerUserId,
    'privacy': privacy.toJson(), 'partnerData': partnerData?.toJson(),
  };

  factory PartnerConnection.fromJson(Map<String, dynamic> j) => PartnerConnection(
    status: PartnerStatus.values[j['status'] ?? 0],
    myCode: j['myCode'],
    codeExpiresAt: j['codeExpiresAt'] != null ? DateTime.tryParse(j['codeExpiresAt']) : null,
    partnerCode: j['partnerCode'],
    partnerName: j['partnerName'],
    partnerUserId: j['partnerUserId'],
    privacy: j['privacy'] != null ? PartnerPrivacySettings.fromJson(Map<String, dynamic>.from(j['privacy'])) : const PartnerPrivacySettings(),
    partnerData: j['partnerData'] != null ? PartnerData.fromJson(Map<String, dynamic>.from(j['partnerData'])) : null,
  );
}

class PartnerNudgeEvent {
  final String senderId;
  final String senderName;
  final String message;
  final String type; // 'hug', 'miss_you', 'gift', 'quiz'
  final DateTime timestamp;
  final Map<String, dynamic>? extra;

  PartnerNudgeEvent({
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.type,
    required this.timestamp,
    this.extra,
  });

  Map<String, dynamic> toJson() => {
    'senderId': senderId,
    'senderName': senderName,
    'message': message,
    'type': type,
    'timestamp': timestamp.toIso8601String(),
    'extra': extra,
  };

  factory PartnerNudgeEvent.fromJson(Map<String, dynamic> j) => PartnerNudgeEvent(
    senderId: j['senderId'] as String? ?? '',
    senderName: j['senderName'] as String? ?? 'Partner',
    message: j['message'] as String? ?? '',
    type: j['type'] as String? ?? 'hug',
    timestamp: j['timestamp'] != null ? (DateTime.tryParse(j['timestamp']) ?? DateTime.now()) : DateTime.now(),
    extra: j['extra'] != null ? Map<String, dynamic>.from(j['extra']) : null,
  );
}
