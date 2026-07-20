import 'dart:math';
import 'package:bloom/features/pregnancy/week_detail/painters/week_detail_painters.dart';
import 'package:flutter/material.dart';

import '../components/shared_components.dart';
import '../theme/week_detail_theme.dart';

class SymptomsSection extends StatelessWidget {
  final List<String> items;

  const SymptomsSection({super.key, required this.items});

  static const List<Color> colors = [
    Color(0xFFFF8A65),
    Color(0xFF7E57C2),
    Color(0xFF42A5F5),
    Color(0xFF66BB6A),
    Color(0xFFFFCA28),
    Color(0xFFEC407A),
    Color(0xFF26C6DA),
    Color(0xFFAB47BC),
    Color(0xFFAED581),
    Color(0xFFFFB74D),
    Color(0xFF90CAF9),
    Color(0xFFF48FB1),
    Color(0xFFB39DDB),
    Color(0xFF81C784),
  ];

  @override
  Widget build(BuildContext context) {
    final random = Random(12);

    return SectionCard(
      title: 'Symptoms',
      color: const Color(0xFFFF9950),
      emoji: '⚡',
      pattern: PatternType.dots,
      child: Wrap(
        spacing: 14,
        runSpacing: 14,
        alignment: WrapAlignment.center,
        children: List.generate(items.length, (index) {
          return FlowerBubble(
            text: items[index],
            color: colors[random.nextInt(colors.length)],
            size: 70 + random.nextInt(25).toDouble(),
          );
        }),
      ),
    );
  }
}

class FlowerBubble extends StatelessWidget {
  final String text;
  final Color color;
  final double size;

  const FlowerBubble({
    super.key,
    required this.text,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final double petal = size * .42;
    final double center = size * .55;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(top: size * .04, child: _petal(petal)),
          Positioned(bottom: size * .04, child: _petal(petal)),
          Positioned(left: size * .04, child: _petal(petal)),
          Positioned(right: size * .04, child: _petal(petal)),

          Container(
            width: center,
            height: center,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(.35),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.sf(
                fontSize: size * .16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _petal(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
