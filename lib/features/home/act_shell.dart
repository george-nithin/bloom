import '../../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import 'frag_home.dart';
import '../cycle/frag_cycle.dart';
import '../shop/frag_shop.dart';
import '../profile/act_profile.dart';
import '../../widgets/global_gradient_background.dart';
import '../pregnancy/act_pregnancy_hub.dart';
import '../postpartum/act_postpartum_hub.dart';
import '../bestie/act_ai_bestie_chat.dart';
import '../insights/frag_insights.dart';

class ShellScreen extends StatefulWidget {
  final BloomState state;

  const ShellScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _currentIndex = 0;

  final List<String> _titles = ["Today", "Calendar", "Insights", "Shop", "Profile"];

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
    


    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final state = widget.state;
        
        // Page switcher
        Widget bodyContent;
        switch (_currentIndex) {
          case 0:
            if (state.isPregnant) {
              bodyContent = PregnancyHubScreen(state: state);
            } else if (state.isPostpartum) {
              bodyContent = PostpartumHubScreen(state: state, onTabSelect: _onTabSelect);
            } else {
              bodyContent = HomeTab(state: state, onTabSelect: _onTabSelect);
            }
            break;
          case 1:
            bodyContent = CycleTab(state: state);
            break;
          case 2:
            bodyContent = InsightsTab(state: state);
            break;
          case 3:
            bodyContent = ShopTab(state: state);
            break;
          case 4:
            bodyContent = ProfileScreen(state: state, isTab: true);
            break;
          default:
            bodyContent = HomeTab(state: state, onTabSelect: _onTabSelect);
        }

        return Scaffold(
      backgroundColor: Colors.transparent, // Let gradient show through
      body: GlobalGradientBackground(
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
                        Text(
                          _titles[_currentIndex],
                          style: GoogleFonts.caveat(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: BloomColors.primary, // Accent
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.notifications_none, color: BloomColors.primary, size: 24),
                              tooltip: "Notifications",
                              onPressed: () {
                                // TODO: Notification screen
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
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [BloomColors.primary, BloomColors.gradientBottom],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  _getInitials(state.name),
                                  style: const TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                
                // Page Body Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: bodyContent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),

      // Bottom Navigation Bar
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Color(0xFFF0E0DA), width: 1),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_outlined, Icons.home, "Today"),
                _buildNavItem(1, Icons.calendar_month_outlined, Icons.calendar_month, "Calendar"),
                _buildNavItem(2, Icons.lightbulb_outline, Icons.lightbulb, "Insights"),
                _buildNavItem(3, Icons.shopping_bag_outlined, Icons.shopping_bag, "Shop"),
                _buildNavItem(4, Icons.person_outline, Icons.person, "Profile"),
              ],
            ),
          ),
        ),
      ),
    );
      },
    );
  }

  Widget _buildNavItem(int index, IconData outlineIcon, IconData filledIcon, String label) {
    final isSelected = _currentIndex == index;
    
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onTabSelect(index),
        child: SizedBox(
          height: 60,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isSelected)
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF9CB2), Color(0xFFFF406C)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF406C).withOpacity(0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                          BoxShadow(
                            color: Colors.white.withOpacity(0.4),
                            blurRadius: 4,
                            offset: const Offset(-2, -2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          outlineIcon,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    )
                  else
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          outlineIcon,
                          color: const Color(0xFFA89B94),
                          size: 22,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          label,
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFA89B94),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
