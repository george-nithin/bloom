// lib/features/pcos/models/question.dart

import 'answer_option.dart';

enum AnswerType {
  singleChoice,
  multipleChoice,
  yesNo,
  slider,
  severity,
  imageChoice,
  number,
  bodyPart,
  skip,
}

/// Info card shown alongside a question for extra context
class InfoCard {
  final String title;
  final String body;
  final String? emoji;

  const InfoCard({required this.title, required this.body, this.emoji});
}

/// A single question in the PCOS assessment
class Question {
  final String id;
  final String question;
  final String? description;
  final String? botEmoji;
  final InfoCard? infoCard;
  final AnswerType answerType;
  final List<AnswerOption> options;

  /// Default next question id (null = end of assessment)
  final String? nextQuestionId;

  /// Conditional routing: answer id -> next question id
  final Map<String, String?>? conditionalNext;

  /// Which answer IDs trigger a supportive message
  final Map<String, String>? supportiveMessages;

  /// Slider config (only for slider type)
  final double? sliderMin;
  final double? sliderMax;
  final double? sliderDivisions;
  final String? sliderUnit;

  const Question({
    required this.id,
    required this.question,
    this.description,
    this.botEmoji,
    this.infoCard,
    required this.answerType,
    this.options = const [],
    this.nextQuestionId,
    this.conditionalNext,
    this.supportiveMessages,
    this.sliderMin,
    this.sliderMax,
    this.sliderDivisions,
    this.sliderUnit,
  });

  /// Resolve next question id based on chosen answer id(s)
  String? resolveNext(List<String> chosenIds) {
    if (conditionalNext != null) {
      for (final id in chosenIds) {
        if (conditionalNext!.containsKey(id)) {
          return conditionalNext![id];
        }
      }
    }
    return nextQuestionId;
  }
}
