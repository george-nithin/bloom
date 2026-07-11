import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/subscription_plan.dart';
import '../../state/bloom_state.dart';
import 'act_plan_detail.dart';
import 'act_my_subscription.dart';

class SubscriptionPlansScreen extends StatefulWidget {
  final BloomState state;
  final bool isUpgrade;

  const SubscriptionPlansScreen({
    Key? key,
    required this.state,
    this.isUpgrade = false,
  }) : super(key: key);

  @override
  State<SubscriptionPlansScreen> createState() => _SubscriptionPlansScreenState();
}

class _SubscriptionPlansScreenState extends State<SubscriptionPlansScreen> {
  BloomPlanTier _highlighted = BloomPlanTier.premium;

  final List<BloomPlan> _paidPlans = [
    BloomPlans.premium,
    BloomPlans.cycle,
    BloomPlans.pregnancy,
    BloomPlans.postpartum,
  ];

  @override
  Widget build(BuildContext context) {
    final currentTier = widget.state.currentTier;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F0FF),
      body: CustomScrollView(
        slivers: [
          // — Hero AppBar —
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            pinned: true,
            expandedHeight: 220,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF2D1B14)),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFB89FD8), Color(0xFFD97FB0), Color(0xFFF0A898)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _Sparkle(left: -30, top: -10, size: 16, color: Colors.white54),
                          _Sparkle(left: -15, top: 5, size: 10, color: Colors.white38),
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFC5C82), Color(0xFF7C3AED)],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
                            ),
                          ),
                          _Sparkle(left: 15, top: 5, size: 10, color: Colors.white38),
                          _Sparkle(left: 30, top: -10, size: 16, color: Colors.white54),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Bloom Premium',
                        style: GoogleFonts.outfit(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Your complete women\'s health companion',
                        style: GoogleFonts.outfit(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Current plan indicator
                  if (currentTier != BloomPlanTier.free)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6BCB9B).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF6BCB9B)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: Color(0xFF6BCB9B), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Current plan: ${BloomPlans.fromTier(currentTier).name}',
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF2D1B14),
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => MySubscriptionScreen(state: widget.state))),
                            child: Text('Manage', style: GoogleFonts.outfit(
                              color: const Color(0xFF6BCB9B),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            )),
                          ),
                        ],
                      ),
                    ),

                  Text(
                    'AVAILABLE PLANS',
                    style: GoogleFonts.outfit(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFA89B94),
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Plan cards
                  ..._paidPlans.map((plan) => _PlanCard(
                    plan: plan,
                    isSelected: _highlighted == plan.tier,
                    isCurrent: currentTier == plan.tier,
                    onTap: () => setState(() => _highlighted = plan.tier),
                    onDetail: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlanDetailScreen(plan: plan, state: widget.state),
                      ),
                    ),
                  )),

                  const SizedBox(height: 8),

                  // Free plan comparison
                  _FreePlanComparison(highlightedPlan: BloomPlans.fromTier(_highlighted)),

                  const SizedBox(height: 24),

                  // Stats social proof
                  _StatsBanner(),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      // Sticky CTA
      bottomNavigationBar: _StickyCtaBar(
        plan: BloomPlans.fromTier(_highlighted),
        state: widget.state,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Plan Card
// ─────────────────────────────────────────────────────────────────────────────
class _PlanCard extends StatelessWidget {
  final BloomPlan plan;
  final bool isSelected;
  final bool isCurrent;
  final VoidCallback onTap;
  final VoidCallback onDetail;

  const _PlanCard({
    required this.plan,
    required this.isSelected,
    required this.isCurrent,
    required this.onTap,
    required this.onDetail,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? plan.primaryColor : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? plan.primaryColor.withOpacity(0.18)
                  : Colors.black.withOpacity(0.05),
              blurRadius: isSelected ? 16 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header gradient bar
            Container(
              height: 6,
              decoration: BoxDecoration(
                gradient: plan.gradient,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Emoji + name
                  Text(plan.emoji, style: const TextStyle(fontSize: 32)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              plan.name,
                              style: GoogleFonts.outfit(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF2D1B14),
                              ),
                            ),
                            if (plan.tier == BloomPlanTier.premium) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  gradient: plan.gradient,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text('BEST VALUE',
                                    style: GoogleFonts.outfit(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                              ),
                            ],
                            if (isCurrent) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF6BCB9B).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: const Color(0xFF6BCB9B)),
                                ),
                                child: Text('CURRENT',
                                    style: GoogleFonts.outfit(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: const Color(0xFF6BCB9B))),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          plan.tagline,
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: const Color(0xFFA89B94),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Price
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${plan.monthlyPriceINR}',
                        style: GoogleFonts.outfit(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: plan.primaryColor,
                        ),
                      ),
                      Text('/month',
                          style: GoogleFonts.outfit(fontSize: 11, color: const Color(0xFFA89B94))),
                    ],
                  ),
                ],
              ),
            ),
            // Top features preview
            if (isSelected) ...[
              const Divider(height: 1, indent: 16, endIndent: 16),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  children: [
                    ...plan.features.take(4).map((f) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              ShaderMask(
                                shaderCallback: (r) => plan.gradient.createShader(r),
                                child: const Icon(Icons.check_circle_rounded,
                                    size: 16, color: Colors.white),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(f,
                                    style: GoogleFonts.outfit(
                                        fontSize: 13, color: const Color(0xFF2D1B14))),
                              ),
                            ],
                          ),
                        )),
                    GestureDetector(
                      onTap: onDetail,
                      child: Text(
                        'See all ${plan.features.length} features →',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: plan.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Free vs. Selected Comparison
// ─────────────────────────────────────────────────────────────────────────────
class _FreePlanComparison extends StatelessWidget {
  final BloomPlan highlightedPlan;
  const _FreePlanComparison({required this.highlightedPlan});

  @override
  Widget build(BuildContext context) {
    final comparisons = [
      ('Ads', false, true),
      ('AI Insights', false, true),
      ('Unlimited tracking', false, true),
      ('Advanced graphs', false, true),
      ('Groups', false, highlightedPlan.tier == BloomPlanTier.premium),
      ('PDF Reports', false, highlightedPlan.tier == BloomPlanTier.premium),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(child: Text('Feature', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFFA89B94)))),
                SizedBox(width: 70, child: Center(child: Text('Free', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFFA89B94))))),
                SizedBox(width: 90, child: Center(child: ShaderMask(
                  shaderCallback: (r) => highlightedPlan.gradient.createShader(r),
                  child: Text(highlightedPlan.name.replaceAll('Bloom ', ''),
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white)),
                ))),
              ],
            ),
          ),
          const Divider(height: 1),
          ...comparisons.map((c) {
            final (label, freeHas, planHas) = c;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(child: Text(label, style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFF2D1B14)))),
                      SizedBox(width: 70, child: Center(child: Icon(
                        freeHas ? Icons.check_circle_rounded : Icons.cancel_rounded,
                        size: 20,
                        color: freeHas ? const Color(0xFF6BCB9B) : const Color(0xFFE0D0D0),
                      ))),
                      SizedBox(width: 90, child: Center(child: planHas
                          ? ShaderMask(
                              shaderCallback: (r) => highlightedPlan.gradient.createShader(r),
                              child: const Icon(Icons.check_circle_rounded, size: 20, color: Colors.white),
                            )
                          : const Icon(Icons.cancel_rounded, size: 20, color: Color(0xFFE0D0D0))
                      )),
                    ],
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
              ],
            );
          }),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Social proof banner
// ─────────────────────────────────────────────────────────────────────────────
class _StatsBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFB89FD8), Color(0xFFD97FB0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset('assets/images/logo.png', width: 56, height: 56, fit: BoxFit.cover),
          ),
          const SizedBox(height: 12),
          Text(
            '"87% of Bloom users feel more in control of their health"',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, height: 1.4),
          ),
          const SizedBox(height: 8),
          Text('Join thousands of women on their wellness journey',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(fontSize: 12, color: Colors.white.withOpacity(0.85))),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sticky CTA bar
// ─────────────────────────────────────────────────────────────────────────────
class _StickyCtaBar extends StatelessWidget {
  final BloomPlan plan;
  final BloomState state;

  const _StickyCtaBar({required this.plan, required this.state});

  @override
  Widget build(BuildContext context) {
    final isCurrent = state.currentTier == plan.tier;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isCurrent ? 'This is your current plan' : 'Start with ${plan.name} at ₹${plan.monthlyPriceINR}/mo',
            style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFFA89B94)),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: isCurrent
                ? () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => MySubscriptionScreen(state: state)))
                : () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => PlanDetailScreen(plan: plan, state: state))),
            child: Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                gradient: isCurrent
                    ? const LinearGradient(colors: [Color(0xFF6BCB9B), Color(0xFF3B82F6)])
                    : plan.gradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: plan.primaryColor.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                isCurrent ? 'Manage Plan' : 'Continue with ${plan.name.replaceAll("Bloom ", "")}',
                style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sparkle helper
// ─────────────────────────────────────────────────────────────────────────────
class _Sparkle extends StatelessWidget {
  final double left;
  final double top;
  final double size;
  final Color color;

  const _Sparkle({required this.left, required this.top, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: left < 0 ? 0 : left, right: left > 0 ? 0 : -left, top: top > 0 ? top : 0),
      child: Icon(Icons.auto_awesome, size: size, color: color),
    );
  }
}
