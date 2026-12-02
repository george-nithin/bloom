import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Modern Glassmorphic Dialog Box matching Bloom design system and reference specs.
class BloomDialog extends StatelessWidget {
  final String title;
  final String? description;
  final IconData? icon;
  final Color? iconColor;
  final Color? iconBgColor;
  final Widget? content;
  final String? primaryButtonLabel;
  final VoidCallback? onPrimaryPressed;
  final String? secondaryButtonLabel;
  final VoidCallback? onSecondaryPressed;

  const BloomDialog({
    Key? key,
    required this.title,
    this.description,
    this.icon,
    this.iconColor,
    this.iconBgColor,
    this.content,
    this.primaryButtonLabel,
    this.onPrimaryPressed,
    this.secondaryButtonLabel,
    this.onSecondaryPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeIconColor = iconColor ?? const Color(0xFFFF7E98);
    final themeIconBgColor = iconBgColor ?? const Color(0xFFFFF0F3);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      elevation: 0,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.8),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Top Ambient Aura Glow Gradient
                Positioned(
                  top: -40,
                  left: -40,
                  right: -40,
                  height: 140,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFFFFB3C6).withValues(alpha: 0.35),
                          const Color(0xFFE8B8FF).withValues(alpha: 0.25),
                          Colors.transparent,
                        ],
                        radius: 1.2,
                      ),
                    ),
                  ),
                ),

                // Dialog Main Content
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Top Circular Badge Icon
                      if (icon != null) ...[
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: themeIconColor.withValues(alpha: 0.20),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: themeIconBgColor,
                              ),
                              child: Icon(
                                icon,
                                size: 26,
                                color: themeIconColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Title
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.roboto(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF191822),
                          height: 1.25,
                        ),
                      ),

                      // Description / Subtitle
                      if (description != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          description!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.roboto(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF6E6778),
                            height: 1.45,
                          ),
                        ),
                      ],

                      // Custom Child Slot (Inputs, Pickers, Checkboxes, etc.)
                      if (content != null) ...[
                        const SizedBox(height: 16),
                        Flexible(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: content!,
                          ),
                        ),
                      ],

                      const SizedBox(height: 24),

                      // Action Buttons
                      _buildActionButtons(context),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final hasPrimary = primaryButtonLabel != null && onPrimaryPressed != null;
    final hasSecondary = secondaryButtonLabel != null && onSecondaryPressed != null;

    if (!hasPrimary && !hasSecondary) return const SizedBox.shrink();

    if (hasPrimary && hasSecondary) {
      return Row(
        children: [
          // Secondary Button
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: onSecondaryPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF5EEFF),
                  foregroundColor: const Color(0xFF6E6778),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: Text(
                  secondaryButtonLabel!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Primary Gradient Button
          Expanded(
            child: SizedBox(
              height: 48,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF7E98), Color(0xFFC752A5)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFC752A5).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: onPrimaryPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    primaryButtonLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Single Button Case
    final btnLabel = primaryButtonLabel ?? secondaryButtonLabel!;
    final btnPressed = onPrimaryPressed ?? onSecondaryPressed!;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF7E98), Color(0xFFC752A5)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFC752A5).withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: btnPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          child: Text(
            btnLabel,
            style: GoogleFonts.roboto(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

/// Convenience function to show the custom Bloom Glassmorphic Dialog cleanly.
Future<T?> showBloomDialog<T>({
  required BuildContext context,
  required String title,
  String? description,
  IconData? icon,
  Color? iconColor,
  Color? iconBgColor,
  Widget? content,
  String? primaryButtonLabel,
  VoidCallback? onPrimaryPressed,
  String? secondaryButtonLabel,
  VoidCallback? onSecondaryPressed,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) {
      return BloomDialog(
        title: title,
        description: description,
        icon: icon,
        iconColor: iconColor,
        iconBgColor: iconBgColor,
        content: content,
        primaryButtonLabel: primaryButtonLabel,
        onPrimaryPressed: onPrimaryPressed,
        secondaryButtonLabel: secondaryButtonLabel,
        onSecondaryPressed: onSecondaryPressed,
      );
    },
  );
}
