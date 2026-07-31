import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../state/bloom_state.dart';
import '../screens/partner_home_dashboard.dart';
import '../screens/partner_quiz_screen.dart';
import '../screens/partner_gifting_screen.dart';
import '../screens/partner_cycle_timeline.dart';
import '../screens/partner_profile_settings.dart';

class PartnerShellScreen extends StatefulWidget {
  final BloomState state;
  const PartnerShellScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<PartnerShellScreen> createState() => _PartnerShellScreenState();
}

class _PartnerShellScreenState extends State<PartnerShellScreen> {
  int _idx = 0;

  static const _kPurple = Color(0xFF8B5CF6);

  final List<_NavItem> _items = const [
    _NavItem(icon: Icons.settings_rounded, label: 'Today'),
    _NavItem(icon: Icons.chat_bubble_outline_rounded, label: 'Quiz'),
    _NavItem(icon: Icons.card_giftcard_rounded, label: 'Gifting'),
    _NavItem(icon: Icons.calendar_month_rounded, label: 'Calendar'),
    _NavItem(icon: Icons.person_outline_rounded, label: 'Profile'),
  ];

  Widget _screen() {
    switch (_idx) {
      case 0: return PartnerHomeDashboard(state: widget.state);
      case 1: return PartnerDailyQuizScreen(state: widget.state);
      case 2: return PartnerGiftingScreen(state: widget.state);
      case 3: return PartnerCycleTimeline(state: widget.state);
      case 4: return PartnerProfileSettings(state: widget.state);
      default: return PartnerHomeDashboard(state: widget.state);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF130C1E),
      body: _screen(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1228),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_items.length, (i) {
                final active = i == _idx;
                return GestureDetector(
                  onTap: () => setState(() => _idx = i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: active
                        ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
                        : const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: active ? _kPurple.withValues(alpha: 0.2) : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _items[i].icon,
                          size: 22,
                          color: active ? const Color(0xFFEC4899) : const Color(0xFF9CA3AF),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _items[i].label,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                            color: active ? Colors.white : const Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}
