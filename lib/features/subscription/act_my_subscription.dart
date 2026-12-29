import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/subscription_plan.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../widgets/bloom_dialog.dart';
import 'act_subscription_plans.dart';

class MySubscriptionScreen extends StatefulWidget {
  final bool showCelebration;

  const MySubscriptionScreen({Key? key, this.showCelebration = false})
    : super(key: key);

  @override
  State<MySubscriptionScreen> createState() => _MySubscriptionScreenState();
}

class _MySubscriptionScreenState extends State<MySubscriptionScreen>
    with TickerProviderStateMixin {
  late AnimationController _celebAnim;
  late AnimationController _fadeAnim;

  @override
  void initState() {
    super.initState();
    _celebAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _fadeAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<BloomState>().syncSubscriptionFromSupabase();
      }
    });
  }

  @override
  void dispose() {
    _celebAnim.dispose();
    _fadeAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final sub = state.activeSubscription;
    final plan = BloomPlans.fromTier(state.currentTier);
    final isFree = plan.isFree;

    if (isFree && !widget.showCelebration) {
      return _buildFreePitch(context);
    }

    return _buildActiveSubscription(context, plan, sub, isFree);
  }

  Widget _buildFreePitch(BuildContext context) {
    final premiumPlan = BloomPlans.premium;
    final monthly = premiumPlan.monthlyPriceINR;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: BloomColors.softScreenGradient,
        ),
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  pinned: true,
                  leading: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: BloomColors.textDark,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 10),
                        Text(
                          "SPECIAL OFFER",
                          style: GoogleFonts.roboto(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: const Color(0xFF6B4CA2),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Bloom Premium",
                          style: GoogleFonts.roboto(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: BloomColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Supercharge your wellness journey\nfrom the get go!",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.roboto(
                            fontSize: 15,
                            color: BloomColors.textMuted,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 48),

                        // Table Header
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                "Choose the right plan for you",
                                style: GoogleFonts.roboto(
                                  fontSize: 12,
                                  color: BloomColors.textMuted,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Center(
                                child: Text(
                                  "Starter",
                                  style: GoogleFonts.roboto(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: BloomColors.textDark,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: BloomColors.gradientTop,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    "Premium",
                                    style: GoogleFonts.roboto(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Feature Rows
                        _buildFeatureRow(
                          Icons.desktop_mac_rounded,
                          "Cross-Platform Access",
                          "Access Bloom anywhere",
                          true,
                          true,
                        ),
                        _buildFeatureRow(
                          Icons.all_inclusive_rounded,
                          "Unlimited Insights",
                          "AI-driven cycle analysis",
                          false,
                          true,
                        ),
                        _buildFeatureRow(
                          Icons.file_download_outlined,
                          "PDF Health Reports",
                          "Export data for your doctor",
                          false,
                          true,
                        ),
                        _buildFeatureRow(
                          Icons.support_agent_rounded,
                          "Priority Support",
                          "Including evenings & weekends",
                          false,
                          true,
                        ),
                        _buildFeatureRow(
                          Icons.verified_rounded,
                          "Verified Expert Guides",
                          "Exclusive medical content",
                          false,
                          true,
                        ),

                        const SizedBox(
                          height: 180,
                        ), // Space for bottom container
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Floating Bottom CTAs
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              SubscriptionPlansScreen(isUpgrade: true),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9F6FC).withOpacity(0.95),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 15,
                              offset: const Offset(0, 5),
                            ),
                          ],
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Bloom Premium now",
                                    style: GoogleFonts.roboto(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: BloomColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "From only ₹$monthly a month!",
                                    style: GoogleFonts.roboto(
                                      fontSize: 14,
                                      color: BloomColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: BloomColors.primary,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                "Save 25%",
                                style: GoogleFonts.roboto(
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
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: double.infinity,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: BloomColors.buttonGradient,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: BloomColors.buttonDark.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Continue with Free Plan",
                          style: GoogleFonts.roboto(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureRow(
    IconData icon,
    String title,
    String subtitle,
    bool starterHas,
    bool premiumHas,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 24, color: BloomColors.textDark),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.roboto(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: BloomColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    color: BloomColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Center(
              child: starterHas
                  ? const Icon(
                      Icons.check_circle_rounded,
                      size: 20,
                      color: BloomColors.primary,
                    )
                  : const Icon(
                      Icons.cancel_outlined,
                      size: 18,
                      color: const Color(0xFFD1D5DB),
                    ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Center(
              child: premiumHas
                  ? const Icon(
                      Icons.check_circle_rounded,
                      size: 20,
                      color: BloomColors.primary,
                    )
                  : const Icon(
                      Icons.cancel_outlined,
                      size: 18,
                      color: const Color(0xFFD1D5DB),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveSubscription(
    BuildContext context,
    BloomPlan plan,
    UserSubscription? sub,
    bool isFree,
  ) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F6FC),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            pinned: true,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: BloomColors.textDark,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'My Subscription',
              style: GoogleFonts.roboto(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: BloomColors.textDark,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 60),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // — Hero card —
                    if (widget.showCelebration) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: plan.gradient,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: plan.primaryColor.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  color: Colors.white54,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.asset(
                                    'assets/images/logo.png',
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.auto_awesome,
                                  color: Colors.white54,
                                  size: 16,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Nice! You're now on",
                              style: GoogleFonts.roboto(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              plan.name,
                              style: GoogleFonts.roboto(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ] else ...[
                      _buildPlanBadge(plan, isFree),
                      const SizedBox(height: 16),
                    ],

                    // — Current Plan Card —
                    if (!isFree && sub != null) ...[
                      Text(
                        'CURRENT PLAN',
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: BloomColors.textMuted,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: plan.primaryColor.withOpacity(0.2),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: plan.primaryColor.withOpacity(0.08),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Align(
                              alignment: Alignment.topLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  gradient: plan.gradient,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  plan.name.toUpperCase(),
                                  style: GoogleFonts.roboto(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.topLeft,
                              child: Text(
                                sub.isYearly ? 'Yearly' : 'Monthly',
                                style: GoogleFonts.roboto(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  color: BloomColors.textDark,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Align(
                              alignment: Alignment.topLeft,
                              child: Text(
                                sub.isCancelled
                                    ? 'Cancelled • Access until ${DateFormat('MMM d, yyyy').format(sub.renewalDate)}'
                                    : 'Your subscription renews on ${DateFormat('MMM d, yyyy').format(sub.renewalDate)}',
                                style: GoogleFonts.roboto(
                                  fontSize: 13,
                                  color: sub.isCancelled
                                      ? const Color(0xFFB45309)
                                      : BloomColors.textMuted,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Divider(height: 1),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                _PlanInfoTile(
                                  label: 'BILLING',
                                  icon: Icons.credit_card_rounded,
                                  value: sub.billingText,
                                ),
                                const SizedBox(width: 16),
                                _PlanInfoTile(
                                  label: sub.isCancelled ? 'ENDS ON' : 'RENEWAL',
                                  icon: Icons.calendar_today_rounded,
                                  value: DateFormat(
                                    'MMM d, yyyy',
                                  ).format(sub.renewalDate),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // — Included Features —
                    Text(
                      'INCLUDED IN ${plan.name.toUpperCase()}',
                      style: GoogleFonts.roboto(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: BloomColors.textMuted,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: plan.features.asMap().entries.map((entry) {
                          final i = entry.key;
                          final f = entry.value;
                          return Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    ShaderMask(
                                      shaderCallback: (r) =>
                                          plan.gradient.createShader(r),
                                      child: const Icon(
                                        Icons.check_circle_rounded,
                                        size: 20,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        f,
                                        style: GoogleFonts.roboto(
                                          fontSize: 14,
                                          color: BloomColors.textDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (i < plan.features.length - 1)
                                const Divider(
                                  height: 1,
                                  indent: 48,
                                  endIndent: 16,
                                ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 24),

                    if (!isFree &&
                        context.read<BloomState>().currentTier !=
                            BloomPlanTier.premium) ...[
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                SubscriptionPlansScreen(isUpgrade: true),
                          ),
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: BloomPlans.premium.gradient,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: BloomPlans.premium.primaryColor
                                    .withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '✨  Upgrade to Bloom Premium',
                            style: GoogleFonts.roboto(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    if (!isFree && sub != null) ...[
                      if (sub.isCancelled)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFFDE68A),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Auto-renewal cancelled • Premium active until ${DateFormat('MMM d, yyyy').format(sub.renewalDate)}',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.roboto(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF92400E),
                            ),
                          ),
                        )
                      else
                        GestureDetector(
                          onTap: () => _showCancelDialog(context),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFF0E5E5)),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              'Cancel Subscription',
                              style: GoogleFonts.roboto(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFD94F4F),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanBadge(BloomPlan plan, bool isFree) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: plan.gradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Text(plan.emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.name,
                  style: GoogleFonts.roboto(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Text(
                  isFree ? 'Your free plan' : plan.tagline,
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    showBloomDialog(
      context: context,
      icon: Icons.star_border_rounded,
      iconColor: const Color(0xFFFF7E98),
      title: 'Cancel Subscription?',
      description:
          'You will lose access to all premium features at the end of your billing period. Are you sure?',
      secondaryButtonLabel: 'Keep Plan',
      onSecondaryPressed: () => Navigator.pop(context),
      primaryButtonLabel: 'Cancel Plan',
      onPrimaryPressed: () async {
        final state = context.read<BloomState>();
        final renewalDate = state.activeSubscription?.renewalDate;
        await state.cancelSubscription();
        if (!mounted || !context.mounted) return;
        final messenger = ScaffoldMessenger.of(context);
        final dateLabel = renewalDate != null
            ? ' until ${DateFormat('MMM d, yyyy').format(renewalDate)}'
            : '';
        Navigator.pop(context);
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Subscription cancelled. Access continues$dateLabel.',
            ),
            backgroundColor: BloomColors.textDark,
          ),
        );
      },
    );
  }
}

class _PlanInfoTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;

  const _PlanInfoTile({
    required this.label,
    required this.icon,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: BloomColors.textMuted),
              const SizedBox(width: 4),
              Text(
                label,
                style: GoogleFonts.roboto(
                  fontSize: 11,
                  color: BloomColors.textMuted,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.roboto(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
