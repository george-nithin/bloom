import 'package:flutter/material.dart';

import '../widgets/bloom_guidance_chat_screen.dart';

class SpecialConditionsSection extends StatelessWidget {
  final String text;

  const SpecialConditionsSection({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final notes = parseGuidanceMessages(text);
    if (notes.isEmpty) return const SizedBox.shrink();

    return BloomGuidanceChatCard(
      key: const ValueKey('special_conditions_chat_card'),
      title: 'Special Conditions',
      subtitle: notes.first,
      icon: Icons.health_and_safety_rounded,
      messageCount: notes.length,
      theme: BloomGuidanceTheme.specialConditions,
      onTap: () => openBloomGuidanceChat(
        context,
        title: 'Special Conditions',
        headerTag: 'Care Guide\nWatch & Discuss',
        subtitle:
            'Key health conditions to keep in mind and discuss with your provider.',
        icon: Icons.health_and_safety_rounded,
        messages: notes,
        theme: BloomGuidanceTheme.specialConditions,
      ),
    );
  }
}
