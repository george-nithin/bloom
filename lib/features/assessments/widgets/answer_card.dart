import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme/bloom_theme.dart';
import '../models/answer_option.dart';

class AnswerCard extends StatelessWidget {
  final AnswerOption option;
  final bool isSelected;
  final bool isMultipleChoice;
  final VoidCallback onTap;

  const AnswerCard({
    super.key,
    required this.option,
    required this.isSelected,
    this.isMultipleChoice = false,
    required this.onTap,
  });

  static IconData iconForOption(String label) {
    final t = label.toLowerCase();
    if (t == 'yes' || t.startsWith('yes,') || t.contains('always') || t.contains('often')) {
      return Icons.check_circle_outline_rounded;
    }
    if (t == 'no' || t.startsWith('no,') || t.contains('never') || t.contains('none')) {
      return Icons.remove_circle_outline_rounded;
    }
    if (t.contains('not sure') || t.contains('unsure') || t.contains('maybe')) {
      return Icons.help_outline_rounded;
    }
    if (t.contains('sometimes') || t.contains('occasionally') || t.contains('mild')) {
      return Icons.timelapse_rounded;
    }
    if (t.contains('pain') || t.contains('cramp') || t.contains('ache') || t.contains('pelvic')) {
      return Icons.healing_rounded;
    }
    if (t.contains('bleed') || t.contains('period') || t.contains('cycle') || t.contains('flow')) {
      return Icons.water_drop_outlined;
    }
    if (t.contains('mood') || t.contains('anxi') || t.contains('sad') || t.contains('irritab') || t.contains('stress')) {
      return Icons.mood_rounded;
    }
    if (t.contains('tired') || t.contains('fatigue') || t.contains('energy') || t.contains('sleep')) {
      return Icons.bedtime_outlined;
    }
    if (t.contains('acne') || t.contains('skin') || t.contains('hair')) {
      return Icons.face_retouching_natural_rounded;
    }
    if (t.contains('weight') || t.contains('bloat') || t.contains('appetite')) {
      return Icons.monitor_weight_outlined;
    }
    if (t.contains('family') || t.contains('history') || t.contains('doctor') || t.contains('diagnos')) {
      return Icons.medical_services_outlined;
    }
    return Icons.radio_button_checked_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final icon = iconForOption(option.label);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark
                    ? BloomColors.primary.withValues(alpha: 0.22)
                    : const Color(0xFFFFF1F6))
                : (isDark ? const Color(0xFF2A2A3E) : Colors.white),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? BloomColors.primary
                  : (isDark
                      ? const Color(0xFF3A3A5A)
                      : const Color(0xFFEFE4E8)),
              width: isSelected ? 1.8 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? BloomColors.primary.withValues(alpha: 0.14)
                    : const Color(0xFF2D1B14).withValues(alpha: 0.025),
                blurRadius: isSelected ? 12 : 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // Clean circular Material icon badge
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? BloomColors.primary.withValues(alpha: 0.16)
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : const Color(0xFFF7F1F3)),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: isSelected
                      ? BloomColors.primary
                      : (isDark ? Colors.white70 : BloomColors.textMuted),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  option.label,
                  style: GoogleFonts.roboto(
                    fontSize: 14.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? (isDark ? Colors.white : BloomColors.textDark)
                        : (isDark ? Colors.white70 : BloomColors.textDark),
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Always-visible tactile selection radio/checkbox affordance
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: isSelected ? BloomColors.primary : Colors.transparent,
                  shape: isMultipleChoice ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius:
                      isMultipleChoice ? BorderRadius.circular(7) : null,
                  border: Border.all(
                    color: isSelected
                        ? BloomColors.primary
                        : (isDark
                            ? Colors.white38
                            : const Color(0xFFD0C2C8)),
                    width: 1.6,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: Colors.white,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
