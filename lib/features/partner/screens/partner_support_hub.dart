import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../state/bloom_state.dart';
import 'package:provider/provider.dart';

class PartnerSupportHub extends StatefulWidget {
  const PartnerSupportHub({Key? key}) : super(key: key);
  @override
  State<PartnerSupportHub> createState() => _PartnerSupportHubState();
}

class _PartnerSupportHubState extends State<PartnerSupportHub> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  static const _kPurple = Color(0xFF7C3AED);

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  String get _phase => context.read<BloomState>().partner.partnerData?.cyclePhase.toLowerCase() ?? 'luteal';
  String get _name => context.read<BloomState>().partner.partnerName ?? 'her';

  Map<String, List<_SupportItem>> get _tips => {
    'period': [
      _SupportItem('💊', 'Offer pain relief', 'Ask if she needs ibuprofen or naproxen before she has to ask.'),
      _SupportItem('🛋️', 'Give her space & comfort', 'Set up a cosy spot with blankets, a hot water bottle and no pressure.'),
      _SupportItem('🍫', 'Bring her cravings', 'Chocolate, salty snacks, or whatever she loves. Do not ask — just bring.'),
      _SupportItem('📺', 'Watch her shows', 'Skip the action movie. Watch what she wants, without complaining.'),
      _SupportItem('💬', 'Check in gently', '"How are you feeling?" goes a long way. Then actually listen.'),
    ],
    'follicular': [
      _SupportItem('🌿', 'Plan something fun', "Her energy is rising — suggest an outing, date, or adventure."),
      _SupportItem('💪', 'Support her goals', "She's motivated. Encourage her projects and fitness goals."),
      _SupportItem('🗣️', 'Have the big conversations', "Clarity and optimism are high — great time to talk about plans."),
      _SupportItem('🌸', 'Celebrate her', "Tell her she looks amazing. She will feel it and believe it this week."),
    ],
    'ovulation': [
      _SupportItem('❤️', 'Plan a date night', "She's at her social peak — make it special."),
      _SupportItem('🎁', 'Surprise her', "A small gift or gesture hits different this week."),
      _SupportItem('🗺️', 'Try something new together', "She's open to new experiences. Suggest something adventurous."),
      _SupportItem('🤝', 'Be present', "Quality time matters more than grand gestures."),
    ],
    'luteal': [
      _SupportItem('🧘', 'Give extra patience', "Mood swings are hormonal, not personal. Stay calm."),
      _SupportItem('🫂', 'Hug without reason', "Physical comfort is powerful during the luteal phase."),
      _SupportItem('🍵', 'Make her tea', "Chamomile or ginger can ease bloating and cramps."),
      _SupportItem('🙊', 'Listen more, fix less', "She doesn't always want a solution — just to be heard."),
      _SupportItem('🌙', 'Protect her sleep', "Turn off lights early, keep noise down. Sleep is crucial now."),
    ]};

  List<_SupportItem> get _gifts => [
    _SupportItem('💐', 'Fresh flowers', 'Always appreciated, no occasion needed.'),
    _SupportItem('🛁', 'Bath salts or bombs', 'A relaxing soak is perfect during PMS or period phase.'),
    _SupportItem('🧴', 'Skincare set', 'A face mask or moisturiser shows you pay attention.'),
    _SupportItem('📚', 'Her favourite book', 'Or a new one in her favourite genre.'),
    _SupportItem('🎧', 'Spotify Premium', 'Music helps her through every phase.'),
    _SupportItem('☕', 'Her favourite café order', 'Show up with it unannounced.'),
    _SupportItem('🎬', 'Movie night kit', 'Snacks, candles, her choice of film — no negotiation.'),
  ];

  List<_SupportItem> get _avoid => [
    _SupportItem('🚫', '"You\'re being emotional"', 'Never invalidate her feelings, even if they seem intense.'),
    _SupportItem('🚫', '"Is it that time of month?"', 'Condescending and dismissive. Never say this.'),
    _SupportItem('🚫', '"Just relax"', 'This never helps. Offer solutions, not dismissals.'),
    _SupportItem('🚫', 'Ignoring her pain', 'Period cramps can be genuinely debilitating. Take them seriously.'),
    _SupportItem('🚫', 'Being visibly annoyed', 'Your frustration makes everything harder for her.'),
  ];

  List<_SupportItem> get _activities => [
    _SupportItem('🧘', 'Yoga together', 'Look up a beginner couple yoga video. She will love it.'),
    _SupportItem('🚶', 'Evening walks', 'Gentle movement is great for PMS and mood.'),
    _SupportItem('🍳', 'Cook together', 'Pick a recipe and make it a date.'),
    _SupportItem('🎮', 'Game night', 'Board games or co-op video games. Low-effort, high-fun.'),
    _SupportItem('📸', 'Photo walk', 'Go somewhere pretty and take photos together.'),
    _SupportItem('📖', 'Read the same book', 'Then discuss. It builds emotional intimacy.'),
  ];

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final phaseTips = _tips[_phase] ?? _tips['luteal']!;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            backgroundColor: _kPurple,
            foregroundColor: Colors.white,
            pinned: true,
            title: Text('Support Hub', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: Colors.white)),
            bottom: TabBar(
              controller: _tabs,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white.withValues(alpha: 0.5),
              indicatorColor: Colors.white,
              labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13),
              tabs: const [Tab(text: 'Tips'), Tab(text: 'Gifts'), Tab(text: 'Avoid'), Tab(text: 'Activities')],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            _buildList(phaseTips, header: 'How to support $_name during her ${_phase} phase'),
            _buildList(_gifts, header: 'Gift ideas she will love'),
            _buildList(_avoid, header: 'Things to avoid saying or doing', isWarning: true),
            _buildList(_activities, header: 'Activities to do together'),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<_SupportItem> items, {required String header, bool isWarning = false}) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: isWarning ? const Color(0xFFFFF3CD) : const Color(0xFFF0ECFF), borderRadius: BorderRadius.circular(16)),
          child: Text(header, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: isWarning ? const Color(0xFF92400E) : _kPurple)),
        ),
        const SizedBox(height: 16),
        ...items.map((item) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4))]),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.title, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF1E1B2E))),
              const SizedBox(height: 4),
              Text(item.desc, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: const Color(0xFF6B7280), height: 1.5)),
            ])),
          ]),
        )),
      ],
    );
  }
}

class _SupportItem {
  final String emoji;
  final String title;
  final String desc;
  const _SupportItem(this.emoji, this.title, this.desc);
}
