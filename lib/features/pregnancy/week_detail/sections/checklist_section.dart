import 'package:flutter/material.dart';

import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';


class ChecklistSection extends StatefulWidget {
  final String title;
  final List<String> items;
  final Color color;
  final Map<String, bool> checkedItems;
  const ChecklistSection({
    Key? key,
    required this.title,
    required this.items,
    required this.color,
    required this.checkedItems,
  }) : super(key: key);
  @override
  State<ChecklistSection> createState() => _ChecklistSectionState();
}

class _ChecklistSectionState extends State<ChecklistSection> {
  @override
  Widget build(BuildContext context) {
    final doneCount = widget.items
        .where((i) => widget.checkedItems[i] == true)
        .length;
    return SectionCard(
      title: widget.title,
      color: widget.color,
      emoji: '✅',
      pattern: PatternType.rings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: widget.items.isEmpty
                        ? 0
                        : doneCount / widget.items.length,
                    minHeight: 8,
                    backgroundColor: widget.color.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation(widget.color),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$doneCount/${widget.items.length}',
                  style: AppTextStyles.sf(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: widget.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...widget.items.map((item) {
            final checked = widget.checkedItems[item] == true;
            return InkWell(
              onTap: () => setState(() => widget.checkedItems[item] = !checked),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: checked ? widget.color : Colors.transparent,
                        border: Border.all(color: widget.color, width: 2),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: checked
                          ? const Icon(
                              Icons.check,
                              size: 15,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: AppTextStyles.sf(
                          fontSize: 15,
                          color: checked
                              ? BloomColors.textMuted
                              : BloomColors.textDark,
                          decoration: checked
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          height: 1.5,
                        ),
                        child: Text(item),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
