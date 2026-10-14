import 'package:flutter/material.dart';

import '../components/shared_components.dart';
import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';
import '../../../../theme/bloom_theme.dart';

class SymptomsSection extends StatelessWidget {
  final List<String> items;

  const SymptomsSection({super.key, required this.items});

  String _getSymptomAssetPath(String text) {
    final t = text.toLowerCase();
    String filename = 'nausea.png'; // default fallback

    if (t.contains('itchy')) filename = 'itchy-skin.png';
    else if (t.contains('acne') || t.contains('skin')) filename = 'acne.png';
    else if (t.contains('appetite')) filename = 'appetite.png';
    else if (t.contains('back')) filename = 'backpain.png';
    else if (t.contains('gum')) filename = 'bleeding-gums.png';
    else if (t.contains('bloat')) filename = 'bloating.png';
    else if (t.contains('braxton') || t.contains('hicks') || t.contains('contraction')) filename = 'braxton-hicks.png';
    else if (t.contains('breast') || t.contains('tender')) filename = 'breasttenderness.png';
    else if (t.contains('colostrum')) filename = 'colostrum-leakage.png';
    else if (t.contains('constipat')) filename = 'constipation.png';
    else if (t.contains('leg cramp')) filename = 'leg-cramps.png';
    else if (t.contains('cramp')) filename = 'cramps.png';
    else if (t.contains('discharge') || t.contains('leukorrhea')) filename = 'discharge.png';
    else if (t.contains('dizzy') || t.contains('dizziness')) filename = 'dizziness.png';
    else if (t.contains('faint')) filename = 'fainting.png';
    else if (t.contains('fatigue') || t.contains('tired') || t.contains('sleep')) filename = 'fatigue.png';
    else if (t.contains('movement')) filename = 'first-fetal-movement.png';
    else if (t.contains('craving')) filename = 'food cravings.png';
    else if (t.contains('aversion')) filename = 'food-aversion.png';
    else if (t.contains('headache')) filename = 'headache.png';
    else if (t.contains('heartburn')) filename = 'heartburn.png';
    else if (t.contains('hemorrhoid')) filename = 'hemorrhoids.png';
    else if (t.contains('flash')) filename = 'hot-flashes.png';
    else if (t.contains('libido')) filename = 'increased-libido.png';
    else if (t.contains('saliva')) filename = 'increased-saliva.png';
    else if (t.contains('insomnia')) filename = 'insomania.png';
    else if (t.contains('ligament')) filename = 'round-ligament-pain.png';
    else if (t.contains('lightning')) filename = 'lightning-crotch.png';
    else if (t.contains('metallic') || t.contains('taste')) filename = 'metallic-taste.png';
    else if (t.contains('mood')) filename = 'mood-swings.png';
    else if (t.contains('nausea')) filename = 'nausea.png';
    else if (t.contains('nesting')) filename = 'nesting instinct.png';
    else if (t.contains('nosebleed') || t.contains('nose bleeding') || t.contains('nose bleed')) filename = 'nose-bleeding.png';
    else if (t.contains('ovulation')) filename = 'ovulation-pain.png';
    else if (t.contains('cervical') || t.contains('mucus')) filename = 'cervic-mucus.png';
    else if (t.contains('pelvic')) filename = 'pelvic-pressure.png';
    else if (t.contains('breath')) filename = 'shortness-of-breath.png';
    else if (t.contains('smell')) filename = 'smell.png';
    else if (t.contains('spotting')) filename = 'spotting.png';
    else if (t.contains('stretch')) filename = 'stretch-marks.png';
    else if (t.contains('stuffy') || t.contains('congestion')) filename = 'stuffy-nose.png';
    else if (t.contains('swell')) filename = 'swelling.png';
    else if (t.contains('urination') || t.contains('urine')) filename = 'frequent-urination.png';
    else if (t.contains('dream')) filename = 'vivid-dreams.png';
    else if (t.contains('shoulder')) filename = 'shoulder-pain.png';
    else if (t.contains('vomit')) filename = 'vomiting.png';

    return 'assets/images/pregnancy/symptoms/$filename';
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return SectionCard(
      title: 'Common Symptoms',
      color: const Color(0xFFFF9950), // Header color
      emoji: '✨',
      pattern: PatternType.dots,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(
            "What you might be feeling this week",
            style: AppTextStyles.sf(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.8, // Adjust ratio to fit image + text nicely
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFF2E8E4)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Placeholder for the symptom PNG/SVG
                    // If the image doesn't exist yet, this gracefully falls back
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return Image.asset(
                              _getSymptomAssetPath(item),
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                // Fallback icon when the PNG/SVG is missing
                                return Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFF0E6),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Icon(
                                      Icons.healing_rounded,
                                      color: const Color(0xFFFF9950),
                                      size: 32,
                                    ),
                                  ),
                                );
                              },
                            );
                          }
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
                      child: Text(
                        item,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.sf(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

