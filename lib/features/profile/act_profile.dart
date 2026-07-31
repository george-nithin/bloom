import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../theme/bloom_theme.dart';
import '../../state/bloom_state.dart';
import '../../models/partner_model.dart';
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
import '../reports/act_lab_report_analyzer.dart';
import '../../services/ad_service.dart';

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
            const SizedBox(height: 16),

            // ── Gems & Rewards (Watch Video Ads) ─────────────────────────
            _buildGemsCard(context),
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
              icon: Icons.document_scanner,
              iconColor: const Color(0xFFFC5C82),
              title: "Medical & Lab Reports",
              subtitle: "OCR parser & AI improvement plan",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        LabReportAnalyzerScreen(state: widget.state),
                  ),
                );
              },
            ),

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

            // ── Partner Sharing Settings ─────────────────────────────────
            if (widget.state.hasPartner) _PartnerSharingSection(state: widget.state),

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

  Widget _buildGemsCard(BuildContext context) {
    final gems = widget.state.gems;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF6366F1), // Indigo
            Color(0xFF8B5CF6), // Purple
            Color(0xFFEC4899), // Pink
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B5CF6).withOpacity(0.3),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.4),
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: const Text('💎', style: TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '$gems Gems',
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Rewards',
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Watch Google reward video ads to earn +100 Gems per ad!',
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showWatchAdDialog(context),
                  icon: const Icon(Icons.play_circle_fill, size: 20),
                  label: const Text(
                    'Google Reward Ad (+100 💎)',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF6366F1),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: () => _showRedeemRewardsSheet(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withOpacity(0.6), width: 1.5),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Use Gems',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showWatchAdDialog(BuildContext context) {
    AdService.instance.showRewardedAd(
      onUserEarnedReward: (reward) {
        widget.state.addGems(100);
        if (mounted) setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎉 Google Reward Ad completed! +100 Gems claimed! 💎'),
            backgroundColor: Color(0xFF8B5CF6),
          ),
        );
      },
      onAdNotReady: (msg) {
        // Fallback preview modal if Google AdMob is loading or running without Play Services
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => _VideoAdDialog(
            state: widget.state,
            onAdCompleted: () {
              widget.state.addGems(100);
              if (mounted) setState(() {});
            },
          ),
        );
      },
    );
  }

  void _showRedeemRewardsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final currentGems = widget.state.gems;

            final rewardItems = [
              {
                'icon': '🌸',
                'title': 'Exclusive Coquette Theme',
                'desc': 'Unlock pastel aesthetics for your personal diary',
                'cost': 200,
              },
              {
                'icon': '❄️',
                'title': 'Cycle Streak Freeze',
                'desc': 'Protect your daily care habit streak for 1 missed day',
                'cost': 100,
              },
              {
                'icon': '🧘',
                'title': 'VIP Self-Care Guide',
                'desc': 'Access expert hormone & nutrition wellness audio',
                'cost': 300,
              },
              {
                'icon': '✨',
                'title': '24-Hour Premium Pass',
                'desc': 'Unlock all Bloom Premium AI features for 1 day',
                'cost': 500,
              },
            ];

            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Gems Store & Perks',
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D1B14),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Redeem your earned video ad rewards',
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B5CF6).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFF8B5CF6).withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          '💎 $currentGems Gems',
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF7C3AED),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: rewardItems.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = rewardItems[index];
                        final cost = item['cost'] as int;
                        final canAfford = currentGems >= cost;

                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: canAfford
                                  ? const Color(0xFF8B5CF6).withOpacity(0.2)
                                  : Colors.grey.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                item['icon'] as String,
                                style: const TextStyle(fontSize: 28),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['title'] as String,
                                      style: const TextStyle(
                                        fontFamily: 'Outfit',
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2D1B14),
                                      ),
                                    ),
                                    Text(
                                      item['desc'] as String,
                                      style: TextStyle(
                                        fontFamily: 'Outfit',
                                        fontSize: 11,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () {
                                  if (canAfford) {
                                    final success = widget.state.spendGems(cost);
                                    if (success) {
                                      setSheetState(() {});
                                      setState(() {});
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Unlocked ${item['title']}! ✨'),
                                          backgroundColor: const Color(0xFF10B981),
                                        ),
                                      );
                                    }
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Watch a video ad to earn more Gems! (Need ${cost - currentGems} more 💎)'),
                                        backgroundColor: const Color(0xFFEF4444),
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: canAfford
                                      ? const Color(0xFF8B5CF6)
                                      : Colors.grey[300],
                                  foregroundColor: canAfford
                                      ? Colors.white
                                      : Colors.grey[600],
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  '$cost 💎',
                                  style: const TextStyle(
                                    fontFamily: 'Outfit',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _VideoAdDialog extends StatefulWidget {
  final BloomState state;
  final VoidCallback onAdCompleted;

  const _VideoAdDialog({
    required this.state,
    required this.onAdCompleted,
  });

  @override
  State<_VideoAdDialog> createState() => _VideoAdDialogState();
}

class _VideoAdDialogState extends State<_VideoAdDialog> with SingleTickerProviderStateMixin {
  int _secondsRemaining = 5;
  bool _isCompleted = false;
  Timer? _timer;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _startAdTimer();
  }

  void _startAdTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 1) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        _timer?.cancel();
        setState(() {
          _secondsRemaining = 0;
          _isCompleted = true;
        });
        widget.onAdCompleted();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1B4B), // Deep navy ad screen
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(
            color: const Color(0xFF8B5CF6).withOpacity(0.5),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ad Top Header Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'SPONSORED AD',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Bloom Partner',
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                if (_isCompleted)
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white70),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Reward in ${_secondsRemaining}s',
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
            const SizedBox(height: 16),

            // Video Screen Area
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF312E81), Color(0xFF4C1D95), Color(0xFF831843)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8B5CF6).withOpacity(0.2),
                    blurRadius: 15,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (!_isCompleted) ...[
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ScaleTransition(
                          scale: Tween(begin: 0.95, end: 1.05).animate(_pulseController),
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withOpacity(0.6), width: 2),
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          '✨ Hydrate & Glow Self-Care Water ✨',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Enjoy this short message from our partner',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
                        child: LinearProgressIndicator(
                          value: (5 - _secondsRemaining) / 5.0,
                          backgroundColor: Colors.white12,
                          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFEC4899)),
                          minHeight: 6,
                        ),
                      ),
                    ),
                  ] else ...[
                    // Completed overlay
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          '💎',
                          style: TextStyle(fontSize: 54),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '+100 GEMS CLAIMED!',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.amber,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Added to your Bloom wallet',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Bottom Action Area
            if (_isCompleted) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('🎉 100 Gems successfully added to your balance!'),
                        backgroundColor: Color(0xFF8B5CF6),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check_circle_rounded),
                  label: const Text(
                    'Collect 100 Gems',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ] else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.info_outline, size: 14, color: Colors.white60),
                  const SizedBox(width: 6),
                  Text(
                    'Keep video open for full 5s to receive reward',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PartnerSharingSection extends StatefulWidget {
  final BloomState state;
  const _PartnerSharingSection({required this.state});

  @override
  State<_PartnerSharingSection> createState() => _PartnerSharingSectionState();
}

class _PartnerSharingSectionState extends State<_PartnerSharingSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final partner = widget.state.partner;
    final privacy = partner.privacy;
    final partnerName = partner.partnerName ?? 'Partner';

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Text('💜', style: TextStyle(fontSize: 24)),
            title: Text(
              'Partner Sharing',
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF2D1B14),
              ),
            ),
            subtitle: Text(
              'Sharing with $partnerName',
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 12,
                color: Color(0xFF10B981),
                fontWeight: FontWeight.w600,
              ),
            ),
            trailing: Icon(
              _expanded
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              color: const Color(0xFF7C3AED),
            ),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
          if (_expanded) ...[
            const Divider(height: 1, color: Color(0xFFF3F4F6)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Choose what $partnerName is allowed to see in their view:',
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 12,
                  color: Color(0xFFA89B94),
                ),
              ),
            ),
            _ToggleTile(
              label: 'Cycle Phase & Day',
              subtitle: 'Phase status, cycle day & predictions',
              value: privacy.showCyclePhase,
              onChanged: (v) => _update(privacy.copyWith(showCyclePhase: v)),
            ),
            _ToggleTile(
              label: 'Mood & Emotional State',
              subtitle: 'Daily mood logs',
              value: privacy.showMoment,
              onChanged: (v) => _update(privacy.copyWith(showMoment: v)),
            ),
            _ToggleTile(
              label: 'Symptoms',
              subtitle: 'Log of physical symptoms',
              value: privacy.showSymptoms,
              onChanged: (v) => _update(privacy.copyWith(showSymptoms: v)),
            ),
            _ToggleTile(
              label: 'Sex Drive',
              subtitle: 'Libido indicators',
              value: privacy.showSexDrive,
              onChanged: (v) => _update(privacy.copyWith(showSexDrive: v)),
            ),
            _ToggleTile(
              label: 'Journal Entries',
              subtitle: 'Personal notes snippets',
              value: privacy.showJournal,
              onChanged: (v) => _update(privacy.copyWith(showJournal: v)),
            ),
            _ToggleTile(
              label: 'Water Intake',
              subtitle: 'Hydration progress',
              value: privacy.showWaterIntake,
              onChanged: (v) => _update(privacy.copyWith(showWaterIntake: v)),
            ),
            _ToggleTile(
              label: 'Medications',
              subtitle: 'Medication and supplement reminders',
              value: privacy.showMedications,
              onChanged: (v) => _update(privacy.copyWith(showMedications: v)),
            ),
            _ToggleTile(
              label: 'Cravings',
              subtitle: 'Shared food & snack cravings',
              value: privacy.showCravings,
              onChanged: (v) => _update(privacy.copyWith(showCravings: v)),
            ),
            _ToggleTile(
              label: 'Pregnancy Progress',
              subtitle: 'Baby growth, week & due date',
              value: privacy.showPregnancy,
              onChanged: (v) => _update(privacy.copyWith(showPregnancy: v)),
            ),
            _ToggleTile(
              label: 'Doctor Appointments',
              subtitle: 'Upcoming medical appointments',
              value: privacy.showAppointments,
              onChanged: (v) => _update(privacy.copyWith(showAppointments: v)),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  void _update(PartnerPrivacySettings updated) {
    widget.state.updatePartnerPrivacy(updated);
    setState(() {});
  }
}

class _ToggleTile extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D1B14),
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 11,
                    color: Color(0xFFA89B94),
                  ),
                ),
              ],
            ),
          ),
          CupertinoSwitch(
            value: value,
            activeTrackColor: const Color(0xFF7C3AED),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

