import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/bloom_theme.dart';

class BloomNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const BloomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// Pill-style bottom navigation bar modeled after the reference design:
/// - Inactive tabs appear as soft neutral circles with muted icons.
/// - The selected tab expands into a Bloom rose-to-coral gradient pill
///   featuring an inner white icon circle and bold white label.
class BloomPillBottomNavBar extends StatelessWidget {
  final List<BloomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BloomPillBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.08),
            blurRadius: 22,
            offset: const Offset(0, -6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == currentIndex;

              return Semantics(
                label: item.label,
                selected: isSelected,
                button: true,
                child: GestureDetector(
                  key: ValueKey('bloom_nav_${item.label.toLowerCase().replaceAll(' ', '_')}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (index != currentIndex) {
                      HapticFeedback.selectionClick();
                    }
                    onTap(index);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    height: 48,
                    padding: isSelected
                        ? const EdgeInsets.fromLTRB(5, 5, 16, 5)
                        : EdgeInsets.zero,
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [
                                BloomColors.primary,
                                Color(0xFFE85D8A),
                                BloomColors.gradientBottom,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isSelected ? null : const Color(0xFFF6F3F5),
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: BloomColors.primary.withValues(alpha: 0.30),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              ),
                            ]
                          : null,
                    ),
                    child: isSelected
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: ShaderMask(
                                    shaderCallback: (bounds) =>
                                        const LinearGradient(
                                      colors: [
                                        BloomColors.primary,
                                        Color(0xFFE85D8A),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ).createShader(bounds),
                                    child: Icon(
                                      item.activeIcon,
                                      size: 20,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 9),
                              Text(
                                item.label,
                                style: GoogleFonts.roboto(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  letterSpacing: -0.1,
                                ),
                              ),
                            ],
                          )
                        : SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: Icon(
                                item.icon,
                                size: 22,
                                color: const Color(0xFFA2979B),
                              ),
                            ),
                          ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
