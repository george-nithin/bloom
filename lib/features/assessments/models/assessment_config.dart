// lib/features/assessments/models/assessment_config.dart

import 'question.dart';

class AssessmentConfig {
  final String id;
  final String title;
  final String description;
  final String iconEmoji;
  final String estimatedTime;
  final List<Question> questions;
  final String? disclaimerText;
  
  // Custom risk evaluation logic returning the risk severity string
  final String Function(Map<String, List<String>> answers) calculateRisk;
  
  // High risk insights specific to this assessment
  final List<String> highRiskInsights;

  const AssessmentConfig({
    required this.id,
    required this.title,
    required this.description,
    required this.iconEmoji,
    required this.estimatedTime,
    required this.questions,
    this.disclaimerText,
    required this.calculateRisk,
    this.highRiskInsights = const [],
  });

  Question? getQuestionById(String questionId) {
    try {
      return questions.firstWhere((q) => q.id == questionId);
    } catch (_) {
      return null;
    }
  }

  Question get firstQuestion => questions.first;
}
