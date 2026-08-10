// lib/features/assessments/repository/pcod_assessment.dart

import '../models/answer_option.dart';
import '../models/question.dart';
import '../models/assessment_config.dart';

AssessmentConfig get pcodAssessmentConfig {
  return AssessmentConfig(
    id: 'pcod',
    title: 'PCOD Assessment',
    description:
        'Understand whether your symptoms may be associated with Polycystic Ovarian Disease (PCOD).',
    iconEmoji: '🌸',
    estimatedTime: '3–5 minutes',
    questions: _questions,
    highRiskInsights: [
      'Discuss these results with your gynecologist.',
      'An ultrasound may be recommended to check for ovarian cysts.',
      'Lifestyle and dietary changes often help manage symptoms.',
      'Consider tracking your cycle and ovulation patterns.',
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
    question: 'Have you ever been diagnosed with PCOD?',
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
    question: 'Have you experienced recent unexplained weight gain?',
    botEmoji: '⚖️',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'q9_yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'q9_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'q10',
  ),
  Question(
    id: 'q10',
    question:
        'Do you find it difficult to lose weight even with diet and exercise?',
    botEmoji: '🏃',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'q10_yes', label: 'Yes, very difficult', riskScore: 2),
      AnswerOption(id: 'q10_somewhat', label: 'Somewhat', riskScore: 1),
      AnswerOption(id: 'q10_no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'q11',
  ),
  Question(
    id: 'q11',
    question: 'Have you noticed any lower abdominal pain or discomfort?',
    description: 'This can sometimes be associated with ovarian cysts.',
    botEmoji: '😣',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'q11_no', label: 'No', riskScore: 0),
      AnswerOption(id: 'q11_mild', label: 'Mild/Occasional', riskScore: 1),
      AnswerOption(id: 'q11_severe', label: 'Severe/Frequent', riskScore: 2),
    ],
    nextQuestionId: 'q12',
  ),
  Question(
    id: 'q12',
    question: 'How would you describe your acne?',
    description:
        'PCOD can sometimes cause mild hormonal acne breakouts.',
    botEmoji: '🫧',
    answerType: AnswerType.severity,
    options: [
      AnswerOption(id: 'q12_none', label: 'None', emoji: '🟢', riskScore: 0),
      AnswerOption(id: 'q12_mild', label: 'Mild', emoji: '🟡', riskScore: 1),
      AnswerOption(
        id: 'q12_moderate',
        label: 'Moderate',
        emoji: '🟠',
        riskScore: 2,
      ),
      AnswerOption(
        id: 'q12_severe',
        label: 'Severe',
        emoji: '🔴',
        riskScore: 3,
      ),
    ],
    nextQuestionId: 'q13',
  ),
  Question(
    id: 'q13',
    question: 'Has your mother, sister, or grandmother been diagnosed with PCOD or PCOS?',
    botEmoji: '👨‍👩‍👧',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(id: 'q13_yes', label: 'Yes', emoji: '✓', riskScore: 3),
      AnswerOption(id: 'q13_no', label: 'No', emoji: '✗', riskScore: 0),
      AnswerOption(
        id: 'q13_unknown',
        label: "Don't Know",
        emoji: '?',
        riskScore: 1,
      ),
    ],
    nextQuestionId: 'q14',
  ),
  Question(
    id: 'q14',
    question: 'How often do you exercise?',
    botEmoji: '🏋️',
    answerType: AnswerType.singleChoice,
    options: [
      AnswerOption(
        id: 'q14_daily',
        label: 'Daily or almost daily',
        emoji: '💪',
        riskScore: 0,
      ),
      AnswerOption(
        id: 'q14_few',
        label: '2–4 times a week',
        emoji: '🏃',
        riskScore: 0,
      ),
      AnswerOption(
        id: 'q14_once',
        label: 'Once a week or less',
        emoji: '🚶',
        riskScore: 1,
      ),
      AnswerOption(
        id: 'q14_never',
        label: 'Rarely or never',
        emoji: '🛋️',
        riskScore: 1,
      ),
    ],
    nextQuestionId: null,
  ),
];
