import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/subscription_plan.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import 'act_plan_detail.dart';
import 'act_my_subscription.dart';

class SubscriptionPlansScreen extends StatefulWidget {
  final bool isUpgrade;

  const SubscriptionPlansScreen({
    Key? key,
    this.isUpgrade = false,
  }) : super(key: key);

  @override
  State<SubscriptionPlansScreen> createState() => _SubscriptionPlansScreenState();
}

class _SubscriptionPlansScreenState extends State<SubscriptionPlansScreen> {
  bool _isYearly = true;
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final currentTier = state.currentTier;
    final premiumPlan = BloomPlans.premium;
    final isCurrent = currentTier == BloomPlanTier.premium;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: BloomColors.softScreenGradient,
        ),
        child: Stack(
          children: [
            // Scrollable Content
            CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  pinned: true,
                  leading: IconButton(
                    icon: const Icon(Icons.close, color: BloomColors.textDark),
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
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: const Color(0xFF6B4CA2), // Darker purple
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "Bloom Premium",
                          style: GoogleFonts.inter(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: BloomColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Supercharge your wellness journey\nfrom the get go!",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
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
                                style: GoogleFonts.inter(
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
                                  style: GoogleFonts.inter(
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
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                decoration: BoxDecoration(
                                  color: BloomColors.gradientTop,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    "Premium",
                                    style: GoogleFonts.inter(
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
                        _buildFeatureRow(Icons.desktop_mac_rounded, "Cross-Platform Access", "Access Bloom anywhere", true, true),
                        _buildFeatureRow(Icons.all_inclusive_rounded, "Unlimited Insights", "AI-driven cycle analysis", false, true),
                        _buildFeatureRow(Icons.file_download_outlined, "PDF Health Reports", "Export data for your doctor", false, true),
                        _buildFeatureRow(Icons.support_agent_rounded, "Priority Support", "Including evenings & weekends", false, true),
                        _buildFeatureRow(Icons.verified_rounded, "Verified Expert Guides", "Exclusive medical content", false, true),

                        const SizedBox(height: 400), // Space for floating card
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Floating Bottom Sheet
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 30, offset: const Offset(0, -10)),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(color: const Color(0xFFE5E7EB), borderRadius: BorderRadius.circular(2)),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(color: BloomColors.gradientTop, shape: BoxShape.circle),
                            child: const Icon(Icons.workspace_premium, size: 20, color: Colors.white),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "Bloom Premium",
                            style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800, color: BloomColors.textDark),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text("Save 25% with the Yearly plan", style: GoogleFonts.inter(fontSize: 14, color: BloomColors.textMuted)),
                      const SizedBox(height: 24),

                      // Pricing Options
                      Row(
                        children: [
                          Expanded(
                            child: _buildPricingCard(
                              title: "1 month",
                              price: "₹${premiumPlan.monthlyPriceINR}",
                              subtitle: "₹${premiumPlan.monthlyPriceINR} /mon",
                              isSelected: !_isYearly,
                              badge: null,
                              onTap: () => setState(() => _isYearly = false),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildPricingCard(
                              title: "1 year",
                              price: "₹${premiumPlan.yearlyPriceINR}",
                              subtitle: "₹${(premiumPlan.yearlyPriceINR / 12).round()} /mon",
                              isSelected: _isYearly,
                              badge: "Save 25%",
                              onTap: () => setState(() => _isYearly = true),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Disclaimer
                      Text(
                        "Recurring billing, cancel anytime. Save 25% with Yearly plan compared to Monthly. Subscription auto-renews at same price until cancelled via App Store Settings.\nTerms & Conditions & Privacy Policy apply.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(fontSize: 11, color: BloomColors.textMuted, height: 1.4),
                      ),

                      const SizedBox(height: 24),

                      // Upgrade CTA
                      GestureDetector(
                        onTap: () {
                          if (isCurrent) {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => MySubscriptionScreen()));
                          } else {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => PlanDetailScreen(plan: premiumPlan)));
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: BloomColors.buttonGradient,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(color: BloomColors.buttonDark.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8)),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            isCurrent ? "Manage Plan" : "Upgrade Now",
                            style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPricingCard({
    required String title,
    required String price,
    required String subtitle,
    required bool isSelected,
    String? badge,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : const Color(0xFFF8F4FC),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? BloomColors.primary : Colors.transparent,
                width: 2,
              ),
              boxShadow: isSelected
                  ? [BoxShadow(color: BloomColors.primary.withOpacity(0.15), blurRadius: 10, offset: const Offset(0, 4))]
                  : [],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
                  child: Column(
                    children: [
                      Text(title, style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF6B7280))),
                      const SizedBox(height: 8),
                      Text(price, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800, color: BloomColors.textDark)),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFFFF0F7) : const Color(0xFFF3E8FA),
                    borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(18), bottomRight: Radius.circular(18)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: isSelected ? BloomColors.primary : BloomColors.textDark,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (badge != null)
            Positioned(
              top: -12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: BloomColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge,
                  style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String title, String subtitle, bool starterHas, bool premiumHas) {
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
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: BloomColors.textDark),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(fontSize: 13, color: BloomColors.textMuted),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Center(
              child: starterHas
                  ? const Icon(Icons.check_circle_rounded, size: 20, color: BloomColors.primary)
                  : const Icon(Icons.cancel_outlined, size: 18, color: Color(0xFFD1D5DB)),
            ),
          ),
          Expanded(
            flex: 1,
            child: Center(
              child: premiumHas
                  ? const Icon(Icons.check_circle_rounded, size: 20, color: BloomColors.primary)
                  : const Icon(Icons.cancel_outlined, size: 18, color: Color(0xFFD1D5DB)),
            ),
          ),
        ],
      ),
    );
  }
}
