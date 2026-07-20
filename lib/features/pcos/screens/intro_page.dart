// lib/features/pcos/screens/intro_page.dart

import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';
import 'disclaimer_page.dart';

class PcosIntroPage extends StatelessWidget {
  const PcosIntroPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1A2E) : BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close_rounded,
              color: isDark ? Colors.white : BloomColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),
              // Icon/Illustration placeholder
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2A2A3E) : Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: BloomColors.primary.withOpacity(0.15),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '✿',
                    style: TextStyle(
                      fontSize: 70,
                      color: BloomColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              Text(
                'PCOS Self Assessment',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : BloomColors.textDark,
                ),
              ),
              const SizedBox(height: 16),
              
              Text(
                'Understand whether your symptoms may be associated with Polycystic Ovary Syndrome (PCOS).',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: isDark ? Colors.white70 : BloomColors.textMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 40),

              // Features list
              _FeatureRow(icon: '⏱️', text: 'Takes around 3–5 minutes', isDark: isDark),
              const SizedBox(height: 16),
              _FeatureRow(icon: '🩺', text: 'Based on established medical guidelines', isDark: isDark),
              const SizedBox(height: 16),
              _FeatureRow(icon: '🔒', text: 'Completely private', isDark: isDark),
              const SizedBox(height: 16),
              _FeatureRow(icon: '💾', text: 'Save progress anytime', isDark: isDark),
              
              const Spacer(),
              
              BloomDarkButton(
                label: 'Start Assessment',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PcosDisclaimerPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final String icon;
  final String text;
  final bool isDark;

  const _FeatureRow({
    required this.icon,
    required this.text,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Text(
          text,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : BloomColors.textDark,
          ),
        ),
      ],
    );
  }
}
