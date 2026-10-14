import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';

class LifestyleSection extends StatelessWidget {
  final String text;
  final Color color;
  final int week;

  const LifestyleSection({
    Key? key,
    required this.text,
    required this.color,
    required this.week,
  }) : super(key: key);

  List<String> _splitSentences(String t) {
    if (t.trim().isEmpty) return [];
    return t.split(RegExp(r'(?<=[.!?])\s+(?=[A-Z])')).where((s) => s.isNotEmpty).toList();
  }

  IconData _getFallbackIcon(String text) {
    final t = text.toLowerCase();
    if (t.contains('sleep') || t.contains('rest') || t.contains('nap')) return Icons.bed_rounded;
    if (t.contains('water') || t.contains('hydrate')) return Icons.water_drop_rounded;
    if (t.contains('eat') || t.contains('diet') || t.contains('food') || t.contains('meal')) return Icons.restaurant_rounded;
    if (t.contains('exercise') || t.contains('walk') || t.contains('yoga') || t.contains('active')) return Icons.fitness_center_rounded;
    if (t.contains('stress') || t.contains('relax') || t.contains('breathe') || t.contains('calm')) return Icons.self_improvement_rounded;
    if (t.contains('vitamin') || t.contains('supplement') || t.contains('pill')) return Icons.medication_rounded;
    if (t.contains('doctor') || t.contains('checkup') || t.contains('appointment')) return Icons.medical_services_rounded;
    return Icons.spa_rounded;
  }

  String? _getSvgPath(String text) {
    final t = text.toLowerCase();
    if (t.contains('work') || t.contains('desk') || t.contains('office')) return 'work.svg';
    if (t.contains('pet') || t.contains('dog') || t.contains('cat')) return 'pets.svg';
    if (t.contains('drink') || t.contains('alcohol') || t.contains('beverage')) return 'drinking.svg';
    if (t.contains('drive') || t.contains('driving') || t.contains('car')) return 'driving.svg';
    if (t.contains('hair') || t.contains('dye')) return 'hair-dye.svg';
    if (t.contains('skin') || t.contains('care')) return 'skin-care.svg';
    if (t.contains('moisturiz') || t.contains('lotion')) return 'moisturizer.svg';
    if (t.contains('plane') || t.contains('fly') || t.contains('flight')) return 'plane.svg';
    if (t.contains('travel') || t.contains('trip')) return 'travel.svg';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final points = _splitSentences(text);
    if (points.isEmpty) return const SizedBox.shrink();
    
    // Determine gradient based on trimester
    List<Color> gradientColors;
    if (week <= 13) {
      gradientColors = [const Color(0xFFFF8577), const Color(0xFFFF9950)]; // Trimester 1
    } else if (week <= 27) {
      gradientColors = [const Color(0xFF5BA4CF), const Color(0xFFB07FD4)]; // Trimester 2
    } else {
      gradientColors = [const Color(0xFF6BCB9B), const Color(0xFF6BBFB5)]; // Trimester 3
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            children: [
              Text(
                'Lifestyle',
                style: AppTextStyles.sf(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2D3748),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 8),
              const Text('🌿', style: TextStyle(fontSize: 20)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: points.length,
            itemBuilder: (context, index) {
              final p = points[index];
              final svgPath = _getSvgPath(p);
              final fallbackIcon = _getFallbackIcon(p);

              return Container(
                width: 240,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: gradientColors[0].withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    // Background Watermark Icon
                    Positioned(
                      right: -20,
                      bottom: -20,
                      child: Opacity(
                        opacity: 0.15,
                        child: svgPath != null
                            ? SvgPicture.asset(
                                'assets/images/pregnancy/wellness/$svgPath',
                                width: 140,
                                height: 140,
                                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                              )
                            : Icon(
                                fallbackIcon,
                                size: 140,
                                color: Colors.white,
                              ),
                      ),
                    ),
                    // Content
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: svgPath != null
                                ? SvgPicture.asset(
                                    'assets/images/pregnancy/wellness/$svgPath',
                                    width: 28,
                                    height: 28,
                                    colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                                  )
                                : Icon(
                                    fallbackIcon,
                                    size: 28,
                                    color: Colors.white,
                                  ),
                          ),
                          const Spacer(),
                          Text(
                            p,
                            style: AppTextStyles.sf(
                              fontSize: 15,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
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
