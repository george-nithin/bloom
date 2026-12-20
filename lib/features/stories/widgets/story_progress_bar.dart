import 'package:flutter/material.dart';

/// Segmented progress indicator bar for Daily Stories (Instagram-style).
class StoryProgressBar extends StatelessWidget {
  final int count;
  final int currentIndex;
  final double currentProgress;
  final Color activeColor;
  final Color inactiveColor;

  const StoryProgressBar({
    super.key,
    required this.count,
    required this.currentIndex,
    required this.currentProgress,
    this.activeColor = Colors.white,
    this.inactiveColor = const Color(0x55FFFFFF),
  });

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();

    return Semantics(
      label: 'Slide ${currentIndex + 1} of $count',
      child: Row(
        children: List.generate(count, (index) {
          final double value;
          if (index < currentIndex) {
            value = 1.0;
          } else if (index == currentIndex) {
            value = currentProgress.clamp(0.0, 1.0);
          } else {
            value = 0.0;
          }

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 3.0,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(color: inactiveColor),
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: value,
                        child: ColoredBox(color: activeColor),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
