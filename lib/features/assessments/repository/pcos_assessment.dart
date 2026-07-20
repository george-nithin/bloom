// lib/features/assessments/repository/pcos_assessment.dart

import '../models/answer_option.dart';
import '../models/question.dart';
import '../models/assessment_config.dart';

AssessmentConfig get pcosAssessmentConfig {
  return AssessmentConfig(
    id: 'pcos',
    title: 'PCOS Assessment',
    description:
        'Understand whether your symptoms may be associated with Polycystic Ovary Syndrome (PCOS).',
    iconEmoji: '✿',
    estimatedTime: '3–5 minutes',
    questions: _questions,
    highRiskInsights: [
      'Discuss these results with an endocrinologist or gynecologist.',
      'Consider tracking your symptoms and cycle lengths.',
      'A doctor may recommend blood tests for hormone levels.',
      'Lifestyle and dietary changes often help manage symptoms.',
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
  Question(
    id: 'q1',
    question: 'Have you ever been diagnosed with PCOS?',
    description: 'This helps us understand your current situation.',
    botEmoji: '🩺',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'q1_yes', label: 'Yes', emoji: '✓', riskScore: 0),
      AnswerOption(id: 'q1_no', label: 'No', emoji: '✗', riskScore: 0),
      AnswerOption(
        id: 'q1_unsure',
        label: 'Not Sure',
        emoji: '?',
        riskScore: 0,
      ),
    ],
    conditionalNext: {'q1_yes': 'q4'},
    nextQuestionId: 'q2',
  ),
  Question(
    id: 'q2',
    question: 'Are you currently pregnant?',
    botEmoji: '🤰',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'q2_yes', label: 'Yes', riskScore: 0),
      AnswerOption(id: 'q2_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'q3',
  ),
  Question(
    id: 'q3',
    question: 'Are you currently breastfeeding?',
    botEmoji: '🤱',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'q3_yes', label: 'Yes', riskScore: 0),
      AnswerOption(id: 'q3_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'q4',
  ),
  Question(
    id: 'q4',
    question: 'Are you currently taking any hormonal medications?',
    description:
        'This includes birth control pills, hormone therapy, or fertility treatments.',
    botEmoji: '💊',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'q4_yes', label: 'Yes', riskScore: 0),
      AnswerOption(id: 'q4_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'q5',
  ),
  Question(
    id: 'q5',
    question: 'Are your menstrual cycles regular?',
    description: 'A regular cycle is typically 21–35 days.',
    botEmoji: '📅',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(
        id: 'q5_yes',
        label: 'Yes, they are regular',
        emoji: '✓',
        riskScore: 0,
      ),
      AnswerOption(
        id: 'q5_no',
        label: 'No, they are irregular',
        emoji: '⚠️',
        riskScore: 3,
      ),
      AnswerOption(
        id: 'q5_unsure',
        label: 'Not Sure',
        emoji: '?',
        riskScore: 1,
      ),
    ],
    conditionalNext: {'q5_yes': 'q8'},
    nextQuestionId: 'q6',
  ),
  Question(
    id: 'q6',
    question: 'How long is your typical cycle?',
    description:
        'Count from the first day of one period to the first day of the next.',
    botEmoji: '📆',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(
        id: 'q6_short',
        label: 'Less than 21 days',
        emoji: '⬅️',
        riskScore: 2,
      ),
      AnswerOption(
        id: 'q6_normal',
        label: '21–35 days',
        emoji: '✓',
        riskScore: 0,
      ),
      AnswerOption(
        id: 'q6_long',
        label: 'More than 35 days',
        emoji: '➡️',
        riskScore: 3,
      ),
      AnswerOption(
        id: 'q6_irreg',
        label: 'Very irregular / unpredictable',
        emoji: '❓',
        riskScore: 4,
      ),
    ],
    nextQuestionId: 'q7',
  ),
  Question(
    id: 'q7',
    question: 'How often do you miss your period?',
    botEmoji: '🗓️',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'q7_never', label: 'Never', riskScore: 0),
      AnswerOption(id: 'q7_sometimes', label: 'Sometimes', riskScore: 2),
      AnswerOption(id: 'q7_frequently', label: 'Frequently', riskScore: 3),
      AnswerOption(
        id: 'q7_three_months',
        label: 'No period for 3+ months',
        riskScore: 5,
      ),
    ],
    nextQuestionId: 'q8',
  ),
  Question(
    id: 'q8',
    question: 'Do you experience heavy or painful periods?',
    botEmoji: '🩸',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'q8_no', label: 'No', riskScore: 0),
      AnswerOption(id: 'q8_mild', label: 'Mildly', riskScore: 1),
      AnswerOption(id: 'q8_heavy', label: 'Yes, heavy bleeding', riskScore: 2),
      AnswerOption(id: 'q8_painful', label: 'Yes, very painful', riskScore: 2),
    ],
    nextQuestionId: 'q9',
  ),
  Question(
    id: 'q9',
    question: 'Have you noticed unwanted hair growth on any of these areas?',
    description:
        'Select all that apply. Unwanted hair growth (hirsutism) is a common PCOS symptom.',
    botEmoji: '🦱',
    answerType: AnswerType.bodyPart,
    options: [
      AnswerOption(id: 'q9_lip', label: 'Upper Lip', emoji: '👄', riskScore: 1),
      AnswerOption(id: 'q9_chin', label: 'Chin', emoji: '🧔', riskScore: 1),
      AnswerOption(id: 'q9_chest', label: 'Chest', emoji: '🫀', riskScore: 2),
      AnswerOption(
        id: 'q9_abdomen',
        label: 'Lower Abdomen',
        emoji: '🤰',
        riskScore: 2,
      ),
      AnswerOption(id: 'q9_thighs', label: 'Thighs', emoji: '🦵', riskScore: 1),
      AnswerOption(
        id: 'q9_arms',
        label: 'Upper Arms',
        emoji: '💪',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'q9_none',
        label: 'None of these',
        emoji: '✗',
        riskScore: 0,
      ),
    ],
    nextQuestionId: 'q10',
  ),
  Question(
    id: 'q10',
    question: 'Have you experienced hair thinning or hair loss on your scalp?',
    description:
        'PCOS-related hair loss typically follows a "male-pattern" thinning.',
    botEmoji: '💇',
    answerType: AnswerType.severity,
    options: [
      AnswerOption(id: 'q10_none', label: 'None', emoji: '🟢', riskScore: 0),
      AnswerOption(id: 'q10_mild', label: 'Mild', emoji: '🟡', riskScore: 1),
      AnswerOption(
        id: 'q10_moderate',
        label: 'Moderate',
        emoji: '🟠',
        riskScore: 2,
      ),
      AnswerOption(
        id: 'q10_severe',
        label: 'Severe',
        emoji: '🔴',
        riskScore: 3,
      ),
    ],
    nextQuestionId: 'q11',
  ),
  Question(
    id: 'q11',
    question: 'How would you describe your acne?',
    description:
        'PCOS-related acne often appears on the jawline, chin, and neck.',
    botEmoji: '🫧',
    answerType: AnswerType.severity,
    options: [
      AnswerOption(id: 'q11_none', label: 'None', emoji: '🟢', riskScore: 0),
      AnswerOption(id: 'q11_mild', label: 'Mild', emoji: '🟡', riskScore: 1),
      AnswerOption(
        id: 'q11_moderate',
        label: 'Moderate',
        emoji: '🟠',
        riskScore: 2,
      ),
      AnswerOption(
        id: 'q11_severe',
        label: 'Severe',
        emoji: '🔴',
        riskScore: 3,
      ),
    ],
    nextQuestionId: 'q12',
  ),
  Question(
    id: 'q12',
    question: 'Have you noticed darker, thicker, velvety skin in any areas?',
    description:
        'Called Acanthosis Nigricans, this often appears on the neck, armpits, or groin.',
    botEmoji: '🌿',
    infoCard: InfoCard(
      title: 'What is Acanthosis Nigricans?',
      body:
          'Dark, velvety skin patches that commonly appear on the neck, armpits, or groin. It can be associated with insulin resistance, which is common in PCOS.',
      emoji: 'ℹ️',
    ),
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'q12_yes', label: 'Yes', emoji: '✓', riskScore: 3),
      AnswerOption(id: 'q12_no', label: 'No', emoji: '✗', riskScore: 0),
      AnswerOption(
        id: 'q12_unsure',
        label: 'Not Sure',
        emoji: '?',
        riskScore: 1,
      ),
    ],
    nextQuestionId: 'q13',
  ),
  Question(
    id: 'q13',
    question:
        'Weight can be a sensitive topic. Would you like to answer a few questions about it?',
    description:
        'Weight and insulin resistance are linked to PCOS. Answering these helps us give you more accurate insights.',
    botEmoji: '💜',
    answerType: AnswerType.skip,
    options: [
      AnswerOption(
        id: 'q13_yes',
        label: "I'm fine with it",
        emoji: '✓',
        riskScore: 0,
      ),
      AnswerOption(
        id: 'q13_skip',
        label: 'Skip this section',
        emoji: '⏭️',
        riskScore: 0,
      ),
    ],
    conditionalNext: {'q13_skip': 'q17'},
    nextQuestionId: 'q14',
  ),
  Question(
    id: 'q14',
    question: 'Have you experienced recent unexplained weight gain?',
    botEmoji: '⚖️',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'q14_yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'q14_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'q15',
  ),
  Question(
    id: 'q15',
    question:
        'Do you find it difficult to lose weight even with diet and exercise?',
    botEmoji: '🏃',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'q15_yes', label: 'Yes, very difficult', riskScore: 2),
      AnswerOption(id: 'q15_somewhat', label: 'Somewhat', riskScore: 1),
      AnswerOption(id: 'q15_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'q16',
  ),
  Question(
    id: 'q16',
    question: 'Do you experience strong cravings for sugar or carbohydrates?',
    description: 'This can be a sign of insulin resistance.',
    botEmoji: '🍬',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'q16_often', label: 'Often', riskScore: 2),
      AnswerOption(id: 'q16_sometimes', label: 'Sometimes', riskScore: 1),
      AnswerOption(id: 'q16_rarely', label: 'Rarely', riskScore: 0),
    ],
    nextQuestionId: 'q17',
  ),
  Question(
    id: 'q17',
    question:
        'Do you often feel exhausted or fatigued, even after a full night\'s sleep?',
    botEmoji: '😴',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'q17_always', label: 'Yes, almost always', riskScore: 2),
      AnswerOption(id: 'q17_often', label: 'Often', riskScore: 1),
      AnswerOption(id: 'q17_sometimes', label: 'Sometimes', riskScore: 0),
      AnswerOption(id: 'q17_rarely', label: 'Rarely', riskScore: 0),
    ],
    nextQuestionId: 'q18',
  ),
  Question(
    id: 'q18',
    question:
        'In the last 3 months, have you experienced any of the following?',
    description: 'Select all that apply.',
    botEmoji: '💙',
    answerType: AnswerType.multipleChoice,
    options: [
      AnswerOption(
        id: 'q18_anxiety',
        label: 'Anxiety',
        emoji: '😰',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'q18_depression',
        label: 'Depression or low mood',
        emoji: '😔',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'q18_swings',
        label: 'Mood swings',
        emoji: '🎭',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'q18_none',
        label: 'None of these',
        emoji: '✓',
        riskScore: 0,
      ),
    ],
    supportiveMessages: {
      'q18_depression':
          'We\'re sorry you\'re feeling this way. If these feelings become overwhelming, please reach out to a healthcare professional or call a mental health helpline. You are not alone. 💜',
    },
    nextQuestionId: 'q19',
  ),
  Question(
    id: 'q19',
    question:
        'Has your mother, sister, or grandmother been diagnosed with PCOS?',
    description:
        'PCOS has a genetic component — having a family member with it increases your risk.',
    botEmoji: '👨‍👩‍👧',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'q19_yes', label: 'Yes', emoji: '✓', riskScore: 3),
      AnswerOption(id: 'q19_no', label: 'No', emoji: '✗', riskScore: 0),
      AnswerOption(
        id: 'q19_unknown',
        label: "Don't Know",
        emoji: '?',
        riskScore: 1,
      ),
    ],
    nextQuestionId: 'q20',
  ),
  Question(
    id: 'q20',
    question: 'How often do you exercise?',
    botEmoji: '🏋️',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(
        id: 'q20_daily',
        label: 'Daily or almost daily',
        emoji: '💪',
        riskScore: 0,
      ),
      AnswerOption(
        id: 'q20_few',
        label: '2–4 times a week',
        emoji: '🏃',
        riskScore: 0,
      ),
      AnswerOption(
        id: 'q20_once',
        label: 'Once a week or less',
        emoji: '🚶',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'q20_never',
        label: 'Rarely or never',
        emoji: '🛋️',
        riskScore: 1,
      ),
    ],
    nextQuestionId: 'q21',
  ),
  Question(
    id: 'q21',
    question: 'How many hours of sleep do you usually get?',
    botEmoji: '🌙',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(
        id: 'q21_less5',
        label: 'Less than 5 hours',
        emoji: '😵',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'q21_5to7',
        label: '5–7 hours',
        emoji: '😐',
        riskScore: 0,
      ),
      AnswerOption(
        id: 'q21_7to9',
        label: '7–9 hours',
        emoji: '😴',
        riskScore: 0,
      ),
      AnswerOption(
        id: 'q21_more9',
        label: 'More than 9 hours',
        emoji: '💤',
        riskScore: 1,
      ),
    ],
    nextQuestionId: 'q22',
  ),
  Question(
    id: 'q22',
    question: 'How would you describe your current stress level?',
    botEmoji: '🧘',
    answerType: AnswerType.severity,
    options: [
      AnswerOption(id: 'q22_low', label: 'Low', emoji: '🟢', riskScore: 0),
      AnswerOption(
        id: 'q22_moderate',
        label: 'Moderate',
        emoji: '🟡',
        riskScore: 0,
      ),
      AnswerOption(id: 'q22_high', label: 'High', emoji: '🟠', riskScore: 1),
      AnswerOption(
        id: 'q22_very_high',
        label: 'Very High',
        emoji: '🔴',
        riskScore: 2,
      ),
    ],
    nextQuestionId: null, // End of assessment
  ),
];
