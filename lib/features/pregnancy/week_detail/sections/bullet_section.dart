import 'package:flutter/material.dart';

import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';

class BulletSection extends StatelessWidget {
  final String title;
  final String text;
  final Color color;
  final String? emoji;
  final IconData? icon;
  const BulletSection({
    super.key,
    required this.title,
    required this.text,
    required this.color,
    this.emoji,
    this.icon,
  });
  @override
  Widget build(BuildContext context) {
    final points = _splitSentences(text);
    return SectionCard(
      title: title,
      color: color,
      emoji: emoji,
      icon: icon ?? Icons.auto_awesome_rounded,
      pattern: PatternType.burst,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: points
            .map(
              (p) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: color.withValues(alpha: 0.14)),
                ),
                child: Text(
                  p,
                  style: AppTextStyles.sf(
                    fontSize: 14.5,
                    color: BloomColors.textDark,
                    height: 1.55,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  List<String> _splitSentences(String text) {
    final bulletPrefix = RegExp(r'^[\s•◦▪▫‣⁃\-\*–—]+');
    return text
        .split(RegExp(r'\n+|(?<=[.!?])\s+'))
        .map((s) => s.replaceFirst(bulletPrefix, '').trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }
}
