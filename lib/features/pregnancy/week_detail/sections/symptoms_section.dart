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
      color: BloomColors.primary,
      icon: Icons.healing_rounded,
      pattern: PatternType.dots,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What you might notice this week',
            style: AppTextStyles.sf(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: BloomColors.textMuted,
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 10,
              crossAxisSpacing: 8,
              childAspectRatio: 0.72,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index]
                  .replaceFirst(RegExp(r'^[\s•◦▪▫‣⁃\-\*–—●]+'), '')
                  .trim();
              return Container(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDF8FA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF2E4E9)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Image.asset(
                          _getSymptomAssetPath(item),
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFEFF4),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.healing_rounded,
                                  color: BloomColors.primary,
                                  size: 20,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.sf(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: BloomColors.textDark,
                        height: 1.2,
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

