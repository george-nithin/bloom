import 'package:flutter/material.dart';

import '../../../../theme/bloom_theme.dart';
import '../theme/week_detail_theme.dart';
import '../components/shared_components.dart';

class SpecialConditionsSection extends StatelessWidget {
  final String text;

  const SpecialConditionsSection({Key? key, required this.text}) : super(key: key);

  List<Map<String, String>> _parseConditions(String text) {
    final knownTitles = [
      'PCOS',
      'Thyroid Disorders',
      'Diabetes',
      'Hypertension',
      'Twin Pregnancy',
      'Previous C-section',
      'Previous Miscarriage',
      'IVF Pregnancy'
    ];

    List<Map<String, dynamic>> found = [];
    for (final title in knownTitles) {
      final index = text.indexOf(title);
      if (index != -1) {
        found.add({'title': title, 'index': index});
      }
    }

    // Sort by index to get them in order
    found.sort((a, b) => (a['index'] as int).compareTo(b['index'] as int));

    List<Map<String, String>> parsed = [];
    for (int i = 0; i < found.length; i++) {
      final title = found[i]['title'] as String;
      final startIndex = (found[i]['index'] as int) + title.length;
      final endIndex = i < found.length - 1 ? found[i + 1]['index'] as int : text.length;
      
      final description = text.substring(startIndex, endIndex).trim();
      parsed.add({
        'title': title,
        'description': description,
      });
    }

    return parsed;
  }

  String _getAssetPath(String title) {
    final t = title.toLowerCase();
    if (t.contains('c-section')) return 'assets/images/pregnancy/special-conditions/c-section.png';
    if (t.contains('diabetes')) return 'assets/images/pregnancy/special-conditions/diabetes.png';
    if (t.contains('hypertension')) return 'assets/images/pregnancy/special-conditions/hypertension.png';
    if (t.contains('ivf')) return 'assets/images/pregnancy/special-conditions/ivf.png';
    if (t.contains('miscarriage')) return 'assets/images/pregnancy/special-conditions/miscarriage.png';
    if (t.contains('pcos')) return 'assets/images/pregnancy/special-conditions/pcos.png';
    if (t.contains('thyroid')) return 'assets/images/pregnancy/special-conditions/thyroid.png';
    if (t.contains('twin')) return 'assets/images/pregnancy/special-conditions/twins.png';
    
    // Fallbacks
    return 'assets/images/pregnancy/special-conditions/pregnancy-baby.png';
  }

  @override
  Widget build(BuildContext context) {
    final conditions = _parseConditions(text);
    if (conditions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Text(
            'Special Conditions ⚠️',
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
          height: 280,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: conditions.length,
            itemBuilder: (context, index) {
              final cond = conditions[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _ConditionCard(
                  title: cond['title']!,
                  description: cond['description']!,
                  assetPath: _getAssetPath(cond['title']!),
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

class _ConditionCard extends StatelessWidget {
  final String title;
  final String description;
  final String assetPath;

  const _ConditionCard({
    required this.title,
    required this.description,
    required this.assetPath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF2E8E4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top illustration area with a soft background
          Container(
            height: 110,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF7F2), // Soft peachy background
            ),
            padding: const EdgeInsets.all(16),
            child: Image.asset(
              assetPath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Center(child: Icon(Icons.medical_services_rounded, size: 48, color: Color(0xFFFF9950)));
              },
            ),
          ),
          
          // Content area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.sf(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2D3748),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Text(
                      description,
                      style: AppTextStyles.sf(
                        fontSize: 14,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF718096),
                      ),
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
