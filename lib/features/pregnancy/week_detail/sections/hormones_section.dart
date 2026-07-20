import 'package:flutter/material.dart';

import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';
import '../helpers/emoji_utils.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';


class HormonesSection extends StatelessWidget {
  final String text;
  const HormonesSection({Key? key, required this.text}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF6BBFB5);
    final points = _splitSentences(text);

    return SectionCard(
      title: 'Hormones',
      color: color,
      emoji: '🧬',
      pattern: PatternType.molecule,
      child: SizedBox(
        height: 150,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: points.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, i) {
            final emoji = EmojiUtils.hormone(i);
            final tileColor = palette[i % palette.length];
            return Container(
              width: 180,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    tileColor.withValues(alpha: 0.12),
                    tileColor.withValues(alpha: 0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: tileColor.withValues(alpha: 0.2)),
                boxShadow: [
                  BoxShadow(
                    color: tileColor.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [tileColor, tileColor.withValues(alpha: 0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(emoji, style: const TextStyle(fontSize: 18)),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Text(
                      points[i],
                      style: AppTextStyles.sf(
                        fontSize: 12.5,
                        color: BloomColors.textDark,
                        height: 1.4,
                      ),
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 6),
                  CustomPaint(
                    size: const Size(double.infinity, 8),
                    painter: WavePainter(tileColor.withValues(alpha: 0.5)),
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
