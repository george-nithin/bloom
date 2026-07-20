import sys

plans_path = "/Users/nithin/bloom/lib/features/subscription/act_subscription_plans.dart"
model_path = "/Users/nithin/bloom/lib/models/subscription_plan.dart"

with open(model_path, "r") as f:
    model_content = f.read()

# Change Premium colors
model_old = """    primaryColor: Color(0xFFD070A8),
    secondaryColor: Color(0xFF7C3AED),"""
model_new = """    primaryColor: Color(0xFFD4AF37), // Gold
    secondaryColor: Color(0xFF1A1A1A), // Luxury Dark"""
model_content = model_content.replace(model_old, model_new)

# Also update emoji? "icons to be replaced". Let's change emojis to unicode symbols or keep emojis but use icons in the UI.
# In the UI, the emojis are text. I will just update the UI.

with open(model_path, "w") as f:
    f.write(model_content)


with open(plans_path, "r") as f:
    plans_content = f.read()


hero_old = """              background: Container(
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
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Your complete women\\'s health companion',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ),"""

hero_new = """              background: Container(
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
              ),"""

plans_content = plans_content.replace(hero_old, hero_new)

# For the stats banner:
stats_old = """class _StatsBanner extends StatelessWidget {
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
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, height: 1.4),
          ),
          const SizedBox(height: 8),
          Text('Join thousands of women on their wellness journey',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.85))),
        ],
      ),
    );
  }
}"""

stats_new = """class _StatsBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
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
            '"Experience the pinnacle of women\\'s wellness tracking."',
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
}"""

plans_content = plans_content.replace(stats_old, stats_new)

# For plan icons in plan cards, if we want to change from emojis:
plan_card_old = """                  // Emoji + name
                  Text(plan.emoji, style: const TextStyle(fontSize: 32)),"""

plan_card_new = """                  // Icon based on plan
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
                  ),"""

plans_content = plans_content.replace(plan_card_old, plan_card_new)

# We need to add the _getPlanIcon method to _PlanCard
card_build_old = """  @override
  Widget build(BuildContext context) {"""

card_build_new = """  IconData _getPlanIcon(BloomPlanTier tier) {
    switch (tier) {
      case BloomPlanTier.free: return Icons.eco;
      case BloomPlanTier.cycle: return Icons.water_drop;
      case BloomPlanTier.pregnancy: return Icons.pregnant_woman;
      case BloomPlanTier.postpartum: return Icons.child_care;
      case BloomPlanTier.premium: return Icons.diamond;
    }
  }

  @override
  Widget build(BuildContext context) {"""

plans_content = plans_content.replace(card_build_old, card_build_new)

with open(plans_path, "w") as f:
    f.write(plans_content)

