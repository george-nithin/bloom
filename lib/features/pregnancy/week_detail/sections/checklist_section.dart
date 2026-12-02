import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';

class ChecklistSection extends StatefulWidget {
  final String title;
  final List<String> items;
  final Color color;
  final Map<String, bool>? checkedItems;

  const ChecklistSection({
    Key? key,
    required this.title,
    required this.items,
    required this.color,
    this.checkedItems,
  }) : super(key: key);

  @override
  State<ChecklistSection> createState() => _ChecklistSectionState();
}

class _ChecklistSectionState extends State<ChecklistSection> {
  int _activeCardIndex = -1; // -1 means default (last card active), or index of card brought forward
  bool _showAllExpanded = false;

  @override
  void initState() {
    super.initState();
    if (widget.items.isNotEmpty) {
      _activeCardIndex = widget.items.length - 1;
    }
  }

  @override
  void didUpdateWidget(covariant ChecklistSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.isNotEmpty && _activeCardIndex >= widget.items.length) {
      _activeCardIndex = widget.items.length - 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    final total = widget.items.length;

    return SectionCard(
      title: widget.title,
      color: widget.color,
      emoji: '📋',
      pattern: PatternType.rings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Subheader bar with item count & view toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.layers_rounded, size: 14, color: widget.color),
                    const SizedBox(width: 5),
                    Text(
                      '$total weekly essentials',
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: widget.color,
                      ),
                    ),
                  ],
                ),
              ),
              if (total > 1)
                InkWell(
                  onTap: () => setState(() => _showAllExpanded = !_showAllExpanded),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _showAllExpanded ? 'Stack view' : 'Expand all',
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: widget.color,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          _showAllExpanded ? Icons.view_agenda_rounded : Icons.unfold_more_rounded,
                          size: 14,
                          color: widget.color,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),

          // Main Card Area: Interactive Stack or Expanded List
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 300),
            crossFadeState: _showAllExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: _buildInteractiveStackedDeck(total),
            secondChild: _buildExpandedList(total),
          ),
        ],
      ),
    );
  }

  // ─── Interactive Stacked Deck View ──────────────────────────────────────────
  Widget _buildInteractiveStackedDeck(int total) {
    const double headerStep = 58.0;
    const double cardHeight = 158.0;
    final double totalHeight = (total - 1) * headerStep + cardHeight + 8.0;

    return SizedBox(
      height: totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: List.generate(total, (i) {
          final itemData = _parseItem(widget.items[i], i, total);
          final isSelected = _activeCardIndex == i;
          final isLast = i == total - 1;

          // Graduated perspective inset (top cards narrower, bottom cards wider)
          final double horizontalInset = isSelected
              ? 0.0
              : (min(total - 1 - i, 4) * 6.0);

          return AnimatedPositioned(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            top: i * headerStep,
            left: horizontalInset,
            right: horizontalInset,
            height: cardHeight,
            child: _StackedChecklistCard(
              data: itemData,
              index: i,
              total: total,
              isLast: isLast,
              isSelected: isSelected,
              onTap: () {
                setState(() {
                  _activeCardIndex = i;
                });
              },
            ),
          );
        }),
      ),
    );
  }

  // ─── Expanded List View ─────────────────────────────────────────────────────
  Widget _buildExpandedList(int total) {
    return Column(
      children: List.generate(total, (i) {
        final itemData = _parseItem(widget.items[i], i, total);
        final isLast = i == total - 1;

        return Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
          child: _StackedChecklistCard(
            data: itemData,
            index: i,
            total: total,
            isLast: isLast,
            isSelected: true,
            onTap: null,
          ),
        );
      }),
    );
  }

  // ─── Helper: Parse raw string into rich card item ───────────────────────────
  _CardItemData _parseItem(String raw, int index, int total) {
    String title = raw.trim();
    String subtitle = '';

    if (title.contains(':')) {
      final parts = title.split(':');
      title = parts[0].trim();
      subtitle = parts.sublist(1).join(':').trim();
    } else if (title.contains(' - ')) {
      final parts = title.split(' - ');
      title = parts[0].trim();
      subtitle = parts.sublist(1).join(' - ').trim();
    } else {
      final words = title.split(' ');
      if (words.length > 5) {
        title = words.take(3).join(' ');
        title = title[0].toUpperCase() + title.substring(1);
        subtitle = raw.trim();
      } else {
        subtitle = _defaultTipFor(title);
      }
    }

    final theme = _palette[index % _palette.length];
    final emoji = _pickEmojiFor(title, subtitle, theme.defaultEmoji);

    return _CardItemData(
      title: title,
      subtitle: subtitle,
      emoji: emoji,
      theme: theme,
    );
  }

  String _defaultTipFor(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('doctor') || lower.contains('appointment') || lower.contains('scan')) {
      return 'Stay on track with your scheduled prenatal care visits and checkups.';
    }
    if (lower.contains('vitamin') || lower.contains('iron') || lower.contains('folic')) {
      return 'Take your daily prenatal supplement with plenty of water for optimal absorption.';
    }
    if (lower.contains('water') || lower.contains('hydrat')) {
      return 'Drink at least 8 to 10 glasses of water daily to support healthy circulation.';
    }
    if (lower.contains('sleep') || lower.contains('rest')) {
      return 'Prioritize restful sleep and use extra body pillows for side sleeping comfort.';
    }
    if (lower.contains('food') || lower.contains('diet') || lower.contains('eat')) {
      return 'Focus on wholesome, nutrient-rich meals packed with protein, fiber, and healthy fats.';
    }
    return 'Recommended wellness task to nurture you and your baby this week.';
  }

  String _pickEmojiFor(String title, String subtitle, String fallback) {
    final text = '$title $subtitle'.toLowerCase();
    if (text.contains('food') || text.contains('cook') || text.contains('eat') || text.contains('diet') || text.contains('meal') || text.contains('snack')) {
      return '🥗';
    }
    if (text.contains('health') || text.contains('doctor') || text.contains('clinic') || text.contains('scan') || text.contains('test') || text.contains('ultrasound') || text.contains('checkup')) {
      return '🩺';
    }
    if (text.contains('work') || text.contains('career') || text.contains('leave') || text.contains('job') || text.contains('office') || text.contains('policy')) {
      return '💼';
    }
    if (text.contains('hobbies') || text.contains('series') || text.contains('book') || text.contains('read') || text.contains('music') || text.contains('tv')) {
      return '📚';
    }
    if (text.contains('visit') || text.contains('travel') || text.contains('walk') || text.contains('place') || text.contains('park')) {
      return '🧭';
    }
    if (text.contains('info') || text.contains('personal') || text.contains('document') || text.contains('plan') || text.contains('register')) {
      return '🔒';
    }
    if (text.contains('vitamin') || text.contains('supplement') || text.contains('iron') || text.contains('folic')) {
      return '💊';
    }
    if (text.contains('water') || text.contains('hydrat') || text.contains('drink')) {
      return '💧';
    }
    if (text.contains('yoga') || text.contains('stretch') || text.contains('exercise') || text.contains('fitness')) {
      return '🧘‍♀️';
    }
    if (text.contains('baby') || text.contains('nursery') || text.contains('crib') || text.contains('clothes') || text.contains('diaper')) {
      return '👶';
    }
    if (text.contains('sleep') || text.contains('rest') || text.contains('bed') || text.contains('nap')) {
      return '🛌';
    }
    return fallback;
  }
}

// ─── Theme Data per Card ─────────────────────────────────────────────────────
class _CardTheme {
  final Color bgColor;
  final Color textColor;
  final Color accentColor;
  final String defaultEmoji;
  final bool isDark;

  const _CardTheme({
    required this.bgColor,
    required this.textColor,
    required this.accentColor,
    required this.defaultEmoji,
    this.isDark = false,
  });
}

class _CardItemData {
  final String title;
  final String subtitle;
  final String emoji;
  final _CardTheme theme;

  const _CardItemData({
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.theme,
  });
}

// ─── Curated Color Palette (Matching Reference Image) ─────────────────────────
const List<_CardTheme> _palette = [
  _CardTheme(
    bgColor: Color(0xFFC7EFE6), // Mint / Seafoam ("Favorite TV Series")
    textColor: Color(0xFF1B3D31),
    accentColor: Color(0xFF5AB69F),
    defaultEmoji: '🌿',
  ),
  _CardTheme(
    bgColor: Color(0xFFF9C6E4), // Soft Pink ("Work & Career")
    textColor: Color(0xFF4E1B38),
    accentColor: Color(0xFFDF74B0),
    defaultEmoji: '💼',
  ),
  _CardTheme(
    bgColor: Color(0xFFC7D3FC), // Periwinkle Blue ("Health Care")
    textColor: Color(0xFF1B2A56),
    accentColor: Color(0xFF6B8DF2),
    defaultEmoji: '🥦',
  ),
  _CardTheme(
    bgColor: Color(0xFFFDF0A6), // Butter Yellow ("Food & Cooking")
    textColor: Color(0xFF4A3C0A),
    accentColor: Color(0xFFE4C333),
    defaultEmoji: '🌭',
  ),
  _CardTheme(
    bgColor: Color(0xFFE9CEF7), // Soft Lilac ("Personal Information")
    textColor: Color(0xFF3C1D4C),
    accentColor: Color(0xFFB878E0),
    defaultEmoji: '🔒',
  ),
  _CardTheme(
    bgColor: Color(0xFF2C7D59), // Emerald Forest Green ("Places to Visit")
    textColor: Color(0xFFFFFFFF),
    accentColor: Color(0xFF70C99E),
    defaultEmoji: '🧭',
    isDark: true,
  ),
  _CardTheme(
    bgColor: Color(0xFFBEE4F8), // Sky Blue ("Your Hobbies")
    textColor: Color(0xFF163C52),
    accentColor: Color(0xFF5AB6E5),
    defaultEmoji: '🎨',
  ),
  _CardTheme(
    bgColor: Color(0xFFFFDFC4), // Peach / Warm Apricot ("Future Plans")
    textColor: Color(0xFF522E13),
    accentColor: Color(0xFFF09A5A),
    defaultEmoji: '✨',
  ),
];

// ─── Single Stacked Card Widget ──────────────────────────────────────────────
class _StackedChecklistCard extends StatelessWidget {
  final _CardItemData data;
  final int index;
  final int total;
  final bool isLast;
  final bool isSelected;
  final VoidCallback? onTap;

  const _StackedChecklistCard({
    Key? key,
    required this.data,
    required this.index,
    required this.total,
    required this.isLast,
    required this.isSelected,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = data.theme;
    final isDark = theme.isDark;
    final textColor = theme.textColor;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: theme.bgColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: Colors.white.withValues(alpha: isDark ? 0.35 : 0.75),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : const Color(0xFF2D1B14))
                  .withValues(alpha: isDark ? 0.22 : 0.08),
              blurRadius: isSelected ? 18 : 10,
              offset: Offset(0, isSelected ? 6 : 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Background Decorative Doodle Swirl Loop (Exact Match to Reference Image)
            Positioned.fill(
              child: CustomPaint(
                painter: _CardSwirlPainter(isDark: isDark),
              ),
            ),

            // Main Content Area
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top Row: Title + Emoji Badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data.title,
                              style: GoogleFonts.roboto(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                                letterSpacing: -0.2,
                              ),
                            ),
                            if (data.subtitle.isNotEmpty) ...[
                              const SizedBox(height: 5),
                              Text(
                                data.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.roboto(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w400,
                                  color: textColor.withValues(
                                    alpha: isDark ? 0.92 : 0.82,
                                  ),
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Round Badge on Right (with glossy translucent border)
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.2)
                              : Colors.white.withValues(alpha: 0.58),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.4)
                                : Colors.white.withValues(alpha: 0.85),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          data.emoji,
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                    ],
                  ),

                  // Bottom Decorative Stars row on the final card (matching reference image)
                  if (isLast) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: textColor.withValues(alpha: 0.45),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: textColor.withValues(alpha: 0.45),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: textColor.withValues(alpha: 0.45),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.star_outline_rounded,
                          size: 16,
                          color: textColor.withValues(alpha: 0.3),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.star_outline_rounded,
                          size: 16,
                          color: textColor.withValues(alpha: 0.3),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Custom Painter: Fluid Swirl Ribbon / Doodle Line ────────────────────────
class _CardSwirlPainter extends CustomPainter {
  final bool isDark;

  const _CardSwirlPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.22)
          : Colors.white.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(size.width * 0.72, 0);

    path.cubicTo(
      size.width * 0.65, size.height * 0.4,
      size.width * 0.95, size.height * 0.45,
      size.width * 0.88, size.height * 0.85,
    );

    path.cubicTo(
      size.width * 0.82, size.height * 1.1,
      size.width * 0.55, size.height * 0.7,
      size.width * 0.45, size.height * 0.95,
    );

    path.cubicTo(
      size.width * 0.38, size.height * 1.15,
      size.width * 0.25, size.height * 0.88,
      size.width * 0.15, size.height,
    );

    canvas.drawPath(path, linePaint);

    final ringPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.12)
          : Colors.white.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.35),
      34,
      ringPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CardSwirlPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
