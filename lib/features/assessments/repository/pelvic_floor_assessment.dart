import '../models/assessment_models.dart';

final List<Question> pelvicFloorQuestions = [
  Question(
    id: 'q1',
    question: 'Do you experience urine leakage when coughing or sneezing?',
    botEmoji: '💧',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'q2',
  ),
  Question(
    id: 'q2',
    question: 'Do you feel a heavy or dragging sensation in your pelvis?',
    botEmoji: '🔽',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'yes', label: 'Yes', riskScore: 2),
      AnswerOption(id: 'no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: 'q3',
  ),
  Question(
    id: 'q3',
    question: 'Do you frequently feel an urgent need to urinate?',
    botEmoji: '🚽',
    answerType: AnswerType.yesNo,
    options: [
      AnswerOption(id: 'yes', label: 'Yes', riskScore: 1),
      AnswerOption(id: 'no', label: 'No', riskScore: 0),
    ],
    nextQuestionId: null,
  ),
];

final pelvicFloorAssessmentConfig = AssessmentConfig(
  id: 'pelvic_floor_assessment',
  title: 'Pelvic Floor Health',
  iconEmoji: '💪',
  description: 'Evaluate your pelvic floor strength and health.',
  estimatedTime: '2 min',
  questions: pelvicFloorQuestions,
  calculateRisk: (answers) {
    int totalScore = 0;
    for (final question in pelvicFloorQuestions) {
      final chosen = answers[question.id] as List<String>?;
      if (chosen == null) continue;
      for (final chosenId in chosen) {
        final option = question.options.where((o) => o.id == chosenId).firstOrNull;
        if (option != null) totalScore += option.riskScore;
      }
    }
    if (totalScore < 1) return 'Good';
    if (totalScore < 3) return 'Fair';
    return 'Needs Attention';
  },
);
