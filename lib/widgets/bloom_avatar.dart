import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/bloom_theme.dart';

enum AvatarCrownStyle {
  topCap,
  scallopPetal,
  sideSwoop,
  tuftBangs,
  diamondMask,
  cloudFluff,
  wavyCrown,
  glassesWave,
  doubleArch,
}

enum AvatarMouthStyle {
  smile,
  bigGrin,
  tongueOut,
  surprisedO,
  gentleCurve,
}

class BloomAvatarSpec {
  final String id;
  final String label;
  final Color baseColor;
  final Color crownColor;
  final Color accentColor;
  final Color cheekColor;
  final AvatarCrownStyle crownStyle;
  final AvatarMouthStyle mouthStyle;
  final bool hasLashes;
  final bool hasGlasses;
  final bool tiltedFace;

  const BloomAvatarSpec({
    required this.id,
    required this.label,
    required this.baseColor,
    required this.crownColor,
    required this.accentColor,
    required this.cheekColor,
    required this.crownStyle,
    required this.mouthStyle,
    this.hasLashes = false,
    this.hasGlasses = false,
    this.tiltedFace = false,
  });
}

/// 12 playful circular vector character avatars styled after the Bloom
/// warm rose, coral, peach, berry, blush, and soft lavender palette.
const List<BloomAvatarSpec> kBloomAvatars = [
  BloomAvatarSpec(
    id: 'bloom_rose',
    label: 'Rosie',
    baseColor: Color(0xFFFF5A9D),
    crownColor: Color(0xFFB66AD6),
    accentColor: Color(0xFFFF88BA),
    cheekColor: Color(0xFFD92677),
    crownStyle: AvatarCrownStyle.topCap,
    mouthStyle: AvatarMouthStyle.smile,
    hasLashes: true,
  ),
  BloomAvatarSpec(
    id: 'bloom_petal',
    label: 'Petal',
    baseColor: Color(0xFFC295E8),
    crownColor: Color(0xFF56C596),
    accentColor: Color(0xFF9C6ADE),
    cheekColor: Color(0xFF8C5AD2),
    crownStyle: AvatarCrownStyle.scallopPetal,
    mouthStyle: AvatarMouthStyle.smile,
    hasLashes: true,
  ),
  BloomAvatarSpec(
    id: 'bloom_peach',
    label: 'Peachy',
    baseColor: Color(0xFFFF9254),
    crownColor: Color(0xFFE8438A),
    accentColor: Color(0xFFF0A898),
    cheekColor: Color(0xFFE06D3B),
    crownStyle: AvatarCrownStyle.tuftBangs,
    mouthStyle: AvatarMouthStyle.gentleCurve,
  ),
  BloomAvatarSpec(
    id: 'bloom_coral',
    label: 'Coral',
    baseColor: Color(0xFFF47B8E),
    crownColor: Color(0xFF8C5E58),
    accentColor: Color(0xFFD96B8A),
    cheekColor: Color(0xFFD94A6A),
    crownStyle: AvatarCrownStyle.sideSwoop,
    mouthStyle: AvatarMouthStyle.smile,
  ),
  BloomAvatarSpec(
    id: 'bloom_warm_sand',
    label: 'Sunny',
    baseColor: Color(0xFFD9A682),
    crownColor: Color(0xFFF05A7E),
    accentColor: Color(0xFF9E6FD6),
    cheekColor: Color(0xFFC28262),
    crownStyle: AvatarCrownStyle.diamondMask,
    mouthStyle: AvatarMouthStyle.bigGrin,
    tiltedFace: true,
  ),
  BloomAvatarSpec(
    id: 'bloom_glasses',
    label: 'Clever',
    baseColor: Color(0xFFF5A3B7),
    crownColor: Color(0xFFC72B6F),
    accentColor: Color(0xFFFF7AA8),
    cheekColor: Color(0xFFE06386),
    crownStyle: AvatarCrownStyle.glassesWave,
    mouthStyle: AvatarMouthStyle.surprisedO,
    hasGlasses: true,
  ),
  BloomAvatarSpec(
    id: 'bloom_berry',
    label: 'Berry',
    baseColor: Color(0xFF9E7CE8),
    crownColor: Color(0xFFF97396),
    accentColor: Color(0xFFFFA06B),
    cheekColor: Color(0xFF7B57C9),
    crownStyle: AvatarCrownStyle.diamondMask,
    mouthStyle: AvatarMouthStyle.smile,
  ),
  BloomAvatarSpec(
    id: 'bloom_cloud',
    label: 'Cozy',
    baseColor: Color(0xFFC99D7D),
    crownColor: Color(0xFF4EB89B),
    accentColor: Color(0xFFF0A898),
    cheekColor: Color(0xFFB07E5F),
    crownStyle: AvatarCrownStyle.cloudFluff,
    mouthStyle: AvatarMouthStyle.tongueOut,
  ),
  BloomAvatarSpec(
    id: 'bloom_blossom',
    label: 'Blossom',
    baseColor: Color(0xFFF9388F),
    crownColor: Color(0xFFFFB284),
    accentColor: Color(0xFFFF7DB4),
    cheekColor: Color(0xFFC71F6D),
    crownStyle: AvatarCrownStyle.wavyCrown,
    mouthStyle: AvatarMouthStyle.bigGrin,
    hasLashes: true,
  ),
  BloomAvatarSpec(
    id: 'bloom_sage',
    label: 'Sage',
    baseColor: Color(0xFF66C7A6),
    crownColor: Color(0xFFF9388F),
    accentColor: Color(0xFFF5B796),
    cheekColor: Color(0xFF3DA382),
    crownStyle: AvatarCrownStyle.topCap,
    mouthStyle: AvatarMouthStyle.gentleCurve,
  ),
  BloomAvatarSpec(
    id: 'bloom_lilac',
    label: 'Lilac',
    baseColor: Color(0xFFD8A0F0),
    crownColor: Color(0xFFE85D8A),
    accentColor: Color(0xFFFFB4C8),
    cheekColor: Color(0xFFB36ED4),
    crownStyle: AvatarCrownStyle.doubleArch,
    mouthStyle: AvatarMouthStyle.smile,
    hasLashes: true,
  ),
  BloomAvatarSpec(
    id: 'bloom_terracotta',
    label: 'Glow',
    baseColor: Color(0xFFEB7B6A),
    crownColor: Color(0xFF6E3B5E),
    accentColor: Color(0xFFFFC1A6),
    cheekColor: Color(0xFFD15647),
    crownStyle: AvatarCrownStyle.tuftBangs,
    mouthStyle: AvatarMouthStyle.bigGrin,
  ),
];

BloomAvatarSpec? findBloomAvatar(String? id) {
  if (id == null || id.isEmpty) return null;
  for (final avatar in kBloomAvatars) {
    if (avatar.id == id) return avatar;
  }
  return null;
}

/// Renders either the user's chosen Bloom vector character avatar or falls back
/// smoothly to the signature Bloom gradient initials circle.
class BloomAvatarWidget extends StatelessWidget {
  final String? avatarId;
  final double size;
  final String fallbackInitials;
  final double? initialsFontSize;

  const BloomAvatarWidget({
    super.key,
    required this.avatarId,
    required this.size,
    this.fallbackInitials = 'B',
    this.initialsFontSize,
  });

  @override
  Widget build(BuildContext context) {
    final spec = findBloomAvatar(avatarId);
    if (spec == null) {
      return Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [BloomColors.primary, BloomColors.gradientBottom],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          fallbackInitials,
          style: GoogleFonts.roboto(
            fontSize: initialsFontSize ?? (size * 0.34),
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: CustomPaint(
          painter: _BloomAvatarPainter(spec: spec),
        ),
      ),
    );
  }
}

class _BloomAvatarPainter extends CustomPainter {
  final BloomAvatarSpec spec;

  const _BloomAvatarPainter({required this.spec});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final r = w / 2;

    // Base circular fill
    canvas.drawCircle(Offset(cx, cy), r, Paint()..color = spec.baseColor);

    // Crown / geometric pattern layer
    final crownPaint = Paint()..color = spec.crownColor;
    final accentPaint = Paint()..color = spec.accentColor;

    switch (spec.crownStyle) {
      case AvatarCrownStyle.topCap:
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, h * 0.04), width: w * 0.96, height: h * 0.34),
          crownPaint,
        );
        break;

      case AvatarCrownStyle.scallopPetal:
        // Scalloped petal top crown
        for (int i = -2; i <= 2; i++) {
          canvas.drawCircle(
            Offset(cx + i * w * 0.22, h * 0.09 + (i.abs() * h * 0.03)),
            w * 0.19,
            crownPaint,
          );
        }
        break;

      case AvatarCrownStyle.sideSwoop:
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx + w * 0.14, h * 0.06), width: w * 1.05, height: h * 0.36),
          crownPaint,
        );
        final bandPaint = Paint()
          ..color = spec.accentColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.075
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.88),
          -math.pi * 0.85,
          math.pi * 0.65,
          false,
          bandPaint,
        );
        break;

      case AvatarCrownStyle.tuftBangs:
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, h * 0.02), width: w * 0.9, height: h * 0.28),
          accentPaint,
        );
        for (int i = -1; i <= 1; i++) {
          canvas.drawCircle(
            Offset(cx + i * w * 0.14, h * 0.16),
            w * 0.12,
            crownPaint,
          );
        }
        break;

      case AvatarCrownStyle.diamondMask:
        // Geometric side triangles / color blocks like reference
        final leftTri = Path()
          ..moveTo(0, h * 0.08)
          ..lineTo(w * 0.36, 0)
          ..lineTo(0, h * 0.62)
          ..close();
        canvas.drawPath(leftTri, accentPaint);

        final rightTri = Path()
          ..moveTo(w * 0.62, 0)
          ..lineTo(w, 0)
          ..lineTo(w, h * 0.44)
          ..close();
        canvas.drawPath(rightTri, crownPaint);

        final bottomArc = Path()
          ..moveTo(0, h * 0.84)
          ..quadraticBezierTo(cx, h * 0.96, w, h * 0.82)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
        canvas.drawPath(bottomArc, accentPaint);
        break;

      case AvatarCrownStyle.cloudFluff:
        for (int i = -2; i <= 2; i++) {
          canvas.drawCircle(
            Offset(cx + i * w * 0.24, h * 0.12 + (i.isOdd ? h * 0.04 : 0)),
            w * 0.22,
            crownPaint,
          );
        }
        break;

      case AvatarCrownStyle.wavyCrown:
        final wavePath = Path()
          ..moveTo(0, 0)
          ..lineTo(w, 0)
          ..lineTo(w, h * 0.24)
          ..quadraticBezierTo(w * 0.75, h * 0.14, cx, h * 0.24)
          ..quadraticBezierTo(w * 0.25, h * 0.34, 0, h * 0.22)
          ..close();
        canvas.drawPath(wavePath, crownPaint);
        break;

      case AvatarCrownStyle.glassesWave:
        canvas.drawCircle(Offset(w * 0.18, h * 0.12), w * 0.28, crownPaint);
        canvas.drawCircle(Offset(w * 0.78, h * 0.10), w * 0.30, crownPaint);
        canvas.drawCircle(Offset(cx, h * 0.05), w * 0.24, accentPaint);
        break;

      case AvatarCrownStyle.doubleArch:
        canvas.drawCircle(Offset(w * 0.25, h * 0.05), w * 0.34, crownPaint);
        canvas.drawCircle(Offset(w * 0.78, h * 0.06), w * 0.32, crownPaint);
        break;
    }

    // Face layer (optionally slightly tilted for playful variety)
    canvas.save();
    if (spec.tiltedFace) {
      canvas.translate(cx, cy);
      canvas.rotate(-0.18);
      canvas.translate(-cx, -cy);
    }

    final eyeY = h * 0.50;
    final eyeSpacing = w * 0.115;
    final eyeW = w * 0.155;
    final eyeH = h * 0.215;

    // Rosy cheeks
    final cheekPaint = Paint()..color = spec.cheekColor.withValues(alpha: 0.45);
    canvas.drawCircle(Offset(cx - w * 0.24, h * 0.63), w * 0.072, cheekPaint);
    canvas.drawCircle(Offset(cx + w * 0.24, h * 0.63), w * 0.072, cheekPaint);

    // Eyes (white ovals + dark pupils)
    final whitePaint = Paint()..color = Colors.white;
    final darkPaint = Paint()..color = const Color(0xFF1F1619);

    final leftEyeCenter = Offset(cx - eyeSpacing, eyeY);
    final rightEyeCenter = Offset(cx + eyeSpacing, eyeY);

    canvas.drawOval(
      Rect.fromCenter(center: leftEyeCenter, width: eyeW, height: eyeH),
      whitePaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: rightEyeCenter, width: eyeW, height: eyeH),
      whitePaint,
    );

    // Pupils
    final pupilR = w * 0.044;
    canvas.drawCircle(
      Offset(leftEyeCenter.dx + w * 0.014, leftEyeCenter.dy + h * 0.012),
      pupilR,
      darkPaint,
    );
    canvas.drawCircle(
      Offset(rightEyeCenter.dx + w * 0.014, rightEyeCenter.dy + h * 0.012),
      pupilR,
      darkPaint,
    );

    // Tiny white eye sparkles
    canvas.drawCircle(
      Offset(leftEyeCenter.dx + w * 0.026, leftEyeCenter.dy - h * 0.006),
      w * 0.015,
      whitePaint,
    );
    canvas.drawCircle(
      Offset(rightEyeCenter.dx + w * 0.026, rightEyeCenter.dy - h * 0.006),
      w * 0.015,
      whitePaint,
    );

    // Eyelashes
    final strokePaint = Paint()
      ..color = const Color(0xFF1F1619)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..strokeCap = StrokeCap.round;

    if (spec.hasLashes) {
      canvas.drawLine(
        Offset(leftEyeCenter.dx - eyeW * 0.45, eyeY - eyeH * 0.35),
        Offset(leftEyeCenter.dx - eyeW * 0.72, eyeY - eyeH * 0.56),
        strokePaint,
      );
      canvas.drawLine(
        Offset(rightEyeCenter.dx + eyeW * 0.45, eyeY - eyeH * 0.35),
        Offset(rightEyeCenter.dx + eyeW * 0.72, eyeY - eyeH * 0.56),
        strokePaint,
      );
    }

    // Playful eyebrows
    final browPaint = Paint()
      ..color = const Color(0xFF1F1619)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.028
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(leftEyeCenter.dx, eyeY - eyeH * 0.65),
        width: eyeW * 0.9,
        height: eyeH * 0.45,
      ),
      math.pi * 1.15,
      math.pi * 0.7,
      false,
      browPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(rightEyeCenter.dx, eyeY - eyeH * 0.65),
        width: eyeW * 0.9,
        height: eyeH * 0.45,
      ),
      math.pi * 1.15,
      math.pi * 0.7,
      false,
      browPaint,
    );

    // Square glasses if enabled
    if (spec.hasGlasses) {
      final glassPaint = Paint()
        ..color = const Color(0xFF1F1619)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.028;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: leftEyeCenter, width: eyeW * 1.38, height: eyeH * 1.15),
          Radius.circular(w * 0.03),
        ),
        glassPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: rightEyeCenter, width: eyeW * 1.38, height: eyeH * 1.15),
          Radius.circular(w * 0.03),
        ),
        glassPaint,
      );
      canvas.drawLine(
        Offset(leftEyeCenter.dx + eyeW * 0.69, eyeY),
        Offset(rightEyeCenter.dx - eyeW * 0.69, eyeY),
        glassPaint,
      );
    }

    // Mouth
    final mouthY = h * 0.67;
    switch (spec.mouthStyle) {
      case AvatarMouthStyle.smile:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(cx, mouthY - h * 0.02), width: w * 0.20, height: h * 0.14),
          0.15,
          math.pi - 0.3,
          false,
          strokePaint,
        );
        break;
      case AvatarMouthStyle.gentleCurve:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(cx, mouthY - h * 0.01), width: w * 0.15, height: h * 0.10),
          0.25,
          math.pi - 0.5,
          false,
          strokePaint,
        );
        break;
      case AvatarMouthStyle.bigGrin:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(cx, mouthY - h * 0.03), width: w * 0.28, height: h * 0.18),
          0.1,
          math.pi - 0.2,
          false,
          strokePaint,
        );
        break;
      case AvatarMouthStyle.tongueOut:
        canvas.drawArc(
          Rect.fromCenter(center: Offset(cx, mouthY - h * 0.02), width: w * 0.24, height: h * 0.15),
          0.1,
          math.pi - 0.2,
          false,
          strokePaint,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx + w * 0.04, mouthY + h * 0.045), width: w * 0.09, height: h * 0.07),
          Paint()..color = BloomColors.primary,
        );
        break;
      case AvatarMouthStyle.surprisedO:
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, mouthY + h * 0.02), width: w * 0.08, height: h * 0.095),
          darkPaint,
        );
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BloomAvatarPainter oldDelegate) {
    return oldDelegate.spec.id != spec.id;
  }
}

/// Opens the Bloom Avatar Picker modal bottom sheet matching the reference design
/// in Bloom's warm rose/blush palette. Returns the chosen avatar ID (or `''` to
/// revert to initials, or `null` if dismissed).
Future<String?> showBloomAvatarPickerSheet(
  BuildContext context, {
  String? currentAvatarId,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _BloomAvatarPickerSheet(
      initialAvatarId: currentAvatarId,
    ),
  );
}

class _BloomAvatarPickerSheet extends StatefulWidget {
  final String? initialAvatarId;

  const _BloomAvatarPickerSheet({this.initialAvatarId});

  @override
  State<_BloomAvatarPickerSheet> createState() =>
      _BloomAvatarPickerSheetState();
}

class _BloomAvatarPickerSheetState extends State<_BloomAvatarPickerSheet> {
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialAvatarId ?? kBloomAvatars.first.id;
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.78;

    return Container(
      key: const ValueKey('bloom_avatar_picker_sheet'),
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFCFD),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5D8DC),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 18),

            // Preview of selected avatar + title
            BloomAvatarWidget(
              avatarId: _selectedId,
              size: 72,
            ),
            const SizedBox(height: 12),
            Text(
              'Choose your avatar',
              textAlign: TextAlign.center,
              style: GoogleFonts.roboto(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: BloomColors.textDark,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Pick a Bloom character for your profile',
              textAlign: TextAlign.center,
              style: GoogleFonts.roboto(
                fontSize: 13,
                color: const Color(0xFF7B6B68),
              ),
            ),
            const SizedBox(height: 18),

            // 3-column circular character avatar grid
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(22, 4, 22, 16),
                  itemCount: kBloomAvatars.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.0,
                  ),
                  itemBuilder: (context, index) {
                    final spec = kBloomAvatars[index];
                    final isSelected = _selectedId == spec.id;

                    return GestureDetector(
                      key: ValueKey('bloom_avatar_option_${spec.id}'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedId = spec.id);
                      },
                      child: Center(
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.all(3.5),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? BloomColors.primary
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: BloomColors.primary
                                              .withValues(alpha: 0.25),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: BloomAvatarWidget(
                                avatarId: spec.id,
                                size: 74,
                              ),
                            ),
                            if (isSelected)
                              Positioned(
                                right: -2,
                                bottom: 0,
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: BloomColors.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Bottom CTA button matching reference in Bloom rose gradient
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    Navigator.pop(context, _selectedId);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    'Select avatar',
                    style: GoogleFonts.roboto(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
