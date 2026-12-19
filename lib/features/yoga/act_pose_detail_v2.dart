import 'package:flutter/material.dart';
import '../../models/yoga_models.dart';
import '../../theme/bloom_theme.dart';

// ─────────────────────────────────────────────────────────────
// Design tokens: Bloom warm ivory/rose/charcoal editorial palette
// ─────────────────────────────────────────────────────────────
class _C {
  static const page = Colors.white;
  static const hero = Color(0xFFF6EEF4);
  static const tint = Color(0xFFFAF3F7);

  static const ink = BloomColors.textDark;
  static const inkSoft = Color(0xFF6B5E68);
  static const inkFaint = BloomColors.textMuted;
  static const hairline = Color(0xFFF0E4EA);

  static const accent = BloomColors.primary;
}

/// Pose detail: hero, key facts, safety info and a three-part guide
/// (Overview, How to, Tips).
class PoseDetailV2Screen extends StatefulWidget {
  final YogaPose pose;

  const PoseDetailV2Screen({Key? key, required this.pose}) : super(key: key);

  @override
  State<PoseDetailV2Screen> createState() => _PoseDetailV2ScreenState();
}

class _PoseDetailV2ScreenState extends State<PoseDetailV2Screen> {
  final ScrollController _scroll = ScrollController();
  int _tab = 0;
  bool _collapsed = false;

  static const List<String> _tabLabels = ['Overview', 'How to', 'Tips'];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final c = _scroll.hasClients && _scroll.offset > 200;
      if (c != _collapsed) setState(() => _collapsed = c);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  String _duration(int s) {
    if (s < 60) return '$s sec';
    final m = s ~/ 60;
    final r = s % 60;
    return r == 0 ? '$m min' : '$m min $r sec';
  }

  int _levelDots() {
    switch (widget.pose.difficulty) {
      case 'Beginner':
        return 1;
      case 'Intermediate':
        return 2;
      case 'Advanced':
        return 3;
      default:
        return 0;
    }
  }

  // ───────────────────────── Build ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final pose = widget.pose;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: _C.page,
      body: CustomScrollView(
        controller: _scroll,
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildHero(pose),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 32 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (pose.sanskrit.isNotEmpty)
                    Text(
                      pose.sanskrit,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontStyle: FontStyle.italic,
                        color: _C.inkFaint,
                      ),
                    ),
                  Text(
                    pose.name,
                    style: const TextStyle(
                      fontSize: 26,
                      height: 1.18,
                      fontWeight: FontWeight.w800,
                      color: _C.ink,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _buildFacts(pose),
                  if (pose.isPeriodSafe || pose.isPregnancySafe) ...[
                    const SizedBox(height: 16),
                    _buildSafety(pose),
                  ],
                  if (pose.bodyFocus.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    _label('Body focus'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: pose.bodyFocus.map(_chip).toList(),
                    ),
                  ],
                  if (pose.bestPhase.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _label('Best during'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: pose.bestPhase.map(_chip).toList(),
                    ),
                  ],
                  const SizedBox(height: 32),
                  _buildTabs(),
                  const SizedBox(height: 24),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, anim) =>
                        FadeTransition(opacity: anim, child: child),
                    child: KeyedSubtree(
                      key: ValueKey(_tab),
                      child: _tab == 0
                          ? _buildOverview(pose)
                          : _tab == 1
                          ? _buildHowTo(pose)
                          : _buildTips(pose),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── Hero ─────────────────────────

  Widget _buildHero(YogaPose pose) {
    final hasImage = pose.imageUrl != null && pose.imageUrl!.isNotEmpty;

    return SliverAppBar(
      expandedHeight: 390,
      pinned: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.90),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: _C.ink,
              size: 20,
            ),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 14, top: 8, bottom: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.schedule_rounded, size: 14, color: _C.accent),
                const SizedBox(width: 5),
                Text(
                  _duration(pose.durationSeconds),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _C.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      title: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: _collapsed ? 1 : 0,
        child: Text(
          pose.name,
          style: const TextStyle(
            color: _C.ink,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Full-bleed editorial pose photo (matches reference)
            if (hasImage)
              Image.network(
                pose.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _heroFallback(),
              )
            else
              _heroFallback(),

            // Subtle gradient scrim
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.14),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.25),
                    ],
                    stops: const [0.0, 0.50, 1.0],
                  ),
                ),
              ),
            ),

            // Floating frosted-glass breath cue pill (matches reference)
            Positioned(
              left: 16,
              bottom: 42,
              child: Container(
                padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.30),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.air_rounded,
                        size: 15,
                        color: _C.ink,
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Text(
                      'Pay attention to your breath',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Rounded white sheet cap overlapping the bottom of the hero photo
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 28,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroFallback() => Container(
    decoration: const BoxDecoration(gradient: BloomColors.softScreenGradient),
    child: const Center(
      child: Icon(Icons.self_improvement_rounded, size: 72, color: _C.accent),
    ),
  );

  // ───────────────────────── Key facts ─────────────────────────

  Widget _buildFacts(YogaPose pose) {
    final dots = _levelDots();

    Widget fact(String label, Widget value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: _C.inkFaint)),
          const SizedBox(height: 6),
          value,
        ],
      ),
    );

    Widget divider() => Container(
      width: 1,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 14),
      color: _C.hairline,
    );

    const valueStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: _C.ink,
    );

    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _C.hairline)),
      ),
      child: Row(
        children: [
          fact(
            'Level',
            Row(
              children: [
                if (dots > 0) ...[
                  Row(
                    children: List.generate(
                      3,
                      (i) => Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.only(right: 3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < dots ? _C.ink : _C.hairline,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    pose.difficulty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: valueStyle,
                  ),
                ),
              ],
            ),
          ),
          divider(),
          fact(
            'Hold for',
            Text(
              _duration(pose.durationSeconds),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: valueStyle,
            ),
          ),
          if (pose.category.isNotEmpty) ...[
            divider(),
            fact(
              'Style',
              Text(
                pose.category,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: valueStyle,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSafety(YogaPose pose) {
    Widget item(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(right: 18),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: _C.accent),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: _C.inkSoft,
            ),
          ),
        ],
      ),
    );

    return Wrap(
      runSpacing: 8,
      children: [
        if (pose.isPeriodSafe)
          item(Icons.water_drop_outlined, 'Safe on your period'),
        if (pose.isPregnancySafe)
          item(Icons.pregnant_woman_rounded, 'Safe in pregnancy'),
      ],
    );
  }

  // ───────────────────────── Chips & labels ─────────────────────────

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w800,
      color: _C.ink,
      letterSpacing: -0.2,
    ),
  );

  Widget _chip(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: _C.hairline),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: _C.inkSoft,
      ),
    ),
  );

  // ───────────────────────── Tabs ─────────────────────────

  Widget _buildTabs() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: _C.hairline)),
      ),
      child: Row(
        children: List.generate(_tabLabels.length, (i) {
          final selected = i == _tab;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _tab = i),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      _tabLabels[i],
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: selected ? _C.ink : _C.inkFaint,
                      ),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 2,
                    color: selected ? _C.accent : Colors.transparent,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  // ───────────────────────── Tab: Overview ─────────────────────────

  Widget _buildOverview(YogaPose pose) {
    if (pose.benefits.isEmpty && pose.avoidIf.isEmpty) {
      return _empty('Benefits and precautions will appear here.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (pose.benefits.isNotEmpty) ...[
          _label('Benefits'),
          const SizedBox(height: 14),
          ...pose.benefits.map(
            (b) => _iconItem(Icons.check_rounded, b, _C.accent),
          ),
        ],
        if (pose.avoidIf.isNotEmpty) ...[
          const SizedBox(height: 24),
          Container(height: 1, color: _C.hairline),
          const SizedBox(height: 24),
          _label('Skip this pose if you have'),
          const SizedBox(height: 14),
          ...pose.avoidIf.map(
            (a) => _iconItem(Icons.close_rounded, a, _C.inkFaint),
          ),
        ],
      ],
    );
  }

  // ───────────────────────── Tab: How to ─────────────────────────

  Widget _buildHowTo(YogaPose pose) {
    if (pose.breathing.isEmpty && pose.steps.isEmpty) {
      return _empty('Step-by-step guidance will appear here.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (pose.breathing.isNotEmpty) ...[
          _note(
            icon: Icons.air_rounded,
            title: 'Breathing',
            body: pose.breathing,
          ),
          const SizedBox(height: 28),
        ],
        if (pose.steps.isNotEmpty) ...[
          _label('Step by step'),
          const SizedBox(height: 18),
          ...List.generate(pose.steps.length, (i) {
            final last = i == pose.steps.length - 1;
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 28,
                    child: Column(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: _C.ink,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (!last)
                          Expanded(
                            child: Container(
                              width: 1.5,
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              color: _C.hairline,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: 3, bottom: last ? 0 : 20),
                      child: Text(
                        pose.steps[i],
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          color: _C.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }

  // ───────────────────────── Tab: Tips ─────────────────────────

  Widget _buildTips(YogaPose pose) {
    if (pose.tips.isEmpty && pose.modification.isEmpty) {
      return _empty('Tips and modifications will appear here.');
    }
    return Column(
      children: [
        if (pose.tips.isNotEmpty)
          _note(
            icon: Icons.lightbulb_outline_rounded,
            title: 'Teacher’s tip',
            body: pose.tips,
          ),
        if (pose.tips.isNotEmpty && pose.modification.isNotEmpty)
          const SizedBox(height: 14),
        if (pose.modification.isNotEmpty)
          _note(
            icon: Icons.tune_rounded,
            title: 'Make it easier',
            body: pose.modification,
          ),
      ],
    );
  }

  Widget _note({
    required IconData icon,
    required String title,
    required String body,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _C.tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 19, color: _C.accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _C.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.55,
                    color: _C.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── Shared bits ─────────────────────────

  Widget _iconItem(IconData icon, String text, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 15, height: 1.45, color: _C.ink),
          ),
        ),
      ],
    ),
  );

  Widget _empty(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 28),
    child: Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 14, color: _C.inkFaint),
      ),
    ),
  );
}
