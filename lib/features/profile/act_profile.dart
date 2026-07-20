import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../theme/bloom_theme.dart';
import '../../state/bloom_state.dart';
import '../shop/act_saved_products.dart';
import '../self_care/act_habits.dart';
import '../reminders/act_reminders.dart';
import '../journal/frag_journal.dart'; // Ensure it's imported for My Diary
import '../analysis/act_weight_analytics.dart'; // Ensure it's imported for My Diary
import 'act_my_details.dart';
import '../squad/act_my_squad.dart';
import '../subscription/act_subscription_plans.dart';
import '../subscription/act_my_subscription.dart';
import '../../models/subscription_plan.dart';
import '../achievements/act_achievements.dart';

class ProfileScreen extends StatefulWidget {
  final BloomState state;
  final bool isTab;

  const ProfileScreen({Key? key, required this.state, this.isTab = false})
    : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.state.name;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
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

  Widget _buildSubscriptionCard(BuildContext context) {
    final tier = widget.state.currentTier;
    final plan = BloomPlans.fromTier(tier);
    final isFree = plan.isFree;

    if (isFree) {
      // Upgrade prompt for free users
      return GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SubscriptionPlansScreen(state: widget.state),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: BloomPlans.premium.gradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: BloomPlans.premium.primaryColor.withOpacity(0.25),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Text('✨', style: TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Unlock Bloom Premium',
                      style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'AI insights, Groups, unlimited tracking & more',
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.85),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size: 16,
              ),
            ],
          ),
        ),
      );
    }

    // Subscribed user — show plan badge + manage
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MySubscriptionScreen(state: widget.state),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: plan.gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: plan.primaryColor.withOpacity(0.2),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(plan.emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.name,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    plan.tagline,
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Manage',
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = BloomColors.primary,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Outfit',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF2D1B14),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'Outfit',
            fontSize: 12,
            color: Color(0xFFA89B94),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 16,
          color: Color(0xFFD0C0C0),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.state.currentUser;

    return Scaffold(
      backgroundColor: widget.isTab
          ? Colors.transparent
          : BloomColors.scaffoldBg,
      appBar: widget.isTab
          ? null
          : AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: Color(0xFF2D1B14)),
                onPressed: () => Navigator.pop(context),
              ),
              title: const Text(
                "My Profile",
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D1B14),
                ),
              ),
              centerTitle: true,
            ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Header
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [BloomColors.primary, BloomColors.gradientBottom],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: BloomColors.primary.withOpacity(0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                _getInitials(widget.state.name),
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.state.name.isNotEmpty ? widget.state.name : "Bestie",
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2D1B14),
              ),
            ),
            Text(
              user != null ? "Google Connected" : "Guest Account",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: user != null
                    ? const Color(0xFF6BCB9B)
                    : const Color(0xFFA89B94),
              ),
            ),
            const SizedBox(height: 32),

            // ── Premium / Subscription card ──────────────────────────────
            _buildSubscriptionCard(context),
            const SizedBox(height: 24),

            // Edit Name
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: BloomColors.primary.withOpacity(0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Display Name",
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D1B14),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _nameController,
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 14,
                            color: Color(0xFF2D1B14),
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: BloomColors.scaffoldBg,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                color: Color(0xFFF0E0DA),
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                color: BloomColors.primary,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          final newName = _nameController.text.trim();
                          if (newName.isNotEmpty) {
                            widget.state.updateName(newName);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Name updated! 🌸")),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: BloomColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          "Save",
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            _buildMenuItem(
              icon: Icons.star_rounded,
              iconColor: const Color(0xFFF9A8D4),
              title: "Achievements",
              subtitle: "Celebrate your wellness milestones",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AchievementsScreen(state: widget.state),
                  ),
                );
              },
            ),

            _buildMenuItem(
              icon: Icons.person_outline,
              iconColor: const Color(0xFF6BCB9B),
              title: "My Details",
              subtitle: "Height, weight, period length & stress",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MyDetailsScreen(state: widget.state),
                  ),
                ).then((_) {
                  setState(() {}); // Refresh when returning
                });
              },
            ),

            _buildMenuItem(
              icon: Icons.flag_rounded,
              iconColor: const Color(0xFFFC5C82),
              title: "Current Goal",
              subtitle: widget.state.isPregnant
                  ? "Pregnancy Journey"
                  : widget.state.isPostpartum
                  ? "Postpartum Journey"
                  : "Cycle Tracking",
              onTap: () {
                _showGoalSelectionSheet(context, widget.state);
              },
            ),

            const SizedBox(height: 24),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "MY BLOOM",
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFA89B94),
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 12),

            _buildMenuItem(
              icon: Icons.favorite,
              iconColor: const Color(0xFFFC5C82),
              title: "Saved Products",
              subtitle: "Your cycle-synced favorites",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        SavedProductsScreen(state: widget.state),
                  ),
                );
              },
            ),

            _buildMenuItem(
              icon: Icons.alarm,
              title: "Reminders",
              subtitle: "Manage daily tasks",
              iconColor: const Color(0xFFD94F4F),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RemindersScreen(state: widget.state),
                  ),
                );
              },
            ),

            _buildMenuItem(
              icon: Icons.check_circle_outline,
              title: "Habits",
              subtitle: "Track your daily care",
              iconColor: const Color(0xFF6BCB9B),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HabitsScreen(state: widget.state),
                  ),
                );
              },
            ),

            _buildMenuItem(
              icon: Icons.book_rounded,
              iconColor: const Color(0xFFB07FD4),
              title: "My Diary",
              subtitle: "Your private journal entries",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Scaffold(
                      appBar: AppBar(
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        leading: IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Color(0xFF2D1B14),
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      body: JournalTab(state: widget.state),
                    ),
                  ),
                );
              },
            ),

            _buildMenuItem(
              icon: Icons.group_rounded,
              iconColor: const Color(0xFF3B82F6),
              title: "My Squad",
              subtitle: "Connect with your besties",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MySquadScreen(state: widget.state),
                  ),
                );
              },
            ),

            _buildMenuItem(
              icon: Icons.monitor_weight_outlined,
              iconColor: const Color(0xFF9333EA),
              title: "Body Metrics",
              subtitle: "Weight tracking & analytics",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        WeightAnalyticsScreen(state: widget.state),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "PREFERENCES",
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFA89B94),
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Push Notifications with CupertinoSwitch
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              margin: const EdgeInsets.only(bottom: 32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: BloomColors.primary.withOpacity(0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: BloomColors.primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      color: BloomColors.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          "Push Notifications",
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2D1B14),
                          ),
                        ),
                        Text(
                          "Receive reminders and updates",
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 12,
                            color: Color(0xFFA89B94),
                          ),
                        ),
                      ],
                    ),
                  ),
                  CupertinoSwitch(
                    value: widget.state.notificationsEnabled,
                    activeTrackColor: BloomColors.primary,
                    onChanged: (bool value) {
                      widget.state.updateNotificationsEnabled(value);
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            value
                                ? "Notifications enabled! 🌸"
                                : "Notifications paused 🤫",
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Sign Out
            if (user != null)
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () {
                    widget.state.signOut();
                    if (!widget.isTab && Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Logged out successfully, bestie"),
                      ),
                    );
                  },
                  icon: const Icon(Icons.logout, color: BloomColors.primary),
                  label: const Text(
                    "Sign Out of Google",
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: BloomColors.primary,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: BloomColors.primary.withOpacity(0.3),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showGoalSelectionSheet(BuildContext context, BloomState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Choose Your Goal",
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D1B14),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text(
                  "Cycle Tracking",
                  style: TextStyle(fontFamily: 'Outfit'),
                ),
                leading: const Icon(Icons.loop, color: BloomColors.primary),
                onTap: () {
                  state.updatePregnancyState(false, null);
                  state.updatePostpartumState(false, null);
                  Navigator.pop(ctx);
                  setState(() {});
                },
              ),
              ListTile(
                title: const Text(
                  "Pregnancy",
                  style: TextStyle(fontFamily: 'Outfit'),
                ),
                leading: const Icon(
                  Icons.pregnant_woman,
                  color: BloomColors.primary,
                ),
                onTap: () {
                  state.updatePregnancyState(true, DateTime.now());
                  state.updatePostpartumState(false, null);
                  Navigator.pop(ctx);
                  setState(() {});
                },
              ),
              ListTile(
                title: const Text(
                  "Postpartum",
                  style: TextStyle(fontFamily: 'Outfit'),
                ),
                leading: const Icon(
                  Icons.baby_changing_station,
                  color: BloomColors.primary,
                ),
                onTap: () {
                  state.updatePostpartumState(true, DateTime.now());
                  state.updatePregnancyState(false, null);
                  Navigator.pop(ctx);
                  setState(() {});
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
