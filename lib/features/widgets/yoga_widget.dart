import 'package:flutter/material.dart';

/// A modernized workout plan card featuring:
/// - Slim, minimal animated progress bar with an end-cap indicator
/// - Understated streak indicator (icon + text, no heavy card/blur)
/// - Subtle press animation on tap
/// - Single clean gradient scrim over the background image
class WorkoutPlanCard extends StatefulWidget {
  final VoidCallback onTap;
  final int completed;
  final int total;

  const WorkoutPlanCard({
    super.key,
    required this.onTap,
    this.completed = 18,
    this.total = 30,
  });

  @override
  State<WorkoutPlanCard> createState() => _WorkoutPlanCardState();
}

class _WorkoutPlanCardState extends State<WorkoutPlanCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progressAnim;
  bool _pressed = false;

  double get _progress => widget.completed / widget.total;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _progressAnim = Tween<double>(
      begin: 0,
      end: _progress,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => _setPressed(true),
      onTapCancel: () => _setPressed(false),
      onTapUp: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          height: 190,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0EC), // Warm soft pastel peach/pink
            borderRadius: BorderRadius.circular(28),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              /// Clean vector illustration on the right
              Positioned(
                right: -10,
                bottom: 0,
                top: 20,
                width: 110,
                child: Image.asset(
                  "assets/images/yoga_girl.webp",
                  fit: BoxFit.contain,
                ),
              ),

              /// Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Small steps,\nlasting strength",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                        letterSpacing: -0.2,
                        color: Color(0xFF2D1B14),
                      ),
                    ),
                    const SizedBox(height: 8),

                    /// Minimal streak indicator pill - placed under the title
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2D1B14).withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            color: Color(0xffFFA726),
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "2 day streak",
                            style: TextStyle(
                              color: const Color(0xFF2D1B14).withOpacity(.8),
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      "${widget.completed} of ${widget.total} workouts",
                                      style: TextStyle(
                                        color: const Color(0xFF2D1B14).withOpacity(.85),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 11,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  AnimatedBuilder(
                                    animation: _progressAnim,
                                    builder: (context, _) => Text(
                                      "${(_progressAnim.value * 100).round()}%",
                                      style: const TextStyle(
                                        color: Color(0xFF2D1B14),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              /// Modern, minimal progress bar — thin track with
                              /// a smooth gradient fill and a subtle end-cap dot
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  const barHeight = 6.0;
                                  return SizedBox(
                                    height: 16,
                                    child: AnimatedBuilder(
                                      animation: _progressAnim,
                                      builder: (context, _) {
                                        final fillWidth =
                                            constraints.maxWidth *
                                            _progressAnim.value;
                                        return Stack(
                                          alignment: Alignment.centerLeft,
                                          children: [
                                            /// Track
                                            Container(
                                              height: barHeight,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF2D1B14).withOpacity(.12),
                                                borderRadius:
                                                    BorderRadius.circular(50),
                                              ),
                                            ),

                                            /// Fill
                                            Container(
                                              width: fillWidth,
                                              height: barHeight,
                                              decoration: BoxDecoration(
                                                gradient: const LinearGradient(
                                                  colors: [
                                                    Color(0xFFFF9A8B),
                                                    Color(0xFFFF6A88),
                                                  ],
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(50),
                                              ),
                                            ),

                                            /// End-cap indicator dot
                                            Positioned(
                                              left: (fillWidth - 7).clamp(
                                                0,
                                                constraints.maxWidth - 14,
                                              ),
                                              child: Container(
                                                width: 14,
                                                height: 14,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Colors.white,
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xFFFF6A88,
                                                    ),
                                                    width: 2.5,
                                                  ),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black
                                                          .withOpacity(.2),
                                                      blurRadius: 4,
                                                      offset: const Offset(
                                                        0,
                                                        2,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),

                        /// Compact Continue button (circular arrow)
                        InkWell(
                          onTap: widget.onTap,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(.12),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                              color: Color(0xFF2D1B14),
                            ),
                          ),
                        ),
                      ],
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
