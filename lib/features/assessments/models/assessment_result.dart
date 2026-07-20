
class AssessmentAnswerRecord {
  final String questionId;
  final String question;
  final String answer;
  final int score;
  final String severity; // e.g., 'Low', 'Medium', 'High'

  const AssessmentAnswerRecord({
    required this.questionId,
    required this.question,
    required this.answer,
    required this.score,
    required this.severity,
  });

  Map<String, dynamic> toJson() => {
    'questionId': questionId,
    'question': question,
    'answer': answer,
    'score': score,
    'severity': severity,
  };

  factory AssessmentAnswerRecord.fromJson(Map<String, dynamic> json) => AssessmentAnswerRecord(
    questionId: json['questionId'] as String,
    question: json['question'] as String,
    answer: json['answer'] as String,
    score: json['score'] as int,
    severity: json['severity'] as String,
  );
}

class AssessmentResult {
  final String id;
  final String assessmentId;
  final DateTime completedAt;
  final int totalScore;
  final int maxScore;
  final int normalizedScore; // 0-100 percentage
  final int resultLevel; // 1 (Excellent) to 5 (High Priority)
  final String summary;
  final String doctorRecommendation;
  final String disclaimer;
  final List<AssessmentAnswerRecord> answers;

  const AssessmentResult({
    required this.id,
    required this.assessmentId,
    required this.completedAt,
    required this.totalScore,
    required this.maxScore,
    required this.normalizedScore,
    required this.resultLevel,
    required this.summary,
    required this.doctorRecommendation,
    required this.disclaimer,
    required this.answers,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'assessmentId': assessmentId,
    'completedAt': completedAt.toIso8601String(),
    'totalScore': totalScore,
    'maxScore': maxScore,
    'normalizedScore': normalizedScore,
    'resultLevel': resultLevel,
    'summary': summary,
    'doctorRecommendation': doctorRecommendation,
    'disclaimer': disclaimer,
    'answers': answers.map((a) => a.toJson()).toList(),
  };

  factory AssessmentResult.fromJson(Map<String, dynamic> json) => AssessmentResult(
    id: json['id'] as String,
    assessmentId: json['assessmentId'] as String,
    completedAt: DateTime.parse(json['completedAt'] as String),
    totalScore: json['totalScore'] as int,
    maxScore: json['maxScore'] as int,
    normalizedScore: json['normalizedScore'] as int,
    resultLevel: json['resultLevel'] as int,
    summary: json['summary'] as String,
    doctorRecommendation: json['doctorRecommendation'] as String,
    disclaimer: json['disclaimer'] as String,
    answers: (json['answers'] as List).map((a) => AssessmentAnswerRecord.fromJson(a as Map<String, dynamic>)).toList(),
  );
}
