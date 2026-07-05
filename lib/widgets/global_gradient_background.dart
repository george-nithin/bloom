import 'package:flutter/material.dart';
import '../theme/bloom_theme.dart';

class GlobalGradientBackground extends StatelessWidget {
  final Widget child;

  const GlobalGradientBackground({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: BloomColors.softScreenGradient,
      ),
      child: child,
    );
  }
}
