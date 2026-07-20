import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/models/partner_model.dart';
import 'package:bloom/features/partner/act_partner_landing.dart';

class PartnerStatusWidget extends StatefulWidget {
  final BloomState state;
  const PartnerStatusWidget({Key? key, required this.state}) : super(key: key);

  @override
  State<PartnerStatusWidget> createState() => _PartnerStatusWidgetState();
}

class _PartnerStatusWidgetState extends State<PartnerStatusWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _revealCode = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, child) {
        final connection = widget.state.partner;
        final status = connection.status;
        final myCode = connection.myCode ?? '------';

        String title = '';
        String subtitle = '';
        Widget? codeWidget;
        Widget targetScreen = PartnerModeScreen(state: widget.state);

        switch (status) {
          case PartnerStatus.notConnected:
            title = 'Invite your partner';
            subtitle = 'Share your journey together ✨';
            break;
          case PartnerStatus.waitingForPartner:
            title = 'Waiting for Partner';
            subtitle = 'Pairing code:';
            codeWidget = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                  ),
                  child: Text(
                    _revealCode ? myCode : '••••••',
                    style: GoogleFonts.vt323(
                      color: Colors.white,
                      fontSize: 22,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _revealCode = !_revealCode;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _revealCode ? Icons.visibility_off : Icons.visibility,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            );
            break;
          case PartnerStatus.pendingAccept:
            title = 'Request Sent';
            subtitle = 'Waiting for them to accept 🌸';
            break;
          case PartnerStatus.connected:
            title = 'Connected with ${connection.partnerName ?? "Partner"}';
            subtitle = connection.partnerData != null
                ? 'Phase: ${connection.partnerData!.cyclePhase} (Day ${connection.partnerData!.cycleDay})'
                : 'Sharing updates live 💜';
            break;
        }

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => targetScreen),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 140,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _AnimatedIntimacyPainter(
                      progress: _controller.value,
                      status: status,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.25),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  status == PartnerStatus.connected ? '💖' : '💜',
                                  style: const TextStyle(fontSize: 18),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.25),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(Icons.arrow_forward_ios,
                                    size: 13,
                                    color: Colors.white.withOpacity(0.9)),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                              shadows: [
                                Shadow(
                                  color: Color(0x33000000),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                subtitle,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  shadows: const [
                                    Shadow(
                                      color: Color(0x22000000),
                                      blurRadius: 3,
                                    ),
                                  ],
                                ),
                              ),
                              if (codeWidget != null) ...[
                                const SizedBox(width: 8),
                                codeWidget,
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A premium, beautiful animated custom painter that renders a soft pastel background,
/// glowing waves, floating hearts, and the "Red String of Fate" connecting two hands.
class _AnimatedIntimacyPainter extends CustomPainter {
  final double progress;
  final PartnerStatus status;

  _AnimatedIntimacyPainter({required this.progress, required this.status});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: status == PartnerStatus.connected
          ? const [
              Color(0xFFB89FD8), // lilac
              Color(0xFFD97FB0), // rose
              Color(0xFFF0A898), // peach
            ]
          : const [
              Color(0xFF8A6AB8), // deep lavender
              Color(0xFFC75D9E), // deep rose
              Color(0xFFD98370), // deep peach
            ],
    );

    final bgPaint = Paint()
      ..shader = bgGradient.createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // ── 2. Animated Glowing Orb ──
    final orbCenter = Offset(w * 0.5, h * 0.5);
    final orbRadius = h * 0.45;
    final pulseScale = 0.95 + 0.05 * math.sin(progress * 2 * math.pi);
    final finalRadius = orbRadius * pulseScale;

    canvas.drawCircle(
      orbCenter,
      finalRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withOpacity(0.35),
            Colors.white.withOpacity(0.0),
          ],
        ).createShader(Rect.fromCircle(center: orbCenter, radius: finalRadius)),
    );

    // ── 3. Draw Stylized Hands Reaching from Edges ──
    _drawStylizedHand(canvas, Offset(20, h * 0.55), true, h);
    _drawStylizedHand(canvas, Offset(w - 20, h * 0.55), false, h);

    // ── 4. The "Red String of Fate" (Pulsing wavy connection line) ──
    final stringPaint = Paint()
      ..color = const Color(0xFFFF4D6D).withOpacity(0.85)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final stringPath = Path();
    final startPt = Offset(52, h * 0.5);
    final endPt = Offset(w - 52, h * 0.5);

    stringPath.moveTo(startPt.dx, startPt.dy);

    // Wavy Bezier path connecting the hands
    final ctrl1 = Offset(
      w * 0.35,
      h * 0.3 + (math.sin(progress * 2 * math.pi) * 15),
    );
    final ctrl2 = Offset(
      w * 0.65,
      h * 0.7 - (math.sin(progress * 2 * math.pi) * 15),
    );
    
    stringPath.cubicTo(ctrl1.dx, ctrl1.dy, ctrl2.dx, ctrl2.dy, endPt.dx, endPt.dy);

    // Add a glowing shadow layer under the string
    canvas.drawPath(
      stringPath,
      Paint()
        ..color = const Color(0xFFFF8FA3).withOpacity(0.35)
        ..strokeWidth = 6.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(stringPath, stringPaint);

    // ── 5. Heart knot in the middle of the string ──
    final knotPt = _getPointOnCubicBezier(startPt, ctrl1, ctrl2, endPt, 0.5);
    _drawHeart(
      canvas,
      knotPt,
      12.0 + (math.sin(progress * 2 * math.pi * 2) * 2),
      const Color(0xFFFF2A54),
    );

    // ── 6. Animated Floating Hearts ──
    _drawFloatingHearts(canvas, w, h);
  }

  // Draw simple hand shape: forearm tapering to fingers
  void _drawStylizedHand(Canvas canvas, Offset wristPoint, bool leftToRight, double h) {
    final handPaint = Paint()
      ..color = Colors.white.withOpacity(0.35)
      ..style = PaintingStyle.fill;

    final path = Path();
    final factor = leftToRight ? 1.0 : -1.0;

    path.moveTo(wristPoint.dx, wristPoint.dy + 16);
    path.lineTo(wristPoint.dx + (20 * factor), wristPoint.dy + 8);
    // Fingertips
    path.quadraticBezierTo(
      wristPoint.dx + (32 * factor),
      wristPoint.dy - 6,
      wristPoint.dx + (32 * factor),
      wristPoint.dy - 10,
    );
    path.quadraticBezierTo(
      wristPoint.dx + (24 * factor),
      wristPoint.dy - 12,
      wristPoint.dx + (16 * factor),
      wristPoint.dy - 5,
    );
    path.lineTo(wristPoint.dx, wristPoint.dy - 16);
    path.close();

    canvas.drawPath(path, handPaint);
  }

  void _drawFloatingHearts(Canvas canvas, double w, double h) {
    final heartConfigs = [
      _HeartConfig(xPercent: 0.28, baseHeightPercent: 0.72, size: 8, speedFactor: 1.2),
      _HeartConfig(xPercent: 0.42, baseHeightPercent: 0.35, size: 12, speedFactor: 1.0),
      _HeartConfig(xPercent: 0.58, baseHeightPercent: 0.80, size: 9, speedFactor: 1.3),
      _HeartConfig(xPercent: 0.72, baseHeightPercent: 0.45, size: 10, speedFactor: 1.1),
    ];

    for (var config in heartConfigs) {
      // Calculate animated vertical drift and horizontal sway
      final floatDist = progress * h * 0.35 * config.speedFactor;
      double y = h * config.baseHeightPercent - floatDist;
      if (y < -20) {
        y += h + 40;
      }
      final sway = math.sin((progress * 2 * math.pi) + (config.xPercent * 10)) * 6;
      final x = w * config.xPercent + sway;

      final opacity = (0.15 + 0.3 * math.sin(progress * math.pi)).clamp(0.1, 0.5);
      _drawHeart(canvas, Offset(x, y), config.size, Colors.white.withOpacity(opacity));
    }
  }

  void _drawHeart(Canvas canvas, Offset center, double size, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final w = size;
    final h = size;

    path.moveTo(center.dx, center.dy - h * 0.25);
    path.cubicTo(
      center.dx - w * 0.5, center.dy - h * 0.75,
      center.dx - w * 0.9, center.dy + h * 0.1,
      center.dx, center.dy + h * 0.65,
    );
    path.cubicTo(
      center.dx + w * 0.9, center.dy + h * 0.1,
      center.dx + w * 0.5, center.dy - h * 0.75,
      center.dx, center.dy - h * 0.25,
    );
    canvas.drawPath(path, paint);
  }

  // Get point on a cubic Bezier curve for placing the heart knot precisely
  Offset _getPointOnCubicBezier(Offset p0, Offset p1, Offset p2, Offset p3, double t) {
    final u = 1 - t;
    final tt = t * t;
    final uu = u * u;
    final uuu = uu * u;
    final ttt = tt * t;

    final x = uuu * p0.dx + 3 * uu * t * p1.dx + 3 * u * tt * p2.dx + ttt * p3.dx;
    final y = uuu * p0.dy + 3 * uu * t * p1.dy + 3 * u * tt * p2.dy + ttt * p3.dy;

    return Offset(x, y);
  }

  @override
  bool shouldRepaint(covariant _AnimatedIntimacyPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.status != status;
}

class _HeartConfig {
  final double xPercent;
  final double baseHeightPercent;
  final double size;
  final double speedFactor;
  _HeartConfig({
    required this.xPercent,
    required this.baseHeightPercent,
    required this.size,
    required this.speedFactor,
  });
}
