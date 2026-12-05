import 'package:flutter/material.dart';

import '../widgets/bloom_guidance_chat_screen.dart';

class LifestyleSection extends StatelessWidget {
  final String text;
  final Color color;
  final int week;

  const LifestyleSection({
    super.key,
    required this.text,
    required this.color,
    required this.week,
  });

  @override
  Widget build(BuildContext context) {
    final tips = parseGuidanceMessages(text);
    if (tips.isEmpty) return const SizedBox.shrink();

    return BloomGuidanceChatCard(
      key: const ValueKey('lifestyle_chat_card'),
      title: 'Lifestyle Guide',
      subtitle: tips.first,
      icon: Icons.spa_rounded,
      messageCount: tips.length,
      theme: BloomGuidanceTheme.lifestyle,
      onTap: () => openBloomGuidanceChat(
        context,
        title: 'Lifestyle',
        headerTag: 'Week $week\nDaily Habits',
        subtitle:
            'Simple everyday adjustments to help you feel balanced and comfortable.',
        icon: Icons.spa_rounded,
        messages: tips,
        theme: BloomGuidanceTheme.lifestyle,
      ),
    );
  }
}
