import 'package:flutter/material.dart';

import '../widgets/bloom_guidance_chat_screen.dart';

class PartnerTipsSection extends StatelessWidget {
  final String text;

  const PartnerTipsSection({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final tips = parseGuidanceMessages(text);
    if (tips.isEmpty) return const SizedBox.shrink();

    return BloomGuidanceChatCard(
      key: const ValueKey('partner_tips_chat_card'),
      title: 'Partner Tips',
      subtitle: tips.first,
      icon: Icons.handshake_rounded,
      messageCount: tips.length,
      theme: BloomGuidanceTheme.partnerTips,
      onTap: () => openBloomGuidanceChat(
        context,
        title: 'Partner Tips',
        headerTag: 'Bloom Guide\nFor Your Partner',
        subtitle:
            'Thoughtful ways to stay connected and supportive together this week.',
        icon: Icons.handshake_rounded,
        messages: tips,
        theme: BloomGuidanceTheme.partnerTips,
      ),
    );
  }
}
