import '../../models/exercise_model.dart';
import '../../models/yoga_models.dart';

/// Converts a rich [Exercise] into a playable [YogaWorkout] with individual
/// [YogaExercise] steps parsed from the instructions or generated smartly.
YogaWorkout exerciseToYogaWorkout(Exercise ex) {
  final durationMinutes = ex.durationOptionsSeconds.isNotEmpty
      ? ex.durationOptionsSeconds.first ~/ 60
      : 15;
  final totalSeconds = durationMinutes * 60;

  final image = _resolveImage(ex);

  // Parse steps from instructions
  final steps = _parseInstructionSteps(ex, totalSeconds, image);

  return YogaWorkout(
    id: ex.id,
    title: ex.name,
    durationMinutes: durationMinutes > 0 ? durationMinutes : 15,
    difficulty: ex.difficulty.isNotEmpty ? ex.difficulty : 'Beginner',
    calories: (durationMinutes > 0 ? durationMinutes : 15) *
        (ex.estimatedCaloriesPerMinute > 0 ? ex.estimatedCaloriesPerMinute : 4),
    equipment: ex.equipmentRequired && ex.equipment.isNotEmpty
        ? ex.equipment.join(', ')
        : 'Yoga Mat',
    illustration: image,
    exercises: steps,
  );
}

List<YogaExercise> _parseInstructionSteps(
    Exercise ex, int totalSeconds, String fallbackImage) {
  final rawInstructions = ex.instructions.trim();
  final steps = <YogaExercise>[];

  if (rawInstructions.isNotEmpty) {
    // Check if instructions are numbered: "1. ... 2. ..."
    final regex = RegExp(r'(?:^|\n)\s*(\d+)[\.\)]\s*(.*?)(?=(?:\n\s*\d+[\.\)]|$))',
        dotAll: true);
    final matches = regex.allMatches(rawInstructions).toList();

    if (matches.isNotEmpty) {
      final perStepSeconds = (totalSeconds / matches.length).round().clamp(30, 300);
      for (int i = 0; i < matches.length; i++) {
        final match = matches[i];
        final stepText = match.group(2)?.trim() ?? '';
        final stepTitle = 'Step ${i + 1}';

        steps.add(YogaExercise(
          id: '${ex.id}_step_${i + 1}',
          title: '$stepTitle: ${ex.name}',
          durationSeconds: perStepSeconds,
          instructions: stepText.isNotEmpty ? stepText : rawInstructions,
          illustration: fallbackImage,
        ));
      }
    } else {
      // Split by double newlines or bullets
      final lines = rawInstructions
          .split(RegExp(r'\n+|\s*•\s*'))
          .map((s) => s.trim())
          .where((s) => s.length > 15)
          .toList();

      if (lines.length > 1) {
        final perStepSeconds = (totalSeconds / lines.length).round().clamp(30, 300);
        for (int i = 0; i < lines.length; i++) {
          steps.add(YogaExercise(
            id: '${ex.id}_part_${i + 1}',
            title: '${ex.name} - Part ${i + 1}',
            durationSeconds: perStepSeconds,
            instructions: lines[i],
            illustration: fallbackImage,
          ));
        }
      }
    }
  }

  // If no steps parsed or empty instructions, create structured 3-phase routine
  if (steps.isEmpty) {
    final warmupSec = (totalSeconds * 0.15).round().clamp(30, 120);
    final cooldownSec = (totalSeconds * 0.15).round().clamp(30, 120);
    final mainSec = totalSeconds - warmupSec - cooldownSec;

    steps.addAll([
      YogaExercise(
        id: '${ex.id}_prep',
        title: 'Preparation & Alignment',
        durationSeconds: warmupSec,
        instructions:
            'Find a comfortable posture on your mat. Focus on deep diaphragmatic breathing, lengthen your spine, and prepare your body for ${ex.name}.',
        illustration: fallbackImage,
      ),
      YogaExercise(
        id: '${ex.id}_main',
        title: '${ex.name} - Active Pose',
        durationSeconds: mainSec > 0 ? mainSec : 300,
        instructions: rawInstructions.isNotEmpty
            ? rawInstructions
            : 'Hold the pose with steady breathing. Engage your core gently and honor your body\'s boundaries without straining.',
        illustration: fallbackImage,
      ),
      YogaExercise(
        id: '${ex.id}_cooldown',
        title: 'Deep Release & Breathe',
        durationSeconds: cooldownSec,
        instructions:
            'Slowly release from the pose. Rest in a neutral position, soften your breath, and notice how your body feels.',
        illustration: fallbackImage,
      ),
    ]);
  }

  return steps;
}

String _resolveImage(Exercise ex) {
  if (ex.imageUrl.isNotEmpty) return ex.imageUrl;
  if (ex.thumbnailUrl.isNotEmpty) return ex.thumbnailUrl;
  final name = ex.name.toLowerCase();
  if (name.contains('relax') || name.contains('sleep') || name.contains('rest')) {
    return 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=900&auto=format&fit=crop';
  }
  if (name.contains('flow') || name.contains('morning') || name.contains('yoga')) {
    return 'https://images.unsplash.com/photo-1599901860904-17e6ed7083a0?q=80&w=900&auto=format&fit=crop';
  }
  if (name.contains('strength') || name.contains('core') || name.contains('hiit')) {
    return 'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=900&auto=format&fit=crop';
  }
  if (name.contains('stretch') || name.contains('flex')) {
    return 'https://images.unsplash.com/photo-1506629082955-511b1aa562c8?q=80&w=900&auto=format&fit=crop';
  }
  if (name.contains('breath') || name.contains('meditat')) {
    return 'https://images.unsplash.com/photo-1506126613408-eca07ce68773?q=80&w=900&auto=format&fit=crop';
  }
  return 'https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=900&auto=format&fit=crop';
}
