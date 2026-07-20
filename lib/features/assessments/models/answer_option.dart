// lib/features/pcos/models/answer_option.dart

/// Represents a single selectable answer in the assessment
class AnswerOption {
  final String id;
  final String label;
  final String? emoji;
  final String? imageAsset;
  final int riskScore; // 0 = no risk, higher = more risk
  final Map<String, dynamic>? metadata;

  const AnswerOption({
    required this.id,
    required this.label,
    this.emoji,
    this.imageAsset,
    this.riskScore = 0,
    this.metadata,
  });
}
