import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/bloom_theme.dart';
import '../models/answer_option.dart';

class SeveritySelector extends StatelessWidget {
  final List<AnswerOption> options;
  final String? selected;
  final ValueChanged<String> onSelect;

  const SeveritySelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  ({Color color, IconData icon}) _styleForOption(AnswerOption opt, int index) {
    final t = opt.label.toLowerCase();
    if (t.contains('none') || t.contains('mild') || t.contains('low') || index == 0) {
      return (color: const Color(0xFF429659), icon: Icons.sentiment_satisfied_rounded);
    }
    if (t.contains('moderate') || t.contains('medium') || index == 1) {
      return (color: const Color(0xFFE59A28), icon: Icons.sentiment_neutral_rounded);
    }
    if (t.contains('high') || t.contains('strong') || index == 2) {
      return (color: const Color(0xFFE07A5F), icon: Icons.sentiment_dissatisfied_rounded);
    }
    return (color: const Color(0xFFD94F4F), icon: Icons.warning_amber_rounded);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: List.generate(options.length, (i) {
          final opt = options[i];
          final isSelected = selected == opt.id;
          final visual = _styleForOption(opt, i);

          return Expanded(
            child: GestureDetector(
              onTap: () => onSelect(opt.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? visual.color.withValues(alpha: isDark ? 0.28 : 0.12)
                      : (isDark ? const Color(0xFF2A2A3E) : Colors.white),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? visual.color
                        : (isDark
                            ? const Color(0xFF3A3A5A)
                            : const Color(0xFFEFE4E8)),
                    width: isSelected ? 1.8 : 1.0,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: visual.color.withValues(alpha: 0.22),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : [],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? visual.color
                            : visual.color.withValues(alpha: 0.14),
                      ),
                      child: Icon(
                        visual.icon,
                        size: 18,
                        color: isSelected ? Colors.white : visual.color,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      opt.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? visual.color
                            : (isDark ? Colors.white70 : BloomColors.textDark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
