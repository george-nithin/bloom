/// Partner Mode — data model & state enum

enum PartnerStatus {
  /// No partner linked, no code generated
  notConnected,
  /// Code generated and sent; waiting for partner to enter it
  waitingForPartner,
  /// Partner entered this user's code; they need to confirm
  pendingAccept,
  /// Both confirmed — fully connected
  connected,
}

/// What data this user allows their partner to see
class PartnerPrivacySettings {
  final bool showPregnancyChance;
  final bool showMoment;
  final bool showSexDrive;
  final bool showSymptoms;
  final bool showCyclePhase;

  const PartnerPrivacySettings({
    this.showPregnancyChance = true,
    this.showMoment = true,
    this.showSexDrive = true,
    this.showSymptoms = true,
    this.showCyclePhase = true,
  });

  PartnerPrivacySettings copyWith({
    bool? showPregnancyChance,
    bool? showMoment,
    bool? showSexDrive,
    bool? showSymptoms,
    bool? showCyclePhase,
  }) {
    return PartnerPrivacySettings(
      showPregnancyChance: showPregnancyChance ?? this.showPregnancyChance,
      showMoment: showMoment ?? this.showMoment,
      showSexDrive: showSexDrive ?? this.showSexDrive,
      showSymptoms: showSymptoms ?? this.showSymptoms,
      showCyclePhase: showCyclePhase ?? this.showCyclePhase,
    );
  }

  Map<String, dynamic> toJson() => {
        'showPregnancyChance': showPregnancyChance,
        'showMoment': showMoment,
        'showSexDrive': showSexDrive,
        'showSymptoms': showSymptoms,
        'showCyclePhase': showCyclePhase,
      };

  factory PartnerPrivacySettings.fromJson(Map<String, dynamic> json) =>
      PartnerPrivacySettings(
        showPregnancyChance: json['showPregnancyChance'] ?? true,
        showMoment: json['showMoment'] ?? true,
        showSexDrive: json['showSexDrive'] ?? true,
        showSymptoms: json['showSymptoms'] ?? true,
        showCyclePhase: json['showCyclePhase'] ?? true,
      );
}

/// Data about the connected partner (read-only, shared by the partner)
class PartnerData {
  final String name;
  final String cyclePhase;      // e.g. "Period", "Ovulation"
  final int cycleDay;           // e.g. 1
  final String? moment;         // e.g. "Good", "Feeling low"
  final String? sexDrive;       // e.g. "Medium", "High"
  final List<String> symptoms;  // e.g. ["Cramps", "Bloating"]
  final double pregnancyChance; // 0.0 – 1.0
  final int? ovulationDaysLeft;
  final String? nextPeriodDate;

  const PartnerData({
    required this.name,
    required this.cyclePhase,
    required this.cycleDay,
    this.moment,
    this.sexDrive,
    this.symptoms = const [],
    this.pregnancyChance = 0.0,
    this.ovulationDaysLeft,
    this.nextPeriodDate,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'cyclePhase': cyclePhase,
        'cycleDay': cycleDay,
        'moment': moment,
        'sexDrive': sexDrive,
        'symptoms': symptoms,
        'pregnancyChance': pregnancyChance,
        'ovulationDaysLeft': ovulationDaysLeft,
        'nextPeriodDate': nextPeriodDate,
      };

  factory PartnerData.fromJson(Map<String, dynamic> json) => PartnerData(
        name: json['name'] ?? 'Partner',
        cyclePhase: json['cyclePhase'] ?? 'Unknown',
        cycleDay: json['cycleDay'] ?? 1,
        moment: json['moment'],
        sexDrive: json['sexDrive'],
        symptoms: List<String>.from(json['symptoms'] ?? []),
        pregnancyChance: (json['pregnancyChance'] ?? 0.0).toDouble(),
        ovulationDaysLeft: json['ovulationDaysLeft'],
        nextPeriodDate: json['nextPeriodDate'],
      );
}

/// Full partner connection state stored in BloomState
class PartnerConnection {
  final PartnerStatus status;
  final String? myCode;           // Code I generated
  final DateTime? codeExpiresAt;  // When my code expires (7 days)
  final String? partnerCode;      // Code from my partner (entered by me)
  final String? partnerName;
  final PartnerPrivacySettings privacy;
  final PartnerData? partnerData; // Live data shared by partner

  const PartnerConnection({
    this.status = PartnerStatus.notConnected,
    this.myCode,
    this.codeExpiresAt,
    this.partnerCode,
    this.partnerName,
    this.privacy = const PartnerPrivacySettings(),
    this.partnerData,
  });

  bool get isCodeExpired {
    if (codeExpiresAt == null) return true;
    return DateTime.now().isAfter(codeExpiresAt!);
  }

  int get codeExpiryDaysLeft {
    if (codeExpiresAt == null) return 0;
    return codeExpiresAt!.difference(DateTime.now()).inDays;
  }

  PartnerConnection copyWith({
    PartnerStatus? status,
    String? myCode,
    DateTime? codeExpiresAt,
    String? partnerCode,
    String? partnerName,
    PartnerPrivacySettings? privacy,
    PartnerData? partnerData,
    bool clearPartnerData = false,
    bool clearMyCode = false,
  }) {
    return PartnerConnection(
      status: status ?? this.status,
      myCode: clearMyCode ? null : (myCode ?? this.myCode),
      codeExpiresAt: clearMyCode ? null : (codeExpiresAt ?? this.codeExpiresAt),
      partnerCode: partnerCode ?? this.partnerCode,
      partnerName: partnerName ?? this.partnerName,
      privacy: privacy ?? this.privacy,
      partnerData: clearPartnerData ? null : (partnerData ?? this.partnerData),
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status.index,
        'myCode': myCode,
        'codeExpiresAt': codeExpiresAt?.toIso8601String(),
        'partnerCode': partnerCode,
        'partnerName': partnerName,
        'privacy': privacy.toJson(),
        'partnerData': partnerData?.toJson(),
      };

  factory PartnerConnection.fromJson(Map<String, dynamic> json) =>
      PartnerConnection(
        status: PartnerStatus.values[json['status'] ?? 0],
        myCode: json['myCode'],
        codeExpiresAt: json['codeExpiresAt'] != null
            ? DateTime.tryParse(json['codeExpiresAt'])
            : null,
        partnerCode: json['partnerCode'],
        partnerName: json['partnerName'],
        privacy: json['privacy'] != null
            ? PartnerPrivacySettings.fromJson(
                Map<String, dynamic>.from(json['privacy']))
            : const PartnerPrivacySettings(),
        partnerData: json['partnerData'] != null
            ? PartnerData.fromJson(
                Map<String, dynamic>.from(json['partnerData']))
            : null,
      );
}
