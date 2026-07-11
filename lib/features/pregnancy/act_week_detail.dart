import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/pregnancy_week_detail.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';

class WeekDetailScreen extends StatefulWidget {
  final BloomState state;
  final int week;

  const WeekDetailScreen({Key? key, required this.state, required this.week}) : super(key: key);

  @override
  State<WeekDetailScreen> createState() => _WeekDetailScreenState();
}

class _WeekDetailScreenState extends State<WeekDetailScreen> {
  PregnancyWeekDetail? _detail;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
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

  // Trimester color palette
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
                Text('📋', style: TextStyle(fontSize: 64)),
                const SizedBox(height: 16),
                Text(
                  'No details yet for Week ${widget.week}',
                  style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: BloomColors.textDark),
                ),
                const SizedBox(height: 8),
                Text(
                  'Check back soon — our team is adding content!',
                  style: GoogleFonts.outfit(color: BloomColors.textMuted),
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
    return CustomScrollView(
      slivers: [
        _buildAppBar(d),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Baby size hero card
              _buildSizeCard(d),
              const SizedBox(height: 16),

              // Text sections
              if (d.overview != null) _buildTextSection('🌟 Overview', d.overview!, _trimesterColor),
              if (d.babyDevelopment != null) _buildTextSection('👶 Baby Development', d.babyDevelopment!, const Color(0xFFFF7E98)),
              if (d.mothersBody != null) _buildTextSection('🌺 Mother\'s Body', d.mothersBody!, const Color(0xFFB07FD4)),
              if (d.hormones != null) _buildTextSection('🔬 Hormones', d.hormones!, const Color(0xFF6BBFB5)),
              if (d.symptoms.isNotEmpty) _buildListSection('💫 Symptoms', d.symptoms, const Color(0xFFFF9950)),
              if (d.nutrition != null) _buildTextSection('🥗 Nutrition', d.nutrition!, const Color(0xFF6BCB9B)),
              if (d.exercise != null) _buildTextSection('🏃 Exercise', d.exercise!, const Color(0xFF5BA4CF)),
              if (d.sleep != null) _buildTextSection('😴 Sleep', d.sleep!, const Color(0xFFB07FD4)),
              if (d.mentalHealth != null) _buildTextSection('🧠 Mental Health', d.mentalHealth!, const Color(0xFFE85D75)),
              if (d.sexAndIntimacy != null) _buildTextSection('💑 Sex & Intimacy', d.sexAndIntimacy!, const Color(0xFFFF7E98)),
              if (d.lifestyle != null) _buildTextSection('🌿 Lifestyle', d.lifestyle!, const Color(0xFF6BCB9B)),
              if (d.medicalCare != null) _buildTextSection('🏥 Medical Care', d.medicalCare!, const Color(0xFF5BA4CF)),
              if (d.specialConditions != null) _buildTextSection('⚠️ Special Conditions', d.specialConditions!, const Color(0xFFFF9950)),
              if (d.checklist.isNotEmpty) _buildChecklistSection(d.checklist),
              if (d.shopping.isNotEmpty) _buildListSection('🛍️ Shopping List', d.shopping, const Color(0xFFB07FD4)),
              if (d.partnerTips != null) _buildTextSection('🤝 Partner Tips', d.partnerTips!, const Color(0xFF6BBFB5)),
              if (d.faq.isNotEmpty) _buildFaqSection(d.faq),
              if (d.mythVsFact.isNotEmpty) _buildMythVsFactSection(d.mythVsFact),
              if (d.redFlags.isNotEmpty) _buildRedFlagsSection(d.redFlags),
              if (d.references.isNotEmpty) _buildReferencesSection(d.references),
            ]),
          ),
        ),
      ],
    );
  }

  SliverAppBar _buildAppBar(PregnancyWeekDetail? d) {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: _trimesterColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'Week ${widget.week}',
          style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_trimesterColor, _trimesterColor.withValues(alpha: 0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 12),
                Text(
                  d?.fruitEmoji ?? '🤰',
                  style: const TextStyle(fontSize: 56),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _trimesterLabel,
                    style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSizeCard(PregnancyWeekDetail d) {
    final hasSize = d.babyLengthCm != null || d.babyWeightG != null;
    if (d.fruitSizeName == null && !hasSize) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: _trimesterColor.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: _trimesterLight,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(d.fruitEmoji ?? '🍑', style: const TextStyle(fontSize: 36)),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your baby this week',
                  style: GoogleFonts.outfit(fontSize: 13, color: BloomColors.textMuted),
                ),
                if (d.fruitSizeName != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Size of a ${d.fruitSizeName}',
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: BloomColors.textDark),
                  ),
                ],
                const SizedBox(height: 8),
                if (d.babyLengthCm != null || d.babyWeightG != null)
                  Row(
                    children: [
                      if (d.babyLengthCm != null)
                        _buildStatChip('📏 ${d.babyLengthCm!.toStringAsFixed(1)} cm', _trimesterColor),
                      if (d.babyLengthCm != null && d.babyWeightG != null) const SizedBox(width: 8),
                      if (d.babyWeightG != null)
                        _buildStatChip('⚖️ ${d.babyWeightG! < 1000 ? '${d.babyWeightG!.toStringAsFixed(0)}g' : '${(d.babyWeightG! / 1000).toStringAsFixed(2)}kg'}', _trimesterColor),
                    ],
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
      child: Text(label, style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
    );
  }

  Widget _buildTextSection(String title, String content, Color color) {
    return _SectionCard(
      title: title,
      color: color,
      child: Text(
        content,
        style: GoogleFonts.outfit(fontSize: 15, color: BloomColors.textDark, height: 1.7),
      ),
    );
  }

  Widget _buildListSection(String title, List<String> items, Color color) {
    return _SectionCard(
      title: title,
      color: color,
      child: Column(
        children: items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 6),
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(item, style: GoogleFonts.outfit(fontSize: 15, color: BloomColors.textDark, height: 1.5))),
            ],
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildChecklistSection(List<String> items) {
    return _SectionCard(
      title: '✅ Checklist',
      color: const Color(0xFF6BCB9B),
      child: Column(
        children: items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF6BCB9B), width: 2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.check, size: 14, color: Color(0xFF6BCB9B)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(item, style: GoogleFonts.outfit(fontSize: 15, color: BloomColors.textDark, height: 1.5))),
            ],
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildFaqSection(List<Map<String, String>> faq) {
    return _SectionCard(
      title: '❓ FAQ',
      color: const Color(0xFF5BA4CF),
      child: Column(
        children: faq.map((item) => _FaqTile(
          question: item['q'] ?? '',
          answer: item['a'] ?? '',
          color: const Color(0xFF5BA4CF),
        )).toList(),
      ),
    );
  }

  Widget _buildMythVsFactSection(List<Map<String, String>> items) {
    return _SectionCard(
      title: '💡 Myth vs Fact',
      color: const Color(0xFFFF9950),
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
                if (entry.key < items.length - 1) const Divider(height: 32),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRedFlagsSection(List<String> items) {
    return _SectionCard(
      title: '🚨 Red Flags — When to Call Your Doctor',
      color: const Color(0xFFE85D75),
      child: Column(
        children: items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_rounded, color: Color(0xFFE85D75), size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(item, style: GoogleFonts.outfit(fontSize: 15, color: BloomColors.textDark, height: 1.5))),
            ],
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildReferencesSection(List<Map<String, String>> refs) {
    return _SectionCard(
      title: '📚 References',
      color: Colors.grey,
      child: Column(
        children: refs.map((ref) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.link, color: Colors.grey, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ref['title'] ?? ref['url'] ?? '',
                  style: GoogleFonts.outfit(fontSize: 14, color: Colors.grey[700], decoration: TextDecoration.underline),
                ),
              ),
            ],
          ),
        )).toList(),
      ),
    );
  }
}

// ─── Reusable Section Card ─────────────────────────────────────────────────
class _SectionCard extends StatefulWidget {
  final String title;
  final Color color;
  final Widget child;

  const _SectionCard({required this.title, required this.color, required this.child});

  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: BloomColors.textDark),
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
            crossFadeState: _expanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
          ),
        ],
      ),
    );
  }
}

// ─── FAQ Accordion Tile ────────────────────────────────────────────────────
class _FaqTile extends StatefulWidget {
  final String question;
  final String answer;
  final Color color;

  const _FaqTile({required this.question, required this.answer, required this.color});

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.question,
                      style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: BloomColors.textDark),
                    ),
                  ),
                  Icon(_open ? Icons.remove : Icons.add, color: widget.color, size: 20),
                ],
              ),
            ),
          ),
          if (_open)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                widget.answer,
                style: GoogleFonts.outfit(fontSize: 14, color: BloomColors.textMuted, height: 1.6),
              ),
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

  const _MythFactCard({required this.label, required this.text, required this.color, required this.icon});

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
                Text(label, style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: color, letterSpacing: 1.2)),
                const SizedBox(height: 4),
                Text(text, style: GoogleFonts.outfit(fontSize: 14, color: BloomColors.textDark, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
