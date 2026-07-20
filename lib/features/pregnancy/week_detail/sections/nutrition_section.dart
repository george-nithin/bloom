import 'package:flutter/material.dart';

import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';
import '../helpers/emoji_utils.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';


class NutritionSection extends StatelessWidget {
  final String text;
  const NutritionSection({Key? key, required this.text}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    const headerColor = Color(0xFF6BCB9B);
    final points = _splitSentences(text);
    const tileColors = [
      Color(0xFF6BCB9B),
      Color(0xFFFF9950),
      Color(0xFF5BA4CF),
      Color(0xFFB07FD4),
    ];

    return SectionCard(
      title: 'Nutrition',
      color: headerColor,
      emoji: '🥗',
      pattern: PatternType.dots,
      child: SizedBox(
        height: 168,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: points.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, i) {
            final emoji = EmojiUtils.nutrition(points[i]);
            final tileColor = tileColors[i % tileColors.length];
            return Container(
              width: 132,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: tileColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: tileColor.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tileColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(emoji, style: const TextStyle(fontSize: 22)),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Text(
                      points[i],
                      style: AppTextStyles.sf(
                        fontSize: 12,
                        color: BloomColors.textDark,
                        height: 1.35,
                      ),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<String> _splitSentences(String text) {
    return text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }
}
