import '../../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import 'frag_home.dart';
import '../cycle/act_daily_symptom_checkin.dart';
import '../cycle/act_phase_welcome.dart';
import '../cycle/frag_cycle.dart';
import '../self_care/frag_self_care.dart';
import '../profile/act_profile.dart';
import '../../widgets/global_gradient_background.dart';
import '../../widgets/bloom_avatar.dart';
import '../../widgets/bloom_pill_bottom_nav_bar.dart';
import '../bestie/act_ai_bestie_chat.dart';
import '../insights/frag_insights.dart';
import '../notifications/act_notifications.dart';
import 'package:provider/provider.dart';
import '../partner/widgets/partner_nudge_listener.dart';

class ShellScreen extends StatefulWidget {

  const ShellScreen({Key? key}) : super(key: key);

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;
  bool _checkingDailyPrompt = false;

  final List<String> _titles = ["Today", "Calendar", "Insights", "Self Care", "Profile"];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowDailySymptomCheckin();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _maybeShowDailySymptomCheckin();
    }
  }

  Future<void> _maybeShowDailySymptomCheckin() async {
    if (_checkingDailyPrompt || !mounted) return;
    _checkingDailyPrompt = true;
    try {
      final bloomState = context.read<BloomState>();

      // 1. Show Flo-style phase welcome screen on first open / new phase
      final shouldShowPhaseWelcome =
          await PhaseWelcomeScreen.shouldShow(bloomState);
      if (!mounted) return;
      if (shouldShowPhaseWelcome) {
        await Navigator.of(context).push<void>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => const PhaseWelcomeScreen(),
          ),
        );
        return;
      }

      // 2. Otherwise check once-per-day symptom check-in
      final shouldShow =
          await DailySymptomCheckinScreen.shouldShowToday(bloomState);
      if (!mounted || !shouldShow) return;

      final logged = await Navigator.of(context).push<List<String>>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => const DailySymptomCheckinScreen(),
        ),
      );
      if (!mounted) return;
      if (logged != null && logged.isNotEmpty) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Logged today's symptoms: ${logged.join(', ')}",
              style: GoogleFonts.roboto(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            backgroundColor: BloomColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        );
      }
    } finally {
      _checkingDailyPrompt = false;
    }
  }

  void _onTabSelect(int idx) {
    setState(() {
      _currentIndex = idx;
    });
  }

  String _getInitials(String name) {
    if (name.isEmpty) return "?";
    final parts = name.split(" ");
    String res = "";
    for (var part in parts) {
      if (part.isNotEmpty) res += part[0];
    }
    return res.toUpperCase().substring(0, res.length.clamp(0, 2));
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    

    return ListenableBuilder(
      listenable: context.read<BloomState>(),
      builder: (context, _) {
        final state = context.read<BloomState>();
        
        // Page switcher
        Widget bodyContent;
        switch (_currentIndex) {
          case 0:
            bodyContent = HomeTab(onTabSelect: _onTabSelect);
            break;
          case 1:
            bodyContent = CycleTab();
            break;
          case 2:
            bodyContent = InsightsTab();
            break;
          case 3:
            bodyContent = const SelfCareTab();
            break;
          case 4:
            bodyContent = ProfileScreen(isTab: true);
            break;
          default:
            bodyContent = HomeTab(onTabSelect: _onTabSelect);
        }

        return Scaffold(
          backgroundColor: Colors.transparent, // Let gradient show through
          body: PartnerNudgeListener(
            child: GlobalGradientBackground(
              child: Stack(
                children: [
            // Main app content
          SafeArea(
            child: Column(
              children: [
                // App Bar
                if (_currentIndex != 4) // hide shell header for profile to avoid duplication
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              BloomColors.primary,
                              Color(0xFFE85D8A),
                              BloomColors.gradientBottom,
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ).createShader(bounds),
                          child: Text(
                            _titles[_currentIndex],
                            style: GoogleFonts.roboto(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              key: const ValueKey('shell_notifications_btn'),
                              icon: const Icon(Icons.notifications_none_rounded, color: BloomColors.primary, size: 23),
                              tooltip: "Notifications",
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const NotificationsScreen(),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.auto_awesome, color: BloomColors.primary, size: 24),
                              tooltip: "AI Bestie",
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => const AIBestieChatScreen()));
                              },
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                _onTabSelect(4); // switch to profile tab
                              },
                              child: BloomAvatarWidget(
                                avatarId: state.avatarId,
                                size: 36,
                                fallbackInitials: _getInitials(state.name),
                                initialsFontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                
                // Page Body Content
                Expanded(
                  child: bodyContent,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  ),

      // Bottom Navigation Bar
      bottomNavigationBar: BloomPillBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onTabSelect,
        items: const [
          BloomNavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'Today',
          ),
          BloomNavItem(
            icon: Icons.calendar_month_outlined,
            activeIcon: Icons.calendar_month_rounded,
            label: 'Calendar',
          ),
          BloomNavItem(
            icon: Icons.lightbulb_outline,
            activeIcon: Icons.lightbulb_rounded,
            label: 'Insights',
          ),
          BloomNavItem(
            icon: Icons.spa_outlined,
            activeIcon: Icons.spa_rounded,
            label: 'Self Care',
          ),
          BloomNavItem(
            icon: Icons.person_outline,
            activeIcon: Icons.person_rounded,
            label: 'Profile',
          ),
        ],
      ),
    );
      },
    );
  }
}
