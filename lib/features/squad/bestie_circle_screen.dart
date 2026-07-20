import 'package:flutter/material.dart';
import '../../theme/bloom_theme.dart';
import '../../state/bloom_state.dart';
import 'components/bestie_onboarding.dart';
import 'components/bestie_feed.dart';
import 'components/bestie_members.dart';
import 'components/bestie_chat.dart';
import 'components/bestie_products.dart';
import 'components/bestie_calendar.dart';
import 'components/bestie_shopping.dart';
import 'components/bestie_location.dart';
import 'components/bestie_settings.dart';

class BestieCircleScreen extends StatefulWidget {
  final BloomState state;

  const BestieCircleScreen({
    Key? key,
    required this.state,
  }) : super(key: key);

  @override
  State<BestieCircleScreen> createState() => _BestieCircleScreenState();
}

class _BestieCircleScreenState extends State<BestieCircleScreen> {
  int _currentTab = 0; // 0: Feed, 1: Calendar, 2: Location, 3: Products, 4: Chat, 5: Shopping, 6: Members, 7: Settings

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final hasGroup = state.squadGroupId != null;

    if (!hasGroup) {
      return Scaffold(
        backgroundColor: BloomColors.scaffoldBg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Color(0xFF2D1B14)),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            "Bestie Circle",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
          ),
          centerTitle: true,
        ),
        body: BestieOnboardingView(
          state: state,
          onGroupCreated: (name, emoji, code) {
            setState(() {
              state.setSquadGroup("BG-${DateTime.now().millisecondsSinceEpoch}", name, code);
            });
          },
          onGroupJoined: (code) {
            setState(() {
              state.setSquadGroup("BG-${DateTime.now().millisecondsSinceEpoch}", "Weekend Queens", code);
            });
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D1B14)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _getTabTitle(),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.people_outline_rounded, color: Color(0xFF2D1B14)),
            onPressed: () => setState(() => _currentTab = 6), // Members view
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Color(0xFF2D1B14)),
            onPressed: () => setState(() => _currentTab = 7), // Settings view
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: const Color(0xFFF0E0DA), width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentTab > 5 ? 0 : _currentTab,
          onTap: (idx) {
            setState(() {
              _currentTab = idx;
            });
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: BloomColors.primary,
          unselectedItemColor: const Color(0xFFA89B94),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.feed_outlined), activeIcon: Icon(Icons.feed), label: "Feed"),
            BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined), activeIcon: Icon(Icons.calendar_month), label: "Calendar"),
            BottomNavigationBarItem(icon: Icon(Icons.location_on_outlined), activeIcon: Icon(Icons.location_on), label: "Location"),
            BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), activeIcon: Icon(Icons.shopping_bag), label: "Products"),
            BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline_rounded), activeIcon: Icon(Icons.chat_bubble_rounded), label: "Chat"),
            BottomNavigationBarItem(icon: Icon(Icons.checklist_rounded), activeIcon: Icon(Icons.checklist_rtl_rounded), label: "Shopping"),
          ],
        ),
      ),
    );
  }

  String _getTabTitle() {
    switch (_currentTab) {
      case 0:
        return "Bestie Circle";
      case 1:
        return "Shared Calendar";
      case 2:
        return "Live Location";
      case 3:
        return "Collections";
      case 4:
        return "Group Chat";
      case 5:
        return "Shopping List";
      case 6:
        return "Circle Roster";
      case 7:
        return "Circle Settings";
      default:
        return "Bestie Circle";
    }
  }

  Widget _buildBody() {
    switch (_currentTab) {
      case 0:
        return BestieFeedView(
          state: widget.state,
          onTabSelect: (idx) {
            setState(() {
              _currentTab = idx;
            });
          },
        );
      case 1:
        return BestieCalendarView(state: widget.state);
      case 2:
        return BestieLocationView(state: widget.state);
      case 3:
        return BestieProductsView(state: widget.state);
      case 4:
        return BestieChatView(state: widget.state);
      case 5:
        return BestieShoppingView(state: widget.state);
      case 6:
        return BestieMembersView(state: widget.state);
      case 7:
        return BestieSettingsView(
          state: widget.state,
          onGroupDissolved: () {
            setState(() {
              widget.state.clearSquadGroup();
              _currentTab = 0;
            });
          },
        );
      default:
        return BestieFeedView(
          state: widget.state,
          onTabSelect: (idx) {
            setState(() {
              _currentTab = idx;
            });
          },
        );
    }
  }
}
