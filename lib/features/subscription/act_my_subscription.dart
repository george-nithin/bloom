import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/subscription_plan.dart';
import '../../state/bloom_state.dart';
import 'act_subscription_plans.dart';

class MySubscriptionScreen extends StatefulWidget {
  final BloomState state;
  final bool showCelebration;

  const MySubscriptionScreen({
    Key? key,
    required this.state,
    this.showCelebration = false,
  }) : super(key: key);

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
    _celebAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
      ..forward();
    _fadeAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))
      ..forward();
  }

  @override
  void dispose() {
    _celebAnim.dispose();
    _fadeAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sub = widget.state.activeSubscription;
    final plan = BloomPlans.fromTier(widget.state.currentTier);
    final isFree = plan.isFree;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F0FF),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF2D1B14)),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text('My Subscription',
                style: GoogleFonts.outfit(
                    fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
          ),

          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 60),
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
                                const Icon(Icons.auto_awesome, color: Colors.white54, size: 16),
                                const SizedBox(width: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.asset('assets/images/logo.png', width: 56, height: 56, fit: BoxFit.cover),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.auto_awesome, color: Colors.white54, size: 16),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text("Nice! You're now on",
                                style: GoogleFonts.outfit(fontSize: 14, color: Colors.white.withOpacity(0.8))),
                            const SizedBox(height: 4),
                            Text(plan.name,
                                style: GoogleFonts.outfit(
                                    fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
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
                      Text('CURRENT PLAN',
                          style: GoogleFonts.outfit(
                              fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFFA89B94), letterSpacing: 1.4)),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: plan.primaryColor.withOpacity(0.3)),
                          boxShadow: [
                            BoxShadow(color: plan.primaryColor.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))
                          ],
                        ),
                        child: Column(
                          children: [
                            // Plan badge label
                            Align(
                              alignment: Alignment.topLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  gradient: plan.gradient,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(plan.name.toUpperCase(),
                                    style: GoogleFonts.outfit(
                                        fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.topLeft,
                              child: Text(
                                sub.isYearly ? 'Yearly' : 'Monthly',
                                style: GoogleFonts.outfit(
                                    fontSize: 26, fontWeight: FontWeight.w900, color: const Color(0xFF2D1B14)),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Align(
                              alignment: Alignment.topLeft,
                              child: Text(
                                'Your subscription renews on ${DateFormat('MMM d, yyyy').format(sub.renewalDate)}',
                                style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFFA89B94)),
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
                                  label: 'RENEWAL',
                                  icon: Icons.calendar_today_rounded,
                                  value: DateFormat('MMM, yyyy').format(sub.renewalDate),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // — Included Features —
                    Text('INCLUDED IN ${plan.name.toUpperCase()}',
                        style: GoogleFonts.outfit(
                            fontSize: 11, fontWeight: FontWeight.bold, color: const Color(0xFFA89B94), letterSpacing: 1.4)),
                    const SizedBox(height: 12),

                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))
                        ],
                      ),
                      child: Column(
                        children: plan.features.asMap().entries.map((entry) {
                          final i = entry.key;
                          final f = entry.value;
                          return Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(
                                  children: [
                                    ShaderMask(
                                      shaderCallback: (r) => plan.gradient.createShader(r),
                                      child: const Icon(Icons.check_circle_rounded,
                                          size: 20, color: Colors.white),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(f,
                                          style: GoogleFonts.outfit(
                                              fontSize: 14, color: const Color(0xFF2D1B14))),
                                    ),
                                  ],
                                ),
                              ),
                              if (i < plan.features.length - 1)
                                const Divider(height: 1, indent: 48, endIndent: 16),
                            ],
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // — Upgrade / Cancel buttons —
                    if (!isFree && widget.state.currentTier != BloomPlanTier.premium) ...[
                      GestureDetector(
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => SubscriptionPlansScreen(state: widget.state, isUpgrade: true))),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: BloomPlans.premium.gradient,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                  color: BloomPlans.premium.primaryColor.withOpacity(0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6))
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text('✨  Upgrade to Bloom Premium',
                              style: GoogleFonts.outfit(
                                  fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    if (!isFree) ...[
                      GestureDetector(
                        onTap: () => _showCancelDialog(context),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE0C0C0)),
                          ),
                          alignment: Alignment.center,
                          child: Text('Cancel Subscription',
                              style: GoogleFonts.outfit(
                                  fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFFD94F4F))),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    if (isFree) ...[
                      GestureDetector(
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => SubscriptionPlansScreen(state: widget.state))),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: BloomPlans.premium.gradient,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                  color: BloomPlans.premium.primaryColor.withOpacity(0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6))
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text('✨  Explore Bloom Plans',
                              style: GoogleFonts.outfit(
                                  fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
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
                Text(plan.name,
                    style: GoogleFonts.outfit(
                        fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
                Text(isFree ? 'Your free plan' : plan.tagline,
                    style: GoogleFonts.outfit(fontSize: 13, color: Colors.white.withOpacity(0.8))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Cancel Subscription?',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
        content: Text(
          'You will lose access to all premium features at the end of your billing period. Are you sure?',
          style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFF2D1B14)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Keep Plan',
                style: GoogleFonts.outfit(color: const Color(0xFF6BCB9B), fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () async {
              await widget.state.cancelSubscription();
              if (!mounted) return;
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text('Cancel Subscription',
                style: GoogleFonts.outfit(color: const Color(0xFFD94F4F), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _PlanInfoTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;

  const _PlanInfoTile({required this.label, required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 14, color: const Color(0xFFA89B94)),
            const SizedBox(width: 4),
            Text(label, style: GoogleFonts.outfit(fontSize: 11, color: const Color(0xFFA89B94), fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF2D1B14))),
        ],
      ),
    );
  }
}
