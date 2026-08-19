import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/partner_model.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../widgets/bloom_dialog.dart';
import 'package:provider/provider.dart';
import '../../state/partner_state.dart';

/// Dashboard shown to the MAIN USER (woman) once she is connected to a partner
class PartnerDashboardScreen extends StatefulWidget {
  const PartnerDashboardScreen({Key? key}) : super(key: key);

  @override
  State<PartnerDashboardScreen> createState() => _PartnerDashboardScreenState();
}

class _PartnerDashboardScreenState extends State<PartnerDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PartnerState>().refreshPartnerData();
    });
  }

  void _onDisconnect() {
    showBloomDialog(
      context: context,
      icon: Icons.link_off_rounded,
      iconColor: const Color(0xFFFF7E98),
      title: 'Disconnect partner?',
      description:
          'You and ${context.read<BloomState>().partner.partnerName ?? 'your partner'} will both be disconnected.',
      secondaryButtonLabel: 'Keep connected',
      onSecondaryPressed: () => Navigator.pop(context),
      primaryButtonLabel: 'Disconnect',
      onPrimaryPressed: () async {
        await context.read<PartnerState>().disconnectPartner();
        if (!mounted) return;
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final partner = context.read<BloomState>().partner;
    final data = partner.partnerData;
    final name = partner.partnerName ?? 'Partner';

    return Scaffold(
      backgroundColor: const Color(0xFFFDF5FA),
      body: Stack(
        children: [
          // Soft bloom blobs
          Positioned(top: -80, right: -60,
            child: _GlowBlob(size: 280, color: BloomColors.gradientTop.withValues(alpha: 0.3))),
          Positioned(bottom: 100, left: -60,
            child: _GlowBlob(size: 220, color: BloomColors.gradientBottom.withValues(alpha: 0.2))),

          RefreshIndicator(
            onRefresh: context.read<PartnerState>().refreshPartnerData,
            color: BloomColors.primary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // ── App Bar ──────────────────────────────────────────
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  pinned: false,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: BloomColors.textDark),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.settings_outlined, color: BloomColors.textDark),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => _PrivacySettingsScreen()),
                      ).then((_) => setState(() {})),
                    ),
                  ],
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Connected banner ──────────────────────────────
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [BloomColors.gradientTop, BloomColors.gradientMid],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: BloomColors.gradientMid.withValues(alpha: 0.35),
                                blurRadius: 20, offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.25),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                                        Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF6BCB9B), shape: BoxShape.circle)),
                                        const SizedBox(width: 6),
                                        Text('Connected', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                                      ]),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(name, style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white)),
                                    Text("You're synced securely. 💕",
                                        style: GoogleFonts.plusJakartaSans(fontSize: 14, color: Colors.white.withValues(alpha: 0.85))),
                                    const SizedBox(height: 16),
                                    GestureDetector(
                                      onTap: () async {
                                        await context.read<BloomState>().sendMissYou();
                                        if (mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Nudge sent! 💕', style: TextStyle(color: Colors.white)),
                                              backgroundColor: Color(0xFFFC5C82),
                                              duration: Duration(seconds: 2),
                                            ),
                                          );
                                        }
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(alpha: 0.25),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(Icons.favorite_rounded, color: Colors.white, size: 16),
                                            const SizedBox(width: 6),
                                            Text('Send "Miss You" nudge', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                width: 56, height: 56,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 28),
                              ),
                            ],
                          ),
                        ),

                        if (data == null) ...[
                          const SizedBox(height: 60),
                          Center(
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              CircularProgressIndicator(color: BloomColors.primary),
                              const SizedBox(height: 16),
                              Text("Syncing $name's data…",
                                  style: GoogleFonts.plusJakartaSans(color: BloomColors.textMuted, fontSize: 15)),
                              const SizedBox(height: 8),
                              Text("Pull down to refresh anytime",
                                  style: GoogleFonts.plusJakartaSans(color: BloomColors.textMuted, fontSize: 13)),
                            ]),
                          ),
                        ] else ...[
                          const SizedBox(height: 28),

                          // ── Cycle phase card ──────────────────────────────
                          Text("${name}'s Cycle Today",
                              style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w800, color: BloomColors.textDark)),
                          const SizedBox(height: 16),

                          _CycleCard(data: data, name: name),
                          const SizedBox(height: 24),

                          // ── Data grid ─────────────────────────────────────
                          if (context.read<BloomState>().partner.privacy.showMoment && data.moment != null ||
                              context.read<BloomState>().isAdult && context.read<BloomState>().partner.privacy.showSexDrive && data.sexDrive != null) ...[
                            Row(children: [
                              if (context.read<BloomState>().partner.privacy.showMoment && data.moment != null)
                                Expanded(child: _DataTile(label: 'Mood', value: data.moment!, icon: Icons.mood_rounded, color: const Color(0xFF10B981))),
                              if (context.read<BloomState>().partner.privacy.showMoment && data.moment != null &&
                                  context.read<BloomState>().isAdult && context.read<BloomState>().partner.privacy.showSexDrive && data.sexDrive != null)
                                const SizedBox(width: 14),
                              if (context.read<BloomState>().isAdult && context.read<BloomState>().partner.privacy.showSexDrive && data.sexDrive != null)
                                Expanded(child: _DataTile(label: 'Energy', value: data.sexDrive!, icon: Icons.bolt_rounded, color: BloomColors.primary)),
                            ]),
                            const SizedBox(height: 14),
                          ],

                          if (context.read<BloomState>().partner.privacy.showPregnancyChance) ...[
                            _PregnancyChanceTile(chance: data.pregnancyChance),
                            const SizedBox(height: 14),
                          ],

                          // ── Symptoms ──────────────────────────────────────
                          if (context.read<BloomState>().partner.privacy.showSymptoms && data.symptoms.isNotEmpty) ...[
                            _SectionCard(
                              title: "Today's Symptoms",
                              child: Wrap(
                                spacing: 8, runSpacing: 8,
                                children: data.symptoms.map((s) => _Chip(label: s, color: BloomColors.primary)).toList(),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],

                          // ── Next period ───────────────────────────────────
                          if (data.nextPeriodDate != null) ...[
                            _NextPeriodCard(dateStr: data.nextPeriodDate!, name: name),
                            const SizedBox(height: 14),
                          ],

                          // ── Tips ──────────────────────────────────────────
                          _TipsCard(phase: data.cyclePhase, partnerName: name),
                          const SizedBox(height: 28),

                          // ── Disconnect ────────────────────────────────────
                          GestureDetector(
                            onTap: _onDisconnect,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFFFE8EE), width: 1.5),
                              ),
                              alignment: Alignment.center,
                              child: Text('Disconnect partner',
                                  style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFFD94F4F))),
                            ),
                          ),
                          const SizedBox(height: 48),
                        ],
                      ],
                    ),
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

// ─── Cycle card ───────────────────────────────────────────────────────────────
class _CycleCard extends StatelessWidget {
  final PartnerData data;
  final String name;
  const _CycleCard({required this.data, required this.name});

  String _phaseMessage(String phase) {
    switch (phase.toLowerCase()) {
      case 'period': return 'Show her some extra care and kindness today 💕';
      case 'follicular': return "She's likely feeling energetic and positive!";
      case 'ovulation': return "She's at peak energy — a great time for meaningful plans.";
      case 'luteal': return 'She may need extra support and comfort right now.';
      default: return 'Check in with her today.';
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

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: BloomColors.buttonDark,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: BloomColors.buttonDark.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 12)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(_phaseEmoji(data.cyclePhase), style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Text(data.cyclePhase.toUpperCase(),
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 11, fontWeight: FontWeight.w800,
                    color: BloomColors.gradientTop, letterSpacing: 1.5)),
          ]),
          const SizedBox(height: 8),
          Text('Day ${data.cycleDay}',
              style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white)),
          if (data.ovulationDaysLeft != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('Ovulation in ${data.ovulationDaysLeft} days',
                  style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white70)),
            ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: data.cycleDay / 28.0,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(BloomColors.gradientTop),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              "$name is in the ${data.cyclePhase.toLowerCase()} phase. ${_phaseMessage(data.cyclePhase)}",
              style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white70, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Data tile ────────────────────────────────────────────────────────────────
class _DataTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _DataTile({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(height: 12),
        Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: BloomColors.textMuted)),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w800, color: BloomColors.textDark)),
      ]),
    );
  }
}

// ─── Pregnancy chance ─────────────────────────────────────────────────────────
class _PregnancyChanceTile extends StatelessWidget {
  final double chance;
  const _PregnancyChanceTile({required this.chance});

  String get _label => chance < 0.15 ? 'Low' : (chance < 0.4 ? 'Medium' : 'High');
  Color get _color => chance < 0.15 ? const Color(0xFF10B981) : (chance < 0.4 ? const Color(0xFFF59E0B) : BloomColors.primary);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: _color.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(Icons.child_care_rounded, size: 20, color: _color)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Pregnancy chance', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: BloomColors.textMuted)),
          const SizedBox(height: 6),
          Row(children: [
            Text(_label, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w800, color: _color)),
            const Spacer(),
            SizedBox(width: 90, child: ClipRRect(borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: chance, backgroundColor: Colors.grey.shade100,
                valueColor: AlwaysStoppedAnimation<Color>(_color), minHeight: 8))),
          ]),
        ])),
      ]),
    );
  }
}

// ─── Section card ─────────────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w800, color: BloomColors.textDark)),
        const SizedBox(height: 14),
        child,
      ]),
    );
  }
}

// ─── Chip ─────────────────────────────────────────────────────────────────────
class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
    );
  }
}

// ─── Next period card ─────────────────────────────────────────────────────────
class _NextPeriodCard extends StatelessWidget {
  final String dateStr;
  final String name;
  const _NextPeriodCard({required this.dateStr, required this.name});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final date = DateTime.tryParse(dateStr);
    final daysLeft = date != null ? date.difference(DateTime.now()).inDays : 0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [BloomColors.gradientMid.withValues(alpha: 0.08), BloomColors.gradientBottom.withValues(alpha: 0.08)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BloomColors.gradientMid.withValues(alpha: 0.2)),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: Icon(Icons.calendar_month_rounded, color: BloomColors.primary, size: 22),
        ),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("${name}'s next period",
              style: GoogleFonts.plusJakartaSans(fontSize: 12, color: BloomColors.textMuted)),
          const SizedBox(height: 4),
          Text('In $daysLeft days',
              style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w900, color: BloomColors.primary)),
          if (date != null)
            Text(DateFormat('MMM d, yyyy').format(date),
                style: GoogleFonts.plusJakartaSans(fontSize: 12, color: BloomColors.textMuted)),
        ]),
      ]),
    );
  }
}

// ─── Tips card ────────────────────────────────────────────────────────────────
class _TipsCard extends StatelessWidget {
  final String phase;
  final String partnerName;
  const _TipsCard({required this.phase, required this.partnerName});

  List<String> get _tips {
    switch (phase.toLowerCase()) {
      case 'period':
        return ['Bring her a hot water bottle', 'Offer her favourite snack', 'Give her extra time to rest', 'Be patient and understanding'];
      case 'follicular':
        return ['Plan an activity together', "She's open to new ideas — share yours!", "Celebrate her energy with a date night"];
      case 'ovulation':
        return ['Great time for important conversations', "She's feeling her best — celebrate it!", 'Plan something special together'];
      case 'luteal':
        return ['Reduce her load where you can', 'Extra hugs go a long way', 'Avoid big decisions together today', 'Let her choose the movie 😄'];
      default:
        return ['Check in with her today', 'Show appreciation often', 'Be present and listen'];
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: BloomColors.gradientMid.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(Icons.lightbulb_rounded, color: BloomColors.gradientMid, size: 18),
          ),
          const SizedBox(width: 12),
          Text('Tips for you today', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800, color: BloomColors.textDark)),
        ]),
        const SizedBox(height: 6),
        Text("Based on $partnerName's ${phase.toLowerCase()} phase",
            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: BloomColors.textMuted)),
        const SizedBox(height: 18),
        ..._tips.map((t) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(children: [
            Icon(Icons.check_circle_rounded, color: const Color(0xFF10B981), size: 16),
            const SizedBox(width: 12),
            Expanded(child: Text(t, style: GoogleFonts.plusJakartaSans(fontSize: 14, color: BloomColors.textDark))),
          ]),
        )),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Privacy Settings Screen
// ─────────────────────────────────────────────────────────────────────────────
class _PrivacySettingsScreen extends StatefulWidget {
  const _PrivacySettingsScreen();

  @override
  State<_PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<_PrivacySettingsScreen> {
  late PartnerPrivacySettings _privacy;

  @override
  void initState() {
    super.initState();
    _privacy = context.read<BloomState>().partner.privacy;
  }

  Future<void> _toggle(PartnerPrivacySettings p) async {
    setState(() => _privacy = p);
    await context.read<PartnerState>().updatePartnerPrivacy(p);
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: BloomColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Privacy Settings",
            style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w800, color: BloomColors.textDark)),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Control what your partner can see',
              style: GoogleFonts.plusJakartaSans(fontSize: 14, color: BloomColors.textMuted)),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: Column(children: [
              _PrivacyToggle(icon: Icons.child_care_rounded, iconColor: BloomColors.primary, label: 'Pregnancy chance',
                  value: _privacy.showPregnancyChance, onChanged: (v) => _toggle(_privacy.copyWith(showPregnancyChance: v))),
              _Divider(),
              _PrivacyToggle(icon: Icons.mood_rounded, iconColor: const Color(0xFF10B981), label: 'Daily mood',
                  value: _privacy.showMoment, onChanged: (v) => _toggle(_privacy.copyWith(showMoment: v))),
              _Divider(),
              if (context.read<BloomState>().isAdult) ...[
                _PrivacyToggle(icon: Icons.bolt_rounded, iconColor: BloomColors.gradientMid, label: 'Energy level',
                    value: _privacy.showSexDrive, onChanged: (v) => _toggle(_privacy.copyWith(showSexDrive: v))),
                _Divider(),
              ],
              _PrivacyToggle(icon: Icons.healing_rounded, iconColor: const Color(0xFFF59E0B), label: 'Symptoms',
                  value: _privacy.showSymptoms, onChanged: (v) => _toggle(_privacy.copyWith(showSymptoms: v))),
              _Divider(),
              _PrivacyToggle(icon: Icons.calendar_month_rounded, iconColor: BloomColors.primary, label: 'Cycle phase',
                  value: _privacy.showCyclePhase, onChanged: (v) => _toggle(_privacy.copyWith(showCyclePhase: v))),
              _Divider(),
              _PrivacyToggle(icon: Icons.water_drop_rounded, iconColor: const Color(0xFF3B82F6), label: 'Water intake',
                  value: _privacy.showWaterIntake, onChanged: (v) => _toggle(_privacy.copyWith(showWaterIntake: v))),
              _Divider(),
              _PrivacyToggle(icon: Icons.local_dining_rounded, iconColor: BloomColors.primary, label: 'Cravings',
                  value: _privacy.showCravings, onChanged: (v) => _toggle(_privacy.copyWith(showCravings: v))),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Divider(height: 1, indent: 64, endIndent: 20, color: Color(0xFFF5F5F5));
}

class _PrivacyToggle extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _PrivacyToggle({required this.icon, required this.iconColor, required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: BloomColors.textDark))),
        Switch(
          value: value, onChanged: onChanged,
          activeColor: BloomColors.primary,
          activeTrackColor: BloomColors.primary.withValues(alpha: 0.2),
        ),
      ]),
    );
  }
}
