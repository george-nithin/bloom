import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../models/pregnancy_week_detail.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';

/// System sans-serif (SF Pro on iOS, graceful fallback elsewhere).
TextStyle _sf({
  double fontSize = 14,
  FontWeight fontWeight = FontWeight.normal,
  Color? color,
  double? height,
  double? letterSpacing,
  TextDecoration? decoration,
  FontStyle? fontStyle,
}) {
  return TextStyle(
    fontFamily: '.SF Pro Text',
    fontFamilyFallback: const [
      'SF Pro Display',
      'Roboto',
      'Helvetica Neue',
      'Arial',
    ],
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color ?? BloomColors.textDark,
    height: height,
    letterSpacing: letterSpacing,
    decoration: decoration,
    fontStyle: fontStyle,
  );
}

/// Rotating palette so consecutive widgets never look identical.
const List<Color> _palette = [
  Color(0xFFFF7E98),
  Color(0xFFB07FD4),
  Color(0xFF6BBFB5),
  Color(0xFF5BA4CF),
  Color(0xFF6BCB9B),
  Color(0xFFFF9950),
];

class WeekDetailScreen extends StatefulWidget {
  final BloomState state;
  final int week;

  const WeekDetailScreen({Key? key, required this.state, required this.week})
    : super(key: key);

  @override
  State<WeekDetailScreen> createState() => _WeekDetailScreenState();
}

class _WeekDetailScreenState extends State<WeekDetailScreen> {
  PregnancyWeekDetail? _detail;
  bool _loading = true;

  // Interactive checklist/shopping/cart state (keyed by item text)
  final Map<String, bool> _checkedItems = {};
  final Map<String, bool> _cartItems = {};

  int _visibleCount = 0;
  bool _revealStarted = false;
  Timer? _revealTimer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final detail = await widget.state.fetchWeekDetail(widget.week);
    if (mounted) {
      setState(() {
        _detail = detail;
        _loading = false;
      });
    }
  }

  void _startReveal(int total) {
    if (_revealStarted || total <= 0) return;
    _revealStarted = true;
    _revealTimer = Timer.periodic(const Duration(milliseconds: 65), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _visibleCount++);
      if (_visibleCount >= total) t.cancel();
    });
  }

  Widget _reveal(int index, Widget child) {
    final visible = index < _visibleCount;
    return AnimatedSlide(
      offset: visible ? Offset.zero : const Offset(0, 0.08),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 420),
        child: child,
      ),
    );
  }

  // ─── Trimester palette ──────────────────────────────────────────────────
  Color get _trimesterColor {
    if (widget.week <= 13) return const Color(0xFFFF7E98);
    if (widget.week <= 26) return const Color(0xFFB07FD4);
    return const Color(0xFF6BBFB5);
  }

  Color get _trimesterLight {
    if (widget.week <= 13) return const Color(0xFFFFF0F3);
    if (widget.week <= 26) return const Color(0xFFF5EFFF);
    return const Color(0xFFEEFAF9);
  }

  String get _trimesterLabel {
    if (widget.week <= 13) return '1st Trimester';
    if (widget.week <= 26) return '2nd Trimester';
    return '3rd Trimester';
  }

  // ─── Helpers ────────────────────────────────────────────────────────────
  List<String> _splitSentences(String text) {
    return text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  String _emojiForKeyword(
    String text,
    Map<String, String> map,
    String fallback,
  ) {
    final lower = text.toLowerCase();
    for (final entry in map.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return fallback;
  }

  static const _symptomEmojiMap = {
    'nausea': '🤢',
    'vomit': '🤮',
    'tired': '😴',
    'fatigue': '😴',
    'sleep': '😴',
    'cramp': '⚡',
    'back': '🦴',
    'headache': '🤕',
    'heartburn': '🔥',
    'bloat': '🎈',
    'swell': '🫧',
    'craving': '🍫',
    'mood': '🎭',
    'breast': '💗',
    'dizzy': '💫',
    'constipat': '🚽',
    'spotting': '🩸',
    'appetite': '🍽️',
    'smell': '👃',
    'skin': '✨',
  };

  static const _nutritionEmojiMap = {
    'protein': '🥩',
    'iron': '🥬',
    'calcium': '🥛',
    'water': '💧',
    'hydrat': '💧',
    'folate': '🥦',
    'folic': '🥦',
    'fiber': '🌾',
    'vitamin': '🍊',
    'fruit': '🍎',
    'vegetable': '🥕',
    'omega': '🐟',
    'dairy': '🧀',
    'whole grain': '🍞',
    'sugar': '🍬',
    'caffeine': '☕',
    'fat': '🥑',
  };

  static const _bodyPartEmojiMap = {
    'belly': '🫄',
    'uterus': '🫄',
    'bump': '🫄',
    'breast': '💗',
    'chest': '💗',
    'back': '🦴',
    'hip': '🦴',
    'joint': '🦴',
    'leg': '🦵',
    'ankle': '🦶',
    'foot': '🦶',
    'feet': '🦶',
    'skin': '✨',
    'hair': '💇',
    'nail': '💅',
    'blood': '🩸',
    'heart': '❤️',
    'lung': '🫁',
    'breath': '🫁',
    'stomach': '🍽️',
    'digest': '🍽️',
  };

  static const _hormoneEmojis = ['🧬', '⚗️', '🔬', '💊', '🧪'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      body: _loading
          ? Center(child: CircularProgressIndicator(color: _trimesterColor))
          : _detail == null
          ? _buildEmpty()
          : _buildContent(),
    );
  }

  Widget _buildEmpty() {
    return CustomScrollView(
      slivers: [
        _buildAppBar(null),
        SliverFillRemaining(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('📋', style: TextStyle(fontSize: 64)),
                const SizedBox(height: 16),
                Text(
                  'No details yet for Week ${widget.week}',
                  style: _sf(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: BloomColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Check back soon — our team is adding content!',
                  style: _sf(color: BloomColors.textMuted),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    final d = _detail!;

    final children = <Widget>[
      _buildSizeCard(d),
      if (d.overview != null) _buildOverviewSection(d.overview!),
      if (d.babyDevelopment != null)
        _buildBabyDevelopmentSection(d.babyDevelopment!),
      if (d.mothersBody != null) _buildMothersBodySection(d.mothersBody!),
      if (d.hormones != null) _buildHormonesSection(d.hormones!),
      if (d.symptoms.isNotEmpty) _buildSymptomsSection(d.symptoms),
      if (d.nutrition != null) _buildNutritionSection(d.nutrition!),
      if (d.exercise != null)
        _buildBulletSection(
          'Exercise',
          d.exercise!,
          const Color(0xFF5BA4CF),
          '🏃',
        ),
      if (d.sleep != null) _buildSleepSection(d.sleep!),
      if (d.mentalHealth != null) _buildMentalHealthSection(d.mentalHealth!),
      if (d.lifestyle != null)
        _buildBulletSection(
          'Lifestyle',
          d.lifestyle!,
          const Color(0xFF6BCB9B),
          '🌿',
        ),
      if (d.medicalCare != null)
        _buildMedicalCareSection(d.medicalCare!, const Color(0xFF5BA4CF)),
      if (d.checklist.isNotEmpty)
        _buildChecklistSection(
          'Checklist',
          d.checklist,
          const Color(0xFF6BCB9B),
        ),
      if (d.shopping.isNotEmpty)
        _buildShoppingGridSection(
          'Shopping List',
          d.shopping,
          const Color(0xFFB07FD4),
        ),
      if (d.partnerTips != null)
        _buildBulletSection(
          'Partner Tips',
          d.partnerTips!,
          const Color(0xFF6BBFB5),
          '🤝',
        ),
      if (d.mythVsFact.isNotEmpty) _buildMythVsFactSection(d.mythVsFact),
      if (d.redFlags.isNotEmpty) _buildRedFlagsSection(d.redFlags),
      if (d.references.isNotEmpty) _buildReferencesSection(d.references),
      if (d.specialConditions != null)
        _buildBulletSection(
          'Special Conditions',
          d.specialConditions!,
          const Color(0xFFFF9950),
          '⚠️',
        ),
      if (d.sexAndIntimacy != null)
        _buildBulletSection(
          'Sex & Intimacy',
          d.sexAndIntimacy!,
          const Color(0xFFFF7E98),
          '💑',
        ),
    ];

    _startReveal(children.length);

    return CustomScrollView(
      slivers: [
        _buildAppBar(d),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _reveal(index, children[index]),
              childCount: children.length,
            ),
          ),
        ),
      ],
    );
  }

  SliverAppBar _buildAppBar(PregnancyWeekDetail? d) {
    return SliverAppBar(
      expandedHeight: 210,
      pinned: true,
      backgroundColor: _trimesterColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'Week ${widget.week}',
          style: _sf(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_trimesterColor, _trimesterColor.withValues(alpha: 0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _BlobBackgroundPainter()),
              ),
              SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 12),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.5, end: 1.0),
                      duration: const Duration(milliseconds: 650),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) =>
                          Transform.scale(scale: value, child: child),
                      child: Text(
                        d?.fruitEmoji ?? '🤰',
                        style: const TextStyle(fontSize: 56),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _trimesterLabel,
                        style: _sf(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "You're doing amazing 💫",
                      style: _sf(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Hero: baby size card with growth ring ─────────────────────────────
  Widget _buildSizeCard(PregnancyWeekDetail d) {
    final hasSize = d.babyLengthCm != null || d.babyWeightG != null;
    if (d.fruitSizeName == null && !hasSize) return const SizedBox.shrink();

    final progress = (widget.week / 40).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _trimesterColor.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            height: 78,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(78, 78),
                  painter: _GrowthRingPainter(progress, _trimesterColor),
                ),
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: _trimesterLight,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.4, end: 1.0),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) =>
                          Transform.scale(scale: value, child: child),
                      child: Text(
                        d.fruitEmoji ?? '🍑',
                        style: const TextStyle(fontSize: 32),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your baby this week',
                  style: _sf(fontSize: 13, color: BloomColors.textMuted),
                ),
                if (d.fruitSizeName != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Size of a ${d.fruitSizeName}',
                    style: _sf(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: BloomColors.textDark,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                if (d.babyLengthCm != null || d.babyWeightG != null)
                  Row(
                    children: [
                      if (d.babyLengthCm != null)
                        _buildStatChip(
                          '📏 ${d.babyLengthCm!.toStringAsFixed(1)} cm',
                          _trimesterColor,
                        ),
                      if (d.babyLengthCm != null && d.babyWeightG != null)
                        const SizedBox(width: 8),
                      if (d.babyWeightG != null)
                        _buildStatChip(
                          '⚖️ ${d.babyWeightG! < 1000 ? '${d.babyWeightG!.toStringAsFixed(0)}g' : '${(d.babyWeightG! / 1000).toStringAsFixed(2)}kg'}',
                          _trimesterColor,
                        ),
                    ],
                  ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: _trimesterLight,
                    valueColor: AlwaysStoppedAnimation(_trimesterColor),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Week ${widget.week} of 40 · ${((1 - progress) * 40).round()} weeks to go',
                  style: _sf(fontSize: 11, color: BloomColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: _sf(fontSize: 12, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }

  // ─── Overview: gradient blob hero card (ref: soft gradient mood cards) ──
  Widget _buildOverviewSection(String text) {
    const color = Color(0xFFFF7E98);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      height: 210,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFDDF6E8),
                    const Color(0xFFFFE9D6),
                    const Color(0xFFFFE1EA),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(painter: _SoftBlobsPainter(color)),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('🌟', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 8),
                    Text(
                      'This week at a glance',
                      style: _sf(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: BloomColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Text(
                    text,
                    style: _sf(
                      fontSize: 14.5,
                      color: BloomColors.textDark,
                      height: 1.6,
                    ),
                    overflow: TextOverflow.fade,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Baby Development: illustration + horizontal milestone strip ──────
  Widget _buildBabyDevelopmentSection(String text) {
    const color = Color(0xFFFF7E98);
    final points = _splitSentences(text);
    final progress = (widget.week / 40).clamp(0.05, 1.0);

    return _SectionCard(
      title: 'Baby Development',
      color: color,
      emoji: '👶',
      pattern: _PatternType.rings,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: SizedBox(
              width: 150,
              height: 150,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) =>
                    CustomPaint(painter: _BabyCharacterPainter(value, color)),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              '${(progress * 100).round()}% grown toward full-term',
              style: _sf(fontSize: 12, color: BloomColors.textMuted),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 132,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: points.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final tileColor = _palette[i % _palette.length];
                return Container(
                  width: 168,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: tileColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: tileColor.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: tileColor,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: _sf(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: Text(
                          points[i],
                          style: _sf(
                            fontSize: 12.5,
                            color: BloomColors.textDark,
                            height: 1.4,
                          ),
                          maxLines: 5,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ─── Mother's Body: bold solid-color stat tile grid ────────────────────
  Widget _buildMothersBodySection(String text) {
    const headerColor = Color(0xFFB07FD4);
    final points = _splitSentences(text);
    const tileColors = [
      Color(0xFFB07FD4),
      Color(0xFFFF7E98),
      Color(0xFF6BBFB5),
      Color(0xFFFF9950),
    ];

    return _SectionCard(
      title: "Mother's Body",
      color: headerColor,
      emoji: '🌺',
      pattern: _PatternType.wave,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.95,
        ),
        itemCount: points.length,
        itemBuilder: (context, i) {
          final tileColor = tileColors[i % tileColors.length];
          final emoji = _emojiForKeyword(points[i], _bodyPartEmojiMap, '🌺');
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [tileColor, tileColor.withValues(alpha: 0.75)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: tileColor.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 18)),
                ),
                const Spacer(),
                Text(
                  points[i],
                  style: _sf(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.35,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ─── Hormones: horizontal molecule cards (ref: colorful podcast blocks) ─
  Widget _buildHormonesSection(String text) {
    const color = Color(0xFF6BBFB5);
    final points = _splitSentences(text);

    return _SectionCard(
      title: 'Hormones',
      color: color,
      emoji: '🧬',
      pattern: _PatternType.molecule,
      child: SizedBox(
        height: 150,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: points.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, i) {
            final emoji = _hormoneEmojis[i % _hormoneEmojis.length];
            final tileColor = _palette[i % _palette.length];
            return Container(
              width: 180,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [tileColor, tileColor.withValues(alpha: 0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: tileColor.withValues(alpha: 0.32),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      shape: BoxShape.circle,
                    ),
                    child: Text(emoji, style: const TextStyle(fontSize: 18)),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Text(
                      points[i],
                      style: _sf(
                        fontSize: 12.5,
                        color: Colors.white,
                        height: 1.4,
                      ),
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 6),
                  CustomPaint(
                    size: const Size(double.infinity, 8),
                    painter: _WavePainter(Colors.white.withValues(alpha: 0.6)),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ─── Symptoms: colorful icon grid (ref: mode tiles) ────────────────────
  Widget _buildSymptomsSection(List<String> items) {
    const headerColor = Color(0xFFFF9950);
    return _SectionCard(
      title: 'Symptoms',
      color: headerColor,
      emoji: '⚡',
      pattern: _PatternType.dots,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.5,
        ),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final item = items[i];
          final emoji = _emojiForKeyword(item, _symptomEmojiMap, '✨');
          final tileColor = _palette[i % _palette.length];
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [tileColor, tileColor.withValues(alpha: 0.72)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: tileColor.withValues(alpha: 0.28),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.28),
                    shape: BoxShape.circle,
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 17)),
                ),
                Text(
                  item,
                  style: _sf(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.25,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ─── Nutrition: horizontal scroll of vibrant food cards (ref: library shelf) ─
  Widget _buildNutritionSection(String text) {
    const headerColor = Color(0xFF6BCB9B);
    final points = _splitSentences(text);
    const tileColors = [
      Color(0xFF6BCB9B),
      Color(0xFFFF9950),
      Color(0xFF5BA4CF),
      Color(0xFFB07FD4),
    ];

    return _SectionCard(
      title: 'Nutrition',
      color: headerColor,
      emoji: '🥗',
      pattern: _PatternType.dots,
      child: SizedBox(
        height: 168,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: points.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, i) {
            final emoji = _emojiForKeyword(
              points[i],
              _nutritionEmojiMap,
              '🍽️',
            );
            final tileColor = tileColors[i % tileColors.length];
            return Container(
              width: 132,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: tileColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: tileColor.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tileColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(emoji, style: const TextStyle(fontSize: 22)),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Text(
                      points[i],
                      style: _sf(
                        fontSize: 12,
                        color: BloomColors.textDark,
                        height: 1.35,
                      ),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ─── Sleep: dark gradient hero card (ref: Breeze session screen) ───────
  Widget _buildSleepSection(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3E2E63), Color(0xFF7B5FC7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7B5FC7).withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            top: -20,
            child: CustomPaint(
              size: const Size(140, 140),
              painter: _MoonPainter(Colors.white),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('😴', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 8),
                  Text(
                    'Sleep',
                    style: _sf(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.only(right: 50),
                child: Text(
                  text,
                  style: _sf(
                    fontSize: 14.5,
                    color: Colors.white.withValues(alpha: 0.88),
                    height: 1.65,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.nightlight_round,
                      size: 15,
                      color: Color(0xFF3E2E63),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Start a wind-down routine',
                      style: _sf(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF3E2E63),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Mental Health: mood wave + book-a-therapist CTA ───────────────────
  Widget _buildMentalHealthSection(String text) {
    const color = Color(0xFFE85D75);
    return _SectionCard(
      title: 'Mental Health',
      color: color,
      emoji: '🧠',
      pattern: _PatternType.wave,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 36,
            width: double.infinity,
            child: CustomPaint(painter: _MoodWavePainter(color)),
          ),
          const SizedBox(height: 12),
          Text(
            text,
            style: _sf(fontSize: 15, color: BloomColors.textDark, height: 1.7),
          ),
          const SizedBox(height: 16),
          _TherapyBookingCard(onBook: () => _showTherapyBooking(context)),
        ],
      ),
    );
  }

  void _showTherapyBooking(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _TherapyBookingSheet(week: widget.week),
    );
  }

  // ─── Generic bullet section (sentence cards) ───────────────────────────
  Widget _buildBulletSection(
    String title,
    String text,
    Color color,
    String emoji,
  ) {
    final points = _splitSentences(text);
    return _SectionCard(
      title: title,
      color: color,
      emoji: emoji,
      pattern: _PatternType.burst,
      child: Column(
        children: points
            .map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 7),
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        p,
                        style: _sf(
                          fontSize: 14.5,
                          color: BloomColors.textDark,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  // ─── Medical Care: reminders + book-appointment CTA ────────────────────
  Widget _buildMedicalCareSection(String text, Color color) {
    final points = _splitSentences(text);
    return StatefulBuilder(
      builder: (context, setLocalState) {
        return _SectionCard(
          title: 'Medical Care',
          color: color,
          emoji: '🏥',
          pattern: _PatternType.burst,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...points.map((p) {
                final reminderOn = _checkedItems['reminder::$p'] == true;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 7),
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          p,
                          style: _sf(
                            fontSize: 14.5,
                            color: BloomColors.textDark,
                            height: 1.55,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => setState(() {
                          _checkedItems['reminder::$p'] = !reminderOn;
                          setLocalState(() {});
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              duration: const Duration(milliseconds: 1400),
                              content: Text(
                                !reminderOn
                                    ? 'Reminder set 🔔'
                                    : 'Reminder removed',
                              ),
                            ),
                          );
                        }),
                        borderRadius: BorderRadius.circular(20),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: reminderOn
                                ? color
                                : color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                reminderOn
                                    ? Icons.notifications_active
                                    : Icons.notifications_none,
                                size: 14,
                                color: reminderOn ? Colors.white : color,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                reminderOn ? 'Set' : 'Remind',
                                style: _sf(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: reminderOn ? Colors.white : color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: InkWell(
                  onTap: () => _showAppointmentBooking(context, color),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color, color.withValues(alpha: 0.75)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.calendar_month,
                          size: 17,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Book Your Appointment',
                          style: _sf(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAppointmentBooking(BuildContext context, Color color) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) =>
          _AppointmentBookingSheet(week: widget.week, color: color),
    );
  }

  // ─── Interactive checklist ──────────────────────────────────────────────
  Widget _buildChecklistSection(String title, List<String> items, Color color) {
    final doneCount = items.where((i) => _checkedItems[i] == true).length;
    return StatefulBuilder(
      builder: (context, setLocalState) {
        return _SectionCard(
          title: title,
          color: color,
          emoji: '✅',
          pattern: _PatternType.rings,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: items.isEmpty ? 0 : doneCount / items.length,
                        minHeight: 8,
                        backgroundColor: color.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '$doneCount/${items.length}',
                    style: _sf(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...items.map((item) {
                final checked = _checkedItems[item] == true;
                return InkWell(
                  onTap: () => setState(() {
                    _checkedItems[item] = !checked;
                    setLocalState(() {});
                  }),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: checked ? color : Colors.transparent,
                            border: Border.all(color: color, width: 2),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: checked
                              ? const Icon(
                                  Icons.check,
                                  size: 15,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            style: _sf(
                              fontSize: 15,
                              color: checked
                                  ? BloomColors.textMuted
                                  : BloomColors.textDark,
                              decoration: checked
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              height: 1.5,
                            ),
                            child: Text(item),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  // ─── Shopping: horizontal-scrolling product grid ───────────────────────
  Widget _buildShoppingGridSection(
    String title,
    List<String> items,
    Color color,
  ) {
    return StatefulBuilder(
      builder: (context, setLocalState) {
        final cartCount = items.where((i) => _cartItems[i] == true).length;
        return _SectionCard(
          title: title,
          color: color,
          emoji: '🛍️',
          pattern: _PatternType.rings,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tap a card to add to your cart',
                    style: _sf(fontSize: 12, color: BloomColors.textMuted),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '🛒 $cartCount',
                      style: _sf(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 320,
                child: GridView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final item = items[i];
                    final tileColor = _palette[i % _palette.length];
                    final inCart = _cartItems[item] == true;
                    final price = 4.99 + (item.hashCode.abs() % 46);
                    final emoji = _emojiForKeyword(
                      item,
                      _nutritionEmojiMap,
                      '🎀',
                    );
                    return _ProductCard(
                      name: item,
                      price: price,
                      color: tileColor,
                      emoji: emoji,
                      inCart: inCart,
                      onTap: () => setState(() {
                        _cartItems[item] = !inCart;
                        setLocalState(() {});
                      }),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMythVsFactSection(List<Map<String, String>> items) {
    const color = Color(0xFFFF9950);
    return _SectionCard(
      title: 'Myth vs Fact',
      color: color,
      emoji: '💡',
      pattern: _PatternType.zigzag,
      child: Column(
        children: items.asMap().entries.map((entry) {
          final item = entry.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                _MythFactCard(
                  label: 'MYTH',
                  text: item['myth'] ?? '',
                  color: const Color(0xFFFF7E98),
                  icon: Icons.close_rounded,
                ),
                const SizedBox(height: 8),
                _MythFactCard(
                  label: 'FACT',
                  text: item['fact'] ?? '',
                  color: const Color(0xFF6BCB9B),
                  icon: Icons.check_circle_outline,
                ),
                if (entry.key < items.length - 1)
                  Divider(
                    height: 32,
                    color: Colors.grey.withValues(alpha: 0.2),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRedFlagsSection(List<String> items) {
    const color = Color(0xFFE85D75);
    return _SectionCard(
      title: 'Red Flags — When to Call Your Doctor',
      color: color,
      pattern: _PatternType.zigzag,
      headerOverride: const _PulsingIcon(
        icon: Icons.warning_rounded,
        color: color,
      ),
      child: Column(
        children: items
            .map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: color.withValues(alpha: 0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.priority_high_rounded,
                      color: color,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item,
                        style: _sf(
                          fontSize: 14.5,
                          color: BloomColors.textDark,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildReferencesSection(List<Map<String, String>> refs) {
    const color = Colors.grey;
    return _SectionCard(
      title: 'References',
      color: color,
      emoji: '📚',
      pattern: _PatternType.dots,
      child: Column(
        children: refs
            .map(
              (ref) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.link,
                        color: Colors.grey,
                        size: 15,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        ref['title'] ?? ref['url'] ?? '',
                        style: _sf(
                          fontSize: 13.5,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ─── Product card for the shopping horizontal grid ─────────────────────────
class _ProductCard extends StatelessWidget {
  final String name;
  final double price;
  final Color color;
  final String emoji;
  final bool inCart;
  final VoidCallback onTap;

  const _ProductCard({
    required this.name,
    required this.price,
    required this.color,
    required this.emoji,
    required this.inCart,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: inCart ? color : color.withValues(alpha: 0.18),
            width: inCart ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.22),
                      color.withValues(alpha: 0.08),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 34)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _sf(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: BloomColors.textDark,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${price.toStringAsFixed(2)}',
                        style: _sf(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: inCart ? color : color.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          inCart ? Icons.check : Icons.add,
                          size: 15,
                          color: inCart ? Colors.white : color,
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
    );
  }
}

// ─── Mental health therapy booking CTA card (ref: dark mood-check card) ────
class _TherapyBookingCard extends StatelessWidget {
  final VoidCallback onBook;
  const _TherapyBookingCard({required this.onBook});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2B2530), Color(0xFF4A3245)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('💬', style: TextStyle(fontSize: 22)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Feeling overwhelmed?',
                  style: _sf(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Talk to a licensed therapist today',
                  style: _sf(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: onBook,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Book',
                    style: _sf(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2B2530),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward,
                    size: 14,
                    color: Color(0xFF2B2530),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TherapyBookingSheet extends StatefulWidget {
  final int week;
  const _TherapyBookingSheet({required this.week});

  @override
  State<_TherapyBookingSheet> createState() => _TherapyBookingSheetState();
}

class _TherapyBookingSheetState extends State<_TherapyBookingSheet> {
  int? _selectedMood;
  bool _confirmed = false;

  static const _moods = ['😊', '😐', '😟', '😢', '😡'];
  static const _moodLabels = ['Good', 'Okay', 'Anxious', 'Sad', 'Frustrated'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          if (!_confirmed) ...[
            Text(
              "What's bothering you today?",
              style: _sf(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'This helps us match you with the right therapist',
              style: _sf(fontSize: 13, color: BloomColors.textMuted),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_moods.length, (i) {
                final selected = _selectedMood == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedMood = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 6,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFFE85D75).withValues(alpha: 0.15)
                          : Colors.grey.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected
                            ? const Color(0xFFE85D75)
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(_moods[i], style: const TextStyle(fontSize: 24)),
                        const SizedBox(height: 4),
                        Text(
                          _moodLabels[i],
                          style: _sf(
                            fontSize: 10,
                            color: BloomColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => setState(() => _confirmed = true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE85D75),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Book Your Session',
                  style: _sf(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ] else ...[
            const Center(child: Text('🎉', style: TextStyle(fontSize: 48))),
            const SizedBox(height: 12),
            Text(
              "You're all set!",
              textAlign: TextAlign.center,
              style: _sf(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "A therapist will reach out within 24 hours to schedule your\nWeek ${widget.week} check-in.",
              textAlign: TextAlign.center,
              style: _sf(
                fontSize: 13,
                color: BloomColors.textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text('Done', style: _sf(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AppointmentBookingSheet extends StatefulWidget {
  final int week;
  final Color color;
  const _AppointmentBookingSheet({required this.week, required this.color});

  @override
  State<_AppointmentBookingSheet> createState() =>
      _AppointmentBookingSheetState();
}

class _AppointmentBookingSheetState extends State<_AppointmentBookingSheet> {
  int? _selectedDay;
  int? _selectedSlot;
  bool _confirmed = false;

  static const _slots = ['9:00 AM', '11:30 AM', '2:00 PM', '4:30 PM'];

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    final now = DateTime.now();
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          if (!_confirmed) ...[
            Text(
              'Book Your Appointment',
              style: _sf(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Week ${widget.week} prenatal check-in',
              style: _sf(fontSize: 13, color: BloomColors.textMuted),
            ),
            const SizedBox(height: 20),
            Text(
              'Choose a day',
              style: _sf(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 68,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 7,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final day = now.add(Duration(days: i));
                  final selected = _selectedDay == i;
                  const weekday = [
                    'Mon',
                    'Tue',
                    'Wed',
                    'Thu',
                    'Fri',
                    'Sat',
                    'Sun',
                  ];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedDay = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 52,
                      decoration: BoxDecoration(
                        color: selected ? color : color.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            weekday[day.weekday - 1],
                            style: _sf(
                              fontSize: 11,
                              color: selected
                                  ? Colors.white70
                                  : BloomColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${day.day}',
                            style: _sf(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: selected
                                  ? Colors.white
                                  : BloomColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Choose a time',
              style: _sf(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(_slots.length, (i) {
                final selected = _selectedSlot == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedSlot = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? color : color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _slots[i],
                      style: _sf(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : BloomColors.textDark,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_selectedDay != null && _selectedSlot != null)
                    ? () => setState(() => _confirmed = true)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  'Confirm Appointment',
                  style: _sf(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ] else ...[
            const Center(child: Text('✅', style: TextStyle(fontSize: 48))),
            const SizedBox(height: 12),
            Text(
              'Appointment booked!',
              textAlign: TextAlign.center,
              style: _sf(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "We'll send you a reminder before your visit.",
              textAlign: TextAlign.center,
              style: _sf(
                fontSize: 13,
                color: BloomColors.textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text('Done', style: _sf(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Pattern types & painters ──────────────────────────────────────────────
enum _PatternType { dots, rings, wave, molecule, burst, zigzag }

CustomPainter _patternPainter(_PatternType type, Color color) {
  switch (type) {
    case _PatternType.dots:
      return _DotsPainter(color);
    case _PatternType.rings:
      return _RingsPainter(color);
    case _PatternType.wave:
      return _WavePainter(color);
    case _PatternType.molecule:
      return _MoleculePainter(color);
    case _PatternType.burst:
      return _BurstPainter(color);
    case _PatternType.zigzag:
      return _ZigzagPainter(color);
  }
}

class _DotsPainter extends CustomPainter {
  final Color color;
  _DotsPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final points = [
      Offset(size.width * 0.2, size.height * 0.25),
      Offset(size.width * 0.7, size.height * 0.2),
      Offset(size.width * 0.5, size.height * 0.5),
      Offset(size.width * 0.25, size.height * 0.75),
      Offset(size.width * 0.8, size.height * 0.7),
    ];
    const radii = [2.5, 1.8, 3.0, 2.0, 1.5];
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], radii[i], paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RingsPainter extends CustomPainter {
  final Color color;
  _RingsPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(center, size.width * 0.22, paint);
    paint.color = color.withValues(alpha: 0.6);
    canvas.drawCircle(center, size.width * 0.36, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WavePainter extends CustomPainter {
  final Color color;
  _WavePainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final path = Path()..moveTo(0, size.height * 0.65);
    for (double x = 0; x <= size.width; x += 2) {
      final y =
          size.height * 0.65 +
          sin(x / size.width * 2 * pi * 1.5) * size.height * 0.12;
      path.lineTo(x, y);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MoleculePainter extends CustomPainter {
  final Color color;
  _MoleculePainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final nodes = [
      Offset(size.width * 0.3, size.height * 0.3),
      Offset(size.width * 0.7, size.height * 0.25),
      Offset(size.width * 0.5, size.height * 0.6),
      Offset(size.width * 0.75, size.height * 0.75),
    ];
    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 1.2;
    canvas.drawLine(nodes[0], nodes[1], linePaint);
    canvas.drawLine(nodes[1], nodes[2], linePaint);
    canvas.drawLine(nodes[2], nodes[3], linePaint);
    final dotPaint = Paint()..color = color;
    for (final n in nodes) {
      canvas.drawCircle(n, 2.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BurstPainter extends CustomPainter {
  final Color color;
  _BurstPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    const rays = 8;
    for (int i = 0; i < rays; i++) {
      final angle = (2 * pi / rays) * i;
      final inner = Offset(
        center.dx + cos(angle) * size.width * 0.28,
        center.dy + sin(angle) * size.height * 0.28,
      );
      final outer = Offset(
        center.dx + cos(angle) * size.width * 0.44,
        center.dy + sin(angle) * size.height * 0.44,
      );
      canvas.drawLine(inner, outer, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ZigzagPainter extends CustomPainter {
  final Color color;
  _ZigzagPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(0, h * 0.6)
      ..lineTo(w * 0.25, h * 0.6)
      ..lineTo(w * 0.35, h * 0.15)
      ..lineTo(w * 0.45, h * 0.85)
      ..lineTo(w * 0.55, h * 0.6)
      ..lineTo(w, h * 0.6);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _GrowthRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  _GrowthRingPainter(this.progress, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;
    final bgPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, bgPaint);
    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GrowthRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// Friendly growing-baby illustration (ref: cute blob mascot style)
class _BabyCharacterPainter extends CustomPainter {
  final double progress; // 0..1
  final Color color;
  _BabyCharacterPainter(this.progress, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = 0.4 + progress * 0.6;
    final center = Offset(size.width / 2, size.height / 2 + 6);

    // faint outer guide circle showing full-term size
    final guidePaint = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width / 2 - 4,
      guidePaint,
    );

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.translate(-center.dx, -center.dy);

    // body blob
    final bodyPaint = Paint()..color = color.withValues(alpha: 0.9);
    final path = Path();
    path.moveTo(center.dx - 32, center.dy + 6);
    path.cubicTo(
      center.dx - 46,
      center.dy + 34,
      center.dx - 24,
      center.dy + 56,
      center.dx,
      center.dy + 52,
    );
    path.cubicTo(
      center.dx + 28,
      center.dy + 48,
      center.dx + 40,
      center.dy + 20,
      center.dx + 26,
      center.dy - 4,
    );
    path.cubicTo(
      center.dx + 20,
      center.dy - 20,
      center.dx - 20,
      center.dy - 18,
      center.dx - 32,
      center.dy + 6,
    );
    path.close();
    canvas.drawPath(path, bodyPaint);

    // head
    canvas.drawCircle(Offset(center.dx - 4, center.dy - 28), 22, bodyPaint);

    // face — cute closed eyes + smile (mascot style)
    final facePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(center.dx - 12, center.dy - 28),
        radius: 4,
      ),
      0.2,
      2.7,
      false,
      facePaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(center.dx + 4, center.dy - 28), radius: 4),
      0.2,
      2.7,
      false,
      facePaint,
    );
    final smilePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(center.dx - 4, center.dy - 20), radius: 6),
      0.3,
      2.5,
      false,
      smilePaint,
    );

    // little cheeks
    final cheekPaint = Paint()..color = Colors.white.withValues(alpha: 0.35);
    canvas.drawCircle(Offset(center.dx - 20, center.dy - 22), 3.2, cheekPaint);
    canvas.drawCircle(Offset(center.dx + 12, center.dy - 22), 3.2, cheekPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BabyCharacterPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _MoonPainter extends CustomPainter {
  final Color color;
  _MoonPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.18);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    canvas.drawCircle(center, radius, paint);
    final cutPaint = Paint()..color = BloomColors.scaffoldBg;
    canvas.drawCircle(
      Offset(center.dx + radius * 0.45, center.dy - radius * 0.15),
      radius * 0.85,
      cutPaint,
    );
    final starPaint = Paint()..color = color.withValues(alpha: 0.4);
    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 0.75),
      2,
      starPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.9),
      1.4,
      starPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MoodWavePainter extends CustomPainter {
  final Color color;
  _MoodWavePainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final path = Path()..moveTo(0, size.height * 0.5);
    final points = [0.5, 0.2, 0.7, 0.35, 0.6, 0.15, 0.5];
    for (var i = 0; i < points.length; i++) {
      final x = size.width * (i / (points.length - 1));
      final y = size.height * points[i];
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);

    final dotPaint = Paint()..color = color;
    for (var i = 0; i < points.length; i++) {
      final x = size.width * (i / (points.length - 1));
      final y = size.height * points[i];
      canvas.drawCircle(Offset(x, y), 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Soft, floating gradient blobs for the overview hero card
class _SoftBlobsPainter extends CustomPainter {
  final Color color;
  _SoftBlobsPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()..color = color.withValues(alpha: 0.10);
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.15),
      size.width * 0.28,
      p1,
    );
    final p2 = Paint()..color = const Color(0xFF6BCB9B).withValues(alpha: 0.10);
    canvas.drawCircle(
      Offset(size.width * 0.1, size.height * 0.9),
      size.width * 0.24,
      p2,
    );
    final p3 = Paint()..color = const Color(0xFFB07FD4).withValues(alpha: 0.08);
    canvas.drawCircle(
      Offset(size.width * 0.75, size.height * 0.85),
      size.width * 0.18,
      p3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Subtle background blobs behind the app bar hero
class _BlobBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()..color = Colors.white.withValues(alpha: 0.08);
    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 0.2),
      size.width * 0.22,
      p1,
    );
    final p2 = Paint()..color = Colors.white.withValues(alpha: 0.06);
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.75),
      size.width * 0.3,
      p2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Header badge (icon/emoji + vector pattern) ────────────────────────────
class _HeaderBadge extends StatelessWidget {
  final IconData icon;
  final String? emoji;
  final Color color;
  final _PatternType pattern;
  const _HeaderBadge({
    required this.icon,
    required this.color,
    required this.pattern,
    this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: ClipOval(
              child: CustomPaint(
                painter: _patternPainter(
                  pattern,
                  Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
          emoji != null
              ? Text(emoji!, style: const TextStyle(fontSize: 20))
              : Icon(icon, color: Colors.white, size: 20),
        ],
      ),
    );
  }
}

// ─── Pulsing icon (used for Red Flags) ─────────────────────────────────────
class _PulsingIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  const _PulsingIcon({required this.icon, required this.color});

  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<_PulsingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1 + _controller.value * 0.15;
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: widget.color.withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(widget.icon, color: widget.color, size: 22),
      ),
    );
  }
}

// ─── Reusable Section Card ─────────────────────────────────────────────────
class _SectionCard extends StatefulWidget {
  final String title;
  final Color color;
  final IconData? icon;
  final String? emoji;
  final _PatternType pattern;
  final Widget child;
  final Widget? headerOverride;

  const _SectionCard({
    required this.title,
    required this.color,
    required this.pattern,
    required this.child,
    this.icon,
    this.emoji,
    this.headerOverride,
  });

  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [widget.color, widget.color.withValues(alpha: 0.25)],
              ),
            ),
          ),
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  widget.headerOverride ??
                      _HeaderBadge(
                        icon: widget.icon ?? Icons.info_outline,
                        emoji: widget.emoji,
                        color: widget.color,
                        pattern: widget.pattern,
                      ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: _sf(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: BloomColors.textDark,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0 : -0.25,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.expand_more, color: widget.color),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            firstChild: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: widget.child,
            ),
            secondChild: const SizedBox.shrink(),
            crossFadeState: _expanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
          ),
        ],
      ),
    );
  }
}

// ─── Myth/Fact Card ────────────────────────────────────────────────────────
class _MythFactCard extends StatelessWidget {
  final String label;
  final String text;
  final Color color;
  final IconData icon;

  const _MythFactCard({
    required this.label,
    required this.text,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: _sf(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: color,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: _sf(
                    fontSize: 14,
                    color: BloomColors.textDark,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
