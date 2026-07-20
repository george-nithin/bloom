import 'package:flutter/material.dart';

import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';


class OverviewCard extends StatelessWidget {
  final String text;
  const OverviewCard({Key? key, required this.text}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFFF7E98);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      height: 210,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFDDF6E8),
                    const Color(0xFFFFE9D6),
                    const Color(0xFFFFE1EA),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(painter: SoftBlobsPainter(color)),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('🌟', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 8),
                    Text(
                      'This week at a glance',
                      style: AppTextStyles.sf(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: BloomColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Text(
                    text,
                    style: AppTextStyles.sf(
                      fontSize: 14.5,
                      color: BloomColors.textDark,
                      height: 1.6,
                    ),
                    overflow: TextOverflow.fade,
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
