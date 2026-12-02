import 'package:flutter/material.dart';

/// Persistent, progressive self-care wellness profile collected gently over time
/// (inspired by Flo & Clover's contextual personalization without overwhelming
/// the user with a single long sequential questionnaire).
class WellnessProfile {
  final List<String> relevantPredictions;
  final List<String> breastExams;
  final List<String> medications;
  final String? ttcDuration;
  final String? idealConceiveMonth;
  final String? sleepQuality;
  final List<String> periodSymptomProfile;
  final String? activityPreference;
  final List<String> nutritionFocus;
  final List<String> skippedTopics;
  final String? updatedAt;

  const WellnessProfile({
    this.relevantPredictions = const [],
    this.breastExams = const [],
    this.medications = const [],
    this.ttcDuration,
    this.idealConceiveMonth,
    this.sleepQuality,
    this.periodSymptomProfile = const [],
    this.activityPreference,
    this.nutritionFocus = const [],
    this.skippedTopics = const [],
    this.updatedAt,
  });

  bool get isEmpty =>
      relevantPredictions.isEmpty &&
      breastExams.isEmpty &&
      medications.isEmpty &&
      (ttcDuration == null || ttcDuration!.isEmpty) &&
      (idealConceiveMonth == null || idealConceiveMonth!.isEmpty) &&
      (sleepQuality == null || sleepQuality!.isEmpty) &&
      periodSymptomProfile.isEmpty &&
      (activityPreference == null || activityPreference!.isEmpty) &&
      nutritionFocus.isEmpty;

  bool hasAnsweredTopic(String topicId) {
    switch (topicId) {
      case WellnessTopicId.predictions:
        return relevantPredictions.isNotEmpty;
      case WellnessTopicId.breastExams:
        return breastExams.isNotEmpty;
      case WellnessTopicId.medications:
        return medications.isNotEmpty;
      case WellnessTopicId.ttcDuration:
        return ttcDuration != null && ttcDuration!.isNotEmpty;
      case WellnessTopicId.idealConceiveMonth:
        return idealConceiveMonth != null && idealConceiveMonth!.isNotEmpty;
      case WellnessTopicId.sleepQuality:
        return sleepQuality != null && sleepQuality!.isNotEmpty;
      case WellnessTopicId.periodSymptoms:
        return periodSymptomProfile.isNotEmpty;
      case WellnessTopicId.activityPreference:
        return activityPreference != null && activityPreference!.isNotEmpty;
      case WellnessTopicId.nutritionFocus:
        return nutritionFocus.isNotEmpty;
      default:
        return false;
    }
  }

  List<String> selectedValuesForTopic(String topicId) {
    switch (topicId) {
      case WellnessTopicId.predictions:
        return relevantPredictions;
      case WellnessTopicId.breastExams:
        return breastExams;
      case WellnessTopicId.medications:
        return medications;
      case WellnessTopicId.ttcDuration:
        return ttcDuration != null && ttcDuration!.isNotEmpty ? [ttcDuration!] : [];
      case WellnessTopicId.idealConceiveMonth:
        return idealConceiveMonth != null && idealConceiveMonth!.isNotEmpty
            ? [idealConceiveMonth!]
            : [];
      case WellnessTopicId.sleepQuality:
        return sleepQuality != null && sleepQuality!.isNotEmpty ? [sleepQuality!] : [];
      case WellnessTopicId.periodSymptoms:
        return periodSymptomProfile;
      case WellnessTopicId.activityPreference:
        return activityPreference != null && activityPreference!.isNotEmpty
            ? [activityPreference!]
            : [];
      case WellnessTopicId.nutritionFocus:
        return nutritionFocus;
      default:
        return [];
    }
  }

  WellnessProfile withTopicAnswer(String topicId, List<String> values) {
    final cleaned = values.where((v) => v.trim().isNotEmpty).toList();
    final updatedSkipped = List<String>.from(skippedTopics)..remove(topicId);
    final now = DateTime.now().toIso8601String();

    switch (topicId) {
      case WellnessTopicId.predictions:
        return copyWith(
          relevantPredictions: cleaned,
          skippedTopics: updatedSkipped,
          updatedAt: now,
        );
      case WellnessTopicId.breastExams:
        return copyWith(
          breastExams: cleaned,
          skippedTopics: updatedSkipped,
          updatedAt: now,
        );
      case WellnessTopicId.medications:
        return copyWith(
          medications: cleaned,
          skippedTopics: updatedSkipped,
          updatedAt: now,
        );
      case WellnessTopicId.ttcDuration:
        return copyWith(
          ttcDuration: cleaned.isEmpty ? null : cleaned.first,
          clearTtcDuration: cleaned.isEmpty,
          skippedTopics: updatedSkipped,
          updatedAt: now,
        );
      case WellnessTopicId.idealConceiveMonth:
        return copyWith(
          idealConceiveMonth: cleaned.isEmpty ? null : cleaned.first,
          clearIdealConceiveMonth: cleaned.isEmpty,
          skippedTopics: updatedSkipped,
          updatedAt: now,
        );
      case WellnessTopicId.sleepQuality:
        return copyWith(
          sleepQuality: cleaned.isEmpty ? null : cleaned.first,
          clearSleepQuality: cleaned.isEmpty,
          skippedTopics: updatedSkipped,
          updatedAt: now,
        );
      case WellnessTopicId.periodSymptoms:
        return copyWith(
          periodSymptomProfile: cleaned,
          skippedTopics: updatedSkipped,
          updatedAt: now,
        );
      case WellnessTopicId.activityPreference:
        return copyWith(
          activityPreference: cleaned.isEmpty ? null : cleaned.first,
          clearActivityPreference: cleaned.isEmpty,
          skippedTopics: updatedSkipped,
          updatedAt: now,
        );
      case WellnessTopicId.nutritionFocus:
        return copyWith(
          nutritionFocus: cleaned,
          skippedTopics: updatedSkipped,
          updatedAt: now,
        );
      default:
        return this;
    }
  }

  WellnessProfile withTopicSkipped(String topicId) {
    if (skippedTopics.contains(topicId)) return this;
    return copyWith(
      skippedTopics: [...skippedTopics, topicId],
      updatedAt: DateTime.now().toIso8601String(),
    );
  }

  WellnessProfile copyWith({
    List<String>? relevantPredictions,
    List<String>? breastExams,
    List<String>? medications,
    String? ttcDuration,
    bool clearTtcDuration = false,
    String? idealConceiveMonth,
    bool clearIdealConceiveMonth = false,
    String? sleepQuality,
    bool clearSleepQuality = false,
    List<String>? periodSymptomProfile,
    String? activityPreference,
    bool clearActivityPreference = false,
    List<String>? nutritionFocus,
    List<String>? skippedTopics,
    String? updatedAt,
  }) {
    return WellnessProfile(
      relevantPredictions: relevantPredictions ?? this.relevantPredictions,
      breastExams: breastExams ?? this.breastExams,
      medications: medications ?? this.medications,
      ttcDuration: clearTtcDuration ? null : (ttcDuration ?? this.ttcDuration),
      idealConceiveMonth: clearIdealConceiveMonth
          ? null
          : (idealConceiveMonth ?? this.idealConceiveMonth),
      sleepQuality: clearSleepQuality ? null : (sleepQuality ?? this.sleepQuality),
      periodSymptomProfile: periodSymptomProfile ?? this.periodSymptomProfile,
      activityPreference: clearActivityPreference
          ? null
          : (activityPreference ?? this.activityPreference),
      nutritionFocus: nutritionFocus ?? this.nutritionFocus,
      skippedTopics: skippedTopics ?? this.skippedTopics,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'relevantPredictions': relevantPredictions,
        'breastExams': breastExams,
        'medications': medications,
        'ttcDuration': ttcDuration,
        'idealConceiveMonth': idealConceiveMonth,
        'sleepQuality': sleepQuality,
        'periodSymptomProfile': periodSymptomProfile,
        'activityPreference': activityPreference,
        'nutritionFocus': nutritionFocus,
        'skippedTopics': skippedTopics,
        'updatedAt': updatedAt,
      };

  factory WellnessProfile.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const WellnessProfile();
    List<String> parseList(dynamic val) {
      if (val is List) {
        return val.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
      }
      return const [];
    }

    String? parseString(dynamic val) {
      if (val is String && val.trim().isNotEmpty) return val.trim();
      return null;
    }

    return WellnessProfile(
      relevantPredictions: parseList(json['relevantPredictions']),
      breastExams: parseList(json['breastExams']),
      medications: parseList(json['medications']),
      ttcDuration: parseString(json['ttcDuration']),
      idealConceiveMonth: parseString(json['idealConceiveMonth']),
      sleepQuality: parseString(json['sleepQuality']),
      periodSymptomProfile: parseList(json['periodSymptomProfile']),
      activityPreference: parseString(json['activityPreference']),
      nutritionFocus: parseList(json['nutritionFocus']),
      skippedTopics: parseList(json['skippedTopics']),
      updatedAt: parseString(json['updatedAt']),
    );
  }
}

abstract class WellnessTopicId {
  static const String predictions = 'predictions';
  static const String breastExams = 'breast_exams';
  static const String medications = 'medications';
  static const String ttcDuration = 'ttc_duration';
  static const String idealConceiveMonth = 'ideal_conceive_month';
  static const String sleepQuality = 'sleep_quality';
  static const String periodSymptoms = 'period_symptoms';
  static const String activityPreference = 'activity_preference';
  static const String nutritionFocus = 'nutrition_focus';
}

class WellnessOption {
  final String value;
  final String label;
  final String? subtitle;
  final bool isExclusive;
  final bool isSelectAll;

  const WellnessOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.isExclusive = false,
    this.isSelectAll = false,
  });
}

class WellnessTopic {
  final String id;
  final String shortLabel;
  final String categoryTag;
  final String question;
  final String? guidanceNote;
  final String teaser;
  final bool multiSelect;
  final bool requiresTryingToConceive;
  final bool hideWhenPregnant;
  final IconData icon;
  final Color accentColor;
  final List<WellnessOption> Function(DateTime now) optionsBuilder;

  const WellnessTopic({
    required this.id,
    required this.shortLabel,
    required this.categoryTag,
    required this.question,
    this.guidanceNote,
    required this.teaser,
    required this.multiSelect,
    this.requiresTryingToConceive = false,
    this.hideWhenPregnant = false,
    required this.icon,
    required this.accentColor,
    required this.optionsBuilder,
  });

  List<WellnessOption> buildOptions({DateTime? now}) =>
      optionsBuilder(now ?? DateTime.now());
}

enum SelfCareToolkitTarget {
  hydration,
  yoga,
  breathing,
  mood,
  assessments,
  reminders,
}

class WellnessInsight {
  final String id;
  final String topicId;
  final String badge;
  final String title;
  final String body;
  final IconData icon;
  final Color accentColor;
  final Color bgColor;
  final SelfCareToolkitTarget? recommendedTool;
  final String? actionLabel;

  const WellnessInsight({
    required this.id,
    required this.topicId,
    required this.badge,
    required this.title,
    required this.body,
    required this.icon,
    required this.accentColor,
    required this.bgColor,
    this.recommendedTool,
    this.actionLabel,
  });
}

const List<String> _kMonthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

List<WellnessOption> _buildIdealConceiveMonthOptions(DateTime now) {
  final List<WellnessOption> options = [];
  for (int i = 1; i <= 6; i++) {
    final conceiveDate = DateTime(now.year, now.month + i, 1);
    final deliveryDate = DateTime(conceiveDate.year, conceiveDate.month + 9, 1);
    final conceiveLabel =
        '${_kMonthNames[conceiveDate.month - 1]} ${conceiveDate.year}';
    final deliveryLabel =
        'Delivery: ${_kMonthNames[deliveryDate.month - 1]} ${deliveryDate.year}';
    options.add(
      WellnessOption(
        value: '$conceiveLabel ($deliveryLabel)',
        label: conceiveLabel,
        subtitle: deliveryLabel,
      ),
    );
  }
  return options;
}

/// Curated catalog of progressive self-care questions modeled after Flo & Clover
/// and women's preventive wellness research.
final List<WellnessTopic> kWellnessTopics = [
  WellnessTopic(
    id: WellnessTopicId.predictions,
    shortLabel: 'Predictions',
    categoryTag: 'Cycle Personalization',
    question: 'Choose the predictions that are most relevant to you',
    teaser: 'Pick which cycle forecasts & daily tips matter most so we keep Self Care clutter-free.',
    multiSelect: true,
    icon: Icons.auto_awesome_rounded,
    accentColor: const Color(0xFFF9388F),
    optionsBuilder: (_) => const [
      WellnessOption(
        value: 'All predictions',
        label: 'All predictions',
        isSelectAll: true,
      ),
      WellnessOption(value: 'Most fertile days', label: 'Most fertile days'),
      WellnessOption(value: 'Less fertile days', label: 'Less fertile days'),
      WellnessOption(value: 'Pregnancy test timing', label: 'Pregnancy test timing'),
      WellnessOption(value: 'Food tips for your cycle', label: 'Food tips for your cycle'),
      WellnessOption(value: 'Best days to make plans', label: 'Best days to make plans'),
      WellnessOption(
        value: 'Recommended activity level',
        label: 'Recommended activity level',
      ),
    ],
  ),
  WellnessTopic(
    id: WellnessTopicId.breastExams,
    shortLabel: 'Breast Health',
    categoryTag: 'Preventive Care',
    question: 'What breast examinations have you had?',
    guidanceNote:
        'We recommend: monthly breast self-examination, ultrasound when indicated, and biennial mammograms after age 40.',
    teaser: 'Share your screening history so Bloom can offer gentle preventive care reminders.',
    multiSelect: true,
    icon: Icons.favorite_rounded,
    accentColor: const Color(0xFFE85D8A),
    optionsBuilder: (_) => const [
      WellnessOption(
        value: 'Breast self-examination',
        label: 'Breast self-examination',
      ),
      WellnessOption(
        value: 'Examination and palpation by a doctor',
        label: 'Examination and palpation by a doctor',
      ),
      WellnessOption(value: 'Breast ultrasound', label: 'Breast ultrasound'),
      WellnessOption(value: 'Mammography', label: 'Mammography'),
      WellnessOption(
        value: "I don't remember",
        label: "I don't remember",
        isExclusive: true,
      ),
      WellnessOption(
        value: 'I have not had a breast exam',
        label: 'I have not had a breast exam',
        isExclusive: true,
      ),
    ],
  ),
  WellnessTopic(
    id: WellnessTopicId.medications,
    shortLabel: 'Medications',
    categoryTag: 'Health Context',
    question: 'What medications are you currently taking?',
    guidanceNote:
        'Some medications can subtly shift cycle length, energy, or sleep patterns.',
    teaser: 'Let us know about current medications to contextualize cycle or mood changes.',
    multiSelect: true,
    icon: Icons.medication_rounded,
    accentColor: const Color(0xFFD96B8A),
    optionsBuilder: (_) => const [
      WellnessOption(value: 'Sedatives', label: 'Sedatives'),
      WellnessOption(value: 'Antihistamines', label: 'Antihistamines'),
      WellnessOption(value: 'Antibiotics', label: 'Antibiotics'),
      WellnessOption(
        value: 'Hormonal or birth control',
        label: 'Hormonal or birth control',
      ),
      WellnessOption(
        value: 'Pain relievers / NSAIDs',
        label: 'Pain relievers / NSAIDs',
      ),
      WellnessOption(
        value: "I'm taking other medications",
        label: "I'm taking other medications",
      ),
      WellnessOption(
        value: "I don't take anything",
        label: "I don't take anything",
        isExclusive: true,
      ),
    ],
  ),
  WellnessTopic(
    id: WellnessTopicId.ttcDuration,
    shortLabel: 'TTC Journey',
    categoryTag: 'Conception Support',
    question: 'How long have you been trying to get pregnant?',
    guidanceNote:
        'Helps Bloom tailor fertility timing guidance and supportive milestones.',
    teaser: 'Share your conception timeline so we can personalize your fertile window insights.',
    multiSelect: false,
    requiresTryingToConceive: true,
    hideWhenPregnant: true,
    icon: Icons.child_friendly_rounded,
    accentColor: const Color(0xFFE06386),
    optionsBuilder: (_) => const [
      WellnessOption(value: 'Less than 6 months', label: 'Less than 6 months'),
      WellnessOption(value: '6–12 months', label: '6–12 months'),
      WellnessOption(value: '1 to 2 years', label: '1 to 2 years'),
      WellnessOption(value: '2 to 3 years', label: '2 to 3 years'),
      WellnessOption(value: '3 to 4 years', label: '3 to 4 years'),
      WellnessOption(value: 'Over 4 years', label: 'Over 4 years'),
    ],
  ),
  WellnessTopic(
    id: WellnessTopicId.idealConceiveMonth,
    shortLabel: 'Target Month',
    categoryTag: 'Conception Planning',
    question:
        "Let's imagine a perfect world in which you can choose your conceive date. What month would it be?",
    teaser: 'Pick an ideal target month to see estimated delivery timing and prep focus.',
    multiSelect: false,
    requiresTryingToConceive: true,
    hideWhenPregnant: true,
    icon: Icons.calendar_month_rounded,
    accentColor: const Color(0xFFF0788C),
    optionsBuilder: _buildIdealConceiveMonthOptions,
  ),
  WellnessTopic(
    id: WellnessTopicId.sleepQuality,
    shortLabel: 'Sleep',
    categoryTag: 'Rest & Recovery',
    question: 'How would you describe your typical sleep?',
    teaser: 'Tell us how you sleep so we can match evening wind-down & breathing routines.',
    multiSelect: false,
    icon: Icons.bedtime_rounded,
    accentColor: const Color(0xFF9C72C2),
    optionsBuilder: (_) => const [
      WellnessOption(value: 'Restful (7–9 hrs)', label: 'Restful (7–9 hrs)'),
      WellnessOption(
        value: 'Light or interrupted',
        label: 'Light or interrupted',
      ),
      WellnessOption(
        value: 'Trouble falling asleep',
        label: 'Trouble falling asleep',
      ),
      WellnessOption(
        value: 'Worse before my period',
        label: 'Worse before my period',
      ),
      WellnessOption(
        value: 'Usually under 6 hours',
        label: 'Usually under 6 hours',
      ),
    ],
  ),
  WellnessTopic(
    id: WellnessTopicId.periodSymptoms,
    shortLabel: 'Cycle Symptoms',
    categoryTag: 'Symptom Relief',
    question: 'Which cycle symptoms show up most often for you?',
    teaser: 'We use this to surface targeted relief stretches, hydration, and self-checks.',
    multiSelect: true,
    hideWhenPregnant: true,
    icon: Icons.spa_rounded,
    accentColor: const Color(0xFFE85D75),
    optionsBuilder: (_) => const [
      WellnessOption(
        value: 'Mild or manageable cramps',
        label: 'Mild or manageable cramps',
      ),
      WellnessOption(
        value: 'Strong cramps or backache',
        label: 'Strong cramps or backache',
      ),
      WellnessOption(
        value: 'Bloating & water retention',
        label: 'Bloating & water retention',
      ),
      WellnessOption(
        value: 'Headaches or migraines',
        label: 'Headaches or migraines',
      ),
      WellnessOption(
        value: 'Mood shifts or irritability',
        label: 'Mood shifts or irritability',
      ),
      WellnessOption(value: 'Skin breakouts', label: 'Skin breakouts'),
      WellnessOption(
        value: 'Low energy / fatigue',
        label: 'Low energy / fatigue',
      ),
      WellnessOption(
        value: 'Mostly symptom-free',
        label: 'Mostly symptom-free',
        isExclusive: true,
      ),
    ],
  ),
  WellnessTopic(
    id: WellnessTopicId.activityPreference,
    shortLabel: 'Movement',
    categoryTag: 'Energy & Fitness',
    question: 'How do you like to move your body?',
    teaser: 'Help Bloom match phase-synced workouts and gentle recovery sessions to you.',
    multiSelect: false,
    icon: Icons.self_improvement_rounded,
    accentColor: const Color(0xFF4EB89B),
    optionsBuilder: (_) => const [
      WellnessOption(
        value: 'Yoga & gentle stretching',
        label: 'Yoga & gentle stretching',
      ),
      WellnessOption(
        value: 'Walking & light cardio',
        label: 'Walking & light cardio',
      ),
      WellnessOption(
        value: 'Strength or HIIT workouts',
        label: 'Strength or HIIT workouts',
      ),
      WellnessOption(value: 'Cycle-synced mix', label: 'Cycle-synced mix'),
      WellnessOption(
        value: 'Just getting started',
        label: 'Just getting started',
      ),
    ],
  ),
  WellnessTopic(
    id: WellnessTopicId.nutritionFocus,
    shortLabel: 'Nutrition',
    categoryTag: 'Cycle Nourishment',
    question: 'What nutrition support helps you most?',
    teaser: 'Choose what you want to focus on for calmer cravings and steady energy.',
    multiSelect: true,
    icon: Icons.restaurant_rounded,
    accentColor: const Color(0xFFF4A261),
    optionsBuilder: (_) => const [
      WellnessOption(
        value: 'Iron & energy foods',
        label: 'Iron & energy foods',
      ),
      WellnessOption(
        value: 'Anti-bloating meals',
        label: 'Anti-bloating meals',
      ),
      WellnessOption(
        value: 'Hormone-balancing foods',
        label: 'Hormone-balancing foods',
      ),
      WellnessOption(
        value: 'Managing sweet cravings',
        label: 'Managing sweet cravings',
      ),
      WellnessOption(
        value: 'Hydration reminders',
        label: 'Hydration reminders',
      ),
      WellnessOption(
        value: 'Prenatal / folate focus',
        label: 'Prenatal / folate focus',
      ),
    ],
  ),
];

/// Generates tailored, non-diagnostic wellness insights and toolkit
/// recommendations from the user's progressively saved [WellnessProfile].
class WellnessInsightEngine {
  static List<WellnessTopic> visibleTopics({
    required bool isPregnant,
    required bool tryingToConceive,
  }) {
    return kWellnessTopics.where((topic) {
      if (topic.requiresTryingToConceive && !tryingToConceive) return false;
      if (topic.hideWhenPregnant && isPregnant) return false;
      return true;
    }).toList();
  }

  /// Returns the single next unanswered, non-skipped topic so we never
  /// overwhelm the user with a long sequential interrogation.
  static WellnessTopic? nextSuggestedTopic(
    WellnessProfile profile, {
    required bool isPregnant,
    required bool tryingToConceive,
  }) {
    final visible = visibleTopics(
      isPregnant: isPregnant,
      tryingToConceive: tryingToConceive,
    );
    for (final topic in visible) {
      if (!profile.hasAnsweredTopic(topic.id) &&
          !profile.skippedTopics.contains(topic.id)) {
        return topic;
      }
    }
    return null;
  }

  static int answeredCount(
    WellnessProfile profile, {
    required bool isPregnant,
    required bool tryingToConceive,
  }) {
    return visibleTopics(
      isPregnant: isPregnant,
      tryingToConceive: tryingToConceive,
    ).where((t) => profile.hasAnsweredTopic(t.id)).length;
  }

  /// Returns the toolkit tiles that should be highlighted as "Recommended"
  /// in Self Care based on the user's saved profile.
  static Set<SelfCareToolkitTarget> recommendedTools(
    WellnessProfile profile, {
    required bool isPregnant,
    required bool tryingToConceive,
  }) {
    final tools = <SelfCareToolkitTarget>{};

    if (profile.nutritionFocus.contains('Hydration reminders') ||
        profile.nutritionFocus.contains('Anti-bloating meals') ||
        profile.periodSymptomProfile.contains('Bloating & water retention')) {
      tools.add(SelfCareToolkitTarget.hydration);
    }

    if (profile.activityPreference == 'Yoga & gentle stretching' ||
        profile.activityPreference == 'Cycle-synced mix' ||
        profile.relevantPredictions.contains('Recommended activity level') ||
        profile.periodSymptomProfile.contains('Strong cramps or backache') ||
        profile.periodSymptomProfile.contains('Mild or manageable cramps')) {
      tools.add(SelfCareToolkitTarget.yoga);
    }

    if (profile.sleepQuality != null &&
            profile.sleepQuality != 'Restful (7–9 hrs)' ||
        profile.periodSymptomProfile.contains('Mood shifts or irritability')) {
      tools.add(SelfCareToolkitTarget.breathing);
    }

    if (profile.periodSymptomProfile.contains('Mood shifts or irritability')) {
      tools.add(SelfCareToolkitTarget.mood);
    }

    if (profile.periodSymptomProfile.contains('Strong cramps or backache') ||
        profile.breastExams.contains('I have not had a breast exam')) {
      tools.add(SelfCareToolkitTarget.assessments);
    }

    if (profile.medications.isNotEmpty &&
        !profile.medications.contains("I don't take anything")) {
      tools.add(SelfCareToolkitTarget.reminders);
    }

    return tools;
  }

  static List<WellnessInsight> generateInsights(
    WellnessProfile profile, {
    required bool isPregnant,
    required bool tryingToConceive,
    int? age,
  }) {
    final insights = <WellnessInsight>[];

    // 1. Predictions focus insight
    if (profile.relevantPredictions.isNotEmpty) {
      final hasAll = profile.relevantPredictions.contains('All predictions');
      final highlights = hasAll
          ? 'full cycle, fertility, food, and energy forecasts'
          : profile.relevantPredictions.take(3).join(', ');
      insights.add(
        WellnessInsight(
          id: 'insight_predictions',
          topicId: WellnessTopicId.predictions,
          badge: 'Cycle Focus',
          title: 'Self Care tuned to your priorities',
          body:
              'We are prioritizing $highlights in your daily rhythm so you see what helps most without noise.',
          icon: Icons.auto_awesome_rounded,
          accentColor: const Color(0xFFF9388F),
          bgColor: const Color(0xFFFFF0F6),
          recommendedTool:
              profile.relevantPredictions.contains('Recommended activity level')
                  ? SelfCareToolkitTarget.yoga
                  : null,
          actionLabel:
              profile.relevantPredictions.contains('Recommended activity level')
                  ? 'Open Yoga & Flow'
                  : null,
        ),
      );
    }

    // 2. Breast health preventive insight
    if (profile.breastExams.isNotEmpty) {
      final noExam = profile.breastExams.contains('I have not had a breast exam') ||
          profile.breastExams.contains("I don't remember");
      final isOver40 = age != null && age >= 40;
      final body = noExam
          ? (isOver40
              ? 'Starting with a monthly self-check a few days after your period—and discussing routine screening with your doctor—is a gentle, empowering habit.'
              : 'A quick 3-minute monthly self-check a few days after your period helps you learn what feels normal for your body.')
          : (isOver40
              ? 'Great job staying proactive with ${profile.breastExams.first.toLowerCase()}. Keep up monthly self-checks and routine biennial screenings.'
              : 'Staying consistent with ${profile.breastExams.first.toLowerCase()} builds lasting preventive awareness. Set a gentle monthly reminder.');
      insights.add(
        WellnessInsight(
          id: 'insight_breast_health',
          topicId: WellnessTopicId.breastExams,
          badge: 'Preventive Care',
          title: noExam
              ? 'Build a gentle monthly check-in'
              : 'Proactive breast health on track',
          body: body,
          icon: Icons.favorite_rounded,
          accentColor: const Color(0xFFE85D8A),
          bgColor: const Color(0xFFFFF1F5),
          recommendedTool: SelfCareToolkitTarget.reminders,
          actionLabel: 'Set Monthly Reminder',
        ),
      );
    }

    // 3. Medications awareness insight
    if (profile.medications.isNotEmpty) {
      final takesNone = profile.medications.contains("I don't take anything");
      if (!takesNone) {
        final medsSummary = profile.medications.take(2).join(' & ');
        insights.add(
          WellnessInsight(
            id: 'insight_medications',
            topicId: WellnessTopicId.medications,
            badge: 'Medication Context',
            title: 'Noted: $medsSummary',
            body:
                'Antibiotics, antihistamines, sedatives, or hormonal meds can subtly influence cervical mucus, sleep, or cycle timing. Bloom factors this into your wellness notes.',
            icon: Icons.medication_rounded,
            accentColor: const Color(0xFFD96B8A),
            bgColor: const Color(0xFFFDF2F6),
            recommendedTool: SelfCareToolkitTarget.reminders,
            actionLabel: 'Manage Med Alerts',
          ),
        );
      }
    }

    // 4. TTC insights — strictly gated to tryingToConceive && !isPregnant
    if (tryingToConceive && !isPregnant) {
      if (profile.ttcDuration != null && profile.ttcDuration!.isNotEmpty) {
        final longJourney = profile.ttcDuration == '1 to 2 years' ||
            profile.ttcDuration == '2 to 3 years' ||
            profile.ttcDuration == '3 to 4 years' ||
            profile.ttcDuration == 'Over 4 years';
        insights.add(
          WellnessInsight(
            id: 'insight_ttc_duration',
            topicId: WellnessTopicId.ttcDuration,
            badge: 'TTC Support',
            title: 'Trying for ${profile.ttcDuration!.toLowerCase()}',
            body: longJourney
                ? 'Your patience and dedication matter. Pairing fertile-window tracking with a check-in from a fertility specialist can bring clarity and peace of mind.'
                : 'Tracking your fertile window, sleep, and stress together gives you the clearest picture of each cycle.',
            icon: Icons.child_friendly_rounded,
            accentColor: const Color(0xFFE06386),
            bgColor: const Color(0xFFFFF0F4),
            recommendedTool: SelfCareToolkitTarget.breathing,
            actionLabel: 'Calm & Reset',
          ),
        );
      }

      if (profile.idealConceiveMonth != null &&
          profile.idealConceiveMonth!.isNotEmpty) {
        insights.add(
          WellnessInsight(
            id: 'insight_ttc_month',
            topicId: WellnessTopicId.idealConceiveMonth,
            badge: 'Conception Plan',
            title: 'Target: ${profile.idealConceiveMonth}',
            body:
                'Starting daily folate, steady hydration, and consistent sleep 2–3 months ahead of your target window supports your body gently.',
            icon: Icons.calendar_month_rounded,
            accentColor: const Color(0xFFF0788C),
            bgColor: const Color(0xFFFFF4F6),
            recommendedTool: SelfCareToolkitTarget.hydration,
            actionLabel: 'Track Hydration',
          ),
        );
      }
    }

    // 5. Sleep & recovery insight
    if (profile.sleepQuality != null && profile.sleepQuality!.isNotEmpty) {
      final restful = profile.sleepQuality == 'Restful (7–9 hrs)';
      insights.add(
        WellnessInsight(
          id: 'insight_sleep',
          topicId: WellnessTopicId.sleepQuality,
          badge: 'Rest & Recovery',
          title: restful
              ? 'Strong sleep foundation'
              : 'Support for ${profile.sleepQuality!.toLowerCase()}',
          body: restful
              ? 'Consistent 7–9 hour sleep keeps cortisol steady and supports smoother hormonal balance across every phase.'
              : 'Progesterone rises in the luteal phase and can raise body temperature. Try 4 minutes of guided breathing before bed to ease into deeper rest.',
          icon: Icons.bedtime_rounded,
          accentColor: const Color(0xFF9C72C2),
          bgColor: const Color(0xFFF6F1FB),
          recommendedTool: restful ? null : SelfCareToolkitTarget.breathing,
          actionLabel: restful ? null : 'Try Guided Breathing',
        ),
      );
    }

    // 6. Period symptoms insight (non-pregnant)
    if (!isPregnant && profile.periodSymptomProfile.isNotEmpty) {
      final symptomFree =
          profile.periodSymptomProfile.contains('Mostly symptom-free');
      if (!symptomFree) {
        final topSymptom = profile.periodSymptomProfile.first;
        final hasCramps = profile.periodSymptomProfile
                .contains('Strong cramps or backache') ||
            profile.periodSymptomProfile.contains('Mild or manageable cramps');
        insights.add(
          WellnessInsight(
            id: 'insight_symptoms',
            topicId: WellnessTopicId.periodSymptoms,
            badge: 'Symptom Relief',
            title: 'Relief plan for $topSymptom',
            body: hasCramps
                ? 'Gentle hip-opening yoga, warmth, and magnesium-rich foods can ease pelvic tension before and during your period.'
                : 'Logging when $topSymptom appears across 2–3 cycles helps Bloom warn you ahead of time with tailored self-care.',
            icon: Icons.spa_rounded,
            accentColor: const Color(0xFFE85D75),
            bgColor: const Color(0xFFFFEEF2),
            recommendedTool: hasCramps
                ? SelfCareToolkitTarget.yoga
                : SelfCareToolkitTarget.assessments,
            actionLabel: hasCramps ? 'Gentle Flow' : 'Explore Assessments',
          ),
        );
      }
    }

    // 7. Activity preference insight
    if (profile.activityPreference != null &&
        profile.activityPreference!.isNotEmpty) {
      insights.add(
        WellnessInsight(
          id: 'insight_activity',
          topicId: WellnessTopicId.activityPreference,
          badge: 'Movement',
          title: '${profile.activityPreference} matches your flow',
          body:
              'Lean into higher-energy sessions during your follicular & ovulation phases, and shift toward restorative stretches in late luteal & period days.',
          icon: Icons.self_improvement_rounded,
          accentColor: const Color(0xFF4EB89B),
          bgColor: const Color(0xFFEBF8F4),
          recommendedTool: SelfCareToolkitTarget.yoga,
          actionLabel: 'Phase-Synced Yoga',
        ),
      );
    }

    // 8. Nutrition focus insight
    if (profile.nutritionFocus.isNotEmpty) {
      final topFocus = profile.nutritionFocus.take(2).join(' & ');
      insights.add(
        WellnessInsight(
          id: 'insight_nutrition',
          topicId: WellnessTopicId.nutritionFocus,
          badge: 'Nourishment',
          title: 'Focus: $topFocus',
          body:
              'Pairing steady hydration with leafy greens, warm herbal teas, and complex carbs helps stabilize energy and reduce luteal cravings.',
          icon: Icons.restaurant_rounded,
          accentColor: const Color(0xFFE68A4A),
          bgColor: const Color(0xFFFFF5EC),
          recommendedTool: SelfCareToolkitTarget.hydration,
          actionLabel: 'Hydration Dashboard',
        ),
      );
    }

    return insights;
  }
}
