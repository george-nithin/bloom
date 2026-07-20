// lib/features/pcos/widgets/severity_selector.dart

import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';
import '../models/answer_option.dart';

class SeveritySelector extends StatelessWidget {
  final List<AnswerOption> options;
  final String? selected;
  final ValueChanged<String> onSelect;

  const SeveritySelector({
    Key? key,
    required this.options,
    required this.selected,
    required this.onSelect,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: options.map((opt) {
          final isSelected = selected == opt.id;
          Color dotColor = Colors.grey;
          if (opt.emoji == '🟢') dotColor = const Color(0xFF4CAF50);
          if (opt.emoji == '🟡') dotColor = const Color(0xFFFFC107);
          if (opt.emoji == '🟠') dotColor = const Color(0xFFFF9800);
          if (opt.emoji == '🔴') dotColor = const Color(0xFFF44336);

          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(opt.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? dotColor.withOpacity(isDark ? 0.3 : 0.12)
                      : (isDark ? const Color(0xFF2A2A3E) : Colors.white),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? dotColor : (isDark ? const Color(0xFF3A3A5A) : const Color(0xFFEDE8F5)),
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: dotColor.withOpacity(0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dotColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      opt.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? dotColor
                            : (isDark ? Colors.white70 : BloomColors.textDark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
