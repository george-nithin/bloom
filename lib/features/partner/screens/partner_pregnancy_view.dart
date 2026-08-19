import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../state/bloom_state.dart';
import '../../../models/partner_model.dart';
import 'package:provider/provider.dart';

class PartnerPregnancyView extends StatelessWidget {
  const PartnerPregnancyView({Key? key}) : super(key: key);

  static const _kPink = Color(0xFFFC5C82);

  PartnerData? _getData(BuildContext context) => context.read<BloomState>().partner.partnerData;
  String _getName(BuildContext context) => context.read<BloomState>().partner.partnerName ?? 'her';

  String _babySize(int week) {
    const sizes = {
      4: '🫐 Poppy seed', 6: '🫐 Lentil', 8: '🫑 Kidney bean', 10: '🍓 Strawberry',
      12: '🍋 Lime', 14: '🍑 Peach', 16: '🥑 Avocado', 18: '🫛 Sweet potato',
      20: '🥭 Mango', 22: '🌽 Corn', 24: '🌽 Ear of corn', 26: '🥬 Lettuce',
      28: '🍆 Eggplant', 30: '🥥 Coconut', 32: '🥜 Squash', 34: '🍈 Cantaloupe',
      36: '🥬 Romaine', 38: '🎃 Pumpkin', 40: '🍉 Watermelon'};
    for (int w = week; w >= 4; w--) {
      if (sizes.containsKey(w)) return sizes[w]!;
    }
    return '🌱 Tiny seed';
  }

  String _milestone(int week) {
    if (week <= 4) return 'The fertilised egg has just implanted.';
    if (week <= 8) return 'The heart is beating! Major organs are forming.';
    if (week <= 12) return 'All essential organs are formed. Fingers and toes visible.';
    if (week <= 16) return 'Baby can make facial expressions. You might feel first kicks soon.';
    if (week <= 20) return "Halfway there! Baby's movements are stronger.";
    if (week <= 24) return 'Baby can hear sounds now. Footprints and fingerprints are forming.';
    if (week <= 28) return "Third trimester begins! Baby's brain is developing rapidly.";
    if (week <= 32) return 'Baby is practising breathing. Eyes open and close.';
    if (week <= 36) return 'Baby is nearly full-term. Getting into position for birth.';
    return 'Baby is ready! Any time now. 🥳';
  }

  String _motherChange(int week) {
    if (week <= 12) return 'She may have morning sickness, fatigue, and tender breasts. Be extra gentle.';
    if (week <= 20) return 'Baby bump is showing. She may feel round ligament pain and Braxton Hicks.';
    if (week <= 28) return 'Back pain and swelling are common. Help with heavy lifting and foot rubs.';
    if (week <= 36) return 'She may feel breathless and have trouble sleeping. Help her stay comfortable.';
    return 'She is ready but likely very uncomfortable. She needs all your love right now.';
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final data = _getData(context);
    final week = data?.pregnancyWeek;
    final isPregnant = data?.isPregnant ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: _kPink,
            foregroundColor: Colors.white,
            title: Text('Pregnancy Progress', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: Colors.white)),
            pinned: true,
          ),
          if (!isPregnant || week == null)
            SliverFillRemaining(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('🤱', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              Text('${_getName(context).isNotEmpty ? _getName(context) : "Your partner"} is not in pregnancy mode', style: GoogleFonts.plusJakartaSans(fontSize: 16, color: const Color(0xFF94A3B8)), textAlign: TextAlign.center),
            ])))
          else
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero progress ring
                    Center(
                      child: Stack(alignment: Alignment.center, children: [
                        SizedBox(width: 180, height: 180,
                          child: CircularProgressIndicator(value: week / 40.0, strokeWidth: 14,
                            backgroundColor: const Color(0xFFFCE7F3), color: _kPink)),
                        Column(mainAxisSize: MainAxisSize.min, children: [
                          Text('Week', style: GoogleFonts.plusJakartaSans(fontSize: 14, color: const Color(0xFF94A3B8))),
                          Text('$week', style: GoogleFonts.plusJakartaSans(fontSize: 52, fontWeight: FontWeight.w900, color: const Color(0xFF1E1B2E))),
                          Text('of 40', style: GoogleFonts.plusJakartaSans(fontSize: 14, color: const Color(0xFF94A3B8))),
                        ]),
                      ]),
                    ),
                    const SizedBox(height: 8),
                    Center(child: Text('${40 - week} weeks to go!', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700, color: _kPink))),
                    const SizedBox(height: 32),

                    // Baby size
                    _InfoCard(
                      title: 'Baby Size This Week',
                      content: _babySize(week),
                      icon: '👶',
                      color: const Color(0xFFFFF0F5),
                    ),
                    const SizedBox(height: 16),

                    // Development milestone
                    _InfoCard(
                      title: "Baby's Milestone",
                      content: _milestone(week),
                      icon: '✨',
                      color: const Color(0xFFF0ECFF),
                    ),
                    const SizedBox(height: 16),

                    // Mother's body
                    _InfoCard(
                      title: "${_getName(context)}'s Body",
                      content: _motherChange(week),
                      icon: '🫀',
                      color: const Color(0xFFFEF3C7),
                    ),
                    const SizedBox(height: 24),

                    // Due date
                    if (data?.pregnancyDueDate != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFFFC5C82), Color(0xFFD97FB0)]),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(children: [
                          const Text('🎀', style: TextStyle(fontSize: 36)),
                          const SizedBox(height: 12),
                          Text('Due Date', style: GoogleFonts.plusJakartaSans(color: Colors.white.withValues(alpha: 0.8), fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(data!.pregnancyDueDate!, style: GoogleFonts.plusJakartaSans(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
                        ]),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Appointments
                    if (data != null && data.appointments.isNotEmpty) ...[
                      Text("Upcoming Scans", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF1E1B2E))),
                      const SizedBox(height: 14),
                      ...data.appointments.take(3).map((a) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 4))]),
                        child: Row(children: [
                          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: _kPink.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                            child: Icon(Icons.local_hospital_rounded, color: _kPink, size: 20)),
                          const SizedBox(width: 14),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(a.title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, color: const Color(0xFF1E1B2E))),
                            Text('${a.dateTime.day}/${a.dateTime.month}/${a.dateTime.year}', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: const Color(0xFF94A3B8))),
                          ])),
                        ]),
                      )),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String content;
  final String icon;
  final Color color;
  const _InfoCard({required this.title, required this.content, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(icon, style: const TextStyle(fontSize: 28)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF6B7280))),
          const SizedBox(height: 6),
          Text(content, style: GoogleFonts.plusJakartaSans(fontSize: 14, color: const Color(0xFF1E1B2E), height: 1.5)),
        ])),
      ]),
    );
  }
}
