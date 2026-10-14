import 'dart:math';
import 'package:flutter/material.dart';

import '../../../../models/pregnancy_week_detail.dart';
import '../../../../theme/bloom_theme.dart';
import '../theme/week_detail_theme.dart';

class BabyDevelopmentSection extends StatelessWidget {
  final PregnancyWeekDetail detail;

  const BabyDevelopmentSection({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final text = detail.babyDevelopment ?? '';
    var chunks = text.split(RegExp(r'\n+')).where((e) => e.trim().isNotEmpty).toList();
    if (chunks.length == 1) {
      chunks = text.split(RegExp(r'(?<=\.)\s+')).where((e) => e.trim().isNotEmpty).toList();
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        _CloverStatsCard(detail: detail),
        const SizedBox(height: 16),
        ...List.generate(chunks.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _DevCard(
              text: chunks[index],
              index: index,
            ),
          );
        }),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _CloverStatsCard extends StatelessWidget {
  final PregnancyWeekDetail detail;
  const _CloverStatsCard({required this.detail});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.02)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Week ${detail.weekNumber} Development',
                  style: AppTextStyles.sf(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: BloomColors.textDark,
                  ),
                ),
              ),
              const Icon(Icons.info_outline, color: Colors.grey, size: 20),
            ],
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: 160,
            child: Stack(
              children: [
                Center(
                  child: SizedBox(
                    width: 100,
                    height: 100,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          top: 0, left: 0,
                          child: Transform.rotate(
                            angle: -pi / 4,
                            child: const Icon(Icons.favorite, color: Color(0xFFFFCCB3), size: 45),
                          ),
                        ),
                        Positioned(
                          top: 0, right: 0,
                          child: Transform.rotate(
                            angle: pi / 4,
                            child: const Icon(Icons.favorite, color: Color(0xFFFFB3B3), size: 45),
                          ),
                        ),
                        Positioned(
                          bottom: 0, left: 0,
                          child: Transform.rotate(
                            angle: -3 * pi / 4,
                            child: const Icon(Icons.favorite, color: Color(0xFFB3D9FF), size: 45),
                          ),
                        ),
                        Positioned(
                          bottom: 0, right: 0,
                          child: Transform.rotate(
                            angle: 3 * pi / 4,
                            child: const Icon(Icons.favorite, color: Color(0xFFE6E6E6), size: 45),
                          ),
                        ),
                        Positioned(
                          top: 20, left: 20,
                          child: Transform.rotate(angle: -pi/4, child: const Icon(Icons.favorite, color: Color(0xFFE65C00), size: 16)),
                        ),
                        Positioned(
                          top: 20, right: 20,
                          child: Transform.rotate(angle: pi/4, child: const Icon(Icons.favorite, color: Color(0xFFD32F2F), size: 16)),
                        ),
                        Positioned(
                          bottom: 20, left: 20,
                          child: Transform.rotate(angle: -3*pi/4, child: const Icon(Icons.favorite, color: Color(0xFF1976D2), size: 16)),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 0, left: 0,
                  child: _StatMetric(color: const Color(0xFFE65C00), label: 'Weight', value: '${detail.babyWeightG?.toStringAsFixed(0) ?? '-'} g'),
                ),
                Positioned(
                  top: 0, right: 0,
                  child: _StatMetric(color: const Color(0xFFD32F2F), label: 'Length', value: '${detail.babyLengthCm?.toStringAsFixed(1) ?? '-'} cm'),
                ),
                Positioned(
                  bottom: 0, left: 0,
                  child: _StatMetric(color: const Color(0xFF1976D2), label: 'Size', value: detail.fruitSizeName ?? '-'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF2E6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.child_care, color: Color(0xFFE65C00), size: 18),
                const SizedBox(width: 8),
                Text(
                  'Baby is growing healthy!',
                  style: AppTextStyles.sf(
                    color: const Color(0xFFCC5200),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _StatMetric extends StatelessWidget {
  final Color color;
  final String label;
  final String value;
  const _StatMetric({required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 3, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 4),
            Text(label, style: AppTextStyles.sf(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.sf(color: BloomColors.textDark, fontSize: 18, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _DevCard extends StatelessWidget {
  final String text;
  final int index;
  const _DevCard({required this.text, required this.index});

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFFFFB3B3), // Reddish
      const Color(0xFFFFCCB3), // Orangeish
      const Color(0xFFB3D9FF), // Bluish
      const Color(0xFFB3FFCC), // Greenish
      const Color(0xFFE6B3FF), // Purplish
    ];
    final color = colors[index % colors.length];
    
    final icons = [Icons.favorite, Icons.water_drop, Icons.air, Icons.local_florist, Icons.star];
    final icon = icons[index % icons.length];

    // Make the icon color a bit darker/richer than the background
    final hsl = HSLColor.fromColor(color);
    final iconColor = hsl.withLightness((hsl.lightness - 0.2).clamp(0.0, 1.0)).withSaturation((hsl.saturation + 0.2).clamp(0.0, 1.0)).toColor();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.02)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.3),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 40,
                    spreadRadius: 10,
                  )
                ]
              ),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Update',
                        style: AppTextStyles.sf(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        text,
                        style: AppTextStyles.sf(
                          fontSize: 13,
                          color: BloomColors.textMuted,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
