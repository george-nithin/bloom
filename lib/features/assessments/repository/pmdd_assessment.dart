// lib/features/assessments/repository/pmdd_assessment.dart

import '../models/answer_option.dart';
import '../models/question.dart';
import '../models/assessment_config.dart';

AssessmentConfig get pmddAssessmentConfig {
  return AssessmentConfig(
    id: 'pmdd',
    title: 'PMDD Assessment',
    description:
        'Understand whether your premenstrual symptoms may be associated with Premenstrual Dysphoric Disorder (PMDD).',
    iconEmoji: '🎢',
    estimatedTime: '5–8 minutes',
    questions: _questions,
    highRiskInsights: [
      'Discuss these results with a healthcare provider or a mental health professional.',
      'Track your symptoms daily alongside your cycle for at least two cycles — this is how PMDD is formally confirmed.',
      'Treatment options may include lifestyle changes, therapy (e.g., CBT), or medication such as SSRIs.',
      'Prioritize self-care and stress management during your luteal phase (the week or two before your period).',
      'If you ever have thoughts of harming yourself, please reach out to a mental health professional or crisis line right away — you do not have to wait for your next period to get support.',
    ],
    calculateRisk: (answers) {
      int totalScore = 0;
      int maxScore = 0;

      for (final question in _questions) {
        final chosen = answers[question.id] ?? [];
        if (chosen.isEmpty) continue;

        final optionScores = question.options.map((o) => o.riskScore);
        if (optionScores.isNotEmpty) {
          if (question.answerType.name == 'multipleChoice' ||
              question.answerType.name == 'bodyPart') {
            maxScore += optionScores.fold(0, (a, b) => a + b);
          } else {
            maxScore += optionScores.reduce((a, b) => a > b ? a : b);
          }
        }

        for (final chosenId in chosen) {
          final option = question.options
              .where((o) => o.id == chosenId)
              .firstOrNull;
          if (option != null) {
            totalScore += option.riskScore;
          }
        }
      }

      final double ratio = maxScore > 0 ? totalScore / maxScore : 0;
      if (ratio < 0.25) {
        return 'Low';
      } else if (ratio < 0.55) {
        return 'Moderate';
      } else {
        return 'High';
      }
    },
  );
}

const List<Question> _questions = [
  // ── SECTION 1: Medical History ───────────────────────────────────────────
  Question(
    id: 'p1',
    question: 'Have you ever been diagnosed with PMDD?',
    description: 'This helps us understand your current situation.',
    botEmoji: '🩺',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'p1_yes', label: 'Yes', emoji: '✓', riskScore: 0),
      AnswerOption(id: 'p1_no', label: 'No', emoji: '✗', riskScore: 0),
      AnswerOption(
        id: 'p1_unsure',
        label: 'Not Sure',
        emoji: '?',
        riskScore: 0,
      ),
    ],
    conditionalNext: {
      'p1_yes':
          'p18', // Already diagnosed — skip core screening, jump to tracking/impact section
    },
    nextQuestionId: 'p2',
  ),

  Question(
    id: 'p2',
    question:
        'Have you ever been diagnosed with depression, an anxiety disorder, or another mood disorder?',
    description:
        'PMDD is distinct from these, but symptoms can overlap — this helps interpret your results correctly.',
    botEmoji: '🧠',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'p2_yes', label: 'Yes', emoji: '✓', riskScore: 0),
      AnswerOption(id: 'p2_no', label: 'No', emoji: '✗', riskScore: 0),
      AnswerOption(
        id: 'p2_unsure',
        label: 'Not Sure',
        emoji: '?',
        riskScore: 0,
      ),
    ],
    nextQuestionId: 'p3',
  ),

  Question(
    id: 'p3',
    question:
        'Are you currently taking any hormonal medications (birth control, hormone therapy) or psychiatric medications?',
    botEmoji: '💊',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'p3_yes', label: 'Yes', riskScore: 0),
      AnswerOption(id: 'p3_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'p4',
  ),

  // ── SECTION 2: Criterion B — Core Affective Symptoms (need ≥1) ───────────
  Question(
    id: 'p4',
    question:
        'In the week before your period, do you experience intense mood swings, sudden sadness, or tearfulness?',
    description:
        'Also called affective lability — including increased sensitivity to rejection.',
    botEmoji: '🎭',
    answerType: AnswerType.severity,
    options: [
      AnswerOption(id: 'p4_never', label: 'Never', emoji: '🟢', riskScore: 0),
      AnswerOption(id: 'p4_mild', label: 'Mild', emoji: '🟡', riskScore: 1),
      AnswerOption(
        id: 'p4_moderate',
        label: 'Moderate',
        emoji: '🟠',
        riskScore: 3,
      ),
      AnswerOption(id: 'p4_severe', label: 'Severe', emoji: '🔴', riskScore: 4),
    ],
    nextQuestionId: 'p5',
  ),

  Question(
    id: 'p5',
    question:
        'Do you feel significant anger, irritability, or increased interpersonal conflicts before your period?',
    botEmoji: '😠',
    answerType: AnswerType.severity,
    options: [
      AnswerOption(id: 'p5_never', label: 'Never', emoji: '🟢', riskScore: 0),
      AnswerOption(id: 'p5_mild', label: 'Mild', emoji: '🟡', riskScore: 1),
      AnswerOption(
        id: 'p5_moderate',
        label: 'Moderate',
        emoji: '🟠',
        riskScore: 3,
      ),
      AnswerOption(id: 'p5_severe', label: 'Severe', emoji: '🔴', riskScore: 4),
    ],
    nextQuestionId: 'p6',
  ),

  Question(
    id: 'p6',
    question:
        'Do you experience a markedly depressed mood, feelings of hopelessness, or self-deprecating thoughts premenstrually?',
    botEmoji: '🌧️',
    answerType: AnswerType.severity,
    options: [
      AnswerOption(id: 'p6_never', label: 'Never', emoji: '🟢', riskScore: 0),
      AnswerOption(id: 'p6_mild', label: 'Mild', emoji: '🟡', riskScore: 1),
      AnswerOption(
        id: 'p6_moderate',
        label: 'Moderate',
        emoji: '🟠',
        riskScore: 3,
      ),
      AnswerOption(id: 'p6_severe', label: 'Severe', emoji: '🔴', riskScore: 4),
    ],
    nextQuestionId: 'p7',
  ),

  Question(
    id: 'p7',
    question:
        'Do you feel intense anxiety, tension, or a feeling of being "keyed up" or on edge?',
    botEmoji: '😰',
    answerType: AnswerType.severity,
    options: [
      AnswerOption(id: 'p7_never', label: 'Never', emoji: '🟢', riskScore: 0),
      AnswerOption(id: 'p7_mild', label: 'Mild', emoji: '🟡', riskScore: 1),
      AnswerOption(
        id: 'p7_moderate',
        label: 'Moderate',
        emoji: '🟠',
        riskScore: 3,
      ),
      AnswerOption(id: 'p7_severe', label: 'Severe', emoji: '🔴', riskScore: 4),
    ],
    nextQuestionId: 'p8',
  ),

  // ── SECTION 3: Criterion C — Additional Symptoms (need enough for total ≥5 with B) ──
  Question(
    id: 'p8',
    question:
        'Do you notice a decreased interest in your usual activities (work, school, friends, hobbies) before your period?',
    botEmoji: '📉',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'p8_yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'p8_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'p9',
  ),

  Question(
    id: 'p9',
    question: 'Do you have difficulty concentrating premenstrually?',
    botEmoji: '🌫️',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'p9_yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'p9_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'p10',
  ),

  Question(
    id: 'p10',
    question:
        'Do you feel unusually lethargic, easily fatigued, or a marked lack of energy before your period?',
    botEmoji: '🔋',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'p10_often', label: 'Often', emoji: '🔴', riskScore: 2),
      AnswerOption(
        id: 'p10_sometimes',
        label: 'Sometimes',
        emoji: '🟡',
        riskScore: 1,
      ),
      AnswerOption(id: 'p10_never', label: 'Never', emoji: '🟢', riskScore: 0),
    ],
    nextQuestionId: 'p11',
  ),

  Question(
    id: 'p11',
    question:
        'Do you notice a marked change in appetite — overeating or specific food cravings — before your period?',
    botEmoji: '🍫',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'p11_yes', label: 'Yes', riskScore: 1),
      AnswerOption(id: 'p11_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'p12',
  ),

  Question(
    id: 'p12',
    question:
        'Do you experience sleep changes before your period — sleeping much more (hypersomnia) or struggling to sleep (insomnia)?',
    botEmoji: '🌙',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(
        id: 'p12_hypersomnia',
        label: 'Sleeping much more',
        emoji: '💤',
        riskScore: 2,
      ),
      AnswerOption(
        id: 'p12_insomnia',
        label: 'Trouble sleeping',
        emoji: '😵',
        riskScore: 2,
      ),
      AnswerOption(
        id: 'p12_none',
        label: 'No change',
        emoji: '🟢',
        riskScore: 0,
      ),
    ],
    nextQuestionId: 'p13',
  ),

  Question(
    id: 'p13',
    question:
        'Do you feel a sense of being overwhelmed or out of control before your period?',
    botEmoji: '🌀',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'p13_yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'p13_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'p14',
  ),

  Question(
    id: 'p14',
    question:
        'Do you experience physical symptoms such as breast tenderness, joint/muscle pain, bloating, or weight gain before your period?',
    botEmoji: '🎈',
    answerType: AnswerType.multipleChoice,
    options: [
      AnswerOption(
        id: 'p14_breast',
        label: 'Breast tenderness or swelling',
        emoji: '💗',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'p14_joint',
        label: 'Joint or muscle pain',
        emoji: '🦴',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'p14_bloating',
        label: 'Bloating',
        emoji: '🎈',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'p14_weight',
        label: 'Weight gain',
        emoji: '⚖️',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'p14_none',
        label: 'None of these',
        emoji: '✓',
        riskScore: 0,
      ),
    ],
    nextQuestionId: 'p15',
  ),

  // ── SECTION 4: Criterion D — Distress & Functional Impact ────────────────
  Question(
    id: 'p15',
    question:
        'Do these symptoms cause significant distress, or interfere with your work, school, social activities, or relationships?',
    description:
        'This is a key part of the diagnostic picture — symptoms need to meaningfully disrupt your life, not just be uncomfortable.',
    botEmoji: '⚡',
    infoCard: InfoCard(
      title: 'Why this matters',
      body:
          'PMDD is distinguished from milder premenstrual symptoms partly by how much they interfere with daily functioning and relationships — not just their presence.',
      emoji: 'ℹ️',
    ),
    answerType: AnswerType.severity,
    options: [
      AnswerOption(
        id: 'p15_none',
        label: 'Not at all',
        emoji: '🟢',
        riskScore: 0,
      ),
      AnswerOption(id: 'p15_mild', label: 'Mildly', emoji: '🟡', riskScore: 1),
      AnswerOption(
        id: 'p15_moderate',
        label: 'Moderately',
        emoji: '🟠',
        riskScore: 3,
      ),
      AnswerOption(
        id: 'p15_severe',
        label: 'Severely',
        emoji: '🔴',
        riskScore: 4,
      ),
    ],
    nextQuestionId: 'p16',
  ),

  // ── SECTION 5: Safety Check ───────────────────────────────────────────────
  Question(
    id: 'p16',
    question:
        'In the days before your period, have you had thoughts of harming yourself or that life isn\'t worth living?',
    description:
        'This question is here because PMDD can, for some people, involve intense premenstrual distress. Your safety matters most.',
    botEmoji: '💜',
    infoCard: InfoCard(
      title: 'You are not alone',
      body:
          'If you are having thoughts of self-harm or suicide, please reach out to a crisis line or mental health professional right away, even before finishing this assessment. In the US, you can call or text 988. Outside the US, please look up your local crisis line or go to your nearest emergency department.',
      emoji: '💜',
    ),
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'p16_yes', label: 'Yes', emoji: '🔴', riskScore: 4),
      AnswerOption(id: 'p16_no', label: 'No', emoji: '🟢', riskScore: 0),
      AnswerOption(
        id: 'p16_prefer_not',
        label: 'Prefer not to say',
        emoji: '—',
        riskScore: 0,
      ),
    ],
    supportiveMessages: {
      'p16_yes':
          'Thank you for sharing that — that takes courage. Please reach out to a mental health professional or crisis line as soon as you can; you do not have to manage this alone. If you are in immediate danger, please contact emergency services or go to your nearest emergency department.',
    },
    nextQuestionId: 'p17',
  ),

  // ── SECTION 6: Criterion A — Cyclicity (the defining feature) ────────────
  Question(
    id: 'p17',
    question:
        'Crucially, do these symptoms mostly disappear within a few days after your period starts, and stay minimal or absent the week after your period?',
    description:
        'PMDD symptoms are strictly tied to the luteal phase (the 1–2 weeks before menstruation) and resolve after onset — this cyclical pattern is what separates PMDD from other mood conditions.',
    botEmoji: '📆',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'p17_yes', label: 'Yes, they go away', riskScore: 4),
      AnswerOption(
        id: 'p17_no',
        label: 'No, they persist all month',
        riskScore: 0,
      ),
    ],
    nextQuestionId: 'p18',
  ),

  Question(
    id: 'p18',
    question:
        'Has this pattern occurred in most of your menstrual cycles over the past year?',
    description:
        'DSM-5 criteria require the pattern to be present in most cycles across roughly a year, not just once or twice.',
    botEmoji: '🗓️',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(
        id: 'p18_most',
        label: 'Yes, most cycles',
        emoji: '🔴',
        riskScore: 3,
      ),
      AnswerOption(
        id: 'p18_some',
        label: 'Some cycles',
        emoji: '🟡',
        riskScore: 1,
      ),
      AnswerOption(id: 'p18_rare', label: 'Rarely', emoji: '🟢', riskScore: 0),
      AnswerOption(
        id: 'p18_unsure',
        label: 'Not sure — I haven\'t tracked it',
        emoji: '?',
        riskScore: 0,
      ),
    ],
    nextQuestionId: 'p19',
  ),

  // ── SECTION 7: Lifestyle & Tracking ──────────────────────────────────────
  Question(
    id: 'p19',
    question:
        'Have you tracked your symptoms alongside your cycle using a diary or app?',
    description:
        'Daily symptom tracking for 2+ cycles is how PMDD is formally confirmed by a clinician.',
    botEmoji: '📝',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(
        id: 'p19_yes',
        label: 'Yes, I track regularly',
        emoji: '✓',
        riskScore: 0,
      ),
      AnswerOption(
        id: 'p19_sometimes',
        label: 'Sometimes',
        emoji: '🟡',
        riskScore: 0,
      ),
      AnswerOption(
        id: 'p19_no',
        label: 'No, not yet',
        emoji: '✗',
        riskScore: 0,
      ),
    ],
    nextQuestionId: 'p20',
  ),

  Question(
    id: 'p20',
    question: 'How would you describe your current stress level day to day?',
    description:
        'High baseline stress can amplify premenstrual symptoms and is useful context for your provider.',
    botEmoji: '🧘',
    answerType: AnswerType.severity,
    options: [
      AnswerOption(id: 'p20_low', label: 'Low', emoji: '🟢', riskScore: 0),
      AnswerOption(
        id: 'p20_moderate',
        label: 'Moderate',
        emoji: '🟡',
        riskScore: 0,
      ),
      AnswerOption(id: 'p20_high', label: 'High', emoji: '🟠', riskScore: 1),
      AnswerOption(
        id: 'p20_very_high',
        label: 'Very High',
        emoji: '🔴',
        riskScore: 1,
      ),
    ],
    nextQuestionId: null, // End of assessment
  ),
];
