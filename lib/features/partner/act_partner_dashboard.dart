import 'dart:ui';
import 'package:flutter/material.dart';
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.state.refreshPartnerData();
    });
  }

  void _onDisconnect() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Disconnect partner?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content: Text(
          'You and ${widget.state.partner.partnerName ?? 'your partner'} will both be disconnected.',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Keep connected', style: TextStyle(color: Color(0xFF7C3AED), fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () async {
              await widget.state.disconnectPartner();
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Disconnect', style: TextStyle(color: Color(0xFFD94F4F), fontWeight: FontWeight.bold)),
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
      backgroundColor: const Color(0xFFFAFAFA),
      body: Stack(
        children: [
          // Liquid Background Blobs
          Positioned(top: -100, right: -50, child: _LiquidBlob(size: 300, color1: const Color(0xFFE0C3FC), color2: const Color(0xFF8EC5FC))),

          RefreshIndicator(
            onRefresh: widget.state.refreshPartnerData,
            color: const Color(0xFFFC5C82),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  pinned: false,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF2D1B14)),
                    onPressed: () => Navigator.pop(context),
                  ),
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
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ─── Connected banner ────────────────────────────────
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFC5C82), Color(0xFFD97FB0)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(color: const Color(0xFFFC5C82).withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10))
                            ],
                          ),
                          child: Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.25), borderRadius: BorderRadius.circular(20)),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF6BCB9B), shape: BoxShape.circle)),
                                        const SizedBox(width: 6),
                                        const Text('Connected', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(name,
                                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white)),
                                  Text("You're synced securely.",
                                      style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.85))),
                                ],
                              ),
                              const Spacer(),
                              Container(
                                width: 56,
                                height: 56,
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
                          const SizedBox(height: 48),
                          Center(
                            child: Column(
                              children: [
                                const CircularProgressIndicator(color: Color(0xFFFC5C82)),
                                const SizedBox(height: 16),
                                Text("Waiting for $name's data...",
                                    style: const TextStyle(color: Color(0xFFA89B94))),
                              ],
                            ),
                          ),
                        ] else ...[
                          const SizedBox(height: 32),

                          // ─── Cycle phase card ────────────────────────────────
                          Text("${name}'s Cycle Today",
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF2D1B14))),
                          const SizedBox(height: 16),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1E2E),
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF7C3AED).withValues(alpha: 0.15),
                                  blurRadius: 24,
                                  offset: const Offset(0, 12),
                                )
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(data.cyclePhase.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFFE0C3FC), letterSpacing: 1.5)),
                                const SizedBox(height: 8),
                                Text('Day ${data.cycleDay}',
                                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white)),
                                if (data.ovulationDaysLeft != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text('Ovulation in ${data.ovulationDaysLeft} days',
                                        style: const TextStyle(fontSize: 13, color: Colors.white70)),
                                  ),
                                const SizedBox(height: 24),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: data.cycleDay / 28.0,
                                    backgroundColor: Colors.white12,
                                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFE0C3FC)),
                                    minHeight: 8,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.05),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    "${name} is in the ${data.cyclePhase.toLowerCase()} phase. ${_phaseMessage(data.cyclePhase)}",
                                    style: const TextStyle(fontSize: 13, color: Colors.white70, height: 1.5),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // ─── Data grid ───────────────────────────────────────
                          Row(
                            children: [
                              if (widget.state.isAdult && widget.state.partner.privacy.showSexDrive && data.sexDrive != null)
                                Expanded(child: _DataTile(label: 'Sex drive', value: data.sexDrive!, icon: Icons.favorite_border_rounded, color: const Color(0xFFFC5C82))),
                              if (widget.state.isAdult && widget.state.partner.privacy.showSexDrive && data.sexDrive != null && widget.state.partner.privacy.showMoment && data.moment != null)
                                const SizedBox(width: 16),
                              if (widget.state.partner.privacy.showMoment && data.moment != null)
                                Expanded(child: _DataTile(label: 'Moment', value: data.moment!, icon: Icons.mood_rounded, color: const Color(0xFF6BCB9B))),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (widget.state.partner.privacy.showPregnancyChance) ...[
                            _PregnancyChanceTile(chance: data.pregnancyChance),
                          ],

                          if (widget.state.partner.privacy.showSymptoms && data.symptoms.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            const Text("Today's symptoms",
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF2D1B14))),
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 20, offset: const Offset(0, 10))],
                              ),
                              child: Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: data.symptoms.map((s) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0ECFF),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(s, style: const TextStyle(fontSize: 13, color: Color(0xFF7C3AED), fontWeight: FontWeight.w700)),
                                )).toList(),
                              ),
                            ),
                          ],

                          const SizedBox(height: 32),

                          // ─── Next period ─────────────────────────────────────
                          if (data.nextPeriodDate != null) ...[
                            _NextPeriodCard(dateStr: data.nextPeriodDate!, name: name),
                            const SizedBox(height: 32),
                          ],

                          // ─── Tips for partner ─────────────────────────────────
                          _PartnerTipsCard(phase: data.cyclePhase, partnerName: name),
                          const SizedBox(height: 32),

                          // Disconnect button
                          GestureDetector(
                            onTap: _onDisconnect,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFF0F0F0)),
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
                              ),
                              alignment: Alignment.center,
                              child: const Text('Disconnect partner',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFFD94F4F))),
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

class _LiquidBlob extends StatelessWidget {
  final double size;
  final Color color1;
  final Color color2;

  const _LiquidBlob({required this.size, required this.color1, required this.color2});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [color1.withValues(alpha: 0.6), color2.withValues(alpha: 0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
        child: Container(color: Colors.transparent),
      ),
    );
  }
}

class _DataTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _DataTile({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: 16),
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFFA89B94))),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF2D1B14))),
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.child_care_rounded, size: 24, color: _color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pregnancy chance', style: TextStyle(fontSize: 12, color: Color(0xFFA89B94))),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(_label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _color)),
                    const Spacer(),
                    SizedBox(
                      width: 100,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: chance,
                          backgroundColor: Colors.grey.shade100,
                          valueColor: AlwaysStoppedAnimation<Color>(_color),
                          minHeight: 8,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [const Color(0xFFFC5C82).withValues(alpha: 0.05), const Color(0xFFD97FB0).withValues(alpha: 0.05)]),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFD0DF)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.calendar_month_rounded, color: Color(0xFFFC5C82), size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("${name}'s next period",
                  style: const TextStyle(fontSize: 13, color: Color(0xFF6B5E59))),
              const SizedBox(height: 4),
              Text('In $daysLeft days', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFFFC5C82))),
              if (date != null)
                Text(DateFormat('MMM d, yyyy').format(date),
                    style: const TextStyle(fontSize: 12, color: Color(0xFFA89B94))),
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
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0ECFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.lightbulb_rounded, color: Color(0xFF7C3AED), size: 18),
              ),
              const SizedBox(width: 12),
              const Text('Tips for you today', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF2D1B14))),
            ],
          ),
          const SizedBox(height: 6),
          Text('Based on ${partnerName}\'s ${phase.toLowerCase()} phase',
              style: const TextStyle(fontSize: 13, color: Color(0xFFA89B94))),
          const SizedBox(height: 20),
          ..._tips.map((t) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Color(0xFF6BCB9B), size: 16),
                const SizedBox(width: 12),
                Expanded(child: Text(t, style: const TextStyle(fontSize: 14, color: Color(0xFF2D1B14)))),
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
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Color(0xFF2D1B14)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Privacy Settings", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF2D1B14))),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Text('Control what your partner can see',
                style: TextStyle(fontSize: 15, color: Color(0xFF6B5E59))),
            const SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: Column(
                children: [
                  _PrivacyToggle(icon: Icons.child_care_rounded, iconColor: const Color(0xFFFC5C82), label: 'Pregnancy chance', value: _privacy.showPregnancyChance, onChanged: (v) => _toggle(_privacy.copyWith(showPregnancyChance: v))),
                  const Divider(height: 1, indent: 64, endIndent: 20, color: Color(0xFFF0F0F0)),
                  _PrivacyToggle(icon: Icons.mood_rounded, iconColor: const Color(0xFF6BCB9B), label: 'Daily moment', value: _privacy.showMoment, onChanged: (v) => _toggle(_privacy.copyWith(showMoment: v))),
                  const Divider(height: 1, indent: 64, endIndent: 20, color: Color(0xFFF0F0F0)),
                  if (widget.state.isAdult) ...[
                    _PrivacyToggle(icon: Icons.favorite_rounded, iconColor: const Color(0xFF7C3AED), label: 'Sex drive', value: _privacy.showSexDrive, onChanged: (v) => _toggle(_privacy.copyWith(showSexDrive: v))),
                    const Divider(height: 1, indent: 64, endIndent: 20, color: Color(0xFFF0F0F0)),
                  ],
                  _PrivacyToggle(icon: Icons.local_hospital_rounded, iconColor: const Color(0xFFF5A623), label: 'Symptoms', value: _privacy.showSymptoms, onChanged: (v) => _toggle(_privacy.copyWith(showSymptoms: v))),
                  const Divider(height: 1, indent: 64, endIndent: 20, color: Color(0xFFF0F0F0)),
                  _PrivacyToggle(icon: Icons.calendar_month_rounded, iconColor: const Color(0xFFFC5C82), label: 'Cycle phase', value: _privacy.showCyclePhase, onChanged: (v) => _toggle(_privacy.copyWith(showCyclePhase: v))),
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
  final IconData icon;
  final Color iconColor;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _PrivacyToggle({required this.icon, required this.iconColor, required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF2D1B14)))),
          Switch(value: value, onChanged: onChanged, activeThumbColor: const Color(0xFF7C3AED), activeTrackColor: const Color(0xFF7C3AED).withValues(alpha: 0.2)),
        ],
      ),
    );
  }
}
