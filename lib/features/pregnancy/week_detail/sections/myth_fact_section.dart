import 'package:flutter/material.dart';


import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';
import '../components/internal_components.dart';


class MythFactSection extends StatelessWidget {
  final List<Map<String, String>> items;
  const MythFactSection({Key? key, required this.items}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFFF9950);
    return SectionCard(
      title: 'Myth vs Fact',
      color: color,
      emoji: '💡',
      pattern: PatternType.zigzag,
      child: Column(
        children: items.asMap().entries.map((entry) {
          final item = entry.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                MythFactCard(
                  label: 'MYTH',
                  text: item['myth'] ?? '',
                  color: const Color(0xFFFF7E98),
                  icon: Icons.close_rounded,
                ),
                const SizedBox(height: 8),
                MythFactCard(
                  label: 'FACT',
                  text: item['fact'] ?? '',
                  color: const Color(0xFF6BCB9B),
                  icon: Icons.check_circle_outline,
                ),
                if (entry.key < items.length - 1)
                  Divider(
                    height: 32,
                    color: Colors.grey.withValues(alpha: 0.2),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
