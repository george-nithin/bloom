import 'package:flutter/material.dart';


import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';


class ReferencesSection extends StatelessWidget {
  final List<Map<String, String>> items;
  const ReferencesSection({Key? key, required this.items}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    const color = Colors.grey;
    return SectionCard(
      title: 'References',
      color: color,
      icon: Icons.menu_book_rounded,
      pattern: PatternType.dots,
      child: Column(
        children: items
            .map(
              (ref) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.link,
                        color: Colors.grey,
                        size: 15,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        ref['title'] ?? ref['url'] ?? '',
                        style: AppTextStyles.sf(
                          fontSize: 13.5,
                          color: Colors.grey[700],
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
