// lib/features/pcos/widgets/body_part_selector.dart

import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';
import '../models/answer_option.dart';

class BodyPartSelector extends StatelessWidget {
  final List<AnswerOption> options;
  final List<String> selectedIds;
  final ValueChanged<String> onToggle;

  const BodyPartSelector({
    Key? key,
    required this.options,
    required this.selectedIds,
    required this.onToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: options.map((opt) {
          final isSelected = selectedIds.contains(opt.id);
          
          return GestureDetector(
            onTap: () => onToggle(opt.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? BloomColors.primary.withOpacity(isDark ? 0.3 : 0.12)
                    : (isDark ? const Color(0xFF2A2A3E) : Colors.white),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isSelected
                      ? BloomColors.primary
                      : (isDark ? const Color(0xFF3A3A5A) : const Color(0xFFEDE8F5)),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: BloomColors.primary.withOpacity(0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (opt.emoji != null) ...[
                    Text(opt.emoji!, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    opt.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected
                          ? BloomColors.primary
                          : (isDark ? Colors.white70 : BloomColors.textDark),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
