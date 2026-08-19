import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../state/bloom_state.dart';
import '../../../models/partner_model.dart';
import 'partner_nickname_screen.dart';
import 'package:provider/provider.dart';
import '../../../state/partner_state.dart';

class PartnerProfileSettings extends StatelessWidget {
  const PartnerProfileSettings({Key? key}) : super(key: key);

  static const _kPurple = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final partner = state.partner;
    final myName = state.name.isEmpty ? 'You' : state.name;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: _kPurple,
            foregroundColor: Colors.white,
            pinned: true,
            expandedHeight: 180,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                ),
                child: SafeArea(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const SizedBox(height: 20),
                    Container(width: 72, height: 72, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Center(child: Text(myName.isNotEmpty ? myName[0].toUpperCase() : '?', style: GoogleFonts.plusJakartaSans(fontSize: 30, fontWeight: FontWeight.w900, color: _kPurple)))),
                    const SizedBox(height: 10),
                    Text(myName, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                    Text('Partner Mode', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.white.withValues(alpha: 0.7))),
                  ]),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Connected partner card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6))]),
                    child: Row(children: [
                      Container(width: 52, height: 52, decoration: const BoxDecoration(color: Color(0xFFFFF0F5), shape: BoxShape.circle),
                        child: Center(child: Text(partner.partnerName?.isNotEmpty == true ? partner.partnerName![0].toUpperCase() : '?', style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.w800, color: const Color(0xFFFC5C82))))),
                      const SizedBox(width: 16),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(partner.partnerName ?? 'Partner', style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w800, color: const Color(0xFF1E1B2E))),
                        const SizedBox(height: 2),
                        Row(children: [
                          Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle)),
                          const SizedBox(width: 6),
                          Text('Connected & synced', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: const Color(0xFF10B981), fontWeight: FontWeight.w600)),
                        ]),
                      ])),
                      const Icon(Icons.favorite_rounded, color: Color(0xFFFC5C82)),
                    ]),
                  ),
                  const SizedBox(height: 24),

                  Text('What you can see', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF1E1B2E))),
                  const SizedBox(height: 12),
                  _PermissionList(privacy: partner.privacy),
                  const SizedBox(height: 24),

                  // Settings items
                  _Section(children: [
                    _SettingsTile(
                      icon: Icons.edit_note_rounded,
                      label: 'Set Partner Nickname',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PartnerNicknameScreen(),
                          ),
                        );
                      },
                    ),
                    _SettingsTile(icon: Icons.info_outline_rounded, label: 'About Partner Mode', onTap: () => _showAbout(context)),
                    _SettingsTile(icon: Icons.help_outline_rounded, label: 'Help & Support', onTap: () {}),
                    _SettingsTile(icon: Icons.privacy_tip_outlined, label: 'Privacy Information', onTap: () => _showPrivacyInfo(context)),
                  ]),
                  const SizedBox(height: 16),
                  _Section(children: [
                    _SettingsTile(icon: Icons.link_off_rounded, label: 'Disconnect Partner', color: Colors.orange, onTap: () => _confirmDisconnect(context)),
                    _SettingsTile(icon: Icons.logout_rounded, label: 'Log Out', color: const Color(0xFFEF4444), onTap: () => _confirmLogout(context)),
                  ]),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => _InfoSheet(
      title: 'About Partner Mode',
      content: 'Partner Mode lets you stay connected with your partner and understand her cycle, mood, and health needs — all in a compassionate, read-only view.\n\nYour partner controls exactly what data is shared with you through her privacy settings. You cannot modify any of her data.',
    ));
  }

  void _showPrivacyInfo(BuildContext context) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (_) => _InfoSheet(
      title: 'Privacy',
      content: 'All data you see is shared voluntarily by your partner. She can change her sharing preferences at any time from her Profile settings.\n\nBloom never shares your data without consent. Your partner code connection is encrypted end-to-end.',
    ));
  }

  void _confirmDisconnect(BuildContext context) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('Disconnect?', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800)),
      content: Text('You and ${context.read<BloomState>().partner.partnerName ?? 'your partner'} will both be disconnected. You can reconnect with a new code later.', style: GoogleFonts.plusJakartaSans()),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.plusJakartaSans(color: Colors.grey))),
        TextButton(onPressed: () async { await context.read<PartnerState>().disconnectPartner(); if (context.mounted) Navigator.pop(context); }, child: Text('Disconnect', style: GoogleFonts.plusJakartaSans(color: Colors.orange, fontWeight: FontWeight.w700))),
      ],
    ));
  }

  void _confirmLogout(BuildContext context) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('Log out?', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800)),
      content: Text('You will be returned to the login screen.', style: GoogleFonts.plusJakartaSans()),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel', style: GoogleFonts.plusJakartaSans(color: Colors.grey))),
        TextButton(onPressed: () async { Navigator.pop(context); await context.read<BloomState>().signOut(); }, child: Text('Log out', style: GoogleFonts.plusJakartaSans(color: const Color(0xFFEF4444), fontWeight: FontWeight.w700))),
      ],
    ));
  }
}

class _PermissionList extends StatelessWidget {
  final PartnerPrivacySettings privacy;
  const _PermissionList({required this.privacy});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final items = [
      ('Cycle & Phase', privacy.showCyclePhase, '📅'),
      ('Mood', privacy.showMoment, '😊'),
      ('Symptoms', privacy.showSymptoms, '🩺'),
      ('Sex Drive', privacy.showSexDrive, '❤️'),
      ('Journal', privacy.showJournal, '📖'),
      ('Water Intake', privacy.showWaterIntake, '💧'),
      ('Medications', privacy.showMedications, '💊'),
      ('Cravings', privacy.showCravings, '🍽️'),
      ('Pregnancy', privacy.showPregnancy, '🤰'),
      ('Appointments', privacy.showAppointments, '🗓️'),
    ];
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6))]),
      child: Column(
        children: items.asMap().entries.map((e) {
          final i = e.key; final item = e.value;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(border: i > 0 ? const Border(top: BorderSide(color: Color(0xFFF3F4F6))) : null),
            child: Row(children: [
              Text(item.$3, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 12),
              Expanded(child: Text(item.$1, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1E1B2E)))),
              Icon(item.$2 ? Icons.check_circle_rounded : Icons.cancel_rounded, color: item.$2 ? const Color(0xFF10B981) : const Color(0xFFE5E7EB), size: 20),
            ]),
          );
        }).toList(),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final List<Widget> children;
  const _Section({required this.children});
  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 6))]),
      child: Column(
        children: children.asMap().entries.map((e) {
          final i = e.key;
          return Container(
            decoration: BoxDecoration(border: i > 0 ? const Border(top: BorderSide(color: Color(0xFFF3F4F6))) : null),
            child: e.value,
          );
        }).toList(),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback? onTap;
  const _SettingsTile({required this.icon, required this.label, this.color, this.onTap});
  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final c = color ?? const Color(0xFF374151);
    return ListTile(
      leading: Icon(icon, color: c, size: 22),
      title: Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: c)),
      trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFFD1D5DB), size: 20),
      onTap: onTap,
    );
  }
}

class _InfoSheet extends StatelessWidget {
  final String title;
  final String content;
  const _InfoSheet({required this.title, required this.content});
  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: EdgeInsets.fromLTRB(24, 12, 24, MediaQuery.of(context).viewInsets.bottom + 32),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFE5E7EB), borderRadius: BorderRadius.circular(4)))),
        const SizedBox(height: 20),
        Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w800, color: const Color(0xFF1E1B2E))),
        const SizedBox(height: 16),
        Text(content, style: GoogleFonts.plusJakartaSans(fontSize: 14, color: const Color(0xFF374151), height: 1.7)),
        const SizedBox(height: 8),
      ]),
    );
  }
}
