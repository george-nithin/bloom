import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/subscription_plan.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import 'wgt_razorpay_checkout_sheet.dart';

// ── Bloom Color Palette ──────────────────────────────────────────────────────
const Color kBloomPink = BloomColors.primary; // Color(0xFFF9388F)
const Color kBloomPinkSoft = Color(0xFFFFF0F5);
const Color kBloomPinkBorder = Color(0xFFFFD6E4);
const Color kBloomCardBg = Colors.white;

/// Information model for individual Premium features displayed on the
/// comparison screen and inside the dynamic feature pop-up.
class PremiumFeatureInfo {
  final String id;
  final String title;
  final String shortDescription;
  final String detailedExplanation;
  final List<String> benefits;
  final IconData icon;

  const PremiumFeatureInfo({
    required this.id,
    required this.title,
    required this.shortDescription,
    required this.detailedExplanation,
    required this.benefits,
    required this.icon,
  });
}

/// The 8 implemented Premium features specified for Bloom Premium
const List<PremiumFeatureInfo> kBloomPremiumFeatures = [
  PremiumFeatureInfo(
    id: 'advanced_cycle_predictions',
    title: 'Advanced cycle predictions and insights',
    shortDescription:
        'Multi-factor weighted cycle predictions and adaptive PMS forecasting',
    detailedExplanation:
        'Understand your cycle beyond basic predictions with adaptive intelligence that models your cycle patterns, hormonal changes, and health trends.',
    benefits: [
      'Multi-factor weighted cycle predictions with recency bias',
      'Adaptive PMS & luteal phase symptom forecasting',
      'Personalized cycle stability scoring and regularity analysis',
    ],
    icon: Icons.auto_awesome_rounded,
  ),
  PremiumFeatureInfo(
    id: 'fertility_window',
    title: 'Detailed fertility window insights',
    shortDescription:
        '6-day fertile window visualization and peak ovulation timing',
    detailedExplanation:
        'Pinpoint your fertile window with high precision using multi-signal tracking including basal body temperature, cervical mucus, and symptom shifts.',
    benefits: [
      'Peak ovulation day calculation and calendar highlighting',
      'Full 6-day fertile window visualization',
      'Conception probability indicators and fertility signals',
    ],
    icon: Icons.favorite_rounded,
  ),
  PremiumFeatureInfo(
    id: 'cycle_analytics_history',
    title: 'Advanced cycle analytics and history',
    shortDescription:
        'Unlimited historical period records, regularity charts, and metrics',
    detailedExplanation:
        'Deep dive into your complete cycle history with detailed trend charts, regularity metrics, and cycle length variance without historical limits.',
    benefits: [
      'Unlimited cycle history (beyond standard 30-day view)',
      'Cycle regularity metrics and standard deviation tracking',
      'Cross-metric graphs (mood, symptoms, sleep vs cycle)',
    ],
    icon: Icons.insights_rounded,
  ),
  PremiumFeatureInfo(
    id: 'premium_articles',
    title: 'Premium health and wellness articles',
    shortDescription:
        'Unrestricted library of medically-reviewed wellness guides',
    detailedExplanation:
        'Access our complete library of medically-reviewed articles, evidence-based wellness guides, and expert gynecologist health tips.',
    benefits: [
      'Unrestricted access to all specialist health guides',
      'Phase-specific nutrition, workouts, and recipes',
      'Hormone health and reproductive wellness deep-dives',
    ],
    icon: Icons.menu_book_rounded,
  ),
  PremiumFeatureInfo(
    id: 'pregnancy_insights',
    title: 'Enhanced pregnancy insights and tracking',
    shortDescription:
        'Weekly baby milestones, contraction timer, and kick counter',
    detailedExplanation:
        'Experience comprehensive pregnancy monitoring with weekly fetal development updates, contraction timer, kick counter, and body change logs.',
    benefits: [
      'Week-by-week baby development insights and fruit comparisons',
      'Integrated kick counter and contraction timing tools',
      'Trimester health dashboards and maternal symptom checklists',
    ],
    icon: Icons.pregnant_woman_rounded,
  ),
  PremiumFeatureInfo(
    id: 'ai_health_reports',
    title: 'AI-powered health report analysis',
    shortDescription:
        'Doctor-ready PDF summaries and smart health radar analysis',
    detailedExplanation:
        'Generate clinical-quality PDF health summaries and gain intelligent AI assessments of your cycle symptoms, regularity, and overall trends.',
    benefits: [
      'Exportable doctor-ready PDF reports for medical appointments',
      'AI analysis of symptom patterns and potential irregularities',
      'Comprehensive cycle health summary and risk indicators',
    ],
    icon: Icons.document_scanner_rounded,
  ),
  PremiumFeatureInfo(
    id: 'educational_content',
    title: 'Exclusive educational content',
    shortDescription:
        'Guided fertility programs, masterclasses, and video sessions',
    detailedExplanation:
        'Learn directly from women’s health specialists through guided courses on menstrual wellness, fertility preparation, PCOS management, and recovery.',
    benefits: [
      'Expert-led video guides and audio relaxation sessions',
      'Guided programs for fertility and reproductive wellness',
      'Exclusive self-care masterclasses and pelvic floor routines',
    ],
    icon: Icons.school_rounded,
  ),
  PremiumFeatureInfo(
    id: 'ad_free',
    title: 'Ad-free experience',
    shortDescription: '100% distraction-free, peaceful wellness tracking',
    detailedExplanation:
        'Enjoy an uninterrupted, peaceful Bloom experience without any banner, interstitial, or rewarded advertisements throughout the entire app.',
    benefits: [
      '100% distraction-free interface across all tabs',
      'Faster, smoother screen loading and transitions',
      'Enhanced privacy and complete focus on your wellness',
    ],
    icon: Icons.block_rounded,
  ),
];

/// The 6 Free features included in the Free plan
const List<Map<String, String>> kBloomFreeFeatures = [
  {
    'title': 'Period tracking and calendar',
    'subtitle':
        'Log start dates, end dates, and flow on a visual monthly calendar',
  },
  {
    'title': 'Basic cycle predictions',
    'subtitle': 'Standard estimates for upcoming period and cycle dates',
  },
  {
    'title': 'Basic pregnancy tracking',
    'subtitle': 'Estimated due date calculator and day count tracking',
  },
  {
    'title': 'Access to selected health articles',
    'subtitle': 'Read essential introductory health and wellness articles',
  },
  {
    'title': 'Basic health insights',
    'subtitle': 'Core logging for daily water, sleep, mood, and symptoms',
  },
  {
    'title': 'Essential cycle information',
    'subtitle': 'Track pain levels, medicines, and quick daily notes',
  },
];

/// Shows the reusable Premium feature bottom sheet for any feature or for the general plan upgrade.
Future<void> showPremiumFeatureBottomSheet(
  BuildContext context, {
  PremiumFeatureInfo? feature,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (ctx) => PremiumFeatureBottomSheet(feature: feature),
  );
}

/// Shows a reusable Manage Subscription bottom sheet pop-up with cancel option.
Future<void> showManageSubscriptionBottomSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (ctx) => const ManageSubscriptionBottomSheet(),
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// CONSOLIDATED SUBSCRIPTION SCREEN
// ═══════════════════════════════════════════════════════════════════════════
class SubscriptionPlansScreen extends StatefulWidget {
  final bool isUpgrade;

  const SubscriptionPlansScreen({Key? key, this.isUpgrade = false})
    : super(key: key);

  @override
  State<SubscriptionPlansScreen> createState() =>
      _SubscriptionPlansScreenState();
}

class _SubscriptionPlansScreenState extends State<SubscriptionPlansScreen> {
  bool _isYearly = true; // Yearly recommended by default

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<BloomState>().syncSubscriptionFromSupabase();
      }
    });
  }

  Future<void> _confirmCancelSubscription(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Cancel Subscription?',
          style: GoogleFonts.roboto(
            fontWeight: FontWeight.w700,
            color: BloomColors.textDark,
          ),
        ),
        content: Text(
          'Are you sure you want to cancel your Bloom Premium subscription? You will still retain access until the end of your current billing period.',
          style: GoogleFonts.roboto(
            fontSize: 14,
            color: BloomColors.textDark.withValues(alpha: 0.8),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Keep Subscription',
              style: GoogleFonts.roboto(
                fontWeight: FontWeight.w600,
                color: BloomColors.textMuted,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Cancel Subscription',
              style: GoogleFonts.roboto(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted && context.mounted) {
      final state = context.read<BloomState>();
      final renewalDate = state.activeSubscription?.renewalDate;
      await state.cancelSubscription();
      if (!mounted || !context.mounted) return;
      final dateLabel = renewalDate != null
          ? ' until ${DateFormat('MMM d, yyyy').format(renewalDate)}'
          : '';
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            'Subscription cancelled. You will keep Premium access$dateLabel.',
          ),
          backgroundColor: BloomColors.textDark,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final isPremium = state.isPremium;
    final premiumPlan = BloomPlans.premium;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: BloomColors.textDark,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (isPremium)
            TextButton(
              onPressed: () => showManageSubscriptionBottomSheet(context),
              child: Text(
                'Manage',
                style: GoogleFonts.roboto(
                  color: kBloomPink,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Tag
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: kBloomPinkSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kBloomPinkBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.workspace_premium_rounded,
                            size: 14,
                            color: kBloomPink,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'BLOOM MEMBERSHIP',
                            style: GoogleFonts.roboto(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: kBloomPink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Header Title & Subtitle
                    Text(
                      'Unlock Your Bloom Experience',
                      style: GoogleFonts.roboto(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Discover more ways to understand and support your health.',
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        color: BloomColors.textMuted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Active Subscription Card (if already subscribed) ──
                    if (isPremium) ...[
                      _buildActiveSubscriptionCard(context, state),
                      const SizedBox(height: 24),
                    ] else ...[
                      // ── Pricing Plan Selector (Monthly vs Yearly) ──
                      _buildPlanSelector(premiumPlan),
                      const SizedBox(height: 24),
                    ],

                    // ── Section 1: Comparison Cards (Premium vs Free) ──
                    _buildPremiumSection(context, isPremium),
                    const SizedBox(height: 20),

                    _buildFreeSection(context),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Sticky Bottom CTA Bar (only if user is not subscribed)
            if (!isPremium) _buildBottomCtaBar(context, premiumPlan),
          ],
        ),
      ),
    );
  }

  /// Active Subscription status card with instant Cancel option (no extra page needed!)
  Widget _buildActiveSubscriptionCard(BuildContext context, BloomState state) {
    final sub = state.activeSubscription;
    final isYearly = sub?.isYearly ?? false;
    final isCancelled = sub?.isCancelled ?? false;
    final renewalDate = sub?.renewalDate;
    final formattedDate = renewalDate != null
        ? DateFormat('MMMM d, yyyy').format(renewalDate)
        : 'Next billing cycle';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: kBloomPinkBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: kBloomPink.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isCancelled ? const Color(0xFFF59E0B) : kBloomPink,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.star_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCancelled
                          ? 'Bloom Premium (Cancelled)'
                          : 'Bloom Premium Active ✨',
                      style: GoogleFonts.roboto(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isCancelled
                          ? 'Active until $formattedDate'
                          : (isYearly
                                ? 'Yearly Plan • Billed annually'
                                : 'Monthly Plan • Billed monthly'),
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        color: isCancelled
                            ? const Color(0xFFB45309)
                            : kBloomPink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFF3E8EC)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isCancelled ? 'Access ends on:' : 'Next renewal date:',
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  color: BloomColors.textMuted,
                ),
              ),
              Text(
                formattedDate,
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: BloomColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (isCancelled)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Text(
                'Auto-renewal is off. You can continue using all Premium features until $formattedDate.',
                style: GoogleFonts.roboto(
                  fontSize: 12.5,
                  color: const Color(0xFF92400E),
                  height: 1.4,
                ),
              ),
            )
          else
            // Cancel Subscription button right here on the same page
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _confirmCancelSubscription(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFD32F2F),
                  side: const BorderSide(color: Color(0xFFFFCDD2)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  'Cancel Subscription',
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Pricing Plan Selector (Monthly vs Yearly) with Bloom Pink styling
  Widget _buildPlanSelector(BloomPlan premiumPlan) {
    final monthlyPrice = premiumPlan.monthlyPriceINR;
    final yearlyPrice = premiumPlan.yearlyPriceINR;
    final yearlyPerMonth = (yearlyPrice / 12).round();

    return Row(
      children: [
        // Monthly Plan
        Expanded(
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _isYearly = false);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: !_isYearly ? kBloomPinkSoft : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: !_isYearly ? kBloomPink : const Color(0xFFE5E7EB),
                  width: !_isYearly ? 2 : 1,
                ),
                boxShadow: !_isYearly
                    ? [
                        BoxShadow(
                          color: kBloomPink.withValues(alpha: 0.12),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Monthly',
                        style: GoogleFonts.roboto(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: !_isYearly ? kBloomPink : BloomColors.textDark,
                        ),
                      ),
                      Icon(
                        !_isYearly
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 18,
                        color: !_isYearly
                            ? kBloomPink
                            : const Color(0xFFD1D5DB),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '₹$monthlyPrice',
                    style: GoogleFonts.roboto(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Billed monthly',
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      color: BloomColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Yearly Plan (Recommended)
        Expanded(
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _isYearly = true);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isYearly ? kBloomPinkSoft : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: _isYearly ? kBloomPink : const Color(0xFFE5E7EB),
                  width: _isYearly ? 2 : 1,
                ),
                boxShadow: _isYearly
                    ? [
                        BoxShadow(
                          color: kBloomPink.withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Yearly',
                            style: GoogleFonts.roboto(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: _isYearly
                                  ? kBloomPink
                                  : BloomColors.textDark,
                            ),
                          ),
                          Icon(
                            _isYearly
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 18,
                            color: _isYearly
                                ? kBloomPink
                                : const Color(0xFFD1D5DB),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '₹$yearlyPerMonth/mo',
                        style: GoogleFonts.roboto(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: BloomColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₹$yearlyPrice/yr billed yearly',
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          color: BloomColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: -26,
                    right: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: kBloomPink,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Save 25%',
                        style: GoogleFonts.roboto(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Section 1A: Premium Features Card
  Widget _buildPremiumSection(BuildContext context, bool isCurrentPremium) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: kBloomPinkBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: kBloomPink.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF9388F), Color(0xFFFF65A3)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.workspace_premium_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'PREMIUM',
                            style: GoogleFonts.roboto(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              isCurrentPremium ? 'ACTIVE' : 'WHAT YOU UNLOCK',
                              style: GoogleFonts.roboto(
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
                        'Tap any feature to view detailed benefits',
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Features List
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: kBloomPremiumFeatures.map((feat) {
                return _buildPremiumFeatureItem(context, feat);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// Individual interactive row in the Premium card
  Widget _buildPremiumFeatureItem(
    BuildContext context,
    PremiumFeatureInfo feat,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            HapticFeedback.selectionClick();
            showPremiumFeatureBottomSheet(context, feature: feat);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: kBloomPinkSoft.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: kBloomPinkBorder.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: kBloomPink.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(feat.icon, color: kBloomPink, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        feat.title,
                        style: GoogleFonts.roboto(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        feat.shortDescription,
                        style: GoogleFonts.roboto(
                          fontSize: 11.5,
                          color: BloomColors.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: kBloomPink,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Section 1B: Free Plan Card
  Widget _buildFreeSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline_rounded,
                    color: Color(0xFF2E7D32),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FREE',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                      ),
                    ),
                    Text(
                      'What you currently have included',
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        color: BloomColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: kBloomFreeFeatures.map((feat) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 6,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_rounded,
                        color: Color(0xFF43A047),
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          feat['title']!,
                          style: GoogleFonts.roboto(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: BloomColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  /// Sticky Bottom CTA Bar
  Widget _buildBottomCtaBar(BuildContext context, BloomPlan premiumPlan) {
    final yearlyPrice = premiumPlan.yearlyPriceINR;
    final monthlyPrice = premiumPlan.monthlyPriceINR;
    final yearlyPerMonth = (yearlyPrice / 12).round();

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isYearly
                        ? '₹$yearlyPerMonth/month'
                        : '₹$monthlyPrice/month',
                    style: GoogleFonts.roboto(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                    ),
                  ),
                  Text(
                    _isYearly
                        ? '₹$yearlyPrice billed yearly (Save 25%)'
                        : 'Billed monthly. Cancel anytime.',
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      color: kBloomPink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  showPremiumFeatureBottomSheet(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kBloomPink,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shadowColor: kBloomPink.withValues(alpha: 0.4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt_rounded, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      'Upgrade to Premium',
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// REUSABLE PREMIUM FEATURE BOTTOM SHEET (Bloom Pink styling)
// ═══════════════════════════════════════════════════════════════════════════
class PremiumFeatureBottomSheet extends StatefulWidget {
  final PremiumFeatureInfo? feature;

  const PremiumFeatureBottomSheet({Key? key, this.feature}) : super(key: key);

  @override
  State<PremiumFeatureBottomSheet> createState() =>
      _PremiumFeatureBottomSheetState();
}

class _PremiumFeatureBottomSheetState extends State<PremiumFeatureBottomSheet> {
  bool _isYearly = true;
  bool _isPurchasing = false;
  String? _errorMessage;

  Future<void> _handleUpgrade(BuildContext context) async {
    if (_isPurchasing) return;
    setState(() {
      _isPurchasing = true;
      _errorMessage = null;
    });

    try {
      final nav = Navigator.of(context);
      final rootContext = nav.context;
      nav.pop(); // Close feature info sheet before opening Razorpay checkout
      await showRazorpayCheckoutSheet(
        rootContext,
        plan: BloomPlans.premium,
        isYearly: _isYearly,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isPurchasing = false;
        _errorMessage = 'Could not open checkout. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final premiumPlan = BloomPlans.premium;
    final feat = widget.feature;

    final monthlyPrice = premiumPlan.monthlyPriceINR;
    final yearlyPrice = premiumPlan.yearlyPriceINR;
    final yearlyPerMonth = (yearlyPrice / 12).round();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),

          // Scrollable content
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Feature Header (when a specific feature was tapped)
                  if (feat != null) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFF9388F), Color(0xFFFF65A3)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: kBloomPink.withValues(alpha: 0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(feat.icon, color: Colors.white, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: kBloomPinkSoft,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'PREMIUM FEATURE',
                                  style: GoogleFonts.roboto(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: kBloomPink,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                feat.title,
                                style: GoogleFonts.roboto(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: BloomColors.textDark,
                                  height: 1.25,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Explanation Paragraph
                    Text(
                      feat.detailedExplanation,
                      style: GoogleFonts.roboto(
                        fontSize: 14,
                        color: BloomColors.textDark.withValues(alpha: 0.8),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Benefits Bullet Points
                    Text(
                      'Premium benefits:',
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: BloomColors.textMuted,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...feat.benefits.map((b) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.check_circle_rounded,
                                size: 16,
                                color: kBloomPink,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                b,
                                style: GoogleFonts.roboto(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: BloomColors.textDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 18),
                    const Divider(height: 1, color: Color(0xFFE5E7EB)),
                    const SizedBox(height: 18),
                  ] else ...[
                    // General Bloom Premium Overview
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: kBloomPinkSoft,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.workspace_premium_rounded,
                            color: kBloomPink,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bloom Premium Plans',
                              style: GoogleFonts.roboto(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: BloomColors.textDark,
                              ),
                            ),
                            Text(
                              'Choose the plan that suits you best',
                              style: GoogleFonts.roboto(
                                fontSize: 13,
                                color: BloomColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Plan Selection Header
                  Text(
                    'Available Subscription Plans',
                    style: GoogleFonts.roboto(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: BloomColors.textMuted,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Pricing Cards (Monthly vs Yearly)
                  Row(
                    children: [
                      // Monthly Plan
                      Expanded(
                        child: _buildPlanSelectionCard(
                          title: 'Monthly Plan',
                          price: '₹$monthlyPrice',
                          period: 'Billed monthly',
                          subPrice: '₹$monthlyPrice/mo',
                          isSelected: !_isYearly,
                          badge: null,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _isYearly = false);
                          },
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Yearly Plan (Recommended)
                      Expanded(
                        child: _buildPlanSelectionCard(
                          title: 'Yearly Plan',
                          price: '₹$yearlyPrice',
                          period: 'Billed annually',
                          subPrice: '₹$yearlyPerMonth/mo',
                          isSelected: _isYearly,
                          badge: 'Save 25%',
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _isYearly = true);
                          },
                        ),
                      ),
                    ],
                  ),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _errorMessage!,
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],

                  const SizedBox(height: 22),

                  // Upgrade Now CTA Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _isPurchasing
                          ? null
                          : () => _handleUpgrade(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kBloomPink,
                        disabledBackgroundColor: kBloomPink.withValues(
                          alpha: 0.5,
                        ),
                        foregroundColor: Colors.white,
                        elevation: 3,
                        shadowColor: kBloomPink.withValues(alpha: 0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: _isPurchasing
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _isYearly
                                  ? 'Upgrade Now — ₹$yearlyPrice/yr'
                                  : 'Upgrade Now — ₹$monthlyPrice/mo',
                              style: GoogleFonts.roboto(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Billing Frequency & Cancellation policy
                  Center(
                    child: Text(
                      _isYearly
                          ? 'Billed annually at ₹$yearlyPrice (₹$yearlyPerMonth/mo). Cancel anytime.'
                          : 'Billed monthly at ₹$monthlyPrice. Cancel anytime.',
                      style: GoogleFonts.roboto(
                        fontSize: 11,
                        color: BloomColors.textMuted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Individual selectable plan card inside bottom sheet
  Widget _buildPlanSelectionCard({
    required String title,
    required String price,
    required String period,
    required String subPrice,
    required bool isSelected,
    required String? badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? kBloomPinkSoft : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? kBloomPink : const Color(0xFFE5E7EB),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: kBloomPink.withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? kBloomPink : BloomColors.textDark,
                      ),
                    ),
                    Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 18,
                      color: isSelected ? kBloomPink : const Color(0xFFD1D5DB),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  price,
                  style: GoogleFonts.roboto(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subPrice,
                  style: GoogleFonts.roboto(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: kBloomPink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  period,
                  style: GoogleFonts.roboto(
                    fontSize: 10,
                    color: BloomColors.textMuted,
                  ),
                ),
              ],
            ),
            if (badge != null)
              Positioned(
                top: -22,
                right: -6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: kBloomPink,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: kBloomPink.withValues(alpha: 0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    badge,
                    style: GoogleFonts.roboto(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// MANAGE SUBSCRIPTION BOTTOM SHEET (Popup with Cancel Option)
// ═══════════════════════════════════════════════════════════════════════════
class ManageSubscriptionBottomSheet extends StatefulWidget {
  const ManageSubscriptionBottomSheet({Key? key}) : super(key: key);

  @override
  State<ManageSubscriptionBottomSheet> createState() =>
      _ManageSubscriptionBottomSheetState();
}

class _ManageSubscriptionBottomSheetState
    extends State<ManageSubscriptionBottomSheet> {
  bool _isCancelling = false;

  Future<void> _handleCancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Cancel Subscription?',
          style: GoogleFonts.roboto(
            fontWeight: FontWeight.w700,
            color: BloomColors.textDark,
          ),
        ),
        content: Text(
          'Are you sure you want to cancel your Bloom Premium subscription? You will continue to have access until the end of your current billing period.',
          style: GoogleFonts.roboto(
            fontSize: 14,
            color: BloomColors.textDark.withValues(alpha: 0.8),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Keep Subscription',
              style: GoogleFonts.roboto(
                fontWeight: FontWeight.w600,
                color: BloomColors.textMuted,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Cancel Subscription',
              style: GoogleFonts.roboto(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted && context.mounted) {
      setState(() => _isCancelling = true);
      final state = context.read<BloomState>();
      final renewalDate = state.activeSubscription?.renewalDate;
      await state.cancelSubscription();
      if (!mounted || !context.mounted) return;
      setState(() => _isCancelling = false);
      final messenger = ScaffoldMessenger.maybeOf(context);
      final dateLabel = renewalDate != null
          ? ' until ${DateFormat('MMM d, yyyy').format(renewalDate)}'
          : '';
      Navigator.pop(context); // Close bottom sheet
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            'Subscription cancelled. You will keep Premium access$dateLabel.',
          ),
          backgroundColor: BloomColors.textDark,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final sub = state.activeSubscription;
    final isYearly = sub?.isYearly ?? false;
    final isCancelled = sub?.isCancelled ?? false;
    final renewalDate = sub?.renewalDate;
    final formattedDate = renewalDate != null
        ? DateFormat('MMMM d, yyyy').format(renewalDate)
        : 'Next billing cycle';

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        12,
        24,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: kBloomPink,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Manage Subscription',
                      style: GoogleFonts.roboto(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                      ),
                    ),
                    Text(
                      isYearly ? 'Yearly Membership' : 'Monthly Membership',
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        color: kBloomPink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: kBloomPinkSoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kBloomPinkBorder),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Status',
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        color: BloomColors.textMuted,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isCancelled
                            ? const Color(0xFFFFF3E0)
                            : const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isCancelled ? 'Cancelled (Active)' : 'Active',
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isCancelled
                              ? const Color(0xFFB45309)
                              : const Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Billing Cycle',
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        color: BloomColors.textMuted,
                      ),
                    ),
                    Text(
                      isYearly ? 'Annual (₹2699/year)' : 'Monthly (₹299/month)',
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: BloomColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isCancelled ? 'Access Ends On' : 'Next Renewal',
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        color: BloomColors.textMuted,
                      ),
                    ),
                    Text(
                      formattedDate,
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: BloomColors.textDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (isCancelled)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Text(
                'Auto-renewal is cancelled. You can continue using all Premium features until $formattedDate.',
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  color: const Color(0xFF92400E),
                  height: 1.4,
                ),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: _isCancelling ? null : () => _handleCancel(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFD32F2F),
                  side: const BorderSide(color: Color(0xFFFFCDD2)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isCancelling
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFD32F2F),
                        ),
                      )
                    : Text(
                        'Cancel Subscription',
                        style: GoogleFonts.roboto(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Close',
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: BloomColors.textMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
