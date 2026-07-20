// lib/features/pcos/models/assessment_result.dart

enum PcosLikelihood { low, moderate, higher }

/// Final result of the PCOS self-assessment
class AssessmentResult {
  final PcosLikelihood likelihood;
  final int totalScore;
  final int maxPossibleScore;
  final List<String> reportedSymptoms;
  final List<String> recommendations;
  final DateTime assessmentDate;

  const AssessmentResult({
    required this.likelihood,
    required this.totalScore,
    required this.maxPossibleScore,
    required this.reportedSymptoms,
    required this.recommendations,
    required this.assessmentDate,
  });

  double get scorePercent => maxPossibleScore == 0 ? 0 : totalScore / maxPossibleScore;

  String get likelihoodLabel {
    switch (likelihood) {
      case PcosLikelihood.low:
        return 'Low Likelihood';
      case PcosLikelihood.moderate:
        return 'Moderate Likelihood';
      case PcosLikelihood.higher:
        return 'Higher Likelihood';
    }
  }

  String get likelihoodDescription {
    switch (likelihood) {
      case PcosLikelihood.low:
        return 'Based on your answers, your reported symptoms show a low association with PCOS. Continue tracking your cycle and speak to your doctor if anything changes.';
      case PcosLikelihood.moderate:
        return 'Based on your answers, you reported some symptoms that may be associated with PCOS. We recommend speaking with a healthcare professional for further evaluation.';
      case PcosLikelihood.higher:
        return 'Based on your answers, you reported several symptoms commonly associated with PCOS. This does not mean you have PCOS, but we strongly recommend consulting a qualified healthcare professional.';
    }
  }
}
