import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../theme/bloom_theme.dart';
import '../../widgets/bloom_avatar.dart';
import '../../state/bloom_state.dart';
import '../../models/partner_model.dart';
import '../shop/act_saved_products.dart';
import '../legal/act_legal_documents.dart';
import '../shop/frag_shop.dart';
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
import 'package:provider/provider.dart';
import '../../state/partner_state.dart';

class ProfileScreen extends StatefulWidget {
  final bool isTab;

  const ProfileScreen({Key? key, this.isTab = false}) : super(key: key);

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
    final tier = context.read<BloomState>().currentTier;
    final plan = BloomPlans.fromTier(tier);
    final isFree = plan.isFree;

    if (isFree) {
      final premium = BloomPlans.premium;
      return GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SubscriptionPlansScreen()),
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
                                  'Unlock Woma Premium',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Thoughtful care, made just for you 💕',
                                  style: TextStyle(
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
      onTap: () => showManageSubscriptionBottomSheet(context),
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
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        plan.tagline,
                        style: TextStyle(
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
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            color: Colors.white.withOpacity(0.75),
          ),
        ),
      ],
    );
  }

  Widget _buildGemsCard(BuildContext context) {
    final gems = context.read<BloomState>().gems;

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
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                  Text(
                    'GEMS COLLECTED',
                    style: TextStyle(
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
                        onTap: _watchPending
                            ? null
                            : () => _showWatchAdDialog(context),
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
                              Row(
                                children: [
                                  const Icon(
                                    Icons.play_circle_fill_rounded,
                                    color: Color(0xFF6366F1),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _watchPending
                                        ? 'Loading video…'
                                        : 'Watch Ad for +100',
                                    style: const TextStyle(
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
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2D1B14),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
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
    final state = context.watch<BloomState>();
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      appBar: widget.isTab
          ? null
          : AppBar(
              backgroundColor: BloomColors.scaffoldBg,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.close, color: BloomColors.textDark),
                onPressed: () => Navigator.pop(context),
              ),
              title: const Text(
                "Settings",
                style: TextStyle(
                  color: BloomColors.textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              centerTitle: true,
            ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          if (widget.isTab) const SizedBox(height: 16),

          _buildProfileHeader(context),

          const SizedBox(height: 24),
          _buildGoalSelection(context),
          const SizedBox(height: 8),

          _buildHeader("Account details", showAction: true),
          _buildPremiumBanner(context),

          _buildHeader("My Woma"),
          _buildSimpleTile(
            icon: Icons.person_rounded,
            accentColor: BloomColors.primary,
            title: "My Details",
            subtitle: "View or edit your personal info.",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => MyDetailsScreen()),
              ).then((_) => setState(() {}));
            },
          ),
          _buildSimpleTile(
            icon: Icons.document_scanner_rounded,
            accentColor: const Color(0xFF4A90D9),
            title: "Medical & Lab Reports",
            subtitle: "View and analyze your uploaded reports.",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => LabReportAnalyzerScreen()),
              );
            },
          ),
          _buildSimpleTile(
            icon: Icons.shopping_bag_rounded,
            accentColor: const Color(0xFFE59A28),
            title: "Woma Shop",
            subtitle: "Curated wellness, skincare & cycle essentials.",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Scaffold(
                    backgroundColor: BloomColors.scaffoldBg,
                    appBar: AppBar(
                      backgroundColor: Colors.white,
                      elevation: 0,
                      leading: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black),
                        onPressed: () => Navigator.pop(context),
                      ),
                      title: const Text(
                        "Woma Shop",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ),
                    body: const ShopTab(),
                  ),
                ),
              );
            },
          ),
          _buildSimpleTile(
            icon: Icons.favorite_rounded,
            accentColor: const Color(0xFFE85D8A),
            title: "Saved Products",
            subtitle: "See your saved wellness products here.",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SavedProductsScreen()),
              );
            },
          ),
          _buildSimpleTile(
            icon: Icons.notifications_active_rounded,
            accentColor: const Color(0xFF8C5CF2),
            title: "Reminders",
            subtitle: "Manage your daily alerts and schedules.",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => RemindersScreen()),
              );
            },
          ),
          _buildSimpleTile(
            icon: Icons.menu_book_rounded,
            accentColor: const Color(0xFFF07B56),
            title: "My Diary",
            subtitle: "Read and revisit your past entries.",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => Scaffold(
                    appBar: AppBar(
                      backgroundColor: Colors.white,
                      elevation: 0,
                      leading: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    body: JournalTab(),
                  ),
                ),
              );
            },
          ),
          _buildSimpleTile(
            icon: Icons.monitor_weight_rounded,
            accentColor: const Color(0xFF3DA6A6),
            title: "Body Metrics",
            subtitle: "Track your weight and body history.",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => WeightAnalyticsScreen()),
              );
            },
          ),

          _buildHeader("Other"),
          _buildSimpleTile(
            icon: Icons.star_rounded,
            accentColor: const Color(0xFFE59A28),
            title: "Rate the app",
            subtitle: "Show some love on the App Store.",
            onTap: () {},
          ),
          _buildSimpleTile(
            icon: Icons.chat_bubble_rounded,
            accentColor: const Color(0xFF8C5CF2),
            title: "Feedback",
            subtitle: "Help us improve Woma for you.",
            onTap: () {},
          ),
          _buildSimpleTile(
            icon: Icons.description_rounded,
            accentColor: const Color(0xFF4A90D9),
            title: "Terms of Use",
            subtitle: "Read our terms and service guidelines.",
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TermsOfUseScreen()),
            ),
          ),
          if (AdService.inspectorEnabled)
            ValueListenableBuilder<bool>(
              valueListenable: AdService.instance.gate.ready,
              builder: (_, ready, _) => ready
                  ? _buildSimpleTile(
                      icon: Icons.bug_report_outlined,
                      title: "Ad Inspector",
                      onTap: AdService.instance.inspectAds,
                    )
                  : const SizedBox.shrink(),
            ),
          ValueListenableBuilder<bool>(
            valueListenable: AdService.instance.privacyRequired,
            builder: (_, showOptions, _) => showOptions
                ? _buildSimpleTile(
                    icon: Icons.privacy_tip_outlined,
                    accentColor: const Color(0xFF56A86B),
                    title: "Ad privacy options",
                    subtitle: "Review or change your advertising choices.",
                    onTap: AdService.instance.gate.showOptions,
                  )
                : const SizedBox.shrink(),
          ),
          _buildSimpleTile(
            icon: Icons.shield_rounded,
            accentColor: const Color(0xFF56A86B),
            title: "Privacy Policy",
            subtitle: "See how we protect your health data.",
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
            ),
          ),

          const SizedBox(height: 6),
          _buildSimpleTile(
            icon: Icons.logout_rounded,
            accentColor: const Color(0xFFD94F4F),
            title: "Log Out",
            subtitle: "Sign out of your Woma account.",
            titleColor: const Color(0xFFD94F4F),
            onTap: () => _confirmLogout(context),
          ),
          _buildSimpleTile(
            icon: Icons.delete_forever_rounded,
            accentColor: const Color(0xFFB91C1C),
            title: "Delete Account",
            subtitle: "Permanently delete your account & all health data.",
            titleColor: const Color(0xFFB91C1C),
            onTap: () => _confirmDeleteAccount(context),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Log Out?",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: BloomColors.textDark,
          ),
        ),
        content: const Text(
          "Are you sure you want to sign out of your Woma account?",
          style: TextStyle(color: Color(0xFF5D4F5A)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Color(0xFF6B5E59)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD94F4F),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Log Out"),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<BloomState>().signOut();
      if (context.mounted && !widget.isTab) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Delete Account Permanently?",
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: BloomColors.textDark,
          ),
        ),
        content: const Text(
          "This will permanently delete your Woma account, cycle history, journals, lab reports, and profile data. This action cannot be undone.",
          style: TextStyle(color: Color(0xFF5D4F5A), height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Color(0xFF6B5E59)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Delete Permanently"),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final error = await context.read<BloomState>().deleteAccount();
    if (!context.mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: const Color(0xFFB91C1C),
        ),
      );
      return;
    }

    if (!widget.isTab) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Widget _buildGoalSelection(BuildContext context) {
    final state = context.watch<BloomState>();
    final isPregnant = state.isPregnant;
    final tryingToConceive = state.tryingToConceive;

    return GridView.count(
      key: const ValueKey('profile_goals_2x2_grid'),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.22,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildGoalCard(
          context,
          icon: Icons.water_drop_rounded,
          accentColor: BloomColors.primary,
          title: "Track cycle",
          subtitle: "Periods & predictions",
          // Track cycle stays active whenever not pregnant (including alongside Get pregnant)
          isSelected: !isPregnant,
          onTap: () {
            if (isPregnant) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PregnancyOffboardingScreen()),
              ).then((_) => setState(() {}));
            } else if (tryingToConceive) {
              state.setTryingToConceive(false);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Switched to Cycle Tracking")),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Cycle Tracking is active")),
              );
            }
          },
        ),
        _buildGoalCard(
          context,
          icon: Icons.favorite_rounded,
          accentColor: const Color(0xFFE07A5F),
          title: "Get pregnant",
          subtitle: "Fertile days & ovulation",
          isSelected: !isPregnant && tryingToConceive,
          onTap: () {
            if (isPregnant) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PregnancyOffboardingScreen()),
              ).then((_) => setState(() {}));
            } else {
              final next = !tryingToConceive;
              state.setTryingToConceive(next);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    next
                        ? "Get Pregnant enabled alongside Cycle Tracking"
                        : "Get Pregnant turned off — Cycle Tracking remains active",
                  ),
                ),
              );
            }
          },
        ),
        _buildGoalCard(
          context,
          icon: Icons.pregnant_woman_rounded,
          accentColor: const Color(0xFF8C5CF2),
          title: "Track pregnancy",
          subtitle: "Week-by-week journey",
          isSelected: isPregnant,
          onTap: () {
            if (!isPregnant) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PregnancyOnboardingScreen()),
              ).then((_) => setState(() {}));
            }
          },
        ),
        _buildGoalCard(
          context,
          icon: Icons.spa_rounded,
          accentColor: const Color(0xFF3DA6A6),
          title: "Perimenopause",
          subtitle: "Coming soon",
          isSelected: false,
          badgeText: "Soon",
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Perimenopause tracking coming soon!"),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildGoalCard(
    BuildContext context, {
    required IconData icon,
    required Color accentColor,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
    String? badgeText,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [accentColor.withValues(alpha: 0.11), Colors.white],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? accentColor : const Color(0xFFF0E6EA),
            width: isSelected ? 1.8 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? accentColor.withValues(alpha: 0.14)
                  : const Color(0xFF2D1B14).withValues(alpha: 0.03),
              blurRadius: isSelected ? 16 : 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.13),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: accentColor, size: 21),
                ),
                if (isSelected)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: accentColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                  )
                else if (badgeText != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: BloomColors.textDark,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
                color: Color(0xFF8C7E84),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    final state = context.watch<BloomState>();
    final tier = state.currentTier;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFFFFEBF2), Color(0xFFFFF5F8), Color(0xFFFFFBF9)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          // Soft radiating sunburst rays centered behind the profile picture
          Positioned.fill(
            child: CustomPaint(
              painter: _AvatarSunburstPainter(
                rayColor: BloomColors.primary.withValues(alpha: 0.085),
                centerYFraction: 0.34,
              ),
            ),
          ),
          // Soft bottom fade so the rays melt gently into the card bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 70,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFFFFBF9).withValues(alpha: 0.0),
                      const Color(0xFFFFFBF9).withValues(alpha: 0.92),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  key: const ValueKey('profile_avatar_picker_trigger'),
                  onTap: () async {
                    final chosen = await showBloomAvatarPickerSheet(
                      context,
                      currentAvatarId: state.avatarId,
                    );
                    if (chosen != null) {
                      await state.setAvatarId(chosen);
                    }
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      // Soft luminous center halo behind avatar
                      Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: BloomColors.primary.withValues(
                                alpha: 0.22,
                              ),
                              blurRadius: 26,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 96,
                        height: 96,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.85),
                          border: Border.all(
                            color: BloomColors.primary.withValues(alpha: 0.28),
                            width: 2.2,
                          ),
                        ),
                        child: BloomAvatarWidget(
                          avatarId: state.avatarId,
                          size: 84,
                          fallbackInitials: _getInitials(state.name),
                          initialsFontSize: 28,
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 2,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [BloomColors.primary, Color(0xFFE85D8A)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.2),
                            boxShadow: [
                              BoxShadow(
                                color: BloomColors.primary.withValues(
                                  alpha: 0.28,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.edit_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                // Soft translucent pill badge (echoing reference's center pill under avatar)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: BloomColors.primary.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: 14,
                        color: BloomColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tier == BloomPlanTier.free
                            ? "Free Plan"
                            : "Woma Premium",
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  state.name.isNotEmpty ? state.name : 'Bestie',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  state.currentUser?.email ?? "Guest Account",
                  style: TextStyle(
                    fontSize: 13.5,
                    color: BloomColors.textDark.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionContainer(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.grey.shade100,
      indent: 56,
      endIndent: 16,
    );
  }

  Widget _buildHeader(String title, {bool showAction = false}) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 28, bottom: 12, right: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: BloomColors.textDark,
              ),
            ),
          ),
          if (showAction) ...[
            const SizedBox(width: 8),
            const Text(
              "Transactions",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF4AC47F), // Green accent for the text
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSimpleTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    Color accentColor = BloomColors.primary,
    Color? titleColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF0E6EA)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2D1B14).withValues(alpha: 0.025),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, color: accentColor, size: 22),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: titleColor ?? BloomColors.textDark,
                          letterSpacing: -0.15,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF8C7E84),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  color:
                      titleColor?.withValues(alpha: 0.7) ??
                      const Color(0xFF9C9196),
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumBanner(BuildContext context) {
    final state = context.watch<BloomState>();
    final isPremium = state.isPremium;
    return GestureDetector(
      onTap: () {
        if (isPremium) {
          showManageSubscriptionBottomSheet(context);
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SubscriptionPlansScreen()),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: BloomColors.screenGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: BloomColors.primary.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.workspace_premium_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Woma Premium",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isPremium
                        ? "Manage your active subscription"
                        : "Unlock your full Woma experience",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              color: Colors.white,
              size: 20,
            ),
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
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D1B14),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                title: const Text("Cycle Tracking", style: TextStyle()),
                leading: const Icon(Icons.loop, color: BloomColors.primary),
                onTap: () {
                  if (state.isPregnant) {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PregnancyOffboardingScreen(),
                      ),
                    ).then((_) => setState(() {}));
                  } else {
                    state.updatePregnancyState(false, null);
                    state.updatePostpartumState(false, null);
                    Navigator.pop(ctx);
                    setState(() {});
                  }
                },
              ),
              ListTile(
                title: const Text("Pregnancy", style: TextStyle()),
                leading: const Icon(
                  Icons.pregnant_woman,
                  color: BloomColors.primary,
                ),
                onTap: () {
                  if (!state.isPregnant) {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PregnancyOnboardingScreen(),
                      ),
                    ).then((_) => setState(() {}));
                  } else {
                    Navigator.pop(ctx);
                  }
                },
              ),
              ListTile(
                title: const Text("Postpartum", style: TextStyle()),
                leading: const Icon(
                  Icons.baby_changing_station,
                  color: BloomColors.primary,
                ),
                onTap: () {
                  if (state.isPregnant) {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PregnancyOffboardingScreen(),
                      ),
                    ).then((_) => setState(() {}));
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

  bool _watchPending = false;

  Future<void> _showWatchAdDialog(BuildContext context) async {
    if (_watchPending) return;
    setState(() => _watchPending = true);
    await AdService.instance.showRewardedAd(
      context: context,
      onUserEarnedReward: (reward) {
        context.read<BloomState>().addGems(100);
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
            onAdCompleted: () {
              context.read<BloomState>().addGems(100);
              if (mounted) setState(() {});
            },
          ),
        );
      },
    );
    if (mounted) setState(() => _watchPending = false);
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
            final currentGems = context.read<BloomState>().gems;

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
                'desc': 'Unlock all Woma Premium AI features for 1 day',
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
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D1B14),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Redeem your earned video ad rewards',
                            style: TextStyle(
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
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2D1B14),
                                      ),
                                    ),
                                    Text(
                                      item['desc'] as String,
                                      style: TextStyle(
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
                                    final success = context
                                        .read<BloomState>()
                                        .spendGems(cost);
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
  final VoidCallback onAdCompleted;

  const _VideoAdDialog({required this.onAdCompleted});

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
    final state = context.watch<BloomState>();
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
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Woma Partner',
                      style: TextStyle(fontSize: 12, color: Colors.white70),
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
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Enjoy this short message from our partner',
                          style: TextStyle(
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
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.amber,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Added to your Woma wallet',
                          style: TextStyle(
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
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
  const _PartnerSharingSection();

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
    final state = context.watch<BloomState>();
    final partner = context.read<BloomState>().partner;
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
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D1B14),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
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
    context.read<PartnerState>().updatePartnerPrivacy(updated);
    setState(() {});
  }
}

/// Draws soft alternating radial sunburst rays emanating behind the profile avatar.
class _AvatarSunburstPainter extends CustomPainter {
  final Color rayColor;
  final double centerYFraction;

  const _AvatarSunburstPainter({
    required this.rayColor,
    this.centerYFraction = 0.34,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * centerYFraction);
    final maxRadius = math.sqrt(
      size.width * size.width + size.height * size.height,
    );
    const rayCount = 22;
    final step = (2 * math.pi) / rayCount;

    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          rayColor.withValues(alpha: rayColor.a * 1.15),
          rayColor.withValues(alpha: rayColor.a * 0.55),
          rayColor.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius * 0.72));

    for (int i = 0; i < rayCount; i++) {
      final startAngle = i * step;
      final endAngle = startAngle + step * 0.48;
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(
          center.dx + maxRadius * math.cos(startAngle),
          center.dy + maxRadius * math.sin(startAngle),
        )
        ..lineTo(
          center.dx + maxRadius * math.cos(endAngle),
          center.dy + maxRadius * math.sin(endAngle),
        )
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AvatarSunburstPainter oldDelegate) =>
      oldDelegate.rayColor != rayColor ||
      oldDelegate.centerYFraction != centerYFraction;
}
