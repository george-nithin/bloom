class PregnancyWeekDetail {
  final String id;
  final int weekNumber;

  // Hero / Size
  final String? fruitSizeName;
  final String? fruitEmoji;
  final double? babyLengthCm;
  final double? babyWeightG;

  // Text sections
  final String? overview;
  final String? babyDevelopment;
  final String? mothersBody;
  final String? hormones;
  final String? nutrition;
  final String? exercise;
  final String? sleep;
  final String? mentalHealth;
  final String? sexAndIntimacy;
  final String? lifestyle;
  final String? medicalCare;
  final String? specialConditions;
  final String? partnerTips;

  // List sections
  final List<String> symptoms;
  final List<String> checklist;
  final List<String> shopping;
  final List<String> redFlags;

  // Structured sections
  final List<Map<String, String>> faq;          // [{q, a}]
  final List<Map<String, String>> mythVsFact;   // [{myth, fact}]
  final List<Map<String, String>> references;   // [{title, url}]

  PregnancyWeekDetail({
    required this.id,
    required this.weekNumber,
    this.fruitSizeName,
    this.fruitEmoji,
    this.babyLengthCm,
    this.babyWeightG,
    this.overview,
    this.babyDevelopment,
    this.mothersBody,
    this.hormones,
    this.nutrition,
    this.exercise,
    this.sleep,
    this.mentalHealth,
    this.sexAndIntimacy,
    this.lifestyle,
    this.medicalCare,
    this.specialConditions,
    this.partnerTips,
    this.symptoms = const [],
    this.checklist = const [],
    this.shopping = const [],
    this.redFlags = const [],
    this.faq = const [],
    this.mythVsFact = const [],
    this.references = const [],
  });

  static final RegExp _leadingBulletRe = RegExp(r'^[\s•◦▪▫‣⁃\-\*–—]+');

  /// Strips leading bullet characters (•, -, *, –, etc.) from every line.
  static String? stripLeadingBullets(String? raw) {
    if (raw == null) return null;
    final cleaned = raw
        .split('\n')
        .map((line) => line.replaceFirst(_leadingBulletRe, '').trim())
        .where((line) => line.isNotEmpty)
        .join('\n');
    return cleaned.isEmpty ? null : cleaned;
  }

  factory PregnancyWeekDetail.fromJson(Map<String, dynamic> json) {
    List<String> _parseStringList(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) {
        return raw
            .map((e) => e.toString().replaceFirst(_leadingBulletRe, '').trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      return [];
    }

    List<Map<String, String>> _parseMapList(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) {
        return raw.map((e) {
          if (e is Map) {
            return e.map((k, v) => MapEntry(k.toString(), v?.toString() ?? ''));
          }
          return <String, String>{};
        }).toList();
      }
      return [];
    }

    return PregnancyWeekDetail(
      id: json['id'] as String? ?? '',
      weekNumber: json['week_number'] as int? ?? 0,
      fruitSizeName: json['fruit_size_name'] as String?,
      fruitEmoji: json['fruit_emoji'] as String?,
      babyLengthCm: (json['baby_length_cm'] as num?)?.toDouble(),
      babyWeightG: (json['baby_weight_g'] as num?)?.toDouble(),
      overview: stripLeadingBullets(json['overview'] as String?),
      babyDevelopment: stripLeadingBullets(json['baby_development'] as String?),
      mothersBody: stripLeadingBullets(json['mothers_body'] as String?),
      hormones: stripLeadingBullets(json['hormones'] as String?),
      nutrition: stripLeadingBullets(json['nutrition'] as String?),
      exercise: stripLeadingBullets(json['exercise'] as String?),
      sleep: stripLeadingBullets(json['sleep'] as String?),
      mentalHealth: stripLeadingBullets(json['mental_health'] as String?),
      sexAndIntimacy: stripLeadingBullets(json['sex_and_intimacy'] as String?),
      lifestyle: stripLeadingBullets(json['lifestyle'] as String?),
      medicalCare: stripLeadingBullets(json['medical_care'] as String?),
      specialConditions:
          stripLeadingBullets(json['special_conditions'] as String?),
      partnerTips: stripLeadingBullets(json['partner_tips'] as String?),
      symptoms: _parseStringList(json['symptoms']),
      checklist: _parseStringList(json['checklist']),
      shopping: _parseStringList(json['shopping']),
      redFlags: _parseStringList(json['red_flags']),
      faq: _parseMapList(json['faq']),
      mythVsFact: _parseMapList(json['myth_vs_fact']),
      references: _parseMapList(json['references']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'week_number': weekNumber,
      'fruit_size_name': fruitSizeName,
      'fruit_emoji': fruitEmoji,
      'baby_length_cm': babyLengthCm,
      'baby_weight_g': babyWeightG,
      'overview': overview,
      'baby_development': babyDevelopment,
      'mothers_body': mothersBody,
      'hormones': hormones,
      'nutrition': nutrition,
      'exercise': exercise,
      'sleep': sleep,
      'mental_health': mentalHealth,
      'sex_and_intimacy': sexAndIntimacy,
      'lifestyle': lifestyle,
      'medical_care': medicalCare,
      'special_conditions': specialConditions,
      'partner_tips': partnerTips,
      'symptoms': symptoms,
      'checklist': checklist,
      'shopping': shopping,
      'red_flags': redFlags,
      'faq': faq,
      'myth_vs_fact': mythVsFact,
      'references': references,
    };
  }
}
