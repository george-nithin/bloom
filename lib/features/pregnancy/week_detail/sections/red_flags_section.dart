import 'package:flutter/material.dart';

import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';


class RedFlagsSection extends StatelessWidget {
  final List<String> items;
  const RedFlagsSection({Key? key, required this.items}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFE85D75);
    return SectionCard(
      title: 'Red Flags — When to Call Your Doctor',
      color: color,
      pattern: PatternType.zigzag,
      headerOverride: const PulsingIcon(
        icon: Icons.warning_rounded,
        color: color,
      ),
      child: Column(
        children: items
            .map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: color.withValues(alpha: 0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.priority_high_rounded,
                      color: color,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item,
                        style: AppTextStyles.sf(
                          fontSize: 14.5,
                          color: BloomColors.textDark,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
