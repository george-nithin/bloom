// lib/features/pcos/widgets/answer_card.dart

import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';
import '../models/answer_option.dart';

class AnswerCard extends StatelessWidget {
  final AnswerOption option;
  final bool isSelected;
  final bool isMultipleChoice;
  final VoidCallback onTap;

  const AnswerCard({
    Key? key,
    required this.option,
    required this.isSelected,
    this.isMultipleChoice = false,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: isSelected
                ? BloomColors.primary.withOpacity(isDark ? 0.2 : 0.1)
                : (isDark ? const Color(0xFF2A2A3E) : Colors.white),
            borderRadius: BorderRadius.circular(16),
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
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            children: [
              if (isMultipleChoice) ...[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: isSelected ? BloomColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSelected
                          ? BloomColors.primary
                          : (isDark ? Colors.white38 : Colors.black26),
                      width: 1.5,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 16),
              ],
              if (option.emoji != null && option.emoji != '✓' && option.emoji != '✗' && option.emoji != '?') ...[
                Text(option.emoji!, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  option.label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? (isDark ? Colors.white : BloomColors.primary)
                        : (isDark ? Colors.white70 : BloomColors.textDark),
                  ),
                ),
              ),
              if (!isMultipleChoice && isSelected) ...[
                const SizedBox(width: 12),
                const Icon(Icons.check_circle_rounded,
                    color: BloomColors.primary, size: 22),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
