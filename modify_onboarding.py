with open('lib/features/auth/act_onboarding.dart', 'r') as f:
    content = f.read()

# Replace build method of _Step3HeightWeightState
class_start = content.find("class _Step3HeightWeightState extends State<_Step3HeightWeight> {")
build_start = content.find("  @override\n  Widget build(BuildContext context) {", class_start)
build_end = content.find("class _RulerCard extends StatelessWidget {", build_start)

new_build = """  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          const SizedBox(height: 12),
          _StepLabel(step: '3', total: '4'),
          const SizedBox(height: 16),
          Text(
            'Help us personalize\\nyour experience',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _BubbleRulerCard(
                  label: 'Weight',
                  displayValue: _wDisplay,
                  bgColor: BloomColors.gradientMid,
                  scrollController: _wScroll,
                  itemCount: ((_wMax - _wMin) / _wStep).round() + 1,
                  itemExtent: _itemExtent,
                  itemBuilder: (i) {
                    final val = _wMin + i * _wStep;
                    return _HorizontalRulerTick(
                      label: val % 1 == 0 ? '${val.toInt()}' : null,
                      isMajor: val % 1 == 0,
                      isMid: val % 0.5 == 0,
                    );
                  },
                ),
                const SizedBox(height: 32),
                _BubbleRulerCard(
                  label: 'Height',
                  displayValue: _hDisplay,
                  bgColor: BloomColors.primary,
                  scrollController: _hScroll,
                  itemCount: ((_hMax - _hMin) / _hStep).round() + 1,
                  itemExtent: _itemExtent,
                  itemBuilder: (i) {
                    final val = _hMin + i * _hStep;
                    return _HorizontalRulerTick(
                      label: val % 10 == 0 ? '${val.toInt()}' : null,
                      isMajor: val % 10 == 0,
                      isMid: val % 5 == 0,
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _InsightBadge(
            icon: Icons.lock_outline_rounded,
            text: 'Your data is encrypted and never shared with anyone.',
          ),
          const SizedBox(height: 14),
          BloomDarkButton(
            label: 'Continue',
            onPressed: widget.onNext,
            height: 54,
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: widget.onNext,
            child: Text(
              'Skip for now',
              style: GoogleFonts.outfit(
                fontSize: 13,
                color: BloomColors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

"""

new_classes = """class _BubbleRulerCard extends StatelessWidget {
  final String label;
  final String displayValue;
  final Color bgColor;
  final ScrollController scrollController;
  final int itemCount;
  final double itemExtent;
  final Widget Function(int) itemBuilder;

  const _BubbleRulerCard({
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
                style: GoogleFonts.outfit(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                displayValue,
                style: GoogleFonts.outfit(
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

class _HorizontalRulerTick extends StatelessWidget {
  final String? label;
  final bool isMajor;
  final bool isMid;

  const _HorizontalRulerTick({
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
            style: GoogleFonts.outfit(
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

// ─────────────────────────────────────────────────────────────────
// SHARED HELPERS
"""

tick_end = content.find("// ─────────────────────────────────────────────────────────────────\n// SHARED HELPERS", build_end)
if tick_end == -1:
    print("Could not find tick_end")

content = content[:build_start] + new_build + new_classes + content[tick_end + len("// ─────────────────────────────────────────────────────────────────\n// SHARED HELPERS"):]

with open('lib/features/auth/act_onboarding.dart', 'w') as f:
    f.write(content)
print("Done")
