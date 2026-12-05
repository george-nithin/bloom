import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../theme/bloom_theme.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';

class ChecklistSection extends StatefulWidget {
  final String title;
  final List<String> items;
  final Color color;
  final Map<String, bool>? checkedItems;

  const ChecklistSection({
    super.key,
    required this.title,
    required this.items,
    required this.color,
    this.checkedItems,
  });

  @override
  State<ChecklistSection> createState() => _ChecklistSectionState();
}

class _ChecklistSectionState extends State<ChecklistSection> {
  final Map<String, bool> _localChecked = {};

  Map<String, bool> get _store => widget.checkedItems ?? _localChecked;

  bool _isChecked(String item) => _store[item] == true;

  void _toggle(String item) {
    setState(() {
      _store[item] = !_isChecked(item);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    final total = widget.items.length;
    final completedCount = widget.items.where(_isChecked).length;
    final progress = total > 0 ? completedCount / total : 0.0;
    final allDone = completedCount == total;

    return SectionCard(
      title: widget.title,
      color: BloomColors.primary,
      icon: Icons.checklist_rounded,
      pattern: PatternType.rings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Progress Summary Banner ───────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: allDone
                    ? const [Color(0xFFEDF9F1), Color(0xFFF6FCF8)]
                    : const [Color(0xFFFFF1F6), Color(0xFFFFF7F2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: allDone
                    ? const Color(0xFF56A86B).withValues(alpha: 0.25)
                    : BloomColors.primary.withValues(alpha: 0.14),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      allDone
                          ? Icons.verified_rounded
                          : Icons.task_alt_rounded,
                      size: 18,
                      color: allDone
                          ? const Color(0xFF429659)
                          : BloomColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        allDone
                            ? 'All caught up for this week'
                            : '$completedCount of $total completed',
                        style: GoogleFonts.roboto(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${(progress * 100).round()}%',
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: allDone
                              ? const Color(0xFF429659)
                              : BloomColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: progress),
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return LinearProgressIndicator(
                        value: value,
                        minHeight: 6,
                        backgroundColor: Colors.white.withValues(alpha: 0.85),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          allDone
                              ? const Color(0xFF56A86B)
                              : BloomColors.primary,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // ── Checklist Task Cards ──────────────────────────────────────────
          ...List.generate(widget.items.length, (index) {
            final raw = widget.items[index];
            final parsed = _parseTask(raw);
            final checked = _isChecked(raw);

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == widget.items.length - 1 ? 0 : 10,
              ),
              child: _ChecklistTaskTile(
                key: ValueKey('checklist_item_$index'),
                title: parsed.title,
                subtitle: parsed.subtitle,
                icon: parsed.icon,
                accent: parsed.accent,
                checked: checked,
                onTap: () => _toggle(raw),
              ),
            );
          }),
        ],
      ),
    );
  }

  _ParsedTask _parseTask(String raw) {
    final cleaned = raw.replaceFirst(RegExp(r'^[\s•◦▪▫‣⁃\-\*–—]+'), '').trim();
    String title = cleaned;
    String? subtitle;

    if (cleaned.contains(':')) {
      final idx = cleaned.indexOf(':');
      final left = cleaned.substring(0, idx).trim();
      final right = cleaned.substring(idx + 1).trim();
      if (left.isNotEmpty && right.isNotEmpty) {
        title = left;
        subtitle = right;
      }
    } else if (cleaned.contains(' - ')) {
      final idx = cleaned.indexOf(' - ');
      final left = cleaned.substring(0, idx).trim();
      final right = cleaned.substring(idx + 3).trim();
      if (left.isNotEmpty && right.isNotEmpty) {
        title = left;
        subtitle = right;
      }
    }

    final lower = '$title ${subtitle ?? ''}'.toLowerCase();
    IconData icon = Icons.auto_awesome_rounded;
    Color accent = BloomColors.primary;

    if (lower.contains('doctor') ||
        lower.contains('clinic') ||
        lower.contains('scan') ||
        lower.contains('test') ||
        lower.contains('ultrasound') ||
        lower.contains('appointment') ||
        lower.contains('checkup')) {
      icon = Icons.medical_services_rounded;
      accent = const Color(0xFF5BA4CF);
    } else if (lower.contains('food') ||
        lower.contains('diet') ||
        lower.contains('eat') ||
        lower.contains('meal') ||
        lower.contains('snack') ||
        lower.contains('nutrition')) {
      icon = Icons.restaurant_rounded;
      accent = const Color(0xFF56A86B);
    } else if (lower.contains('water') ||
        lower.contains('hydrat') ||
        lower.contains('drink')) {
      icon = Icons.water_drop_rounded;
      accent = const Color(0xFF4CA89E);
    } else if (lower.contains('vitamin') ||
        lower.contains('supplement') ||
        lower.contains('iron') ||
        lower.contains('folic')) {
      icon = Icons.medication_rounded;
      accent = const Color(0xFFE07A5F);
    } else if (lower.contains('yoga') ||
        lower.contains('stretch') ||
        lower.contains('walk') ||
        lower.contains('exercise') ||
        lower.contains('fitness')) {
      icon = Icons.self_improvement_rounded;
      accent = const Color(0xFF8C5CF2);
    } else if (lower.contains('sleep') ||
        lower.contains('rest') ||
        lower.contains('nap')) {
      icon = Icons.bedtime_rounded;
      accent = const Color(0xFF7B61FF);
    } else if (lower.contains('baby') ||
        lower.contains('nursery') ||
        lower.contains('crib') ||
        lower.contains('clothes') ||
        lower.contains('bag')) {
      icon = Icons.child_care_rounded;
      accent = BloomColors.primary;
    }

    return _ParsedTask(
      title: title,
      subtitle: subtitle,
      icon: icon,
      accent: accent,
    );
  }
}

class _ParsedTask {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color accent;

  const _ParsedTask({
    required this.title,
    this.subtitle,
    required this.icon,
    required this.accent,
  });
}

class _ChecklistTaskTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color accent;
  final bool checked;
  final VoidCallback onTap;

  const _ChecklistTaskTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.accent,
    required this.checked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        decoration: BoxDecoration(
          color: checked ? const Color(0xFFF6FBF8) : const Color(0xFFFDF8FA),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: checked
                ? const Color(0xFF56A86B).withValues(alpha: 0.3)
                : const Color(0xFFF1E3E8),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Tactile animated checkbox
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: checked ? const Color(0xFF56A86B) : Colors.white,
                border: Border.all(
                  color: checked
                      ? const Color(0xFF56A86B)
                      : BloomColors.primary.withValues(alpha: 0.45),
                  width: 1.8,
                ),
              ),
              child: checked
                  ? const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 13),
            // Title + optional subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.roboto(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: checked
                          ? BloomColors.textMuted
                          : BloomColors.textDark,
                      decoration: checked
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      decorationColor: BloomColors.textMuted,
                      height: 1.35,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: GoogleFonts.roboto(
                        fontSize: 12.5,
                        color: BloomColors.textMuted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Category icon badge
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: checked
                    ? const Color(0xFF56A86B).withValues(alpha: 0.12)
                    : accent.withValues(alpha: 0.11),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                icon,
                size: 17,
                color: checked ? const Color(0xFF56A86B) : accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
