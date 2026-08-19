import 'package:flutter/material.dart';
import '../../models/subscription_plan.dart';
import '../../state/bloom_state.dart';
import 'act_plan_detail.dart';
import 'act_my_subscription.dart';
import 'package:provider/provider.dart';

class SubscriptionPlansScreen extends StatefulWidget {
  final bool isUpgrade;

  const SubscriptionPlansScreen({
    Key? key,
    this.isUpgrade = false}) : super(key: key);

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

  IconData _getPlanIcon(BloomPlanTier tier) {
    switch (tier) {
      case BloomPlanTier.free: return Icons.eco;
      case BloomPlanTier.cycle: return Icons.water_drop;
      case BloomPlanTier.pregnancy: return Icons.pregnant_woman;
      case BloomPlanTier.postpartum: return Icons.child_care;
      case BloomPlanTier.premium: return Icons.diamond;
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final currentTier = context.read<BloomState>().currentTier;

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
                    colors: [Color(0xFF1A1A1A), Color(0xFF2D2D2D)],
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
                          _Sparkle(left: -30, top: -10, size: 16, color: Color(0xFFD4AF37).withOpacity(0.8)),
                          _Sparkle(left: -15, top: 5, size: 10, color: Color(0xFFD4AF37).withOpacity(0.5)),
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFD4AF37), Color(0xFFF9F5E8)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xFFD4AF37).withOpacity(0.4),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(Icons.diamond, color: Color(0xFF1A1A1A), size: 40),
                            ),
                          ),
                          _Sparkle(left: 15, top: 5, size: 10, color: Color(0xFFD4AF37).withOpacity(0.5)),
                          _Sparkle(left: 30, top: -10, size: 16, color: Color(0xFFD4AF37).withOpacity(0.8)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Bloom Premium',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFD4AF37),
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        'Elevate your wellness journey',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                          letterSpacing: 0.5,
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
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF2D1B14),
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => MySubscriptionScreen())),
                            child: Text('Manage', style: TextStyle(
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
                    style: TextStyle(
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
                        builder: (_) => PlanDetailScreen(plan: plan, ),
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
    required this.onDetail});

  IconData _getPlanIcon(BloomPlanTier tier) {
    switch (tier) {
      case BloomPlanTier.free: return Icons.eco;
      case BloomPlanTier.cycle: return Icons.water_drop;
      case BloomPlanTier.pregnancy: return Icons.pregnant_woman;
      case BloomPlanTier.postpartum: return Icons.child_care;
      case BloomPlanTier.premium: return Icons.diamond;
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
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
                  // Icon based on plan
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: plan.primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getPlanIcon(plan.tier),
                      color: plan.primaryColor,
                      size: 24,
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
                              plan.name,
                              style: TextStyle(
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
                                    style: TextStyle(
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
                                    style: TextStyle(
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
                          style: TextStyle(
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
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: plan.primaryColor,
                        ),
                      ),
                      Text('/month',
                          style: TextStyle(fontSize: 11, color: const Color(0xFFA89B94))),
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
                                    style: TextStyle(
                                        fontSize: 13, color: const Color(0xFF2D1B14))),
                              ),
                            ],
                          ),
                        )),
                    GestureDetector(
                      onTap: onDetail,
                      child: Text(
                        'See all ${plan.features.length} features →',
                        style: TextStyle(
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

  IconData _getPlanIcon(BloomPlanTier tier) {
    switch (tier) {
      case BloomPlanTier.free: return Icons.eco;
      case BloomPlanTier.cycle: return Icons.water_drop;
      case BloomPlanTier.pregnancy: return Icons.pregnant_woman;
      case BloomPlanTier.postpartum: return Icons.child_care;
      case BloomPlanTier.premium: return Icons.diamond;
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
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
                Expanded(child: Text('Feature', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFFA89B94)))),
                SizedBox(width: 70, child: Center(child: Text('Free', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFFA89B94))))),
                SizedBox(width: 90, child: Center(child: ShaderMask(
                  shaderCallback: (r) => highlightedPlan.gradient.createShader(r),
                  child: Text(highlightedPlan.name.replaceAll('Bloom ', ''),
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white)),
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
                      Expanded(child: Text(label, style: TextStyle(fontSize: 14, color: const Color(0xFF2D1B14)))),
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
  IconData _getPlanIcon(BloomPlanTier tier) {
    switch (tier) {
      case BloomPlanTier.free: return Icons.eco;
      case BloomPlanTier.cycle: return Icons.water_drop;
      case BloomPlanTier.pregnancy: return Icons.pregnant_woman;
      case BloomPlanTier.postpartum: return Icons.child_care;
      case BloomPlanTier.premium: return Icons.diamond;
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1A1A), Color(0xFF2D2D2D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.3), width: 1),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFD4AF37).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.workspace_premium, color: Color(0xFFD4AF37), size: 32),
          ),
          const SizedBox(height: 12),
          Text(
            '"Experience the pinnacle of women\'s wellness tracking."',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFFD4AF37), height: 1.4),
          ),
          const SizedBox(height: 8),
          Text('Join thousands of women who have unlocked their full potential.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.white70)),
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

  const _StickyCtaBar({required this.plan});

  IconData _getPlanIcon(BloomPlanTier tier) {
    switch (tier) {
      case BloomPlanTier.free: return Icons.eco;
      case BloomPlanTier.cycle: return Icons.water_drop;
      case BloomPlanTier.pregnancy: return Icons.pregnant_woman;
      case BloomPlanTier.postpartum: return Icons.child_care;
      case BloomPlanTier.premium: return Icons.diamond;
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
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
            style: TextStyle(fontSize: 13, color: const Color(0xFFA89B94)),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: isCurrent
                ? () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => MySubscriptionScreen()))
                : () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => PlanDetailScreen(plan: plan, ))),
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
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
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

  IconData _getPlanIcon(BloomPlanTier tier) {
    switch (tier) {
      case BloomPlanTier.free: return Icons.eco;
      case BloomPlanTier.cycle: return Icons.water_drop;
      case BloomPlanTier.pregnancy: return Icons.pregnant_woman;
      case BloomPlanTier.postpartum: return Icons.child_care;
      case BloomPlanTier.premium: return Icons.diamond;
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Padding(
      padding: EdgeInsets.only(left: left < 0 ? 0 : left, right: left > 0 ? 0 : -left, top: top > 0 ? top : 0),
      child: Icon(Icons.auto_awesome, size: size, color: color),
    );
  }
}
