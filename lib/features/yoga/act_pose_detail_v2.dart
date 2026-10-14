import 'package:flutter/material.dart';
import '../../models/yoga_models.dart';

/// Rich pose detail screen (V2) showing sanskrit, body focus chips,
/// step-by-step guide, breathing instructions, and modifications
class PoseDetailV2Screen extends StatefulWidget {
  final YogaPose pose;

  const PoseDetailV2Screen({Key? key, required this.pose}) : super(key: key);

  @override
  State<PoseDetailV2Screen> createState() => _PoseDetailV2ScreenState();
}

class _PoseDetailV2ScreenState extends State<PoseDetailV2Screen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Color _difficultyColor() {
    switch (widget.pose.difficulty) {
      case 'Beginner':     return const Color(0xFF26de81);
      case 'Intermediate': return const Color(0xFFFFCA57);
      case 'Advanced':     return const Color(0xFFFF6B8A);
      default:             return const Color(0xFF9D88E3);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pose = widget.pose;
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Sliver App Bar ─────────────────────────────────
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: const Color(0xFFFFF0E6),
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: const Icon(Icons.arrow_back, color: Colors.black),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFFF0E6), Color(0xFFFFDDD5)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 80),
                    if (pose.imageUrl != null && pose.imageUrl!.isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(pose.imageUrl!, height: 120, width: 120, fit: BoxFit.cover),
                      )
                    else
                      Text(pose.emoji, style: const TextStyle(fontSize: 72)),
                    const SizedBox(height: 12),
                    Text(pose.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
                    if (pose.sanskrit.isNotEmpty)
                      Text(pose.sanskrit, style: const TextStyle(fontSize: 15, color: Color(0xFF9D88E3), fontStyle: FontStyle.italic)),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Badges row ─────────────────────────────────
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _badge(pose.difficulty, _difficultyColor()),
                      _badge('${pose.durationSeconds}s', const Color(0xFF54A0FF)),
                      if (pose.category.isNotEmpty) _badge(pose.category, const Color(0xFF9D88E3)),
                      if (pose.isPeriodSafe) _badge('🩸 Period Safe', const Color(0xFFFF6B8A)),
                      if (pose.isPregnancySafe) _badge('🤰 Pregnancy Safe', const Color(0xFF26de81)),
                    ],
                  ),
                ),

                // ── Body Focus chips ───────────────────────────
                if (pose.bodyFocus.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Text('Body Focus', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: pose.bodyFocus.map((f) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF9D88E3).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(f, style: const TextStyle(fontSize: 12, color: Color(0xFF7551D4), fontWeight: FontWeight.w500)),
                      )).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // ── Best Phase ─────────────────────────────────
                if (pose.bestPhase.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Row(
                      children: [
                        const Text('Best in: ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        ...pose.bestPhase.map((p) => Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B8A).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(p, style: const TextStyle(fontSize: 12, color: Color(0xFFFF6B8A), fontWeight: FontWeight.w500)),
                        )),
                      ],
                    ),
                  ),

                // ── Tab Bar ────────────────────────────────────
                Container(
                  color: Colors.white,
                  child: TabBar(
                    controller: _tabCtrl,
                    labelColor: const Color(0xFF9D88E3),
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: const Color(0xFF9D88E3),
                    tabs: const [
                      Tab(text: 'Overview'),
                      Tab(text: 'How To'),
                      Tab(text: 'Tips'),
                    ],
                  ),
                ),
                const SizedBox(height: 4),

                // ── Tab Content ────────────────────────────────
                SizedBox(
                  height: 500,
                  child: TabBarView(
                    controller: _tabCtrl,
                    children: [
                      _buildOverviewTab(pose),
                      _buildHowToTab(pose),
                      _buildTipsTab(pose),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(YogaPose pose) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pose.benefits.isNotEmpty) ...[
            _sectionHeader('✨ Benefits'),
            ...pose.benefits.map((b) => _bulletItem(b, const Color(0xFF26de81))),
            const SizedBox(height: 16),
          ],
          if (pose.avoidIf.isNotEmpty) ...[
            _sectionHeader('⚠️ Avoid If'),
            ...pose.avoidIf.map((a) => _bulletItem(a, const Color(0xFFFF6B8A))),
          ],
        ],
      ),
    );
  }

  Widget _buildHowToTab(YogaPose pose) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pose.breathing.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF9D88E3).withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Text('💨', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 10),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Breathing', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      Text(pose.breathing, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ],
                  )),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (pose.steps.isNotEmpty) ...[
            _sectionHeader('Step by Step'),
            ...pose.steps.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(color: Color(0xFF9D88E3), shape: BoxShape.circle),
                    child: Center(child: Text('${e.key + 1}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(e.value, style: const TextStyle(fontSize: 14, height: 1.4)),
                  )),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildTipsTab(YogaPose pose) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pose.tips.isNotEmpty) ...[
            _sectionHeader('💡 Tips'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFCA57).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFCA57).withOpacity(0.3)),
              ),
              child: Text(pose.tips, style: const TextStyle(fontSize: 14, height: 1.5)),
            ),
            const SizedBox(height: 20),
          ],
          if (pose.modification.isNotEmpty) ...[
            _sectionHeader('🔧 Modification'),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF54A0FF).withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF54A0FF).withOpacity(0.3)),
              ),
              child: Text(pose.modification, style: const TextStyle(fontSize: 14, height: 1.5)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
  );

  Widget _bulletItem(String text, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(top: 5, right: 10),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14, height: 1.4))),
      ],
    ),
  );

  Widget _badge(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
  );
}
