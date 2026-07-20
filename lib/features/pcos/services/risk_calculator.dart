// lib/features/pcos/services/risk_calculator.dart

import '../models/assessment_result.dart';
import '../repository/pcos_questions.dart';

/// Calculates PCOS likelihood from answers
class RiskCalculator {
  static AssessmentResult calculate(Map<String, List<String>> answers) {
    int totalScore = 0;
    int maxScore = 0;
    final reportedSymptoms = <String>[];

    // Walk through questions in order
    for (final question in PcosQuestions.questions) {
      final chosen = answers[question.id] ?? [];
      if (chosen.isEmpty) continue;

      // Calculate max possible score for this question
      final optionScores = question.options.map((o) => o.riskScore);
      if (optionScores.isNotEmpty) {
        if (question.answerType.name == 'multipleChoice' ||
            question.answerType.name == 'bodyPart') {
          maxScore += optionScores.fold(0, (a, b) => a + b);
        } else {
          maxScore += optionScores.reduce((a, b) => a > b ? a : b);
        }
      }

      // Sum chosen scores
      for (final chosenId in chosen) {
        final option = question.options.where((o) => o.id == chosenId).firstOrNull;
        if (option != null) {
          totalScore += option.riskScore;
        }
      }

      // Detect reported symptoms
      _detectSymptoms(question.id, chosen, reportedSymptoms);
    }

    // Score thresholds (empirical for UX — not clinical)
    final PcosLikelihood likelihood;
    final double ratio = maxScore > 0 ? totalScore / maxScore : 0;
    if (ratio < 0.25) {
      likelihood = PcosLikelihood.low;
    } else if (ratio < 0.55) {
      likelihood = PcosLikelihood.moderate;
    } else {
      likelihood = PcosLikelihood.higher;
    }

    return AssessmentResult(
      likelihood: likelihood,
      totalScore: totalScore,
      maxPossibleScore: maxScore,
      reportedSymptoms: reportedSymptoms,
      recommendations: _buildRecommendations(likelihood, reportedSymptoms),
      assessmentDate: DateTime.now(),
    );
  }

  static void _detectSymptoms(
    String questionId,
    List<String> chosen,
    List<String> symptoms,
  ) {
    switch (questionId) {
      case 'q5':
        if (chosen.any((c) => c == 'q5_no')) symptoms.add('Irregular menstrual cycles');
        break;
      case 'q7':
        if (chosen.any((c) => c == 'q7_frequently' || c == 'q7_three_months')) {
          symptoms.add('Missed or absent periods');
        }
        break;
      case 'q9':
        final hasSites = chosen.any((c) => c != 'q9_none');
        if (hasSites) symptoms.add('Unwanted hair growth (hirsutism)');
        break;
      case 'q10':
        if (chosen.any((c) => c == 'q10_mild' || c == 'q10_moderate' || c == 'q10_severe')) {
          symptoms.add('Scalp hair thinning');
        }
        break;
      case 'q11':
        if (chosen.any((c) => c == 'q11_moderate' || c == 'q11_severe')) {
          symptoms.add('Moderate to severe acne');
        }
        break;
      case 'q12':
        if (chosen.any((c) => c == 'q12_yes')) {
          symptoms.add('Dark skin patches (Acanthosis Nigricans)');
        }
        break;
      case 'q14':
        if (chosen.any((c) => c == 'q14_yes')) symptoms.add('Unexplained weight gain');
        break;
      case 'q17':
        if (chosen.any((c) => c == 'q17_always' || c == 'q17_often')) {
          symptoms.add('Chronic fatigue');
        }
        break;
      case 'q18':
        if (chosen.any((c) => c == 'q18_anxiety')) symptoms.add('Anxiety');
        if (chosen.any((c) => c == 'q18_depression')) symptoms.add('Low mood / depression');
        if (chosen.any((c) => c == 'q18_swings')) symptoms.add('Mood swings');
        break;
      case 'q19':
        if (chosen.any((c) => c == 'q19_yes')) symptoms.add('Family history of PCOS');
        break;
    }
  }

  static List<String> _buildRecommendations(
    PcosLikelihood likelihood,
    List<String> symptoms,
  ) {
    final recs = <String>[
      'Track your menstrual cycle for the next 3 months',
      'Maintain a balanced, anti-inflammatory diet',
      'Exercise regularly — aim for 30 minutes, 5 days a week',
    ];

    if (likelihood == PcosLikelihood.moderate || likelihood == PcosLikelihood.higher) {
      recs.insert(0, 'Schedule an appointment with a gynecologist or endocrinologist');
      recs.add('Discuss hormone panel testing with your doctor');
      recs.add('Ask about an ultrasound to examine your ovaries');
    }

    if (symptoms.contains('Chronic fatigue')) {
      recs.add('Get a thyroid function test to rule out thyroid issues');
    }

    if (symptoms.contains('Unexplained weight gain')) {
      recs.add('Request a fasting glucose and insulin test');
    }

    if (symptoms.contains('Low mood / depression') || symptoms.contains('Anxiety')) {
      recs.add('Consider speaking with a mental health professional');
    }

    recs.add('Continue tracking symptoms in the Bloom app');
    return recs;
  }
}
