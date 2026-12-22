import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/story_background_config.dart';
import '../models/story_palette.dart';

/// Native Flutter background rendering engine for Daily Stories v2.
///
/// Generates all 12 editorial background styles locally using Flutter widgets
/// and [CustomPainter]—requiring zero network requests and keeping the lower
/// content zone visually clean for high-contrast text legibility.
class StoryBackgroundEngine {
  StoryBackgroundEngine._();

  static Widget buildBackground({
    required StoryPalette palette,
    required StoryBackgroundStyle style,
    StoryBackgroundConfig config = const StoryBackgroundConfig(),
    bool isThumbnail = false,
  }) {
    return RepaintBoundary(
      child: StoryBackground(
        palette: palette,
        style: style,
        config: config,
        isThumbnail: isThumbnail,
      ),
    );
  }
}

/// Reusable Layer 1 widget that renders a native story background.
class StoryBackground extends StatelessWidget {
  final StoryPalette palette;
  final StoryBackgroundStyle style;
  final StoryBackgroundConfig config;
  final bool isThumbnail;

  const StoryBackground({
    super.key,
    required this.palette,
    required this.style,
    this.config = const StoryBackgroundConfig(),
    this.isThumbnail = false,
  });

  @override
  Widget build(BuildContext context) {
    if (style == StoryBackgroundStyle.solid) {
      return ColoredBox(color: palette.primary, child: const SizedBox.expand());
    }

    return SizedBox.expand(
      child: CustomPaint(
        isComplex: true,
        willChange: false,
        painter: _StoryBackgroundPainter(
          palette: palette,
          style: style,
          config: config,
          isThumbnail: isThumbnail,
        ),
      ),
    );
  }
}

class _StoryBackgroundPainter extends CustomPainter {
  final StoryPalette palette;
  final StoryBackgroundStyle style;
  final StoryBackgroundConfig config;
  final bool isThumbnail;

  const _StoryBackgroundPainter({
    required this.palette,
    required this.style,
    required this.config,
    required this.isThumbnail,
  });

  static const double _darkInkLuminance = 0.006; // approx #141218

  /// Matches StoryPaletteEngine's contrast polarity so light palettes keep
  /// luminous backgrounds behind dark ink instead of blending into near-black
  /// `palette.dark` (e.g. `#321E3B` on Bloom Daily Stories v2 palettes).
  bool get _isLightBackground {
    final lum = palette.primary.computeLuminance();
    final whiteRatio = 1.05 / (lum + 0.05);
    final darkRatio = (lum + 0.05) / (_darkInkLuminance + 0.05);
    return darkRatio >= whiteRatio;
  }

  /// Tonal end colour paired with `palette.primary` for base gradients and
  /// lower readability calm-down overlays.
  Color get _tonalEndColor => _isLightBackground
      ? Color.lerp(palette.primary, palette.light, 0.28)!
      : palette.dark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    if (config.flipHorizontal) {
      canvas.save();
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final rect = Offset.zero & size;
    final alphaScale = (config.intensity * (isThumbnail ? 0.92 : 1.0)).clamp(
      0.3,
      1.2,
    );

    switch (style) {
      case StoryBackgroundStyle.solid:
        canvas.drawRect(rect, Paint()..color = palette.primary);
        break;
      case StoryBackgroundStyle.linearGradient:
        _paintLinearGradient(canvas, rect);
        break;
      case StoryBackgroundStyle.radialGradient:
        _paintRadialGradient(canvas, rect, size);
        break;
      case StoryBackgroundStyle.organicShapes:
        _paintOrganicShapes(canvas, rect, size, alphaScale);
        break;
      case StoryBackgroundStyle.layeredWaves:
        _paintLayeredWaves(canvas, rect, size, alphaScale);
        break;
      case StoryBackgroundStyle.geometricShapes:
        _paintGeometricShapes(canvas, rect, size, alphaScale);
        break;
      case StoryBackgroundStyle.softCurves:
        _paintSoftCurves(canvas, rect, size, alphaScale);
        break;
      case StoryBackgroundStyle.abstractCircles:
        _paintAbstractCircles(canvas, rect, size, alphaScale);
        break;
      case StoryBackgroundStyle.diagonalComposition:
        _paintDiagonalComposition(canvas, rect, size, alphaScale);
        break;
      case StoryBackgroundStyle.layeredTonal:
        _paintLayeredTonal(canvas, rect, size, alphaScale);
        break;
      case StoryBackgroundStyle.minimalAbstract:
        _paintMinimalAbstract(canvas, rect, size, alphaScale);
        break;
      case StoryBackgroundStyle.editorialColorBlock:
        _paintEditorialColorBlock(canvas, rect, size, alphaScale);
        break;
    }

    // Gentle readability calm-down in the lower content zone so text always reads crisply.
    // On light palettes (dark ink), calm into the light tonal colour so dark text never
    // sits on top of `palette.dark` (e.g. #321E3B on #321E3B).
    if (!isThumbnail) {
      final calmPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.54, 0.80, 1.0],
          colors: _isLightBackground
              ? [
                  palette.primary.withValues(alpha: 0.0),
                  palette.primary.withValues(alpha: 0.56),
                  _tonalEndColor.withValues(alpha: 0.88),
                ]
              : [
                  palette.primary.withValues(alpha: 0.0),
                  palette.primary.withValues(alpha: 0.52),
                  palette.dark.withValues(alpha: 0.78),
                ],
        ).createShader(rect);
      canvas.drawRect(rect, calmPaint);
    }

    if (config.flipHorizontal) {
      canvas.restore();
    }
  }

  void _paintBaseGradient(Canvas canvas, Rect rect) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [palette.primary, _tonalEndColor],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  void _paintLinearGradient(Canvas canvas, Rect rect) {
    final rad = config.angleDegrees * math.pi / 180.0;
    final dx = math.cos(rad);
    final dy = math.sin(rad);
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment(-dx, -dy),
        end: Alignment(dx, dy),
        stops: const [0.0, 0.55, 1.0],
        colors: [palette.secondary, palette.primary, _tonalEndColor],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  void _paintRadialGradient(Canvas canvas, Rect rect, Size size) {
    canvas.drawRect(rect, Paint()..color = _tonalEndColor);
    final glow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, -0.35),
        radius: 0.95,
        colors: [
          palette.secondary.withValues(alpha: 0.95),
          palette.primary.withValues(alpha: 0.88),
          _tonalEndColor,
        ],
        stops: const [0.0, 0.52, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, glow);

    final accentOrb = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.7, -0.65),
        radius: 0.55,
        colors: [
          palette.accent.withValues(alpha: 0.28),
          palette.accent.withValues(alpha: 0.0),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, accentOrb);
  }

  void _paintOrganicShapes(
    Canvas canvas,
    Rect rect,
    Size size,
    double alphaScale,
  ) {
    _paintBaseGradient(canvas, rect);

    final blob1 = Path()
      ..moveTo(-size.width * 0.1, size.height * 0.14)
      ..cubicTo(
        size.width * 0.25,
        -size.height * 0.06,
        size.width * 0.82,
        size.height * 0.04,
        size.width * 1.08,
        size.height * 0.28,
      )
      ..cubicTo(
        size.width * 0.86,
        size.height * 0.52,
        size.width * 0.28,
        size.height * 0.44,
        -size.width * 0.1,
        size.height * 0.36,
      )
      ..close();

    canvas.drawPath(
      blob1,
      Paint()
        ..color = palette.secondary.withValues(
          alpha: (0.42 * alphaScale).clamp(0.1, 0.65),
        ),
    );

    final blob2 = Path()
      ..moveTo(size.width * 0.45, -size.height * 0.04)
      ..cubicTo(
        size.width * 0.92,
        size.height * 0.02,
        size.width * 1.12,
        size.height * 0.34,
        size.width * 0.78,
        size.height * 0.50,
      )
      ..cubicTo(
        size.width * 0.48,
        size.height * 0.58,
        size.width * 0.22,
        size.height * 0.24,
        size.width * 0.45,
        -size.height * 0.04,
      )
      ..close();

    canvas.drawPath(
      blob2,
      Paint()
        ..color = palette.accent.withValues(
          alpha: (0.18 * alphaScale).clamp(0.06, 0.32),
        ),
    );
  }

  void _paintLayeredWaves(
    Canvas canvas,
    Rect rect,
    Size size,
    double alphaScale,
  ) {
    _paintBaseGradient(canvas, rect);

    for (var layer = 0; layer < 3; layer++) {
      final baseY = size.height * (0.20 + layer * 0.14);
      final amp = size.height * (0.06 - layer * 0.01);
      final path = Path()..moveTo(0, 0)..lineTo(0, baseY);
      path.cubicTo(
        size.width * 0.30,
        baseY - amp,
        size.width * 0.68,
        baseY + amp,
        size.width,
        baseY - amp * 0.4,
      );
      path
        ..lineTo(size.width, 0)
        ..close();

      final color = layer == 0
          ? palette.accent.withValues(alpha: (0.16 * alphaScale).clamp(0.05, 0.28))
          : palette.secondary.withValues(
              alpha: ((0.30 - layer * 0.07) * alphaScale).clamp(0.08, 0.45),
            );
      canvas.drawPath(path, Paint()..color = color);
    }
  }

  void _paintGeometricShapes(
    Canvas canvas,
    Rect rect,
    Size size,
    double alphaScale,
  ) {
    _paintBaseGradient(canvas, rect);

    // Top-right rotated rounded diamond
    canvas.save();
    canvas.translate(size.width * 0.82, size.height * 0.16);
    canvas.rotate(math.pi / 4);
    final side = size.width * 0.44;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: side, height: side),
        const Radius.circular(28),
      ),
      Paint()
        ..color = palette.secondary.withValues(
          alpha: (0.36 * alphaScale).clamp(0.1, 0.55),
        ),
    );
    canvas.restore();

    // Left geometric triangle accent
    final tri = Path()
      ..moveTo(-size.width * 0.08, size.height * 0.12)
      ..lineTo(size.width * 0.48, size.height * 0.26)
      ..lineTo(-size.width * 0.08, size.height * 0.48)
      ..close();
    canvas.drawPath(
      tri,
      Paint()
        ..color = palette.accent.withValues(
          alpha: (0.18 * alphaScale).clamp(0.06, 0.30),
        ),
    );
  }

  void _paintSoftCurves(
    Canvas canvas,
    Rect rect,
    Size size,
    double alphaScale,
  ) {
    _paintBaseGradient(canvas, rect);

    final arch = Path()
      ..moveTo(0, size.height * 0.46)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.24,
        size.width,
        size.height * 0.46,
      )
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();

    canvas.drawPath(
      arch,
      Paint()
        ..color = palette.secondary.withValues(
          alpha: (0.32 * alphaScale).clamp(0.1, 0.5),
        ),
    );

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isThumbnail ? 2.5 : 3.5
      ..color = palette.accent.withValues(
        alpha: (0.28 * alphaScale).clamp(0.1, 0.45),
      );

    final ribbon = Path()
      ..moveTo(-size.width * 0.05, size.height * 0.36)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.14,
        size.width * 1.05,
        size.height * 0.38,
      );
    canvas.drawPath(ribbon, strokePaint);
  }

  void _paintAbstractCircles(
    Canvas canvas,
    Rect rect,
    Size size,
    double alphaScale,
  ) {
    _paintBaseGradient(canvas, rect);

    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.14),
      size.width * 0.48,
      Paint()
        ..color = palette.secondary.withValues(
          alpha: (0.34 * alphaScale).clamp(0.1, 0.52),
        ),
    );

    canvas.drawCircle(
      Offset(size.width * 0.14, size.height * 0.32),
      size.width * 0.32,
      Paint()
        ..color = palette.accent.withValues(
          alpha: (0.18 * alphaScale).clamp(0.06, 0.30),
        ),
    );

    canvas.drawCircle(
      Offset(size.width * 0.52, size.height * 0.24),
      size.width * 0.24,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isThumbnail ? 2.0 : 3.0
        ..color = palette.light.withValues(
          alpha: (0.22 * alphaScale).clamp(0.08, 0.35),
        ),
    );
  }

  void _paintDiagonalComposition(
    Canvas canvas,
    Rect rect,
    Size size,
    double alphaScale,
  ) {
    canvas.drawRect(rect, Paint()..color = palette.primary);

    final band1 = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.30)
      ..lineTo(0, size.height * 0.50)
      ..close();
    canvas.drawPath(
      band1,
      Paint()
        ..color = palette.secondary.withValues(
          alpha: (0.48 * alphaScale).clamp(0.15, 0.65),
        ),
    );

    final band2 = Path()
      ..moveTo(0, size.height * 0.45)
      ..lineTo(size.width, size.height * 0.25)
      ..lineTo(size.width, size.height * 0.33)
      ..lineTo(0, size.height * 0.53)
      ..close();
    canvas.drawPath(
      band2,
      Paint()
        ..color = palette.accent.withValues(
          alpha: (0.22 * alphaScale).clamp(0.08, 0.36),
        ),
    );
  }

  void _paintLayeredTonal(
    Canvas canvas,
    Rect rect,
    Size size,
    double alphaScale,
  ) {
    canvas.drawRect(rect, Paint()..color = _tonalEndColor);

    final topLayer = Rect.fromLTWH(0, 0, size.width, size.height * 0.62);
    canvas.drawRect(topLayer, Paint()..color = palette.primary);

    final innerPill = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.08,
        size.height * 0.10,
        size.width * 0.84,
        size.height * 0.44,
      ),
      Radius.circular(isThumbnail ? 16 : 36),
    );
    canvas.drawRRect(
      innerPill,
      Paint()
        ..color = palette.secondary.withValues(
          alpha: (0.34 * alphaScale).clamp(0.12, 0.52),
        ),
    );
  }

  void _paintMinimalAbstract(
    Canvas canvas,
    Rect rect,
    Size size,
    double alphaScale,
  ) {
    _paintBaseGradient(canvas, rect);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isThumbnail ? 1.8 : 2.5
      ..color = palette.light.withValues(
        alpha: (0.20 * alphaScale).clamp(0.08, 0.32),
      );

    final center = Offset(size.width * 0.5, size.height * 0.30);
    canvas.drawCircle(center, size.width * 0.30, ringPaint);
    canvas.drawCircle(center, size.width * 0.44, ringPaint);

    canvas.drawCircle(
      Offset(size.width * 0.80, size.height * 0.14),
      size.width * 0.08,
      Paint()
        ..color = palette.accent.withValues(
          alpha: (0.35 * alphaScale).clamp(0.12, 0.5),
        ),
    );
  }

  void _paintEditorialColorBlock(
    Canvas canvas,
    Rect rect,
    Size size,
    double alphaScale,
  ) {
    canvas.drawRect(rect, Paint()..color = palette.primary);

    // Bold editorial upper colour block for the illustration stage
    final topBlock = RRect.fromRectAndCorners(
      Rect.fromLTWH(0, 0, size.width, size.height * 0.56),
      bottomLeft: Radius.circular(isThumbnail ? 18 : 42),
      bottomRight: Radius.circular(isThumbnail ? 18 : 42),
    );
    canvas.drawRRect(
      topBlock,
      Paint()
        ..color = palette.secondary.withValues(
          alpha: (0.50 * alphaScale).clamp(0.20, 0.72),
        ),
    );

    // Crisp accent tab on the upper-left edge
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.06,
          size.height * 0.08,
          size.width * 0.22,
          size.height * 0.035,
        ),
        const Radius.circular(999),
      ),
      Paint()
        ..color = palette.accent.withValues(
          alpha: (0.45 * alphaScale).clamp(0.15, 0.65),
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _StoryBackgroundPainter oldDelegate) {
    return oldDelegate.palette != palette ||
        oldDelegate.style != style ||
        oldDelegate.config != config ||
        oldDelegate.isThumbnail != isThumbnail;
  }
}
