import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/bloom_theme.dart';
import '../models/answer_option.dart';
import 'answer_card.dart';

class BodyPartSelector extends StatelessWidget {
  final List<AnswerOption> options;
  final List<String> selectedIds;
  final ValueChanged<String> onToggle;

  const BodyPartSelector({
    super.key,
    required this.options,
    required this.selectedIds,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        alignment: WrapAlignment.start,
        children: options.map((opt) {
          final isSelected = selectedIds.contains(opt.id);
          final icon = AnswerCard.iconForOption(opt.label);

          return GestureDetector(
            onTap: () => onToggle(opt.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.fromLTRB(10, 9, 14, 9),
              decoration: BoxDecoration(
                color: isSelected
                    ? (isDark
                        ? BloomColors.primary.withValues(alpha: 0.28)
                        : const Color(0xFFFFF0F5))
                    : (isDark ? const Color(0xFF2A2A3E) : Colors.white),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isSelected
                      ? BloomColors.primary
                      : (isDark
                          ? const Color(0xFF3A3A5A)
                          : const Color(0xFFEFE4E8)),
                  width: isSelected ? 1.8 : 1.0,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: BloomColors.primary.withValues(alpha: 0.14),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? BloomColors.primary
                          : const Color(0xFFF6EFF2),
                    ),
                    child: Icon(
                      isSelected ? Icons.check_rounded : icon,
                      size: 14,
                      color: isSelected ? Colors.white : BloomColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      opt.label,
                      style: GoogleFonts.roboto(
                        fontSize: 13.5,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? BloomColors.primary
                            : (isDark ? Colors.white70 : BloomColors.textDark),
                      ),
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
