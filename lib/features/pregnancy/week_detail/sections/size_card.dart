import 'package:flutter/material.dart';

import '../../../../models/pregnancy_week_detail.dart';
import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';


class SizeCard extends StatelessWidget {
  final int week;
  final PregnancyWeekDetail detail;
  final Color trimesterColor;
  final Color trimesterLight;
  const SizeCard({
    Key? key,
    required this.week,
    required this.detail,
    required this.trimesterColor,
    required this.trimesterLight,
  }) : super(key: key);

  String _getFruitAsset(String? fruitName) {
    if (fruitName == null) return 'assets/images/pregnancy/fruits/poppy-seed.png';
    String filename;
    final name = fruitName.toLowerCase();
    
    if (name.contains('poppy')) filename = 'poppy-seed.png';
    else if (name.contains('sesame')) filename = 'sesame.png';
    else if (name.contains('lentil')) filename = 'lentils.png';
    else if (name.contains('blueberry')) filename = 'blueberry.png';
    else if (name.contains('raspberry')) filename = 'raspberry.png';
    else if (name.contains('grapefruit')) filename = 'grapefruit.png'; // order matters
    else if (name.contains('grape')) filename = 'grapes.png';
    else if (name.contains('kumquat')) filename = 'grapes.png'; // fallback
    else if (name.contains('fig')) filename = 'fig.png';
    else if (name.contains('lime')) filename = 'lime.png';
    else if (name.contains('lemon')) filename = 'lemon.png';
    else if (name.contains('peach')) filename = 'peach.png';
    else if (name.contains('apple')) filename = 'apple.png';
    else if (name.contains('avocado')) filename = 'avocado.png';
    else if (name.contains('pear')) filename = 'pear.png';
    else if (name.contains('bell pepper') || name.contains('bell')) filename = 'bell-pepper.png';
    else if (name.contains('mango')) filename = 'mango.png';
    else if (name.contains('banana')) filename = 'banana.png';
    else if (name.contains('carrot')) filename = 'carrot.png';
    else if (name.contains('papaya')) filename = 'papaya.png';
    else if (name.contains('corn')) filename = 'corn.png';
    else if (name.contains('rutabaga')) filename = 'Rutabaga.png';
    else if (name.contains('scallion')) filename = 'Scallion.png';
    else if (name.contains('cauliflower')) filename = 'Cauliflower.png';
    else if (name.contains('eggplant')) filename = 'Eggplant.png';
    else if (name.contains('acorn squash') || name.contains('acorn')) filename = 'Acorn squash.png';
    else if (name.contains('cabbage')) filename = 'Cabbage.png';
    else if (name.contains('coconut')) filename = 'coconut.png';
    else if (name.contains('squash') || name.contains('jicama')) filename = 'Squash.png';
    else if (name.contains('pineapple')) filename = 'pineapple.png';
    else if (name.contains('cantaloupe')) filename = 'Cantaloupe.png';
    else if (name.contains('honeydew')) filename = 'Honeydew melon.png';
    else if (name.contains('romaine')) filename = 'Head of romaine.png';
    else if (name.contains('winter melon')) filename = 'winter-melon.png';
    else if (name.contains('leek')) filename = 'Leek.png';
    else if (name.contains('mini watermelon') || name.contains('watermelon')) filename = 'mini-watermelon.png';
    else if (name.contains('pumpkin')) filename = 'Small pumpkin.png';
    else filename = 'poppy-seed.png';

    return 'assets/images/pregnancy/fruits/$filename';
  }

  @override
  Widget build(BuildContext context) {
    final hasSize = detail.babyLengthCm != null || detail.babyWeightG != null;
    if (detail.fruitSizeName == null && !hasSize)
      return const SizedBox.shrink();
    final progress = (week / 40).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [trimesterColor.withValues(alpha: 0.08), Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: trimesterColor.withValues(alpha: 0.14),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              SizedBox(
                width: 78,
                height: 78,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(78, 78),
                      painter: GrowthRingPainter(progress, trimesterColor),
                    ),
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        color: trimesterLight,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Image.asset(
                            _getFruitAsset(detail.fruitSizeName),
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your baby this week',
                      style: AppTextStyles.sf(
                        fontSize: 13,
                        color: BloomColors.textMuted,
                      ),
                    ),
                    if (detail.fruitSizeName != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Size of a ${detail.fruitSizeName}',
                        style: AppTextStyles.sf(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: trimesterLight,
                        valueColor: AlwaysStoppedAnimation(trimesterColor),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Week $week of 40 · ${((1 - progress) * 40).round()} weeks to go',
                      style: AppTextStyles.sf(
                        fontSize: 12,
                        color: BloomColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (detail.babyLengthCm != null || detail.babyWeightG != null) ...[
          const SizedBox(height: 24),
          if (detail.babyWeightG != null)
            MetricCard(
              icon: Icons.scale_rounded,
              color: const Color(0xFFFF8577),
              title: detail.babyWeightG! < 1000 
                  ? '${detail.babyWeightG!.toStringAsFixed(0)} g' 
                  : '${(detail.babyWeightG! / 1000).toStringAsFixed(2)} kg',
              subtitle: 'Stable weight',
              topTrailingText: '9:49 AM',
              trailingChart: const MockLineChart(color: Color(0xFFFF8577)),
            ),
          if (detail.babyLengthCm != null)
            MetricCard(
              icon: Icons.straighten_rounded,
              color: const Color(0xFFB07FD4),
              title: '${detail.babyLengthCm!.toStringAsFixed(1)} cm',
              subtitle: 'Steady growth',
              topTrailingText: '12:08 PM',
              trailingChart: const MockProgressTrack(color: Color(0xFFB07FD4)),
            ),
        ],
      ],
    );
  }
}
