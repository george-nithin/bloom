import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/account_type.dart';
import '../../theme/bloom_theme.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Public API
//   • AccountHeroAnimation(selectedType: ..., height: ...)
// Uses Bloom's light brand palette (BloomColors) — no extra packages needed.
// ─────────────────────────────────────────────────────────────────────────────

class AccountScene {
  final String label;
  final String caption;
  final IconData icon;

  /// `t` loops 0 → 1. `accent` is the scene's Bloom accent colour.
  final Widget Function(double t, Color accent) art;

  const AccountScene({
    required this.label,
    required this.caption,
    required this.icon,
    required this.art,
  });
}

const _rose = BloomColors.primary;
const _lavender = Color(0xFF8B5FD1);
const _peach = BloomColors.gradientBottom;
const _ink = BloomColors.textDark;
const _muted = Color(0xFF6B5E68);
const _mint = Color(0xFF10B981);

final List<AccountScene> individualScenes = [
  AccountScene(
    label: 'Cycle tracking',
    caption: 'Know exactly where you are in your cycle',
    icon: Icons.autorenew_rounded,
    art: _cycleArt,
  ),
  AccountScene(
    label: 'Calendar marking',
    caption: 'Mark periods, fertile days & ovulation',
    icon: Icons.calendar_month_rounded,
    art: _calendarArt,
  ),
  AccountScene(
    label: 'Pregnancy journey',
    caption: 'Follow your baby week by week',
    icon: Icons.pregnant_woman_rounded,
    art: _pregnancyArt,
  ),
  AccountScene(
    label: 'Pregnancy test',
    caption: 'Log tests and results privately',
    icon: Icons.science_rounded,
    art: _testArt,
  ),
  AccountScene(
    label: 'Mood & symptoms',
    caption: 'Log how you feel every single day',
    icon: Icons.mood_rounded,
    art: _moodArt,
  ),
];

final List<AccountScene> partnerScenes = [
  AccountScene(
    label: 'Connect as a couple',
    caption: 'Link with your partner in seconds',
    icon: Icons.favorite_rounded,
    art: _coupleArt,
  ),
  AccountScene(
    label: 'Invite code',
    caption: 'Join using their private code',
    icon: Icons.vpn_key_rounded,
    art: _inviteArt,
  ),
  AccountScene(
    label: 'Shared tracking',
    caption: 'See only what your partner chooses to share',
    icon: Icons.insights_rounded,
    art: _togglesArt,
  ),
  AccountScene(
    label: 'Gifting',
    caption: 'Surprise them at just the right moment',
    icon: Icons.card_giftcard_rounded,
    art: _giftArt,
  ),
  AccountScene(
    label: 'Care reminders',
    caption: 'Know when they could use extra support',
    icon: Icons.notifications_active_rounded,
    art: _careArt,
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// Framed, calm hero preview matching Bloom's light soft-gradient design system
// ─────────────────────────────────────────────────────────────────────────────

class AccountHeroAnimation extends StatefulWidget {
  final double height;
  final AccountType? selectedType;

  const AccountHeroAnimation({
    super.key,
    this.height = 180,
    this.selectedType,
  });

  @override
  State<AccountHeroAnimation> createState() => _AccountHeroAnimationState();
}

class _AccountHeroAnimationState extends State<AccountHeroAnimation>
    with SingleTickerProviderStateMixin {
  static const int _slotSeconds = 5;
  late AnimationController _ctrl;
  late List<(AccountScene, Color)> _items;

  List<(AccountScene, Color)> _buildItems(AccountType? type) {
    if (type == AccountType.individual) {
      return [
        for (final s in individualScenes) (s, _rose),
      ];
    }
    if (type == AccountType.partner) {
      return [
        for (final s in partnerScenes) (s, _lavender),
      ];
    }
    return [
      (individualScenes[0], _rose),
      (individualScenes[1], _rose),
      (individualScenes[2], _rose),
      (partnerScenes[0], _lavender),
      (partnerScenes[2], _lavender),
      (partnerScenes[3], _lavender),
    ];
  }

  @override
  void initState() {
    super.initState();
    _items = _buildItems(widget.selectedType);
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(seconds: _slotSeconds * _items.length),
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant AccountHeroAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedType != widget.selectedType) {
      _items = _buildItems(widget.selectedType);
      _ctrl.duration = Duration(seconds: _slotSeconds * _items.length);
      _ctrl
        ..reset()
        ..repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = _items.length;
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final p = _ctrl.value * n;
          final i = p.floor() % n;
          final local = p - p.floor();
          final scene = _items[i].$1;
          final accent = _items[i].$2;

          final fadeIn = Curves.easeOut.transform((local / 0.12).clamp(0.0, 1.0));
          final fadeOut =
              Curves.easeIn.transform(((1 - local) / 0.12).clamp(0.0, 1.0));
          final env = math.min(fadeIn, fadeOut);

          return Stack(
            alignment: Alignment.center,
            children: [
              // Soft Bloom halo behind the large hero illustration
              Container(
                width: widget.height * 0.95,
                height: widget.height * 0.95,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.78 * env),
                      accent.withValues(alpha: 0.12 * env),
                      accent.withValues(alpha: 0),
                    ],
                    stops: const [0.0, 0.58, 1.0],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Opacity(
                  opacity: env,
                  child: Transform.scale(
                    scale: 0.94 + 0.06 * env,
                    child: Transform.translate(
                      offset: Offset(0, 3 * math.sin(2 * math.pi * local)),
                      child: SizedBox.expand(
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: SizedBox(
                            width: 170,
                            height: 130,
                            child: scene.art(local, accent),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────

double _seg(double t, double a, double b, [Curve c = Curves.easeOutCubic]) =>
    c.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

double _wave(double t, [double k = 1, double phase = 0]) =>
    0.5 + 0.5 * math.sin(2 * math.pi * (t * k + phase));

void _sparkle(Canvas c, Offset o, double r, Paint p) {
  final path = Path()
    ..moveTo(o.dx, o.dy - r)
    ..quadraticBezierTo(o.dx, o.dy, o.dx + r, o.dy)
    ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r)
    ..quadraticBezierTo(o.dx, o.dy, o.dx - r, o.dy)
    ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r);
  c.drawPath(path, p);
}

Path _heart(Offset c, double s) {
  return Path()
    ..moveTo(c.dx, c.dy + s * 0.9)
    ..cubicTo(c.dx - s * 1.7, c.dy - s * 0.1, c.dx - s * 0.9, c.dy - s * 1.25,
        c.dx, c.dy - s * 0.35)
    ..cubicTo(c.dx + s * 0.9, c.dy - s * 1.25, c.dx + s * 1.7, c.dy - s * 0.1,
        c.dx, c.dy + s * 0.9)
    ..close();
}

void _drawText(Canvas c, String s, Offset center, double size, Color color,
    {FontWeight w = FontWeight.w500}) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(fontSize: size, color: color, fontWeight: w),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
}

// ─────────────────────────────────────────────────────────────────────────────
// INDIVIDUAL scenes (Bloom light palette)
// ─────────────────────────────────────────────────────────────────────────────

Widget _cycleArt(double t, Color accent) {
  final e = _seg(t, 0.05, 0.7);
  final day = (1 + 13 * e).round();
  final fade = 1 - _seg(t, 0.93, 1, Curves.linear);
  return Opacity(
    opacity: fade,
    child: Stack(
      alignment: Alignment.center,
      children: [
        CustomPaint(
          size: const Size(170, 130),
          painter: _RingPainter(
            progress: (1 + 13 * e) / 28,
            c1: accent,
            c2: BloomColors.gradientBottom,
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(
              scale: 1 + 0.12 * _wave(t, 3),
              child: Icon(Icons.water_drop_rounded, color: accent, size: 19),
            ),
            Text(
              'Day $day',
              style: GoogleFonts.roboto(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: _ink,
              ),
            ),
            Opacity(
              opacity: _seg(t, 0.7, 0.85),
              child: Text(
                'Fertile window',
                style: GoogleFonts.roboto(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: accent,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color c1, c2;
  _RingPainter({required this.progress, required this.c1, required this.c2});

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = math.min(size.width, size.height) / 2 - 10;
    final rect = Rect.fromCircle(center: c, radius: r);

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..color = c1.withValues(alpha: 0.12),
    );

    final sweep = 2 * math.pi * progress;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: 0,
          endAngle: math.max(sweep, 0.01),
          colors: [c1, c2],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect),
    );

    for (var d = 11; d <= 16; d++) {
      final a = -math.pi / 2 + 2 * math.pi * (d / 28);
      final o = c + Offset(math.cos(a), math.sin(a)) * (r - 14);
      canvas.drawCircle(
        o,
        d == 14 ? 3.2 : 2.2,
        Paint()
          ..color = progress >= d / 28
              ? c1
              : _ink.withValues(alpha: 0.18),
      );
    }

    final tipA = -math.pi / 2 + sweep;
    final tip = c + Offset(math.cos(tipA), math.sin(tipA)) * r;
    canvas.drawCircle(tip, 9, Paint()..color = c1.withValues(alpha: 0.25));
    canvas.drawCircle(tip, 4.5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

Widget _calendarArt(double t, Color accent) {
  return CustomPaint(
    size: const Size(170, 130),
    painter: _CalendarPainter(t, accent),
  );
}

class _CalendarPainter extends CustomPainter {
  final double t;
  final Color accent;
  _CalendarPainter(this.t, this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final fade = 1 - _seg(t, 0.93, 1, Curves.linear);
    final panel = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(16),
    );
    canvas.drawRRect(panel, Paint()..color = Colors.white);
    canvas.drawRRect(
      panel,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = accent.withValues(alpha: 0.22),
    );

    _drawText(canvas, 'My cycle', Offset(size.width / 2, 13), 10.5, _ink,
        w: FontWeight.w700);

    const cols = 7, rows = 5, startOffset = 2;
    final cw = size.width / cols;
    final top = 26.0;
    final ch = (size.height - top - 4) / rows;

    for (var i = 0; i < cols * rows; i++) {
      final day = i - startOffset + 1;
      if (day < 1 || day > 31) continue;
      final center = Offset((i % cols + 0.5) * cw, top + (i ~/ cols + 0.5) * ch);
      bool filled = false;

      if (day >= 3 && day <= 7) {
        final s = _seg(t, 0.08 + (day - 3) * 0.06, 0.2 + (day - 3) * 0.06,
            Curves.easeOutBack);
        if (s > 0.3) filled = true;
        canvas.drawCircle(center, 8.5 * s.clamp(0.0, 1.2),
            Paint()..color = accent.withValues(alpha: 0.92 * fade));
      }
      if (day >= 12 && day <= 16) {
        final s = _seg(t, 0.5 + (day - 12) * 0.05, 0.62 + (day - 12) * 0.05,
            Curves.easeOutBack);
        if (s > 0.3) filled = true;
        canvas.drawCircle(
          center,
          8.5 * s.clamp(0.0, 1.2),
          Paint()..color = BloomColors.gradientTop.withValues(alpha: 0.78 * fade),
        );
      }
      if (day == 14) {
        final s = _seg(t, 0.78, 0.9, Curves.easeOutBack);
        canvas.drawCircle(
          center,
          10.5 * s.clamp(0.0, 1.2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = accent.withValues(alpha: fade),
        );
        _sparkle(canvas, center + const Offset(8, -9), 4.5 * s.clamp(0.0, 1.0),
            Paint()..color = _peach.withValues(alpha: fade));
      }

      _drawText(
        canvas,
        '$day',
        center,
        9,
        filled ? Colors.white : _ink.withValues(alpha: 0.75),
        w: filled ? FontWeight.w700 : FontWeight.w500,
      );
    }
  }

  @override
  bool shouldRepaint(_CalendarPainter old) => old.t != t;
}

Widget _pregnancyArt(double t, Color accent) {
  final e = _seg(t, 0.0, 0.85);
  final week = 4 + (36 * e).round();
  final size = 54 + 22 * e;
  return Stack(
    alignment: Alignment.center,
    children: [
      CustomPaint(size: const Size(170, 130), painter: _PregnancyPainter(t, accent)),
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [BloomColors.gradientMid, accent],
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.30),
                  blurRadius: 14,
                ),
              ],
            ),
            child: Transform.scale(
              scale: 1 + 0.06 * _wave(t, 3),
              child: Icon(Icons.pregnant_woman_rounded,
                  color: Colors.white, size: size * 0.60),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Week $week',
            style: GoogleFonts.roboto(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _ink,
            ),
          ),
        ],
      ),
    ],
  );
}

class _PregnancyPainter extends CustomPainter {
  final double t;
  final Color accent;
  _PregnancyPainter(this.t, this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (var i = 0; i < 2; i++) {
      final f = (t * 2 + i * 0.5) % 1.0;
      canvas.drawCircle(
        c,
        34 + 38 * f,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = accent.withValues(alpha: (1 - f) * 0.30),
      );
    }
    for (var i = 0; i < 3; i++) {
      final a = 2 * math.pi * (t + i / 3);
      final o = c + Offset(math.cos(a) * 66, math.sin(a) * 44);
      _sparkle(canvas, o, 4.5 + 1.8 * _wave(t, 3, i / 3),
          Paint()..color = BloomColors.gradientMid.withValues(alpha: 0.75));
    }
  }

  @override
  bool shouldRepaint(_PregnancyPainter old) => old.t != t;
}

Widget _testArt(double t, Color accent) {
  return CustomPaint(
    size: const Size(170, 130),
    painter: _TestPainter(t, accent),
  );
}

class _TestPainter extends CustomPainter {
  final double t;
  final Color accent;
  _TestPainter(this.t, this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final fade = 1 - _seg(t, 0.93, 1, Curves.linear);
    final c = size.center(Offset.zero);

    canvas.save();
    canvas.translate(c.dx, c.dy - 4);
    canvas.rotate(-0.42);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(0, 5), width: 124, height: 34),
        const Radius.circular(12),
      ),
      Paint()
        ..color = _ink.withValues(alpha: 0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 124, height: 34),
      const Radius.circular(12),
    );
    canvas.drawRRect(body, Paint()..color = Colors.white);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(-62, -17, 34, 34),
        topLeft: const Radius.circular(12),
        bottomLeft: const Radius.circular(12),
      ),
      Paint()..color = accent,
    );
    final window = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(12, 0), width: 62, height: 20),
      const Radius.circular(6),
    );
    canvas.drawRRect(window, Paint()..color = const Color(0xFFF3EAF4));

    final l1 = _seg(t, 0.10, 0.28, Curves.linear) * fade;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(-2, 0), width: 3.5, height: 15),
        const Radius.circular(2),
      ),
      Paint()..color = _muted.withValues(alpha: l1),
    );
    final l2raw = _seg(t, 0.42, 0.58, Curves.easeOutBack);
    final l2 = l2raw.clamp(0.0, 1.0) * fade;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: const Offset(24, 0),
            width: 3.5,
            height: 15 * l2raw.clamp(0.0, 1.2)),
        const Radius.circular(2),
      ),
      Paint()..color = accent.withValues(alpha: l2),
    );
    canvas.restore();

    final sp = _seg(t, 0.6, 0.72, Curves.easeOutBack).clamp(0.0, 1.0) * fade;
    final glow = Paint()..color = accent.withValues(alpha: 0.7 * sp);
    _sparkle(canvas, Offset(c.dx + 48, c.dy - 30), 6 * sp + 1.5 * _wave(t, 3), glow);
    _sparkle(canvas, Offset(c.dx - 52, c.dy + 26), 4.5 * sp, glow);
    _sparkle(canvas, Offset(c.dx + 6, c.dy - 46), 4 * sp,
        Paint()..color = _peach.withValues(alpha: sp));

    final badge = _seg(t, 0.7, 0.82, Curves.elasticOut) * fade;
    final bc = Offset(c.dx + 52, c.dy + 30);
    canvas.drawCircle(bc, 12 * badge, Paint()..color = _mint);
    if (badge > 0.4) {
      final check = Path()
        ..moveTo(bc.dx - 5, bc.dy)
        ..lineTo(bc.dx - 1.5, bc.dy + 3.5)
        ..lineTo(bc.dx + 5, bc.dy - 3.5);
      canvas.drawPath(
        check,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(_TestPainter old) => old.t != t;
}

Widget _moodArt(double t, Color accent) {
  final items = <(String, IconData, double)>[
    ('Cramps', Icons.healing_rounded, 0.12),
    ('Happy', Icons.sentiment_very_satisfied_rounded, 0.38),
    ('Energy', Icons.bolt_rounded, 0.64),
  ];
  const pos = [Offset(4, 8), Offset(54, 48), Offset(10, 88)];
  final fade = 1 - _seg(t, 0.93, 1, Curves.linear);

  return Stack(
    children: [
      for (var i = 0; i < items.length; i++)
        Positioned(
          left: pos[i].dx,
          top: pos[i].dy + 4 * math.sin(2 * math.pi * (t + i / 3)),
          child: Builder(builder: (_) {
            final raw = _seg(t, items[i].$3, items[i].$3 + 0.1, Curves.easeOutBack);
            final sel = raw.clamp(0.0, 1.0) * fade;
            final active = sel > 0.45;
            return Transform.scale(
              scale: 1 + 0.08 * raw.clamp(0.0, 1.2) * fade,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: Color.lerp(
                    Colors.white,
                    accent,
                    sel,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(items[i].$2, size: 15, color: active ? Colors.white : accent),
                    const SizedBox(width: 6),
                    Text(
                      items[i].$1,
                      style: GoogleFonts.roboto(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: active ? Colors.white : _ink,
                      ),
                    ),
                    if (sel > 0.5) ...[
                      const SizedBox(width: 5),
                      const Icon(Icons.check_circle_rounded,
                          size: 14, color: Colors.white),
                    ],
                  ],
                ),
              ),
            );
          }),
        ),
    ],
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// PARTNER scenes (Bloom light palette)
// ─────────────────────────────────────────────────────────────────────────────

Widget _coupleArt(double t, Color accent) {
  return CustomPaint(
    size: const Size(170, 130),
    painter: _CouplePainter(t, accent),
  );
}

class _CouplePainter extends CustomPainter {
  final double t;
  final Color accent;
  _CouplePainter(this.t, this.accent);

  void _avatar(Canvas c, Offset o, Color col) {
    c.drawCircle(o, 25, Paint()..color = col.withValues(alpha: 0.16));
    c.drawCircle(
      o,
      25,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = col,
    );
    c.drawCircle(o.translate(0, -6), 7, Paint()..color = col);
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: o, radius: 23)));
    c.drawPath(
      Path()
        ..addArc(
          Rect.fromCenter(center: o.translate(0, 18), width: 30, height: 28),
          math.pi,
          math.pi,
        ),
      Paint()..color = col,
    );
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = 82.0;
    final q = 0.5 - 0.5 * math.cos(2 * math.pi * t);
    final gap = 54 - 27 * q;

    canvas.drawLine(
      Offset(cx - gap, cy),
      Offset(cx + gap, cy),
      Paint()
        ..strokeWidth = 2
        ..color = _ink.withValues(alpha: 0.12 * (1 - q)),
    );

    _avatar(canvas, Offset(cx - gap, cy), _rose);
    _avatar(canvas, Offset(cx + gap, cy), accent);

    final h = _seg(q, 0.7, 1.0, Curves.elasticOut);
    if (h > 0.01) {
      final hc = Offset(cx, 26 - 3 * _wave(t, 4));
      canvas.drawCircle(hc, 16 * h, Paint()..color = _rose.withValues(alpha: 0.16));
      canvas.drawPath(_heart(hc, 10 * h), Paint()..color = _rose);
      final sp = Paint()..color = accent.withValues(alpha: 0.7 * h.clamp(0.0, 1.0));
      _sparkle(canvas, hc + const Offset(22, -2), 4 * h, sp);
      _sparkle(canvas, hc + const Offset(-24, 6), 3.2 * h, sp);
    }

    for (var i = 0; i < 3; i++) {
      final f = (t * 2 + i / 3) % 1.0;
      final a = q > 0.8 ? (1 - f) * 0.7 : 0.0;
      if (a <= 0) continue;
      canvas.drawPath(
        _heart(Offset(cx + (i - 1) * 16, 56 - 28 * f), 3.2),
        Paint()..color = _rose.withValues(alpha: a),
      );
    }
  }

  @override
  bool shouldRepaint(_CouplePainter old) => old.t != t;
}

Widget _inviteArt(double t, Color accent) {
  const code = 'K7M2Q9';
  final fade = 1 - _seg(t, 0.93, 1, Curves.linear);
  final conn = _seg(t, 0.68, 0.8) * fade;

  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        'INVITE CODE',
        style: GoogleFonts.roboto(
          fontSize: 10,
          letterSpacing: 1.6,
          fontWeight: FontWeight.w700,
          color: _muted,
        ),
      ),
      const SizedBox(height: 10),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < code.length; i++)
            Builder(builder: (_) {
              final start = 0.08 + i * 0.08;
              final raw = _seg(t, start, start + 0.1, Curves.easeOutBack);
              final p = raw.clamp(0.0, 1.0) * fade;
              return Transform.scale(
                scale: 0.9 + 0.1 * raw.clamp(0.0, 1.2),
                child: Container(
                  width: 22,
                  height: 32,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: Color.lerp(
                        _ink.withValues(alpha: 0.15),
                        accent,
                        p,
                      )!,
                      width: 1.4,
                    ),
                  ),
                  child: Center(
                    child: Opacity(
                      opacity: p,
                      child: Text(
                        code[i],
                        style: GoogleFonts.roboto(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
      const SizedBox(height: 12),
      Opacity(
        opacity: conn,
        child: Transform.scale(
          scale: 0.8 + 0.2 * conn,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: _mint.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded, size: 14, color: _mint),
                const SizedBox(width: 5),
                Text(
                  'Connected',
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _mint,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

Widget _togglesArt(double t, Color accent) {
  final rows = <(String, IconData, double, bool)>[
    ('Cycle', Icons.water_drop_rounded, 0.12, true),
    ('Mood', Icons.mood_rounded, 0.32, true),
    ('Notes', Icons.lock_rounded, 0.0, false),
  ];
  final fade = 1 - _seg(t, 0.93, 1, Curves.linear);

  return Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (final r in rows)
        Container(
          width: 160,
          height: 34,
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _ink.withValues(alpha: 0.08)),
          ),
          child: Builder(builder: (_) {
            final on = r.$4 ? _seg(t, r.$3, r.$3 + 0.08) * fade : 0.0;
            return Row(
              children: [
                Icon(r.$2,
                    size: 15,
                    color: r.$4 ? accent : _muted.withValues(alpha: 0.6)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    r.$1,
                    style: GoogleFonts.roboto(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: r.$4 ? _ink : _muted,
                    ),
                  ),
                ),
                Container(
                  width: 34,
                  height: 18,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Color.lerp(
                        _ink.withValues(alpha: 0.14), accent, on),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Align(
                    alignment: Alignment(-1 + 2 * on, 0),
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
    ],
  );
}

Widget _giftArt(double t, Color accent) {
  return CustomPaint(
    size: const Size(170, 130),
    painter: _GiftPainter(t, accent),
  );
}

class _GiftPainter extends CustomPainter {
  final double t;
  final Color accent;
  _GiftPainter(this.t, this.accent);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final open = _seg(t, 0.30, 0.42, Curves.easeOutBack) *
        (1 - _seg(t, 0.88, 0.96, Curves.easeIn));
    final lift = 26 * open;
    final ribbon = Paint()..color = _rose;
    final bodyP = Paint()..color = accent;
    final lidP = Paint()..color = Color.lerp(accent, Colors.white, 0.20)!;

    canvas.save();
    if (t > 0.18 && t < 0.30) {
      canvas.translate(cx, 100);
      canvas.rotate(0.05 * math.sin(t * 220));
      canvas.translate(-cx, -100);
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - 32, 80, 64, 44),
        const Radius.circular(8),
      ),
      bodyP,
    );
    canvas.drawRect(Rect.fromLTWH(cx - 6, 80, 12, 44), ribbon);

    canvas.save();
    canvas.translate(cx, 72 - lift);
    canvas.rotate(-0.25 * open);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 74, height: 16),
        const Radius.circular(6),
      ),
      lidP,
    );
    canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: 12, height: 16), ribbon);
    final bow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = _rose;
    canvas.drawOval(Rect.fromCenter(center: const Offset(-8, -10), width: 16, height: 12), bow);
    canvas.drawOval(Rect.fromCenter(center: const Offset(8, -10), width: 16, height: 12), bow);
    canvas.restore();
    canvas.restore();

    if (t > 0.38 && t < 0.92) {
      final p = ((t - 0.38) / 0.52).clamp(0.0, 1.0);
      final colors = [accent, _rose, _peach, BloomColors.gradientTop, _mint];
      final origin = Offset(cx, 66);
      for (var i = 0; i < 16; i++) {
        final a = -math.pi / 2 + ((i - 7.5) / 8) * math.pi * 0.85;
        final v = 42 + (i * 37 % 30);
        final pos = origin +
            Offset(math.cos(a) * v * p, math.sin(a) * v * p + 46 * p * p);
        final col = colors[i % colors.length].withValues(alpha: 1 - p);
        if (i % 4 == 0) {
          canvas.drawPath(_heart(pos, 3.4), Paint()..color = col);
        } else {
          canvas.save();
          canvas.translate(pos.dx, pos.dy);
          canvas.rotate(p * 8 + i);
          canvas.drawRect(
            const Rect.fromLTWH(-2.5, -1.5, 5, 3),
            Paint()..color = col,
          );
          canvas.restore();
        }
      }
    }
  }

  @override
  bool shouldRepaint(_GiftPainter old) => old.t != t;
}

Widget _careArt(double t, Color accent) {
  final swing = math.sin(2 * math.pi * t * 5) *
      0.45 *
      (1 - _seg(t, 0.3, 0.55, Curves.linear));
  final raw = _seg(t, 0.4, 0.58, Curves.easeOutBack);
  final slide = raw.clamp(0.0, 1.0);
  final fade = 1 - _seg(t, 0.93, 1, Curves.linear);

  return Stack(
    children: [
      Positioned(
        top: 4,
        left: 0,
        right: 0,
        child: Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Transform.rotate(
                angle: swing,
                alignment: Alignment.topCenter,
                child: Icon(Icons.notifications_active_rounded,
                    size: 46, color: accent),
              ),
              Positioned(
                right: 2,
                top: 2,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _rose,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      Positioned(
        bottom: 8,
        left: 4,
        right: 4,
        child: Opacity(
          opacity: slide * fade,
          child: Transform.translate(
            offset: Offset(0, 28 * (1 - raw.clamp(0.0, 1.2))),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: _rose.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite_rounded,
                        size: 13, color: _rose),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Extra care day today',
                      style: GoogleFonts.roboto(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
