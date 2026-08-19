import '../models/assessment_models.dart';

final List<Question> thyroidQuestions = [
  Question(
    id: 'q1',
    question: 'Are you experiencing unexplained weight changes?',
    botEmoji: '⚖️',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'q2',
  ),
  Question(
    id: 'q2',
    question: 'Do you feel unusually tired or sluggish?',
    botEmoji: '😴',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'yes', label: 'Yes', riskScore: 1),
      AnswerOption(id: 'no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'q3',
  ),
  Question(
    id: 'q3',
    question: 'Are you sensitive to cold or heat?',
    botEmoji: '🌡️',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'yes', label: 'Yes', riskScore: 1),
      AnswerOption(id: 'no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: null,
  ),
];

final thyroidAssessmentConfig = AssessmentConfig(
  id: 'thyroid_risk_assessment',
  title: 'Thyroid Risk',
  iconEmoji: '🔬',
  description: 'Assess potential thyroid imbalances.',
  estimatedTime: '2 min',
  questions: thyroidQuestions,
  calculateRisk: (answers) {
    int totalScore = 0;
    for (final question in thyroidQuestions) {
      final chosen = answers[question.id] as List<String>?;
      if (chosen == null) continue;
      for (final chosenId in chosen) {
        final option = question.options.where((o) => o.id == chosenId).firstOrNull;
        if (option != null) totalScore += option.riskScore;
      }
    }
    if (totalScore < 1) return 'Low';
    if (totalScore < 3) return 'Moderate';
    return 'High';
  },
);
