import 'package:flutter/material.dart';
import '../../../widgets/bloom_pill_bottom_nav_bar.dart';
import '../../../widgets/global_gradient_background.dart';
import'../screens/partner_cycle_timeline.dart';
import'../screens/partner_gifting_screen.dart';
import'../screens/partner_home_dashboard.dart';
import'../screens/partner_profile_settings.dart';
import'../screens/partner_quiz_screen.dart';
import'../widgets/partner_nudge_listener.dart';
import'../widgets/partner_ui_kit.dart';

class PartnerShellScreen extends StatefulWidget {
  const PartnerShellScreen({super.key});

  @override
  State<PartnerShellScreen> createState() => _PartnerShellScreenState();
}

class _PartnerShellScreenState extends State<PartnerShellScreen> {
  int _idx = 0;

  final List<_NavItem> _items = const [
    _NavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label:'Today',
    ),
    _NavItem(
      icon: Icons.quiz_outlined,
      activeIcon: Icons.quiz_rounded,
      label:'Quiz',
    ),
    _NavItem(
      icon: Icons.card_giftcard_outlined,
      activeIcon: Icons.card_giftcard_rounded,
      label:'Gifting',
    ),
    _NavItem(
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month_rounded,
      label:'Calendar',
    ),
    _NavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label:'Profile',
    ),
  ];

  Widget _screen() {
    switch (_idx) {
      case 0:
        return const PartnerHomeDashboard();
      case 1:
        return const PartnerDailyQuizScreen();
      case 2:
        return const PartnerGiftingScreen();
      case 3:
        return const PartnerCycleTimeline();
      case 4:
        return const PartnerProfileSettings();
      default:
        return const PartnerHomeDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PartnerTheme.surfaceBg,
      body: PartnerNudgeListener(
        child: GlobalGradientBackground(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: KeyedSubtree(
              key: ValueKey(_idx),
              child: _screen(),
            ),
          ),
        ),
      ),
      bottomNavigationBar: BloomPillBottomNavBar(
        currentIndex: _idx,
        onTap: (i) {
          if (_idx != i) {
            setState(() => _idx = i);
          }
        },
        items: _items
            .map(
              (item) => BloomNavItem(
                icon: item.icon,
                activeIcon: item.activeIcon,
                label: item.label,
              ),
            )
            .toList(),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
