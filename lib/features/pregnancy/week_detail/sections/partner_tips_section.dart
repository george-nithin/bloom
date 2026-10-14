import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../../theme/bloom_theme.dart';
import '../theme/week_detail_theme.dart';
import '../components/shared_components.dart';

class PartnerTipsSection extends StatefulWidget {
  final String text;

  const PartnerTipsSection({Key? key, required this.text}) : super(key: key);

  @override
  State<PartnerTipsSection> createState() => _PartnerTipsSectionState();
}

class _PartnerTipsSectionState extends State<PartnerTipsSection> {
  late List<String> _tips;

  @override
  void initState() {
    super.initState();
    _tips = _parseTips(widget.text);
  }

  List<String> _parseTips(String text) {
    // Split by sentence, ignore empty
    final points = text.split(RegExp(r'(?<=[.!?])\s+')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    if (points.isEmpty) return [text];
    return points;
  }

  @override
  Widget build(BuildContext context) {
    if (_tips.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Text(
            'Partner Tips 🤝',
            style: AppTextStyles.sf(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF2D3748),
              letterSpacing: -0.5,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 320,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _tips.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _PartnerTipCard(
                  tip: _tips[index],
                  index: index,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _PartnerTipCard extends StatefulWidget {
  final String tip;
  final int index;

  const _PartnerTipCard({required this.tip, required this.index});

  @override
  State<_PartnerTipCard> createState() => _PartnerTipCardState();
}

class _PartnerTipCardState extends State<_PartnerTipCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  
  static const List<Color> _gradientColors = [
    Color(0xFFFFD166), // Yellow
    Color(0xFFEF476F), // Red/Pink
    Color(0xFF118AB2), // Blue
  ];

  @override
  void initState() {
    super.initState();
    // Offset the start time based on index so they don't all pulse exactly in sync
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..value = (widget.index * 0.3) % 1.0
     ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = _gradientColors[widget.index % _gradientColors.length];
    
    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias, // Clip the blurred blob so it doesn't spill out
      child: Stack(
        children: [
          // Animated blurred gradient blob at the bottom
          Positioned(
            bottom: -50,
            left: -20,
            right: -20,
            height: 200,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                // Sine wave oscillation for breathing effect
                final scale = 1.0 + (0.2 * math.sin(_controller.value * math.pi));
                final moveX = 20 * math.cos(_controller.value * math.pi * 2);
                
                return Transform.translate(
                  offset: Offset(moveX, 0),
                  child: Transform.scale(
                    scale: scale,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color.withOpacity(0.6), // Semi-transparent for softer look
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Blur filter applied over the blob
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: const SizedBox.shrink(),
            ),
          ),

          // Content overlay
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '"${widget.tip}"',
                    style: AppTextStyles.sf(
                      fontSize: 16,
                      height: 1.5,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF1A202C),
                    ),
                    maxLines: 7,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Pseudo "Author" row to match the design screenshot
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEDF2F7),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text('💬', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bloom Tips',
                          style: AppTextStyles.sf(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2D3748),
                          ),
                        ),
                        Text(
                          'For Partners',
                          style: AppTextStyles.sf(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF718096),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
