import 'package:flutter/material.dart';


import '../theme/week_detail_theme.dart';
import '../helpers/emoji_utils.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';


class MothersBodySection extends StatelessWidget {
  final String text;
  const MothersBodySection({Key? key, required this.text}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    const headerColor = Color(0xFFB07FD4);
    final points = _splitSentences(text);
    const tileColors = [
      Color(0xFFB07FD4),
      Color(0xFFFF7E98),
      Color(0xFF6BBFB5),
      Color(0xFFFF9950),
    ];

    return SectionCard(
      title: "Mother's Body",
      color: headerColor,
      icon: Icons.pregnant_woman_rounded,
      pattern: PatternType.wave,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.95,
        ),
        itemCount: points.length,
        itemBuilder: (context, i) {
          final tileColor = tileColors[i % tileColors.length];
          final icon = EmojiUtils.bodyPart(points[i]);
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [tileColor, tileColor.withValues(alpha: 0.75)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: tileColor.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: Colors.white, size: 19),
                ),
                const Spacer(),
                Text(
                  points[i],
                  style: AppTextStyles.sf(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.35,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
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
