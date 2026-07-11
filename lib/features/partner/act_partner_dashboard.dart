import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/partner_model.dart';
import '../../state/bloom_state.dart';

/// Dashboard shown to the user once they are connected to a partner
class PartnerDashboardScreen extends StatefulWidget {
  final BloomState state;
  const PartnerDashboardScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<PartnerDashboardScreen> createState() => _PartnerDashboardScreenState();
}

class _PartnerDashboardScreenState extends State<PartnerDashboardScreen> {
  void _onDisconnect() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Disconnect partner?', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
        content: Text(
          'You and ${widget.state.partner.partnerName ?? 'your partner'} will both be disconnected.',
          style: GoogleFonts.outfit(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Keep connected', style: GoogleFonts.outfit(color: const Color(0xFF7C3AED), fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () async {
              await widget.state.disconnectPartner();
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text('Disconnect', style: GoogleFonts.outfit(color: const Color(0xFFD94F4F), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final partner = widget.state.partner;
    final data = partner.partnerData;
    final name = partner.partnerName ?? 'Partner';

    return Scaffold(
      backgroundColor: const Color(0xFFF0ECFF),
      body: Stack(
        children: [
          Positioned(top: -60, right: -40, child: _Blob(size: 220)),

          CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                pinned: false,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF2D1B14)),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text('Partner Mode', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.settings_outlined, color: Color(0xFF2D1B14)),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => _PartnerSettingsSheet(state: widget.state)),
                    ).then((_) => setState(() {})),
                  ),
                ],
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ─── Connected banner ────────────────────────────────
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFC5C82), Color(0xFFD97FB0)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [BoxShadow(color: const Color(0xFFFC5C82).withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 8))],
                        ),
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF6BCB9B), shape: BoxShape.circle)),
                                      const SizedBox(width: 6),
                                      Text('Connected', style: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(name,
                                    style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                                Text("You're synced 💕",
                                    style: GoogleFonts.outfit(fontSize: 13, color: Colors.white.withOpacity(0.85))),
                              ],
                            ),
                            const Spacer(),
                            const Text('👫', style: TextStyle(fontSize: 48)),
                          ],
                        ),
                      ),

                      if (data == null) ...[
                        const SizedBox(height: 32),
                        Center(child: Text("Waiting for $name's data...",
                            style: GoogleFonts.outfit(color: const Color(0xFFA89B94)))),
                      ] else ...[
                        const SizedBox(height: 24),

                        // ─── Cycle phase card ────────────────────────────────
                        Text("${name}'s Cycle Today",
                            style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF2D1B14))),
                        const SizedBox(height: 12),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A1A2E),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 6))],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name, style: GoogleFonts.outfit(fontSize: 11, color: Colors.white54)),
                              const SizedBox(height: 4),
                              Text(data.cyclePhase, style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFFD97FB0))),
                              Text('${data.cycleDay}${_ordinal(data.cycleDay)} Day',
                                  style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
                              if (data.ovulationDaysLeft != null)
                                Text('Ovulation: ${data.ovulationDaysLeft} days left',
                                    style: GoogleFonts.outfit(fontSize: 12, color: Colors.white60)),
                              const SizedBox(height: 16),
                              Text('Cycle phase', style: GoogleFonts.outfit(fontSize: 11, color: Colors.white60)),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: data.cycleDay / 28.0,
                                  backgroundColor: Colors.white12,
                                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFC5C82)),
                                  minHeight: 8,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text('Day ${data.cycleDay}', style: GoogleFonts.outfit(fontSize: 10, color: Colors.white38)),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "${name} is currently in the ${data.cyclePhase.toLowerCase()} phase of her cycle. ${_phaseMessage(data.cyclePhase)}",
                                style: GoogleFonts.outfit(fontSize: 12, color: Colors.white60, height: 1.4),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // ─── Data grid ───────────────────────────────────────
                        Row(
                          children: [
                            if (widget.state.partner.privacy.showSexDrive && data.sexDrive != null)
                              Expanded(child: _DataTile(label: 'Sex drive', value: data.sexDrive!, emoji: '💕')),
                            const SizedBox(width: 12),
                            if (widget.state.partner.privacy.showMoment && data.moment != null)
                              Expanded(child: _DataTile(label: 'Moment', value: data.moment!, emoji: '✨')),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (widget.state.partner.privacy.showPregnancyChance) ...[
                          _PregnancyChanceTile(chance: data.pregnancyChance),
                        ],

                        if (widget.state.partner.privacy.showSymptoms && data.symptoms.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text("Today's symptoms",
                              style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF2D1B14))),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 4))],
                            ),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: data.symptoms.map((s) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF0F5),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: const Color(0xFFFFD0DF)),
                                ),
                                child: Text(s, style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFFD97FB0), fontWeight: FontWeight.w600)),
                              )).toList(),
                            ),
                          ),
                        ],

                        const SizedBox(height: 24),

                        // ─── Next period ─────────────────────────────────────
                        if (data.nextPeriodDate != null) ...[
                          _NextPeriodCard(dateStr: data.nextPeriodDate!, name: name),
                          const SizedBox(height: 24),
                        ],

                        // ─── Tips for partner ─────────────────────────────────
                        _PartnerTipsCard(phase: data.cyclePhase, partnerName: name),
                        const SizedBox(height: 24),

                        // Disconnect button
                        GestureDetector(
                          onTap: _onDisconnect,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE0C0C0)),
                            ),
                            alignment: Alignment.center,
                            child: Text('Disconnect partner',
                                style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFFD94F4F))),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _ordinal(int n) {
    if (n >= 11 && n <= 13) return 'th';
    switch (n % 10) {
      case 1: return 'st';
      case 2: return 'nd';
      case 3: return 'rd';
      default: return 'th';
    }
  }

  String _phaseMessage(String phase) {
    switch (phase.toLowerCase()) {
      case 'period': return 'Show her some extra care and kindness today 💕';
      case 'follicular': return "She's likely feeling energetic and positive!";
      case 'ovulation': return "She's at peak energy—a great time for meaningful plans.";
      case 'luteal': return 'She may need extra support and comfort right now.';
      default: return '';
    }
  }
}

class _DataTile extends StatelessWidget {
  final String label;
  final String value;
  final String emoji;
  const _DataTile({required this.label, required this.value, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFFA89B94))),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(value, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF2D1B14))),
            ],
          ),
        ],
      ),
    );
  }
}

class _PregnancyChanceTile extends StatelessWidget {
  final double chance;
  const _PregnancyChanceTile({required this.chance});

  String get _label {
    if (chance < 0.15) return 'Low';
    if (chance < 0.4) return 'Medium';
    return 'High';
  }

  Color get _color {
    if (chance < 0.15) return const Color(0xFF6BCB9B);
    if (chance < 0.4) return const Color(0xFFF5A623);
    return const Color(0xFFFC5C82);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pregnancy chance', style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFFA89B94))),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(_label, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: _color)),
              const Spacer(),
              SizedBox(
                width: 100,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: chance,
                    backgroundColor: Colors.grey.shade100,
                    valueColor: AlwaysStoppedAnimation<Color>(_color),
                    minHeight: 10,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NextPeriodCard extends StatelessWidget {
  final String dateStr;
  final String name;
  const _NextPeriodCard({required this.dateStr, required this.name});

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(dateStr);
    final daysLeft = date != null ? date.difference(DateTime.now()).inDays : 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [const Color(0xFFFC5C82).withOpacity(0.08), const Color(0xFFD97FB0).withOpacity(0.08)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFD0DF)),
      ),
      child: Row(
        children: [
          const Text('🗓️', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("${name}'s next period",
                  style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFFA89B94))),
              Text('In $daysLeft days', style: GoogleFonts.outfit(fontSize: 17, fontWeight: FontWeight.w800, color: const Color(0xFFD97FB0))),
              if (date != null)
                Text(DateFormat('MMM d, yyyy').format(date),
                    style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFFA89B94))),
            ],
          ),
        ],
      ),
    );
  }
}

class _PartnerTipsCard extends StatelessWidget {
  final String phase;
  final String partnerName;
  const _PartnerTipsCard({required this.phase, required this.partnerName});

  List<String> get _tips {
    switch (phase.toLowerCase()) {
      case 'period':
        return ['Bring her a hot water bottle', 'Offer her favourite snack', 'Give her extra time to rest', 'Be patient and understanding'];
      case 'follicular':
        return ['Plan an activity together', "She's open to new ideas—share yours!", "Celebrate her energy with a date night"];
      case 'ovulation':
        return ['Great time for important conversations', "She's feeling her best—celebrate it!", 'Plan something special together'];
      case 'luteal':
        return ['Reduce her load where you can', 'Extra hugs go a long way', 'Avoid big decisions together today', 'Let her choose the movie 😄'];
      default:
        return ['Check in with her today', 'Show appreciation often', 'Be present and listen'];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('💡', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text('Tips for you today', style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF2D1B14))),
            ],
          ),
          const SizedBox(height: 4),
          Text('Based on ${partnerName}\'s ${phase.toLowerCase()} phase',
              style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFFA89B94))),
          const SizedBox(height: 14),
          ..._tips.map((t) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                const Icon(Icons.favorite_rounded, color: Color(0xFFFC5C82), size: 14),
                const SizedBox(width: 10),
                Expanded(child: Text(t, style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF2D1B14)))),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Partner Settings (privacy toggles from dashboard)
// ─────────────────────────────────────────────────────────────────────────────
class _PartnerSettingsSheet extends StatefulWidget {
  final BloomState state;
  const _PartnerSettingsSheet({required this.state});

  @override
  State<_PartnerSettingsSheet> createState() => _PartnerSettingsSheetState();
}

class _PartnerSettingsSheetState extends State<_PartnerSettingsSheet> {
  late PartnerPrivacySettings _privacy;

  @override
  void initState() {
    super.initState();
    _privacy = widget.state.partner.privacy;
  }

  Future<void> _toggle(PartnerPrivacySettings p) async {
    setState(() => _privacy = p);
    await widget.state.updatePartnerPrivacy(p);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F0FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF2D1B14)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Privacy Settings", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text('Control what your partner can see',
                style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFFA89B94))),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: Column(
                children: [
                  _PrivacyToggle(emoji: '🌸', label: 'Pregnancy chance', value: _privacy.showPregnancyChance, onChanged: (v) => _toggle(_privacy.copyWith(showPregnancyChance: v))),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _PrivacyToggle(emoji: '✨', label: 'Moment', value: _privacy.showMoment, onChanged: (v) => _toggle(_privacy.copyWith(showMoment: v))),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _PrivacyToggle(emoji: '💕', label: 'Sex drive', value: _privacy.showSexDrive, onChanged: (v) => _toggle(_privacy.copyWith(showSexDrive: v))),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _PrivacyToggle(emoji: '⚡', label: 'Symptoms', value: _privacy.showSymptoms, onChanged: (v) => _toggle(_privacy.copyWith(showSymptoms: v))),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _PrivacyToggle(emoji: '🔴', label: 'Cycle phase', value: _privacy.showCyclePhase, onChanged: (v) => _toggle(_privacy.copyWith(showCyclePhase: v))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyToggle extends StatelessWidget {
  final String emoji;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _PrivacyToggle({required this.emoji, required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: const Color(0xFFFFF0F5), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(emoji, style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: GoogleFonts.outfit(fontSize: 15, color: const Color(0xFF2D1B14)))),
          Switch(value: value, onChanged: onChanged, activeColor: const Color(0xFF7C3AED), activeTrackColor: const Color(0xFFD8D0FF)),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final double size;
  final double opacity;
  const _Blob({required this.size, this.opacity = 0.45});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: size, height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [const Color(0xFFFF9BAB), const Color(0xFFFF9BAB).withOpacity(0)]),
        ),
      ),
    );
  }
}
