import 'dart:async';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../theme/bloom_theme.dart';
import '../../state/bloom_state.dart';
import '../../models/partner_model.dart';
import '../shop/act_saved_products.dart';
import 'act_pregnancy_onboarding.dart';
import 'act_pregnancy_offboarding.dart';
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
  String _getInitials(String name) {
    if (name.isEmpty) return "?";
    final parts = name.split(" ");
    String res = "";
    for (var part in parts) {
      if (part.isNotEmpty) res += part[0];
    }
    return res.toUpperCase().substring(0, res.length.clamp(0, 2));
  }

  // ── Shared building blocks ──────────────────────────────────────────────

  Widget _glass({
    required Widget child,
    EdgeInsetsGeometry? padding,
    double radius = 22,
    double opacity = 0.62,
    double blur = 18,
    Border? border,
    List<BoxShadow>? shadow,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow:
            shadow ??
            [
              BoxShadow(
                color: const Color(0xFF6B4A3D).withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding ?? const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(opacity),
              borderRadius: BorderRadius.circular(radius),
              border:
                  border ??
                  Border.all(color: Colors.white.withOpacity(0.75), width: 1.2),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  /// A soft duotone icon bubble — gradient fill, glow, thin light ring.
  Widget _iconBubble(IconData icon, Color color, {double size = 46}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [color.withOpacity(0.30), color.withOpacity(0.10)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withOpacity(0.85), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.20),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: color, size: size * 0.46),
    );
  }

  Widget _blob(double size, Color color) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }

  Widget _buildAmbientBackground() {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFF4EE), Color(0xFFFBEFF6), Color(0xFFF5F1FB)],
            ),
          ),
        ),
        Positioned(
          top: -70,
          left: -60,
          child: _blob(220, const Color(0xFFFFC9B0).withOpacity(0.5)),
        ),
        Positioned(
          top: 150,
          right: -90,
          child: _blob(260, const Color(0xFFE2C7F5).withOpacity(0.42)),
        ),
        Positioned(
          bottom: 60,
          left: -50,
          child: _blob(220, const Color(0xFFB9E8D4).withOpacity(0.3)),
        ),
        Positioned(
          bottom: -120,
          right: -40,
          child: _blob(240, const Color(0xFFFFD3E0).withOpacity(0.38)),
        ),
      ],
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 2),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 3,
            decoration: BoxDecoration(
              color: BloomColors.primary.withOpacity(0.55),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'Outfit',
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFFA89B94),
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ── Premium card ─────────────────────────────────────────────────────────

  Widget _featureChip(IconData icon, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.16),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.28)),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscriptionCard(BuildContext context) {
    final tier = widget.state.currentTier;
    final plan = BloomPlans.fromTier(tier);
    final isFree = plan.isFree;

    if (isFree) {
      final premium = BloomPlans.premium;
      return GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SubscriptionPlansScreen(state: widget.state),
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: premium.primaryColor.withOpacity(0.32),
                blurRadius: 26,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(gradient: premium.gradient),
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.22),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.5),
                                width: 1.3,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.workspace_premium_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Unlock Bloom Premium',
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Thoughtful care, made just for you 💕',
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
                          _featureChip(
                            Icons.auto_awesome_rounded,
                            'AI Insights',
                          ),
                          const SizedBox(width: 8),
                          _featureChip(Icons.groups_rounded, 'Squad'),
                          const SizedBox(width: 8),
                          _featureChip(
                            Icons.all_inclusive_rounded,
                            'Unlimited',
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Start Free Trial',
                                style: TextStyle(
                                  fontFamily: 'Outfit',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: premium.primaryColor,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                                color: premium.primaryColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: -18,
                  right: -6,
                  child: Icon(
                    Icons.favorite_rounded,
                    color: Colors.white.withOpacity(0.14),
                    size: 88,
                  ),
                ),
                Positioned(
                  bottom: -20,
                  left: -18,
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white.withOpacity(0.10),
                    size: 70,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Subscribed user — plan badge + manage
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MySubscriptionScreen(state: widget.state),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: plan.primaryColor.withOpacity(0.28),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: plan.gradient),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.4),
                      width: 1.2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(plan.emoji, style: const TextStyle(fontSize: 24)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.name,
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        plan.tagline,
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.88),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.22),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white.withOpacity(0.35)),
                  ),
                  child: const Text(
                    'Manage',
                    style: TextStyle(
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
        ),
      ),
    );
  }

  // ── Gems card ────────────────────────────────────────────────────────────

  Widget _gemStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Outfit',
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Outfit',
            fontSize: 10.5,
            color: Colors.white.withOpacity(0.75),
          ),
        ),
      ],
    );
  }

  Widget _buildGemsCard(BuildContext context) {
    final gems = widget.state.gems;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B5CF6).withOpacity(0.32),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF6366F1),
                    Color(0xFF8B5CF6),
                    Color(0xFFEC4899),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.14),
                        ),
                      ),
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.22),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.55),
                            width: 1.4,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Text('💎', style: TextStyle(fontSize: 28)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$gems',
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                  Text(
                    'GEMS COLLECTED',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                      color: Colors.white.withOpacity(0.82),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _gemStat('+100 💎', 'PER AD')),
                      Container(
                        width: 1,
                        height: 30,
                        color: Colors.white.withOpacity(0.25),
                      ),
                      Expanded(child: _gemStat('4', 'PERKS')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _showWatchAdDialog(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 13,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.play_circle_fill_rounded,
                                    color: Color(0xFF6366F1),
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Watch Ad for +100',
                                    style: TextStyle(
                                      fontFamily: 'Outfit',
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5,
                                      color: Color(0xFF3F3D8A),
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF6366F1,
                                  ).withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                  color: Color(0xFF6366F1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () => _showRedeemRewardsSheet(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                    ),
                    child: Text(
                      'Use Gems in Store  →',
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                        color: Colors.white.withOpacity(0.92),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: -34,
              left: -34,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Menu item ────────────────────────────────────────────────────────────

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = BloomColors.primary,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: _glass(
            radius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                _iconBubble(icon, iconColor),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2D1B14),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 11.5,
                          color: Color(0xFFA89B94),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.7),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFF0E0DA)),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: Color(0xFFBBA9A2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.state.currentUser;

    return Scaffold(
      backgroundColor: Colors.transparent,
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
      body: Stack(
        children: [
          Positioned.fill(child: _buildAmbientBackground()),
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, widget.isTab ? 14 : 4, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ── Profile Header ────────────────────────────────────
                SizedBox(
                  width: 108,
                  height: 108,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        top: 2,
                        left: 4,
                        child: Icon(
                          Icons.favorite_rounded,
                          color: BloomColors.primary.withOpacity(0.28),
                          size: 15,
                        ),
                      ),
                      Positioned(
                        bottom: 6,
                        right: 0,
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          color: const Color(0xFFB07FD4).withOpacity(0.4),
                          size: 14,
                        ),
                      ),
                      Container(
                        width: 96,
                        height: 96,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.85),
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: BloomColors.primary.withOpacity(0.28),
                              blurRadius: 22,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                BloomColors.primary,
                                BloomColors.gradientBottom,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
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
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.state.name.isNotEmpty ? widget.state.name : "Bestie",
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2D1B14),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  "We're blooming with you, every phase 💕",
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: const Color(0xFFB78D8D).withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 10),
                _glass(
                  radius: 30,
                  opacity: 0.55,
                  blur: 12,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: user != null
                              ? const Color(0xFF6BCB9B)
                              : const Color(0xFFA89B94),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        user != null ? "Google Connected" : "Guest Account",
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: user != null
                              ? const Color(0xFF3F9E71)
                              : const Color(0xFF8C7F79),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // ── Premium / Subscription card ──────────────────────
                _buildSubscriptionCard(context),
                const SizedBox(height: 14),

                // ── Gems & Rewards ────────────────────────────────────
                _buildGemsCard(context),
                const SizedBox(height: 22),

                _buildMenuItem(
                  icon: Icons.star_rounded,
                  iconColor: const Color(0xFFF9A8D4),
                  title: "Achievements",
                  subtitle: "Celebrate your wellness milestones",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            AchievementsScreen(state: widget.state),
                      ),
                    );
                  },
                ),

                _buildMenuItem(
                  icon: Icons.person_rounded,
                  iconColor: const Color(0xFF6BCB9B),
                  title: "My Details",
                  subtitle: "Height, weight, period length & stress",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            MyDetailsScreen(state: widget.state),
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

                const SizedBox(height: 10),

                Align(
                  alignment: Alignment.centerLeft,
                  child: _sectionLabel("MY BLOOM"),
                ),

                _buildMenuItem(
                  icon: Icons.document_scanner_rounded,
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
                  icon: Icons.favorite_rounded,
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
                  icon: Icons.alarm_rounded,
                  title: "Reminders",
                  subtitle: "Manage daily tasks",
                  iconColor: const Color(0xFFD94F4F),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            RemindersScreen(state: widget.state),
                      ),
                    );
                  },
                ),

                _buildMenuItem(
                  icon: Icons.check_circle_rounded,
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
                        builder: (context) =>
                            MySquadScreen(state: widget.state),
                      ),
                    );
                  },
                ),

                _buildMenuItem(
                  icon: Icons.monitor_weight_rounded,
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

                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: _sectionLabel("PREFERENCES"),
                ),

                // Push Notifications
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: _glass(
                    radius: 22,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        _iconBubble(
                          Icons.notifications_active_rounded,
                          BloomColors.primary,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                "Push Notifications",
                                style: TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF2D1B14),
                                ),
                              ),
                              Text(
                                "Receive reminders and updates",
                                style: TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 11.5,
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
                ),

                // ── Partner Sharing — special, always last ───────────
                if (widget.state.hasPartner)
                  _PartnerSharingSection(state: widget.state),

                // Sign Out
                if (user != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: SizedBox(
                      width: double.infinity,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            widget.state.signOut();
                            if (!widget.isTab && Navigator.canPop(context)) {
                              Navigator.pop(context);
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Logged out successfully, bestie",
                                ),
                              ),
                            );
                          },
                          child: _glass(
                            radius: 18,
                            opacity: 0.5,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            border: Border.all(
                              color: BloomColors.primary.withOpacity(0.3),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.logout_rounded,
                                  color: BloomColors.primary,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Sign Out of Google",
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: BloomColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showGoalSelectionSheet(BuildContext context, BloomState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
                  if (state.isPregnant) {
                    Navigator.pop(ctx);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => PregnancyOffboardingScreen(state: state))).then((_) => setState(() {}));
                  } else {
                    state.updatePregnancyState(false, null);
                    state.updatePostpartumState(false, null);
                    Navigator.pop(ctx);
                    setState(() {});
                  }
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
                  if (!state.isPregnant) {
                    Navigator.pop(ctx);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => PregnancyOnboardingScreen(state: state))).then((_) => setState(() {}));
                  } else {
                    Navigator.pop(ctx);
                  }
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
                  if (state.isPregnant) {
                    Navigator.pop(ctx);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => PregnancyOffboardingScreen(state: state))).then((_) => setState(() {}));
                  } else {
                    state.updatePostpartumState(true, DateTime.now());
                    state.updatePregnancyState(false, null);
                    Navigator.pop(ctx);
                    setState(() {});
                  }
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showWatchAdDialog(BuildContext context) {
    AdService.instance.showRewardedAd(
      onUserEarnedReward: (reward) {
        widget.state.addGems(100);
        if (mounted) setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '🎉 Google Reward Ad completed! +100 Gems claimed! 💎',
            ),
            backgroundColor: Color(0xFF8B5CF6),
          ),
        );
      },
      onAdNotReady: (msg) {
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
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
                                    final success = widget.state.spendGems(
                                      cost,
                                    );
                                    if (success) {
                                      setSheetState(() {});
                                      setState(() {});
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Unlocked ${item['title']}! ✨',
                                          ),
                                          backgroundColor: const Color(
                                            0xFF10B981,
                                          ),
                                        ),
                                      );
                                    }
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Watch a video ad to earn more Gems! (Need ${cost - currentGems} more 💎)',
                                        ),
                                        backgroundColor: const Color(
                                          0xFFEF4444,
                                        ),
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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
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

  const _VideoAdDialog({required this.state, required this.onAdCompleted});

  @override
  State<_VideoAdDialog> createState() => _VideoAdDialogState();
}

class _VideoAdDialogState extends State<_VideoAdDialog>
    with SingleTickerProviderStateMixin {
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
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
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white70,
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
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
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF312E81),
                    Color(0xFF4C1D95),
                    Color(0xFF831843),
                  ],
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
                          scale: Tween(
                            begin: 0.95,
                            end: 1.05,
                          ).animate(_pulseController),
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.6),
                                width: 2,
                              ),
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
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(20),
                        ),
                        child: LinearProgressIndicator(
                          value: (5 - _secondsRemaining) / 5.0,
                          backgroundColor: Colors.white12,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFEC4899),
                          ),
                          minHeight: 6,
                        ),
                      ),
                    ),
                  ] else ...[
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('💎', style: TextStyle(fontSize: 54)),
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
            if (_isCompleted) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          '🎉 100 Gems successfully added to your balance!',
                        ),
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
                  const Icon(
                    Icons.info_outline,
                    size: 14,
                    color: Colors.white60,
                  ),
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

// ── Partner Sharing — special treatment, always the last card ────────────

class _PartnerSharingSection extends StatefulWidget {
  final BloomState state;
  const _PartnerSharingSection({required this.state});

  @override
  State<_PartnerSharingSection> createState() => _PartnerSharingSectionState();
}

class _PartnerSharingSectionState extends State<_PartnerSharingSection>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  IconData _iconFor(String label) {
    switch (label) {
      case 'Cycle Phase & Day':
        return Icons.loop_rounded;
      case 'Mood & Emotional State':
        return Icons.mood_rounded;
      case 'Symptoms':
        return Icons.healing_rounded;
      case 'Sex Drive':
        return Icons.favorite_rounded;
      case 'Journal Entries':
        return Icons.menu_book_rounded;
      case 'Water Intake':
        return Icons.water_drop_rounded;
      case 'Medications':
        return Icons.medication_rounded;
      case 'Cravings':
        return Icons.restaurant_rounded;
      case 'Pregnancy Progress':
        return Icons.pregnant_woman_rounded;
      case 'Doctor Appointments':
        return Icons.event_available_rounded;
      default:
        return Icons.visibility_rounded;
    }
  }

  Widget _iconBubble(IconData icon, Color color, {double size = 34}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [color.withOpacity(0.28), color.withOpacity(0.08)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.46, color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final partner = widget.state.partner;
    final privacy = partner.privacy;
    final partnerName = partner.partnerName ?? 'Partner';

    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(1.6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(27),
          gradient: const LinearGradient(
            colors: [Color(0xFF8B5CF6), Color(0xFFEC4899), Color(0xFF6366F1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF8B5CF6).withOpacity(0.22),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25.5),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.72),
                borderRadius: BorderRadius.circular(25.5),
              ),
              child: Column(
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.vertical(
                        top: const Radius.circular(25.5),
                        bottom: Radius.circular(_expanded ? 0 : 25.5),
                      ),
                      onTap: () => setState(() => _expanded = !_expanded),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF8B5CF6),
                                    Color(0xFFEC4899),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                '💜',
                                style: TextStyle(fontSize: 22),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Partner Sharing',
                                    style: TextStyle(
                                      fontFamily: 'Outfit',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF2D1B14),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      FadeTransition(
                                        opacity: Tween(
                                          begin: 0.35,
                                          end: 1.0,
                                        ).animate(_pulseController),
                                        child: Container(
                                          width: 7,
                                          height: 7,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Color(0xFF10B981),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Live with $partnerName',
                                        style: const TextStyle(
                                          fontFamily: 'Outfit',
                                          fontSize: 12,
                                          color: Color(0xFF3F9E71),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.7),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(
                                    0xFF8B5CF6,
                                  ).withOpacity(0.25),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                _expanded
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                color: const Color(0xFF7C3AED),
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 220),
                    crossFadeState: _expanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    firstChild: const SizedBox(
                      width: double.infinity,
                      height: 0,
                    ),
                    secondChild: Column(
                      children: [
                        Container(
                          height: 1,
                          margin: const EdgeInsets.symmetric(horizontal: 14),
                          color: const Color(0xFF8B5CF6).withOpacity(0.12),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: Text(
                            'Choose what $partnerName is allowed to see in their view',
                            style: const TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 12,
                              color: Color(0xFFA89B94),
                            ),
                          ),
                        ),
                        _toggleTile(
                          'Cycle Phase & Day',
                          'Phase status, cycle day & predictions',
                          privacy.showCyclePhase,
                          (v) => _update(privacy.copyWith(showCyclePhase: v)),
                        ),
                        _toggleTile(
                          'Mood & Emotional State',
                          'Daily mood logs',
                          privacy.showMoment,
                          (v) => _update(privacy.copyWith(showMoment: v)),
                        ),
                        _toggleTile(
                          'Symptoms',
                          'Log of physical symptoms',
                          privacy.showSymptoms,
                          (v) => _update(privacy.copyWith(showSymptoms: v)),
                        ),
                        _toggleTile(
                          'Sex Drive',
                          'Libido indicators',
                          privacy.showSexDrive,
                          (v) => _update(privacy.copyWith(showSexDrive: v)),
                        ),
                        _toggleTile(
                          'Journal Entries',
                          'Personal notes snippets',
                          privacy.showJournal,
                          (v) => _update(privacy.copyWith(showJournal: v)),
                        ),
                        _toggleTile(
                          'Water Intake',
                          'Hydration progress',
                          privacy.showWaterIntake,
                          (v) => _update(privacy.copyWith(showWaterIntake: v)),
                        ),
                        _toggleTile(
                          'Medications',
                          'Medication and supplement reminders',
                          privacy.showMedications,
                          (v) => _update(privacy.copyWith(showMedications: v)),
                        ),
                        _toggleTile(
                          'Cravings',
                          'Shared food & snack cravings',
                          privacy.showCravings,
                          (v) => _update(privacy.copyWith(showCravings: v)),
                        ),
                        _toggleTile(
                          'Pregnancy Progress',
                          'Baby growth, week & due date',
                          privacy.showPregnancy,
                          (v) => _update(privacy.copyWith(showPregnancy: v)),
                        ),
                        _toggleTile(
                          'Doctor Appointments',
                          'Upcoming medical appointments',
                          privacy.showAppointments,
                          (v) => _update(privacy.copyWith(showAppointments: v)),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _toggleTile(
    String label,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: value
              ? const Color(0xFF8B5CF6).withOpacity(0.08)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            _iconBubble(
              _iconFor(label),
              value ? const Color(0xFF7C3AED) : const Color(0xFFB3A6AF),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 13.5,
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
            Transform.scale(
              scale: 0.85,
              child: CupertinoSwitch(
                value: value,
                activeTrackColor: const Color(0xFF7C3AED),
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _update(PartnerPrivacySettings updated) {
    widget.state.updatePartnerPrivacy(updated);
    setState(() {});
  }
}
