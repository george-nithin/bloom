import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../state/bloom_state.dart';
import '../../../models/partner_model.dart';
import '../../../theme/bloom_theme.dart';
import 'partner_cycle_timeline.dart';
import 'partner_pregnancy_view.dart';
import 'partner_support_hub.dart';
import 'partner_quiz_screen.dart';
import 'partner_gifting_screen.dart';
import 'package:provider/provider.dart';
import '../../../state/partner_state.dart';

class PartnerHomeDashboard extends StatefulWidget {
  const PartnerHomeDashboard({Key? key}) : super(key: key);
  @override
  State<PartnerHomeDashboard> createState() => _PartnerHomeDashboardState();
}

class _PartnerHomeDashboardState extends State<PartnerHomeDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<PartnerState>().refreshPartnerData());
  }

  String get _greeting {
    final h = TimeOfDay.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Color _phaseColor(String phase) {
    switch (phase.toLowerCase()) {
      case 'period': return const Color(0xFFFC5C82);
      case 'follicular': return const Color(0xFF10B981);
      case 'ovulation': return const Color(0xFFF59E0B);
      case 'luteal': return BloomColors.gradientMid;
      default: return BloomColors.textMuted;
    }
  }

  String _phaseEmoji(String phase) {
    switch (phase.toLowerCase()) {
      case 'period': return '🌸';
      case 'follicular': return '🌱';
      case 'ovulation': return '✨';
      case 'luteal': return '🌙';
      default: return '💜';
    }
  }

  String _supportTip(String phase) {
    switch (phase.toLowerCase()) {
      case 'period': return 'Bring her a heating pad 🔥 or her favourite snack. Extra cuddles go a long way today.';
      case 'follicular': return "She's feeling bright and energetic! Plan something fun together this week.";
      case 'ovulation': return "Peak energy days — she might be more social. A surprise date would be perfect!";
      case 'luteal': return 'She may need more reassurance this week. Listen more, fix less. Your presence matters most.';
      default: return 'Check in with her today — a simple "thinking of you" can mean everything.';
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final partner = context.read<BloomState>().partner;
    final data = partner.partnerData;
    final name = context.read<BloomState>().partnerNickname;
    final myName = context.read<BloomState>().name.isEmpty ? 'You' : context.read<BloomState>().name;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF5FA),
      body: RefreshIndicator(
        onRefresh: context.read<PartnerState>().refreshPartnerData,
        color: BloomColors.primary,
        child: CustomScrollView(
          slivers: [
            // ── Header ──────────────────────────────────────────
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  Container(
                    height: 240,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [BloomColors.gradientTop, BloomColors.gradientMid, BloomColors.gradientBottom],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(36),
                        bottomRight: Radius.circular(36),
                      ),
                    ),
                  ),
                  Positioned(top: -40, right: -60,
                    child: _GlowBlob(size: 220, color: BloomColors.gradientTop.withValues(alpha: 0.5))),
                  Positioned(top: 80, left: -40,
                    child: _GlowBlob(size: 160, color: BloomColors.primary.withValues(alpha: 0.2))),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('$_greeting, $myName 👋',
                                        style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13, color: Colors.white.withValues(alpha: 0.8))),
                                    const SizedBox(height: 4),
                                    Text("Here's how $name is doing",
                                        style: GoogleFonts.plusJakartaSans(
                                            fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                                    if (data?.email != null) ...[
                                      const SizedBox(height: 2),
                                      Text(data!.email!,
                                          style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13, color: Colors.white.withValues(alpha: 0.7))),
                                    ],
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  Icon(Icons.favorite_rounded, size: 14, color: Colors.white.withValues(alpha: 0.9)),
                                  const SizedBox(width: 6),
                                  Text('$myName & $name', style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12, color: Colors.white.withValues(alpha: 0.9), fontWeight: FontWeight.w700)),
                                ]),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if (data != null) _PhaseHeroCard(data: data, name: name, color: _phaseColor(data.cyclePhase), emoji: _phaseEmoji(data.cyclePhase)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Content ──────────────────────────────────────────
            if (data == null)
              SliverFillRemaining(
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    CircularProgressIndicator(color: BloomColors.primary),
                    const SizedBox(height: 16),
                    Text("Syncing $name's data…",
                        style: GoogleFonts.plusJakartaSans(color: BloomColors.textMuted, fontSize: 15)),
                  ]),
                ),
              )
            else
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Pregnancy banner
                      if (data.isPregnant && context.read<BloomState>().partner.privacy.showPregnancy) ...[
                        _PregnancyBanner(
                          data: data, name: name,
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PartnerPregnancyView())),
                        ),
                        const SizedBox(height: 20),
                      ],

                      // Partner Quiz Card (Image 3)
                      _PartnerQuizHomeCard(),
                      const SizedBox(height: 14),

                      // Gifting Marketplace Banner
                      _GiftingHomeBanner(),
                      const SizedBox(height: 20),

                      // Today's tip
                      _SupportTipCard(tip: _supportTip(data.cyclePhase), phase: data.cyclePhase),
                      const SizedBox(height: 24),

                      // Quick access
                      Text("Quick Access", style: GoogleFonts.plusJakartaSans(
                          fontSize: 18, fontWeight: FontWeight.w800, color: BloomColors.textDark)),
                      const SizedBox(height: 14),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 1.4,
                        children: [
                          _QuickCard(
                            icon: Icons.mood_rounded, label: 'Mood',
                            value: data.moment ?? 'Not logged',
                            color: const Color(0xFF10B981),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _MoodDetailSheet(data: data, name: name))),
                          ),
                          _QuickCard(
                            icon: Icons.healing_rounded, label: 'Symptoms',
                            value: data.symptoms.isEmpty ? 'No symptoms' : '${data.symptoms.length} logged',
                            color: const Color(0xFFF59E0B),
                            onTap: () => _showSymptomsSheet(context, data, name),
                          ),
                          _QuickCard(
                            icon: Icons.local_dining_rounded, label: 'Cravings',
                            value: data.cravings.isEmpty ? 'None today' : data.cravings.first.foodName,
                            color: BloomColors.primary,
                            onTap: () => _showCravingsSheet(context, data, name),
                          ),
                          _QuickCard(
                            icon: Icons.water_drop_rounded, label: 'Hydration',
                            value: data.waterIntakeMl > 0 ? '${(data.waterIntakeMl / 1000).toStringAsFixed(1)}L' : 'Not tracked',
                            color: const Color(0xFF3B82F6),
                            onTap: null,
                          ),
                          if (data.appointments.isNotEmpty)
                            _QuickCard(
                              icon: Icons.calendar_today_rounded, label: 'Next Appt',
                              value: DateFormat('MMM d').format(data.appointments.first.dateTime),
                              color: BloomColors.secondary,
                              onTap: () => _showAppointmentsSheet(context, data, name),
                            ),
                          if (data.medications.isNotEmpty)
                            _QuickCard(
                              icon: Icons.medication_rounded, label: 'Meds Today',
                              value: '${data.medications.length} reminder${data.medications.length > 1 ? 's' : ''}',
                              color: BloomColors.gradientMid,
                              onTap: null,
                            ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Journal snippet
                      if (data.journalSnippet != null && context.read<BloomState>().partner.privacy.showJournal) ...[
                        _JournalSnippetCard(snippet: data.journalSnippet!, name: name),
                        const SizedBox(height: 20),
                      ],

                      // Send hug
                      _SendHugCard(onHug: () => _sendHug(context), onMissYou: () => _sendMissYou(context), name: name),
                      const SizedBox(height: 20),

                      // Support hub shortcut
                      _NavCard(
                        emoji: '💡',
                        title: 'Partner Support Hub',
                        subtitle: 'Tips, gift ideas & how to help',
                        gradient: const LinearGradient(
                          colors: [BloomColors.gradientTop, BloomColors.gradientMid],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        lightText: true,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PartnerSupportHub())),
                      ),
                      const SizedBox(height: 14),

                      // Cycle timeline shortcut
                      _NavCard(
                        emoji: '📅',
                        title: 'Cycle Timeline',
                        subtitle: 'See her full cycle calendar',
                        gradient: null,
                        lightText: false,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PartnerCycleTimeline())),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showSymptomsSheet(BuildContext ctx, PartnerData data, String name) {
    showModalBottomSheet(context: ctx, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => _SymptomsSheet(data: data, name: name));
  }

  void _showCravingsSheet(BuildContext ctx, PartnerData data, String name) {
    showModalBottomSheet(context: ctx, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => _CravingsSheet(data: data, name: name));
  }

  void _showAppointmentsSheet(BuildContext ctx, PartnerData data, String name) {
    showModalBottomSheet(context: ctx, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => _AppointmentsSheet(data: data, name: name));
  }

  void _sendHug(BuildContext ctx) async {
    await context.read<PartnerState>().sendPartnerMessage('Sending you a virtual hug! 🤗', 'hug');
    if (!mounted) return;
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(content: Text('Hug sent! 🤗'), backgroundColor: BloomColors.primary, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    );
  }

  void _sendMissYou(BuildContext ctx) async {
    await context.read<PartnerState>().sendPartnerMessage('I miss you! 💕', 'miss_you');
    if (!mounted) return;
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(content: Text('Message sent! 💕'), backgroundColor: BloomColors.primary, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    );
  }
}

// ─── Glow blob ────────────────────────────────────────────────────────────────
class _GlowBlob extends StatelessWidget {
  final double size;
  final Color color;
  const _GlowBlob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
        child: Container(color: Colors.transparent),
      ),
    );
  }
}

// ─── Phase hero card ──────────────────────────────────────────────────────────
class _PhaseHeroCard extends StatelessWidget {
  final PartnerData data;
  final String name;
  final Color color;
  final String emoji;
  const _PhaseHeroCard({required this.data, required this.name, required this.color, required this.emoji});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.cyclePhase.toUpperCase(),
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white.withValues(alpha: 0.8), letterSpacing: 1.5)),
                Text('Day ${data.cycleDay}',
                    style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                if (data.nextPeriodDate != null)
                  Text('Next period ~${_formatDate(data.nextPeriodDate!)}',
                      style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.white.withValues(alpha: 0.8))),
              ],
            ),
          ),
          Column(
            children: [
              Text('Day', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.white.withValues(alpha: 0.7))),
              Text('${data.cycleDay}/28', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(String iso) {
    try { return DateFormat('MMM d').format(DateTime.parse(iso)); } catch (_) { return iso; }
  }
}

// ─── Support tip ──────────────────────────────────────────────────────────────
class _SupportTipCard extends StatelessWidget {
  final String tip;
  final String phase;
  const _SupportTipCard({required this.tip, required this.phase});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: BloomColors.softScreenGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BloomColors.gradientMid.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('💡', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Today's Support Tip",
                    style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700, color: BloomColors.gradientMid)),
                const SizedBox(height: 6),
                Text(tip, style: GoogleFonts.plusJakartaSans(fontSize: 14, color: BloomColors.textDark, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Quick card ───────────────────────────────────────────────────────────────
class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback? onTap;
  const _QuickCard({required this.icon, required this.label, required this.value, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 18),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: BloomColors.textMuted, fontWeight: FontWeight.w600)),
                Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w800, color: BloomColors.textDark), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Journal snippet ──────────────────────────────────────────────────────────
class _JournalSnippetCard extends StatelessWidget {
  final String snippet;
  final String name;
  const _JournalSnippetCard({required this.snippet, required this.name});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Text('📖', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Text("$name's Journal", style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w800, color: BloomColors.textDark)),
          ]),
          const SizedBox(height: 12),
          Text('"$snippet"', style: GoogleFonts.plusJakartaSans(fontSize: 14, color: BloomColors.textMuted, fontStyle: FontStyle.italic, height: 1.5)),
        ],
      ),
    );
  }
}

// ─── Send hug card ────────────────────────────────────────────────────────────
class _SendHugCard extends StatelessWidget {
  final VoidCallback onHug;
  final VoidCallback onMissYou;
  final String name;
  const _SendHugCard({required this.onHug, required this.onMissYou, required this.name});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Send $name a message 💌", style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w800, color: BloomColors.textDark)),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: GestureDetector(
                onTap: onHug,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: BloomColors.softScreenGradient,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: BloomColors.gradientMid.withValues(alpha: 0.3)),
                  ),
                  child: Column(children: [
                    const Text('🤗', style: TextStyle(fontSize: 24)),
                    const SizedBox(height: 4),
                    Text('Send a hug', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: BloomColors.textDark)),
                  ]),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: onMissYou,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: BloomColors.softScreenGradient,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: BloomColors.gradientMid.withValues(alpha: 0.3)),
                  ),
                  child: Column(children: [
                    const Text('💕', style: TextStyle(fontSize: 24)),
                    const SizedBox(height: 4),
                    Text('Miss you', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: BloomColors.textDark)),
                  ]),
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

// ─── Nav card ─────────────────────────────────────────────────────────────────
class _NavCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final LinearGradient? gradient;
  final bool lightText;
  final VoidCallback onTap;
  const _NavCard({required this.emoji, required this.title, required this.subtitle, this.gradient, required this.lightText, required this.onTap});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final Color titleColor = lightText ? Colors.white : BloomColors.textDark;
    final Color subtitleColor = lightText ? Colors.white.withValues(alpha: 0.8) : BloomColors.textMuted;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: gradient,
          color: gradient == null ? Colors.white : null,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800, color: titleColor)),
            Text(subtitle, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: subtitleColor)),
          ])),
          Icon(Icons.arrow_forward_ios_rounded, color: lightText ? Colors.white : const Color(0xFFD1D5DB), size: 16),
        ]),
      ),
    );
  }
}

// ─── Pregnancy banner ─────────────────────────────────────────────────────────
class _PregnancyBanner extends StatelessWidget {
  final PartnerData data;
  final String name;
  final VoidCallback onTap;
  const _PregnancyBanner({required this.data, required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: BloomColors.softScreenGradient,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: BloomColors.primary.withValues(alpha: 0.3)),
        ),
        child: Row(children: [
          const Text('🤱', style: TextStyle(fontSize: 36)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$name is pregnant!', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800, color: BloomColors.textDark)),
            if (data.pregnancyWeek != null)
              Text('Week ${data.pregnancyWeek} • Tap for details', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: BloomColors.textMuted)),
          ])),
          Icon(Icons.arrow_forward_ios_rounded, color: BloomColors.primary, size: 16),
        ]),
      ),
    );
  }
}

// ─── Mood detail (push route) ─────────────────────────────────────────────────
class _MoodDetailSheet extends StatelessWidget {
  final PartnerData data;
  final String name;
  const _MoodDetailSheet({required this.data, required this.name});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close_rounded, color: BloomColors.textDark), onPressed: () => Navigator.pop(context)),
        title: Text("$name's Mood", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: BloomColors.textDark)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('😊', style: TextStyle(fontSize: 72)),
            const SizedBox(height: 20),
            Text(data.moment ?? 'No mood logged today', style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w800, color: BloomColors.textDark), textAlign: TextAlign.center),
            if (data.sexDrive != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: BloomColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                child: Text('Energy: ${data.sexDrive}', style: GoogleFonts.plusJakartaSans(color: BloomColors.primary, fontWeight: FontWeight.w700)),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

// ─── Symptoms sheet ───────────────────────────────────────────────────────────
class _SymptomsSheet extends StatelessWidget {
  final PartnerData data;
  final String name;
  const _SymptomsSheet({required this.data, required this.name});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFE5E7EB), borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          Text("$name's Symptoms Today", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: BloomColors.textDark)),
          const SizedBox(height: 16),
          if (data.symptoms.isEmpty)
            Text('No symptoms logged today! 🌟', style: GoogleFonts.plusJakartaSans(color: BloomColors.textMuted, fontSize: 15))
          else
            Wrap(spacing: 8, runSpacing: 8, children: data.symptoms.map((s) => _Chip(label: s)).toList()),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ─── Cravings sheet ───────────────────────────────────────────────────────────
class _CravingsSheet extends StatelessWidget {
  final PartnerData data;
  final String name;
  const _CravingsSheet({required this.data, required this.name});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFE5E7EB), borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          Text("$name's Cravings", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: BloomColors.textDark)),
          const SizedBox(height: 16),
          if (data.cravings.isEmpty)
            Text('No cravings shared today.', style: GoogleFonts.plusJakartaSans(color: BloomColors.textMuted, fontSize: 15))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: data.cravings.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final c = data.cravings[i];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Text(c.foodEmoji ?? '🍽️', style: const TextStyle(fontSize: 28)),
                  title: Text(c.foodName, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, color: BloomColors.textDark)),
                );
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ─── Appointments sheet ───────────────────────────────────────────────────────
class _AppointmentsSheet extends StatelessWidget {
  final PartnerData data;
  final String name;
  const _AppointmentsSheet({required this.data, required this.name});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFE5E7EB), borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 20),
          Text("$name's Upcoming Appointments", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: BloomColors.textDark)),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: data.appointments.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final a = data.appointments[i];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFDF5FA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: BloomColors.gradientMid.withValues(alpha: 0.2)),
                ),
                child: Row(children: [
                  Icon(Icons.calendar_today_rounded, color: BloomColors.primary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(a.title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, color: BloomColors.textDark)),
                    Text(DateFormat('MMM d, y • h:mm a').format(a.dateTime), style: GoogleFonts.plusJakartaSans(fontSize: 12, color: BloomColors.textMuted)),
                    if (a.location != null) Text(a.location!, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: BloomColors.textMuted)),
                  ])),
                ]),
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ─── Chip helper ──────────────────────────────────────────────────────────────
class _Chip extends StatelessWidget {
  final String label;
  const _Chip({required this.label});
  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: BloomColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: BloomColors.primary)),
    );
  }
}

class _PartnerQuizHomeCard extends StatelessWidget {
  const _PartnerQuizHomeCard();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PartnerDailyQuizScreen()),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFFDE68A)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Partner Quiz',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF78350F),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDE68A),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '06:16:19',
                      style: GoogleFonts.spaceMono(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF78350F),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Color(0xFF78350F),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GiftingHomeBanner extends StatelessWidget {
  const _GiftingHomeBanner();

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PartnerGiftingScreen()),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFEC4899).withValues(alpha: 0.2),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            const Text('🎁', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Surprise ${state.partnerNickname} 💕',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Send chocolates, tea, or cramp relief gifts',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Shop',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF8B5CF6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
