import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bloom/state/bloom_state.dart';
import 'package:bloom/models/partner_model.dart';
import 'package:bloom/features/partner/act_partner_landing.dart';
import 'package:bloom/features/partner/screens/partner_quiz_screen.dart';
import 'package:provider/provider.dart';

/// Pinterest-style partner card: two glossy 3D heart "counters" floating over
/// a soft pastel-cloud background, with drifting mini hearts, sparkles, and
/// cute mascot blobs hugging each heart.
class PartnerStatusWidget extends StatefulWidget {
  const PartnerStatusWidget({Key? key}) : super(key: key);

  @override
  State<PartnerStatusWidget> createState() => _PartnerStatusWidgetState();
}

class _PartnerStatusWidgetState extends State<PartnerStatusWidget>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController; // heart bounce + shine sweep
  late final AnimationController
  _driftController; // floating hearts + glow drift
  bool _revealCode = false;

  // TODO: wire these up to real persisted counters on BloomState / PartnerModel.
  int _myMissYouCount = 0;
  double _burst = 0; // 0→1 one-shot animation played when Miss U is tapped

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _driftController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _driftController.dispose();
    super.dispose();
  }

  void _sendMissYou() {
    HapticFeedback.mediumImpact();
    setState(() {
      _myMissYouCount += 1;
      _burst = 1;
    });
    // TODO: call context.read<BloomState>().partner.sendMissYou() (or equivalent) here
    // to actually persist + notify the partner.
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _burst = 0);
    });
  }

  void _openPartnerScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PartnerModeScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return ListenableBuilder(
      listenable: context.read<BloomState>(),
      builder: (context, child) {
        final connection = context.read<BloomState>().partner;
        final status = connection.status;

        return status == PartnerStatus.connected
            ? _buildConnectedCard(connection)
            : _buildPromptCard(status, connection);
      },
    );
  }

  // ───────────────────────── Connected: dual heart-counter scene ─────────────────────────

  Widget _buildConnectedCard(PartnerConnection connection) {
    final partnerName = connection.partnerName ?? 'Partner';
    final partnerCount = connection.partnerData?.missYouCount ?? 0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE91E8C).withOpacity(0.18),
              blurRadius: 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Soft pastel cloud background + drifting glow blobs.
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _driftController,
                builder: (context, _) => CustomPaint(
                  painter: _CloudBackgroundPainter(
                    progress: _driftController.value,
                  ),
                ),
              ),
            ),
            // Drifting mini hearts + sparkles.
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _driftController,
                builder: (context, _) => CustomPaint(
                  painter: _AmbientParticlesPainter(
                    progress: _driftController.value,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GestureDetector(
                    onTap: _openPartnerScreen,
                    child: Row(
                      children: [
                        const _AvatarStack(),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'You & $partnerName',
                            style: GoogleFonts.inter(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF3B2A52),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.55),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 12,
                            color: Color(0xFFE91E8C),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _HeartScene(
                          count: partnerCount,
                          label: 'from $partnerName',
                          baseColor: const Color(
                            0xFFB89FE0,
                          ), // lilac glass heart
                          mascotColor: const Color(0xFFC9B6E8),
                          armSide: -1,
                          pulse: _pulseController,
                          pulseOffset: 0.0,
                          burst: 0,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _HeartScene(
                          count: _myMissYouCount,
                          label: 'from Me',
                          baseColor: const Color(
                            0xFFFF5C93,
                          ), // rose glass heart
                          mascotColor: const Color(0xFFFF9AC0),
                          armSide: 1,
                          pulse: _pulseController,
                          pulseOffset: 0.5,
                          burst: _burst,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _sendMissYou,
                    child: AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        final glow = 0.25 + 0.2 * _pulseController.value;
                        return Container(
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFFFF5C93),
                                Color(0xFFFF8FA3),
                                Color(0xFFFFB199),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFFFF5C93,
                                ).withOpacity(glow),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: child,
                        );
                      },
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Transform.scale(
                              scale: 1 + (_burst * 0.5 * (1 - _burst)),
                              child: const Icon(
                                Icons.favorite_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Miss U',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PartnerDailyQuizScreen(),
                        ),
                      );
                    },
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.stars_rounded, color: Color(0xFFD97706), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Daily Partner Quiz',
                            style: GoogleFonts.inter(
                              color: const Color(0xFF78350F),
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── Not yet connected / pending states ─────────────────────────

  Widget _buildPromptCard(PartnerStatus status, PartnerConnection connection) {
    final myCode = connection.myCode ?? '------';

    String title;
    String subtitle;
    switch (status) {
      case PartnerStatus.notConnected:
        title = 'Invite your partner';
        subtitle = 'Share your journey together';
        break;
      case PartnerStatus.waitingForPartner:
        title = 'Waiting for Partner';
        subtitle = 'Share your pairing code below';
        break;
      case PartnerStatus.pendingAccept:
        title = 'Request Sent';
        subtitle = 'Waiting for them to accept';
        break;
      default:
        title = '';
        subtitle = '';
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: GestureDetector(
        onTap: _openPartnerScreen,
        child: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFE91E8C).withOpacity(0.14),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _driftController,
                  builder: (context, _) => CustomPaint(
                    painter: _CloudBackgroundPainter(
                      progress: _driftController.value,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _driftController,
                  builder: (context, _) => CustomPaint(
                    painter: _AmbientParticlesPainter(
                      progress: _driftController.value,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, _) {
                        final scale =
                            1.0 +
                            0.06 * math.sin(_pulseController.value * math.pi);
                        return Transform.scale(
                          scale: scale,
                          child: SizedBox(
                            width: 58,
                            height: 58,
                            child: CustomPaint(
                              painter: _GlossyHeartPainter(
                                baseColor: const Color(0xFFFF5C93),
                                shine: _pulseController.value,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: GoogleFonts.inter(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF3B2A52),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            style: GoogleFonts.inter(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF6E5F82),
                            ),
                          ),
                          if (status == PartnerStatus.waitingForPartner) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.6),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    _revealCode ? myCode : '••••••',
                                    style: GoogleFonts.vt323(
                                      color: const Color(0xFFE91E8C),
                                      fontSize: 18,
                                      letterSpacing: 2,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () => setState(
                                    () => _revealCode = !_revealCode,
                                  ),
                                  child: Icon(
                                    _revealCode
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                    size: 16,
                                    color: const Color(0xFFE91E8C),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 13,
                      color: Color(0xFF9A87AE),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Overlapping partner + user avatar circles for the connected-card header.
class _AvatarStack extends StatelessWidget {
  const _AvatarStack();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return SizedBox(
      width: 46,
      height: 28,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            child: _avatarBubble(const Color(0xFFB89FE0), '💜'),
          ),
          Positioned(
            left: 18,
            child: _avatarBubble(const Color(0xFFFF5C93), '🐰'),
          ),
        ],
      ),
    );
  }

  Widget _avatarBubble(Color color, String emoji) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: color.withOpacity(0.22),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: const TextStyle(fontSize: 12)),
    );
  }
}

/// A glossy heart with a cute mascot blob "hugging" it from one side, a count,
/// and a label — mirrors the reference screenshot's two-heart scene.
class _HeartScene extends StatelessWidget {
  final int count;
  final String label;
  final Color baseColor;
  final Color mascotColor;
  final int armSide; // -1 mascot on left, 1 mascot on right
  final Animation<double> pulse;
  final double pulseOffset;
  final double burst; // 0..1, plays a sparkle burst when > 0

  const _HeartScene({
    required this.count,
    required this.label,
    required this.baseColor,
    required this.mascotColor,
    required this.armSide,
    required this.pulse,
    required this.pulseOffset,
    required this.burst});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Column(
      children: [
        SizedBox(
          height: 92,
          child: AnimatedBuilder(
            animation: pulse,
            builder: (context, child) {
              final t = (pulse.value + pulseOffset) % 1.0;
              final scale = 1.0 + 0.045 * math.sin(t * math.pi);
              final shine = (pulse.value + pulseOffset) % 1.0;
              return Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    bottom: 4,
                    left: armSide < 0 ? 0 : null,
                    right: armSide > 0 ? 0 : null,
                    child: CustomPaint(
                      size: const Size(34, 46),
                      painter: _MascotBlobPainter(
                        color: mascotColor,
                        armSide: armSide,
                      ),
                    ),
                  ),
                  Transform.scale(
                    scale: scale,
                    child: SizedBox(
                      width: 78,
                      height: 78,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(78, 78),
                            painter: _GlossyHeartPainter(
                              baseColor: baseColor,
                              shine: shine,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '$count',
                              style: GoogleFonts.inter(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                shadows: const [
                                  Shadow(
                                    color: Color(0x33000000),
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (burst > 0)
                            ...List.generate(6, (i) {
                              final angle = (i / 6) * 2 * math.pi;
                              final dist = 46 * burst;
                              return Opacity(
                                opacity: (1 - burst).clamp(0, 1),
                                child: Transform.translate(
                                  offset: Offset(
                                    math.cos(angle) * dist,
                                    math.sin(angle) * dist,
                                  ),
                                  child: const Icon(
                                    Icons.favorite,
                                    size: 10,
                                    color: Color(0xFFFF5C93),
                                  ),
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6E5F82),
          ),
        ),
      ],
    );
  }
}

/// Soft, cute rounded blob mascot with one arm reaching toward the heart —
/// a simplified nod to the huggy characters in the reference shot.
class _MascotBlobPainter extends CustomPainter {
  final Color color;
  final int armSide;
  _MascotBlobPainter({required this.color, required this.armSide});

  @override
  void paint(Canvas canvas, Size size) {
    final bodyPaint = Paint()..color = color;
    final w = size.width;
    final h = size.height;

    // Body (rounded blob).
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, h * 0.28, w, h * 0.72),
      Radius.circular(w * 0.5),
    );
    canvas.drawRRect(bodyRect, bodyPaint);

    // Head.
    canvas.drawCircle(Offset(w * 0.5, h * 0.22), w * 0.42, bodyPaint);

    // Arm reaching toward the heart.
    final armPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.34
      ..strokeCap = StrokeCap.round;
    final armStart = Offset(w * (armSide < 0 ? 0.7 : 0.3), h * 0.58);
    final armEnd = Offset(w * (armSide < 0 ? 1.25 : -0.25), h * 0.42);
    canvas.drawLine(armStart, armEnd, armPaint);

    // Face.
    final eyePaint = Paint()..color = const Color(0xFF3B2A52);
    canvas.drawCircle(Offset(w * 0.38, h * 0.2), 1.6, eyePaint);
    canvas.drawCircle(Offset(w * 0.62, h * 0.2), 1.6, eyePaint);
    final smile = Path()
      ..moveTo(w * 0.4, h * 0.28)
      ..quadraticBezierTo(w * 0.5, h * 0.33, w * 0.6, h * 0.28);
    canvas.drawPath(
      smile,
      Paint()
        ..color = const Color(0xFF3B2A52)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );

    // Blush cheeks.
    final blushPaint = Paint()..color = Colors.white.withOpacity(0.5);
    canvas.drawCircle(Offset(w * 0.24, h * 0.24), 2.2, blushPaint);
    canvas.drawCircle(Offset(w * 0.76, h * 0.24), 2.2, blushPaint);
  }

  @override
  bool shouldRepaint(covariant _MascotBlobPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.armSide != armSide;
}

/// Glossy, 3D "glass heart" with a soft radial fill, moving specular shine,
/// and drop shadow.
class _GlossyHeartPainter extends CustomPainter {
  final Color baseColor;
  final double shine; // 0..1, sweeps a highlight across the heart

  _GlossyHeartPainter({required this.baseColor, this.shine = 0});

  @override
  void paint(Canvas canvas, Size size) {
    final path = _heartPath(size);

    canvas.drawShadow(path, baseColor.withOpacity(0.55), 8, true);

    final gradient = RadialGradient(
      center: const Alignment(-0.35, -0.55),
      radius: 1.15,
      colors: [
        Color.lerp(baseColor, Colors.white, 0.62)!,
        baseColor,
        Color.lerp(baseColor, Colors.black, 0.12)!,
      ],
      stops: const [0.0, 0.6, 1.0],
    );
    canvas.drawPath(
      path,
      Paint()..shader = gradient.createShader(Offset.zero & size),
    );

    canvas.save();
    canvas.clipPath(path);

    // Fixed specular highlight blob.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.36, size.height * 0.3),
        width: size.width * 0.3,
        height: size.height * 0.16,
      ),
      Paint()
        ..color = Colors.white.withOpacity(0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Moving diagonal shine sweep for a lively "glass" feel.
    final sweepX = -size.width * 0.4 + shine * size.width * 1.8;
    final shinePaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withOpacity(0.0),
          Colors.white.withOpacity(0.35),
          Colors.white.withOpacity(0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(sweepX, 0, size.width * 0.35, size.height));
    canvas.drawRect(
      Rect.fromLTWH(sweepX, 0, size.width * 0.35, size.height),
      shinePaint,
    );

    canvas.restore();
  }

  Path _heartPath(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();
    path.moveTo(w * 0.5, h * 0.94);
    path.cubicTo(w * 0.08, h * 0.64, -w * 0.06, h * 0.26, w * 0.22, h * 0.08);
    path.cubicTo(w * 0.38, -h * 0.02, w * 0.5, h * 0.12, w * 0.5, h * 0.24);
    path.cubicTo(w * 0.5, h * 0.12, w * 0.62, -h * 0.02, w * 0.78, h * 0.08);
    path.cubicTo(w * 1.06, h * 0.26, w * 0.92, h * 0.64, w * 0.5, h * 0.94);
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _GlossyHeartPainter oldDelegate) =>
      oldDelegate.baseColor != baseColor || oldDelegate.shine != shine;
}

/// Soft peach → pink → lavender cloud gradient with slowly drifting glow blobs.
class _CloudBackgroundPainter extends CustomPainter {
  final double progress;
  _CloudBackgroundPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFE3EC), Color(0xFFFFD1E3), Color(0xFFE7D3F5)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    void glow(Offset center, double radius, Color color, double opacity) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [color.withOpacity(opacity), color.withOpacity(0)],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    final drift = math.sin(progress * 2 * math.pi);
    glow(Offset(w * 0.15 + drift * 10, h * 0.2), h * 0.55, Colors.white, 0.55);
    glow(
      Offset(w * 0.85 - drift * 12, h * 0.85),
      h * 0.6,
      const Color(0xFFFFC1D9),
      0.5,
    );
    glow(Offset(w * 0.5, h * 0.95), h * 0.7, Colors.white, 0.35);
  }

  @override
  bool shouldRepaint(covariant _CloudBackgroundPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Tiny drifting hearts + twinkling sparkles floating up through the card.
class _AmbientParticlesPainter extends CustomPainter {
  final double progress;
  _AmbientParticlesPainter({required this.progress});

  static final List<_Particle> _particles = List.generate(10, (i) {
    final rnd = math.Random(i * 97);
    return _Particle(
      x: rnd.nextDouble(),
      size: 4 + rnd.nextDouble() * 6,
      speed: 0.6 + rnd.nextDouble() * 0.8,
      isHeart: i % 3 != 0,
      phase: rnd.nextDouble(),
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final t = (progress * p.speed + p.phase) % 1.0;
      final y = size.height * (1 - t) - size.height * 0.1;
      final sway = math.sin((t * 2 * math.pi) + p.x * 8) * 6;
      final x = size.width * p.x + sway;
      final opacity = (math.sin(t * math.pi)).clamp(0.0, 1.0) * 0.5;

      if (p.isHeart) {
        _drawMiniHeart(
          canvas,
          Offset(x, y),
          p.size,
          Colors.white.withOpacity(opacity),
        );
      } else {
        canvas.drawCircle(
          Offset(x, y),
          p.size * 0.28,
          Paint()..color = Colors.white.withOpacity(opacity * 1.4),
        );
      }
    }
  }

  void _drawMiniHeart(Canvas canvas, Offset center, double size, Color color) {
    final path = Path();
    final w = size;
    final h = size;
    path.moveTo(center.dx, center.dy - h * 0.25);
    path.cubicTo(
      center.dx - w * 0.5,
      center.dy - h * 0.75,
      center.dx - w * 0.9,
      center.dy + h * 0.1,
      center.dx,
      center.dy + h * 0.65,
    );
    path.cubicTo(
      center.dx + w * 0.9,
      center.dy + h * 0.1,
      center.dx + w * 0.5,
      center.dy - h * 0.75,
      center.dx,
      center.dy - h * 0.25,
    );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _AmbientParticlesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _Particle {
  final double x;
  final double size;
  final double speed;
  final bool isHeart;
  final double phase;
  _Particle({
    required this.x,
    required this.size,
    required this.speed,
    required this.isHeart,
    required this.phase});
}
