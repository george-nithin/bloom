import '../../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../widgets/generic_modals.dart';
import 'frag_home.dart';
import '../cycle/frag_cycle.dart';
import '../shop/frag_shop.dart';
import '../profile/act_profile.dart';
import '../../widgets/medicine_reminder_dialogs.dart';
import '../../widgets/global_gradient_background.dart';
import '../cycle/act_daily_health_log.dart';
import '../pregnancy/act_pregnancy_hub.dart';
import '../postpartum/act_postpartum_hub.dart';
import '../bestie/act_ai_bestie_chat.dart';

class ShellScreen extends StatefulWidget {
  final BloomState state;

  const ShellScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _currentIndex = 0;

  final List<String> _titles = ["Today", "Calendar", "Shop", "Profile"];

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
        bodyContent = ShopTab(state: state);
        break;
      case 3:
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
            // Background Blob 1
            Positioned(
              top: -60,
              right: -60,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  color: BloomColors.primary.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // Background Blob 2
            Positioned(
              bottom: 100,
              left: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: BloomColors.gradientBottom.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // Main app content
          SafeArea(
            child: Column(
              children: [
                // App Bar
                if (_currentIndex != 3) // hide shell header for profile to avoid duplication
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
                              icon: const Icon(Icons.auto_awesome, color: BloomColors.primary, size: 22),
                              tooltip: "Daily Suggestions",
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) => DailySuggestionsDialog(state: state),
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                _onTabSelect(3); // switch to profile tab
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
      
      // Floating Action Button for AI Bestie
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AIBestieChatScreen()));
        },
        backgroundColor: const Color(0xFF9E8FB2), // Match the AI Bestie color
        icon: const Icon(Icons.auto_awesome, color: Colors.white),
        label: const Text(
          "AI Bestie",
          style: TextStyle(
            fontFamily: 'Outfit',
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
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
                _buildCenterActionButton(),
                _buildNavItem(2, Icons.shopping_bag_outlined, Icons.shopping_bag, "Shop"),
                _buildNavItem(3, Icons.person_outline, Icons.person, "Profile"),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData outlineIcon, IconData filledIcon, String label) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? BloomColors.primary : const Color(0xFFA89B94);
    
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onTabSelect(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 150),
              child: Icon(
                isSelected ? filledIcon : outlineIcon,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 9,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterActionButton() {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          builder: (context) => Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.monitor_weight_outlined, color: Color(0xFFFC5C82)),
                  title: const Text("Log Daily Health", style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold)),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => DailyHealthLogScreen(state: widget.state)));
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.medication_outlined, color: Color(0xFF6B9BFA)),
                  title: const Text("Add Medicine Reminder", style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold)),
                  onTap: () {
                    Navigator.pop(context);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => const ChooseMedicineDialog(),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(
          color: Color(0xFFFC5C82),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}
