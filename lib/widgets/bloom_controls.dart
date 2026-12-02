import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/bloom_theme.dart';

class ArcDial extends StatefulWidget {
  final int value;
  final int min;
  final int max;
  final Animation<double> pulseAnim;
  final ValueChanged<int> onChanged;

  const ArcDial({
    required this.value,
    required this.min,
    required this.max,
    required this.pulseAnim,
    required this.onChanged,
  });

  @override
  State<ArcDial> createState() => ArcDialState();
}
class ArcDialState extends State<ArcDial>
    with SingleTickerProviderStateMixin {
  late AnimationController _numCtrl;
  late Animation<int> _numAnim;
  int _prevVal = 5;

  static const double _startRad = -200 * math.pi / 180;
  static const double _sweepRad = 220 * math.pi / 180;

  @override
  void initState() {
    super.initState();
    _prevVal = widget.value;
    _numCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _numAnim = IntTween(
      begin: widget.value,
      end: widget.value,
    ).animate(_numCtrl);
  }

  @override
  void didUpdateWidget(ArcDial old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _numAnim = IntTween(
        begin: _prevVal,
        end: widget.value,
      ).animate(CurvedAnimation(parent: _numCtrl, curve: Curves.easeOut));
      _prevVal = widget.value;
      _numCtrl
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _numCtrl.dispose();
    super.dispose();
  }

  double _valToAngle(int val) {
    final t = (val - widget.min) / (widget.max - widget.min);
    return _startRad + t * _sweepRad;
  }

  void _handlePan(DragUpdateDetails d, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final pos = d.localPosition - center;
    double angle = math.atan2(pos.dy, pos.dx);
    if (angle > math.pi / 2) {
      angle -= 2 * math.pi;
    }
    final normalized = (angle - _startRad) / _sweepRad;
    final newVal = (widget.min + normalized * (widget.max - widget.min))
        .round()
        .clamp(widget.min, widget.max);
    if (newVal != widget.value) widget.onChanged(newVal);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(
          constraints.maxWidth,
          math.min(constraints.maxHeight, 300.0),
        );
        final size = Size(side, side);
        return GestureDetector(
          onPanUpdate: (d) => _handlePan(d, size),
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Arc track + progress
                CustomPaint(
                  size: size,
                  painter: ArcPainter(
                    value: widget.value,
                    min: widget.min,
                    max: widget.max,
                  ),
                ),

                // Tick numbers on arc
                ...List.generate(widget.max - widget.min + 1, (i) {
                  final val = widget.min + i;
                  final angle = _valToAngle(val);
                  final radius = size.width / 2 - 20;
                  final x = size.width / 2 + radius * math.cos(angle);
                  final y = size.height / 2 + radius * math.sin(angle);
                  final isSel = val == widget.value;
                  final isNear = (val - widget.value).abs() <= 1;
                  return Positioned(
                    left: x - 15,
                    top: y - 15,
                    child: GestureDetector(
                      onTap: () => widget.onChanged(val),
                      child: AnimatedScale(
                        scale: isSel ? 1.4 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: isSel
                                ? const LinearGradient(
                                    colors: [
                                      BloomColors.gradientTop,
                                      BloomColors.gradientMid,
                                    ],
                                  )
                                : null,
                            color: isSel
                                ? null
                                : isNear
                                ? BloomColors.primaryLight.withOpacity(0.35)
                                : Colors.transparent,
                          ),
                          child: Center(
                            child: Text(
                              '$val',
                              style: GoogleFonts.roboto(
                                fontSize: isSel ? 11 : 9,
                                fontWeight: isSel
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSel
                                    ? Colors.white
                                    : BloomColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),

                // Center pulsing number
                AnimatedBuilder(
                  animation: widget.pulseAnim,
                  builder: (context, child) => Transform.scale(
                    scale: widget.pulseAnim.value,
                    child: child,
                  ),
                  child: Container(
                    width: 138,
                    height: 138,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        colors: [Color(0xFFF5EAF8), Color(0xFFEDD5F0)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: BloomColors.gradientMid.withOpacity(0.25),
                          blurRadius: 30,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedBuilder(
                          animation: _numAnim,
                          builder: (context, _) => Text(
                            '${_numAnim.value}',
                            style: GoogleFonts.roboto(
                              fontSize: 56,
                              fontWeight: FontWeight.w800,
                              color: BloomColors.textDark,
                              height: 1.0,
                            ),
                          ),
                        ),
                        Text(
                          widget.value == 1 ? 'day' : 'days',
                          style: GoogleFonts.roboto(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: BloomColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
class ArcPainter extends CustomPainter {
  final int value, min, max;
  ArcPainter({required this.value, required this.min, required this.max});

  static const double _startRad = -200 * math.pi / 180;
  static const double _sweepRad = 220 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 20;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      rect,
      _startRad,
      _sweepRad,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFE8D5F0),
    );

    final progress = (value - min) / (max - min);
    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [
          BloomColors.gradientTop,
          BloomColors.gradientMid,
          BloomColors.gradientBottom,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawArc(rect, _startRad, progress * _sweepRad, false, progressPaint);

    final thumbAngle = _startRad + progress * _sweepRad;
    final tx = center.dx + radius * math.cos(thumbAngle);
    final ty = center.dy + radius * math.sin(thumbAngle);

    canvas.drawCircle(
      Offset(tx, ty),
      14,
      Paint()
        ..color = BloomColors.gradientMid.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(
      Offset(tx, ty),
      12,
      Paint()
        ..shader = const LinearGradient(
          colors: [BloomColors.gradientTop, BloomColors.gradientMid],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: Offset(tx, ty), radius: 12)),
    );
    canvas.drawCircle(
      Offset(tx, ty),
      5,
      Paint()..color = Colors.white.withOpacity(0.7),
    );
  }

  @override
  bool shouldRepaint(ArcPainter old) => old.value != value;
}
class BubbleRulerCard extends StatelessWidget {
  final String label;
  final String displayValue;
  final Color bgColor;
  final ScrollController scrollController;
  final int itemCount;
  final double itemExtent;
  final Widget Function(int) itemBuilder;

  const BubbleRulerCard({
    required this.label,
    required this.displayValue,
    required this.bgColor,
    required this.scrollController,
    required this.itemCount,
    required this.itemExtent,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 20),
              Text(
                label,
                style: GoogleFonts.roboto(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                displayValue,
                style: GoogleFonts.roboto(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 50,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) {
                        return const LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Colors.transparent,
                            Colors.white,
                            Colors.white,
                            Colors.transparent,
                          ],
                          stops: [0.0, 0.3, 0.7, 1.0],
                        ).createShader(bounds);
                      },
                      blendMode: BlendMode.dstIn,
                      child: ListView.builder(
                        controller: scrollController,
                        scrollDirection: Axis.horizontal,
                        itemCount: itemCount,
                        itemExtent: itemExtent,
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.symmetric(
                            horizontal: MediaQuery.of(context).size.width / 2 - 24 - (itemExtent / 2)),
                        itemBuilder: (context, i) => itemBuilder(i),
                      ),
                    ),
                    // Center indicator
                    Container(
                      width: 3,
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
        // Notch
        Positioned(
          bottom: -10,
          child: Transform.rotate(
            angle: 3.14159 / 4,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
class HorizontalRulerTick extends StatelessWidget {
  final String? label;
  final bool isMajor;
  final bool isMid;

  const HorizontalRulerTick({
    this.label,
    required this.isMajor,
    required this.isMid,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (label != null)
          Text(
            label!,
            style: GoogleFonts.roboto(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        if (label != null) const SizedBox(height: 4),
        Container(
          width: isMajor ? 3.0 : isMid ? 2.5 : 2.0,
          height: isMajor ? 24 : isMid ? 16 : 10,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: isMajor ? 1.0 : isMid ? 0.7 : 0.4),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}
