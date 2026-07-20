import 'package:flutter/material.dart';
import '../../models/yoga_models.dart';

class PoseDetailScreen extends StatefulWidget {
  final YogaExercise exercise;
  final String? phaseSuitability; // current user phase

  const PoseDetailScreen({
    Key? key,
    required this.exercise,
    this.phaseSuitability,
  }) : super(key: key);

  @override
  State<PoseDetailScreen> createState() => _PoseDetailScreenState();
}

class _PoseDetailScreenState extends State<PoseDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  bool _mistakesExpanded = false;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Column(
              children: [
                _buildTabBar(),
                _buildTabContent(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: const Color(0xFFFFF0E6),
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back, color: Colors.black),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: GestureDetector(
            onTap: () {},
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.bookmark_border, color: Colors.black),
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          color: const Color(0xFFFFF0E6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 60),
              Text(widget.exercise.illustration,
                  style: const TextStyle(fontSize: 90)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _difficultyBadge('Intermediate'),
                  const SizedBox(width: 8),
                  _holdBadge(),
                ],
              ),
            ],
          ),
        ),
        title: Text(
          widget.exercise.title,
          style: const TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
    );
  }

  Widget _difficultyBadge(String level) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFB07FD4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(level,
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _holdBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 14, color: Colors.black54),
          const SizedBox(width: 4),
          Text(
            '${widget.exercise.durationSeconds}s hold',
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabCtrl,
        labelColor: const Color(0xFFB07FD4),
        unselectedLabelColor: Colors.black54,
        indicatorColor: const Color(0xFFB07FD4),
        indicatorWeight: 3,
        tabs: const [
          Tab(text: 'Overview'),
          Tab(text: 'Muscles'),
          Tab(text: 'Safety'),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    return SizedBox(
      height: 800,
      child: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildOverviewTab(),
          _buildMusclesTab(),
          _buildSafetyTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Instructions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            widget.exercise.instructions,
            style: const TextStyle(
                fontSize: 15, color: Colors.black87, height: 1.7),
          ),
          const SizedBox(height: 20),
          const Text('Benefits',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ..._benefits.map((b) => _benefitRow(b)),
          const SizedBox(height: 20),
          const Text('Breathing',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _breathingCard(),
          const SizedBox(height: 20),
          const Text('Common Mistakes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _mistakesAccordion(),
          const SizedBox(height: 20),
          const Text('Variations',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _variationCard(
                  '🌱',
                  'Beginner',
                  'Use a block under hips for support',
                  const Color(0xFFDCEFD3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _variationCard(
                  '⚡',
                  'Advanced',
                  'Extend arms overhead for a deeper stretch',
                  const Color(0xFFD9C7F0),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static const _benefits = [
    'Improves spinal flexibility and posture',
    'Releases tension in hips and lower back',
    'Calms the nervous system',
    'Stretches thighs and ankles',
  ];

  Widget _benefitRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: Color(0xFFDCEFD3),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, size: 14, color: Color(0xFF4CAF50)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: 14, color: Colors.black87)),
          ),
        ],
      ),
    );
  }

  Widget _breathingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F0FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Text('🌬️', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Breathing Pattern',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _breatheChip('Inhale 4s', const Color(0xFFDCEFD3)),
                    const SizedBox(width: 6),
                    _breatheChip('Hold 4s', const Color(0xFFFFF0E6)),
                    const SizedBox(width: 6),
                    _breatheChip('Exhale 6s', const Color(0xFFFFD1D9)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _breatheChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style: const TextStyle(fontSize: 11)),
    );
  }

  Widget _mistakesAccordion() {
    return GestureDetector(
      onTap: () => setState(() => _mistakesExpanded = !_mistakesExpanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBE6),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded,
                    color: Color(0xFFFF9800), size: 20),
                const SizedBox(width: 8),
                const Expanded(
                    child: Text('Common Mistakes',
                        style: TextStyle(fontWeight: FontWeight.bold))),
                Icon(
                  _mistakesExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.black54,
                ),
              ],
            ),
            if (_mistakesExpanded) ...[
              const SizedBox(height: 12),
              ...[
                'Rounding the spine — keep it neutral',
                'Holding breath — breathe deeply throughout',
                'Forcing the position — ease into it slowly',
              ].map((m) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('•  ',
                            style: TextStyle(
                                color: Color(0xFFFF9800), fontSize: 14)),
                        Expanded(
                            child: Text(m,
                                style: const TextStyle(
                                    fontSize: 13, color: Colors.black87))),
                      ],
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _variationCard(
      String emoji, String label, String desc, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 8),
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(desc,
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildMusclesTab() {
    final muscles = [
      ('🦵', 'Quadriceps', 'Primary'),
      ('🍑', 'Glutes', 'Primary'),
      ('🧘', 'Hip Flexors', 'Secondary'),
      ('💪', 'Core', 'Secondary'),
      ('🦶', 'Calves', 'Stabilizer'),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0E6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(widget.exercise.illustration,
                  style: const TextStyle(fontSize: 80)),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Targeted Muscles',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...muscles.map((m) => _muscleRow(m.$1, m.$2, m.$3)),
        ],
      ),
    );
  }

  Widget _muscleRow(String emoji, String name, String type) {
    final color = type == 'Primary'
        ? const Color(0xFFB07FD4)
        : type == 'Secondary'
            ? const Color(0xFFFCAE68)
            : const Color(0xFF6BCB9B);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(name,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 15)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(type,
                style: TextStyle(
                    fontSize: 12, color: color, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Phase Suitability',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _phasePill('🩸 Menstrual', const Color(0xFFFFD1D9), true),
              _phasePill('🌱 Follicular', const Color(0xFFDCEFD3), true),
              _phasePill('✨ Ovulation', const Color(0xFFD9C7F0), true),
              _phasePill('🍂 Luteal', const Color(0xFFFBE4D6), true),
              _phasePill('🤰 Pregnancy', const Color(0xFFE2F0CB), false),
              _phasePill('👶 Postpartum', const Color(0xFFFFDAC1), true),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Contraindications',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _contraindicationCard(
              'Avoid if you have severe knee injuries or pain'),
          const SizedBox(height: 8),
          _contraindicationCard(
              'Not recommended in late pregnancy (3rd trimester)'),
          const SizedBox(height: 8),
          _contraindicationCard(
              'Consult doctor if recovering from hip surgery'),
          const SizedBox(height: 24),
          const Text('Pregnancy Notes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE2F0CB),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('🤰', style: TextStyle(fontSize: 28)),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Modify by placing a bolster under hips. Avoid during 3rd trimester. Always listen to your body.',
                    style: TextStyle(fontSize: 14, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _phasePill(String label, Color color, bool suitable) {
    return Opacity(
      opacity: suitable ? 1.0 : 0.5,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: suitable ? color : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500)),
            const SizedBox(width: 4),
            Icon(
              suitable ? Icons.check_circle_outline : Icons.cancel_outlined,
              size: 14,
              color: suitable ? Colors.green : Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Widget _contraindicationCard(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.block_outlined,
              color: Color(0xFFE85D75), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: 13, color: Colors.black87)),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Color(0xFFB07FD4)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Add to Plan',
                  style: TextStyle(color: Color(0xFFB07FD4))),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB07FD4),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('Got It',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
