import 'package:flutter/material.dart';
import 'package:liquid_progress_indicator_v2/liquid_progress_indicator.dart';
import 'bottle_path.dart';

class LiquidFillWidget extends StatelessWidget {
  final double percentage;
  final Widget? centerWidget;

  const LiquidFillWidget({
    Key? key,
    required this.percentage,
    this.centerWidget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bottleSize = const Size(120, 240);
    final path = BottlePathProvider.getPath(bottleSize);

    return Container(
      width: bottleSize.width,
      height: bottleSize.height,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(255, 27, 27, 200).withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: ClipPath(
        clipper: _BottleClipper(path),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
          ),
          child: LiquidCustomProgressIndicator(
            value: percentage,
            valueColor: AlwaysStoppedAnimation(
              const Color.fromARGB(255, 255, 255, 255).withOpacity(0.85),
            ),
            backgroundColor: Colors.white.withOpacity(0.15),
            direction: Axis.vertical,
            shapePath: path,
            center: centerWidget ?? const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}

class _BottleClipper extends CustomClipper<Path> {
  final Path path;
  _BottleClipper(this.path);

  @override
  Path getClip(Size size) => path;

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
