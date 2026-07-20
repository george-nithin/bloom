import 'package:flutter/material.dart';
import '../theme/bloom_theme.dart';

/// A custom Text widget for the Bloom app that standardizes typography.
/// Uses the system font (San Francisco on iOS) by default.
class BloomText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final Color? color;

  const BloomText(
    this.text, {
    Key? key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.color,
  }) : super(key: key);

  /// Standard body text
  factory BloomText.body(String text, {Color? color, TextAlign? textAlign}) {
    return BloomText(
      text,
      color: color ?? BloomColors.textDark,
      textAlign: textAlign,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.normal),
    );
  }

  /// Large header text (e.g., titles)
  factory BloomText.h1(String text, {Color? color, TextAlign? textAlign}) {
    return BloomText(
      text,
      color: color ?? BloomColors.textDark,
      textAlign: textAlign,
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
    );
  }

  /// Medium header text (e.g., subtitles)
  factory BloomText.h2(String text, {Color? color, TextAlign? textAlign}) {
    return BloomText(
      text,
      color: color ?? BloomColors.textDark,
      textAlign: textAlign,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    );
  }

  /// Small muted text for captions and secondary information
  factory BloomText.muted(String text, {TextAlign? textAlign}) {
    return BloomText(
      text,
      color: BloomColors.textMuted,
      textAlign: textAlign,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: style?.copyWith(color: color) ?? TextStyle(color: color),
    );
  }
}

/// A custom TextField widget for the Bloom app that standardizes inputs.
class BloomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final void Function(String)? onChanged;

  const BloomTextField({
    Key? key,
    this.controller,
    this.hintText,
    this.labelText,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 16, color: BloomColors.textDark),
      decoration: InputDecoration(
        hintText: hintText,
        labelText: labelText,
        hintStyle: TextStyle(color: BloomColors.textMuted.withOpacity(0.7)),
        labelStyle: const TextStyle(color: BloomColors.textMuted),
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: BloomColors.primary, width: 2),
        ),
      ),
    );
  }
}
