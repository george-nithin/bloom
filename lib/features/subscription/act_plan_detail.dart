import 'package:flutter/material.dart';
import '../../models/subscription_plan.dart';
import '../../state/bloom_state.dart';
import 'act_my_subscription.dart';
import 'package:provider/provider.dart';

class PlanDetailScreen extends StatefulWidget {
  final BloomPlan plan;

  const PlanDetailScreen({Key? key, required this.plan}) : super(key: key);

  @override
  State<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends State<PlanDetailScreen>
    with SingleTickerProviderStateMixin {
  bool _isYearly = false;
  bool _isLoading = false;
  late AnimationController _checkAnim;

  @override
  void initState() {
    super.initState();
    _checkAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void dispose() {
    _checkAnim.dispose();
    super.dispose();
  }

  String get _priceLabel => _isYearly
      ? '₹${widget.plan.yearlyPriceINR}/year  (₹${(widget.plan.yearlyPriceINR / 12).round()}/mo)'
      : '₹${widget.plan.monthlyPriceINR}/month';

  Future<void> _onSubscribe() async {
    setState(() => _isLoading = true);
    await Future.delayed(
      const Duration(milliseconds: 1200),
    ); // Simulate payment
    if (!mounted) return;
    await context.read<BloomState>().purchasePlan(
      widget.plan.tier,
      isYearly: _isYearly,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => MySubscriptionScreen(showCelebration: true),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final plan = widget.plan;
    final isCurrent = context.read<BloomState>().currentTier == plan.tier;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F0FF),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            pinned: true,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: Color(0xFF2D1B14),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              plan.name,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D1B14),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // — Hero banner —
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: plan.gradient,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        Text(plan.emoji, style: const TextStyle(fontSize: 48)),
                        const SizedBox(height: 12),
                        Text(
                          plan.name,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          plan.tagline,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.85),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // — Billing toggle (Monthly / Yearly) —
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        _BillingOption(
                          label: 'Monthly',
                          sublabel: '₹${plan.monthlyPriceINR}/mo',
                          isSelected: !_isYearly,
                          plan: plan,
                          onTap: () => setState(() => _isYearly = false),
                        ),
                        _BillingOption(
                          label: 'Yearly',
                          sublabel: '₹${(plan.yearlyPriceINR / 12).round()}/mo',
                          isSelected: _isYearly,
                          plan: plan,
                          badge:
                              'Save ${((1 - plan.yearlyPriceINR / (plan.monthlyPriceINR * 12)) * 100).round()}%',
                          onTap: () => setState(() => _isYearly = true),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      _isYearly
                          ? 'Billed as ₹${plan.yearlyPriceINR} once a year'
                          : 'Billed monthly. Cancel anytime.',
                      style: TextStyle(
                        fontSize: 12,
                        color: const Color(0xFFA89B94),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // — Features —
                  Text(
                    'INCLUDED IN ${plan.name.toUpperCase()}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFA89B94),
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
                        final feature = entry.value;
                        return AnimatedBuilder(
                          animation: _checkAnim,
                          builder: (_, __) {
                            final delay = (i * 0.04).clamp(0.0, 0.8);
                            final progress =
                                ((_checkAnim.value - delay) / (1 - delay))
                                    .clamp(0.0, 1.0);
                            return Opacity(
                              opacity: progress,
                              child: Transform.translate(
                                offset: Offset(20 * (1 - progress), 0),
                                child: Column(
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
                                              feature,
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: const Color(0xFF2D1B14),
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
                                ),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Terms
                  Text(
                    'By subscribing you agree to our Terms of Service and Privacy Policy. Subscriptions auto-renew unless cancelled at least 24 hours before the renewal date.',
                    style: TextStyle(
                      fontSize: 11,
                      color: const Color(0xFFA89B94),
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // Sticky CTA
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                key: ValueKey(_priceLabel),
                isCurrent ? 'You are on this plan' : _priceLabel,
                style: TextStyle(fontSize: 13, color: const Color(0xFFA89B94)),
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: isCurrent ? null : (_isLoading ? null : _onSubscribe),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  gradient: isCurrent
                      ? const LinearGradient(
                          colors: [Color(0xFF6BCB9B), Color(0xFF3B82F6)],
                        )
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
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        isCurrent
                            ? '✓  Current Plan'
                            : 'Subscribe — $_priceLabel',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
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

class _BillingOption extends StatelessWidget {
  final String label;
  final String sublabel;
  final bool isSelected;
  final BloomPlan plan;
  final String? badge;
  final VoidCallback onTap;

  const _BillingOption({
    required this.label,
    required this.sublabel,
    required this.isSelected,
    required this.plan,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: isSelected ? plan.gradient : null,
            color: isSelected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF2D1B14),
                    ),
                  ),
                  if (badge != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withOpacity(0.25)
                            : plan.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badge!,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : plan.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                sublabel,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected
                      ? Colors.white.withOpacity(0.8)
                      : const Color(0xFFA89B94),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
