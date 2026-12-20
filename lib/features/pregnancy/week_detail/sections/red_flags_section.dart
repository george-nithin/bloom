import 'package:flutter/material.dart';

import '../../../../theme/bloom_theme.dart';

import '../theme/week_detail_theme.dart';
import '../painters/week_detail_painters.dart';
import '../components/shared_components.dart';


class RedFlagsSection extends StatelessWidget {
  final List<String> items;
  const RedFlagsSection({Key? key, required this.items}) : super(key: key);

  String _getRedFlagAssetPath(String text) {
    final t = text.toLowerCase();
    String? filename;

    if (t.contains('bleed') || t.contains('blood') || t.contains('spotting') || t.contains('hemorrhage')) {
      filename = 'spotting.webp';
    } else if (t.contains('fever') || t.contains('temperatur')) {
      filename = 'hot-flashes.webp';
    } else if (t.contains('cramp') || t.contains('contract') || t.contains('painful')) {
      filename = 'cramps.webp';
    } else if (t.contains('shoulder')) {
      filename = 'shoulder-pain.webp';
    } else if (t.contains('pain') || t.contains('ach')) {
      filename = 'pelvic-pressure.webp';
    } else if (t.contains('vision') || t.contains('blur') || t.contains('spot')) {
      filename = 'dizziness.webp';
    } else if (t.contains('movement') || t.contains('kick') || t.contains('baby')) {
      filename = 'first-fetal-movement.webp';
    } else if (t.contains('swell') || t.contains('puff') || t.contains('edema')) {
      filename = 'swelling.webp';
    } else if (t.contains('fluid') || t.contains('water') || t.contains('leak') || t.contains('gush')) {
      filename = 'discharge.webp';
    } else if (t.contains('headache')) {
      filename = 'headache.webp';
    } else if (t.contains('faint') || t.contains('dizzi') || t.contains('collapse')) {
      filename = 'fainting.webp';
    } else if (t.contains('vomit') || t.contains('nausea') || t.contains('sick')) {
      filename = 'vomiting.webp';
    } else if (t.contains('breath')) {
      filename = 'shortness-of-breath.webp';
    }

    if (filename == null) {
      return 'assets/images/pregnancy/symptoms.webp';
    }
    return 'assets/images/pregnancy/symptoms/$filename';
  }

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFE85D75);
    return SectionCard(
      title: 'Red Flags — When to Call Your Doctor',
      color: color,
      pattern: PatternType.zigzag,
      headerOverride: const PulsingIcon(
        icon: Icons.warning_rounded,
        color: color,
      ),
      child: Column(
        children: items
            .map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withValues(alpha: 0.15)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        _getRedFlagAssetPath(item),
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(Icons.warning_rounded, color: color, size: 24);
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        item,
                        style: AppTextStyles.sf(
                          fontSize: 15,
                          color: BloomColors.textDark,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
