import 'package:flutter/material.dart';

class RewardDialog extends StatelessWidget {
  final String title;
  final String? subtitle1Key;
  final String? subtitle1Value;
  final String? subtitle2Key;
  final String? subtitle2Value;
  final String buttonText;
  final VoidCallback onButtonPressed;
  final Widget? icon;
  final IconData? buttonIcon;
  final List<Color>? gradientColors;

  const RewardDialog({
    Key? key,
    required this.title,
    this.subtitle1Key,
    this.subtitle1Value,
    this.subtitle2Key,
    this.subtitle2Value,
    required this.buttonText,
    required this.onButtonPressed,
    this.icon,
    this.buttonIcon,
    this.gradientColors,
  }) : super(key: key);

  static void show(
    BuildContext context, {
    required String title,
    String? subtitle1Key,
    String? subtitle1Value,
    String? subtitle2Key,
    String? subtitle2Value,
    required String buttonText,
    required VoidCallback onButtonPressed,
    Widget? icon,
    IconData? buttonIcon,
    List<Color>? gradientColors,
  }) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: RewardDialog(
          title: title,
          subtitle1Key: subtitle1Key,
          subtitle1Value: subtitle1Value,
          subtitle2Key: subtitle2Key,
          subtitle2Value: subtitle2Value,
          buttonText: buttonText,
          onButtonPressed: onButtonPressed,
          icon: icon,
          buttonIcon: buttonIcon,
          gradientColors: gradientColors,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors ?? const [
      Color(0xFFFF8C00), // Dark orange
      Color(0xFFFFB74D), // Light orange
    ];
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.first.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          // Icon
          Center(
            child: icon ?? const Icon(
              Icons.auto_awesome, // Closest material icon to the sparkle star
              color: Color(0xFFFFE082),
              size: 80,
            ),
          ),
          const SizedBox(height: 24),
          // Title (Reward amount)
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 48),
          // Subtitles
          if (subtitle1Key != null && subtitle1Value != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  subtitle1Key!,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle1Value!,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          if (subtitle1Key != null) const SizedBox(height: 12),
          if (subtitle2Key != null && subtitle2Value != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  subtitle2Key!,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle2Value!,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 32),
          // Button
          GestureDetector(
            onTap: () {
              Navigator.of(context).pop();
              onButtonPressed();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2), // Glassmorphism effect
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      if (buttonIcon != null) ...[
                        Icon(buttonIcon, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        buttonText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.chevron_right,
                      color: colors.first,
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
