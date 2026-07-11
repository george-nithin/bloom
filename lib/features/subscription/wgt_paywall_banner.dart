import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/subscription_plan.dart';
import '../../state/bloom_state.dart';
import '../subscription/act_subscription_plans.dart';

/// A reusable paywall widget that wraps locked premium features.
/// Shows a blurred card with an unlock CTA.
class PaywallBanner extends StatelessWidget {
  final BloomState state;
  final String featureName;
  final String featureDescription;
  final String featureEmoji;
  /// Minimum tier required to unlock. Defaults to [BloomPlanTier.premium].
  final BloomPlanTier requiredTier;
  /// Widget shown if user has the required tier.
  final Widget child;

  const PaywallBanner({
    Key? key,
    required this.state,
    required this.featureName,
    required this.featureDescription,
    required this.child,
    this.featureEmoji = '✨',
    this.requiredTier = BloomPlanTier.premium,
  }) : super(key: key);

  bool _hasAccess() {
    final tier = state.currentTier;
    if (requiredTier == BloomPlanTier.premium) return tier == BloomPlanTier.premium;
    if (requiredTier == BloomPlanTier.cycle) return tier == BloomPlanTier.cycle || tier == BloomPlanTier.premium;
    if (requiredTier == BloomPlanTier.pregnancy) return tier == BloomPlanTier.pregnancy || tier == BloomPlanTier.premium;
    if (requiredTier == BloomPlanTier.postpartum) return tier == BloomPlanTier.postpartum || tier == BloomPlanTier.premium;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (_hasAccess()) return child;

    final plan = BloomPlans.fromTier(requiredTier);

    return Stack(
      children: [
        // Blurred underlying widget
        IgnorePointer(
          child: Opacity(
            opacity: 0.25,
            child: child,
          ),
        ),
        // Blur overlay
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              color: Colors.white.withOpacity(0.05),
            ),
          ),
        ),
        // Unlock card
        Positioned(
          left: 16,
          right: 16,
          top: 0,
          bottom: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: plan.primaryColor.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Gradient icon circle
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: plan.gradient,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(featureEmoji, style: const TextStyle(fontSize: 26)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    featureName,
                    style: GoogleFonts.outfit(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF2D1B14),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    featureDescription,
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      color: const Color(0xFFA89B94),
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  // Unlock button
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SubscriptionPlansScreen(state: state, isUpgrade: true),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: plan.gradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: plan.primaryColor.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.lock_open_rounded, color: Colors.white, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'Unlock with ${plan.name}',
                            style: GoogleFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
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
}

/// A compact inline paywall nudge bar (for use inside lists)
class PaywallNudge extends StatelessWidget {
  final BloomState state;
  final String label;
  final BloomPlanTier requiredTier;

  const PaywallNudge({
    Key? key,
    required this.state,
    required this.label,
    this.requiredTier = BloomPlanTier.premium,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final plan = BloomPlans.fromTier(requiredTier);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SubscriptionPlansScreen(state: state, isUpgrade: true)),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [plan.primaryColor.withOpacity(0.08), plan.secondaryColor.withOpacity(0.08)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: plan.primaryColor.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            ShaderMask(
              shaderCallback: (r) => plan.gradient.createShader(r),
              child: const Icon(Icons.lock_rounded, size: 18, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF2D1B14)),
              ),
            ),
            ShaderMask(
              shaderCallback: (r) => plan.gradient.createShader(r),
              child: Text(
                'Upgrade →',
                style: GoogleFonts.outfit(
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
}
