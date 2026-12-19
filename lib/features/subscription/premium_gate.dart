import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import 'act_subscription_plans.dart';

/// Centralized Bloom Premium feature-gating helper.
/// Uses a single authoritative `BloomState.isPremium` tier.
abstract class PremiumGate {
  /// Maximum number of reminders allowed on the Free plan.
  static const int freeReminderLimit = 3;

  /// Returns true when the current user has an active Bloom Premium plan.
  static bool isUnlocked(BuildContext context) {
    return context.read<BloomState>().isPremium;
  }

  /// Checks whether the user has Bloom Premium.
  /// If unlocked, returns `true`.
  /// If locked, presents a Bloom Premium upgrade bottom sheet and returns `false`.
  static bool requirePremium(
    BuildContext context, {
    required String featureName,
    required String description,
    IconData icon = Icons.workspace_premium_rounded,
  }) {
    if (isUnlocked(context)) return true;
    HapticFeedback.lightImpact();
    showUpgradeSheet(
      context,
      featureName: featureName,
      description: description,
      icon: icon,
    );
    return false;
  }

  /// Opens the Bloom Premium upgrade bottom sheet.
  static Future<void> showUpgradeSheet(
    BuildContext context, {
    required String featureName,
    required String description,
    IconData icon = Icons.workspace_premium_rounded,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => _PremiumUpgradeSheet(
        featureName: featureName,
        description: description,
        icon: icon,
      ),
    );
  }

  /// Navigates directly to [SubscriptionPlansScreen].
  static void openPlans(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SubscriptionPlansScreen(isUpgrade: true),
      ),
    );
  }
}

/// Small crisp PRO pill badge for indicating locked Premium features.
class PremiumCrownBadge extends StatelessWidget {
  final String label;
  const PremiumCrownBadge({super.key, this.label = 'PRO'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [BloomColors.primary, BloomColors.gradientMid],
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.workspace_premium_rounded,
            size: 11,
            color: Colors.white,
          ),
          const SizedBox(width: 3),
          Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-screen Bloom Premium gate for standalone pushed routes.
class PremiumLockedScaffold extends StatelessWidget {
  final String featureName;
  final String description;
  final IconData icon;
  final List<String> highlights;

  const PremiumLockedScaffold({
    super.key,
    required this.featureName,
    required this.description,
    this.icon = Icons.workspace_premium_rounded,
    this.highlights = const [],
  });

  @override
  Widget build(BuildContext context) {
    return BloomGradientScaffold(
      soft: true,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.88),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: BloomColors.primaryLight.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: BloomColors.textDark,
                      ),
                    ),
                  ),
                  const Spacer(),
                  const PremiumCrownBadge(label: 'BLOOM PREMIUM'),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: _PremiumLockCard(
                    featureName: featureName,
                    description: description,
                    icon: icon,
                    highlights: highlights,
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

/// Embedded Bloom Premium gate for bottom-nav tab views (no back button).
class PremiumLockedTabView extends StatelessWidget {
  final String featureName;
  final String description;
  final IconData icon;
  final List<String> highlights;

  const PremiumLockedTabView({
    super.key,
    required this.featureName,
    required this.description,
    this.icon = Icons.workspace_premium_rounded,
    this.highlights = const [],
  });

  @override
  Widget build(BuildContext context) {
    return BloomGradientScaffold(
      soft: true,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 110),
            child: _PremiumLockCard(
              featureName: featureName,
              description: description,
              icon: icon,
              highlights: highlights,
            ),
          ),
        ),
      ),
    );
  }
}

class _PremiumLockCard extends StatelessWidget {
  final String featureName;
  final String description;
  final IconData icon;
  final List<String> highlights;

  const _PremiumLockCard({
    required this.featureName,
    required this.description,
    required this.icon,
    required this.highlights,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: BloomColors.primaryLight.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: BloomColors.gradientMid.withValues(alpha: 0.16),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [BloomColors.primary, BloomColors.gradientMid],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(icon, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 18),
          const PremiumCrownBadge(label: 'PREMIUM FEATURE'),
          const SizedBox(height: 12),
          Text(
            featureName,
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: BloomColors.textDark,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 13.5,
              color: BloomColors.textDark.withValues(alpha: 0.65),
              height: 1.45,
            ),
          ),
          if (highlights.isNotEmpty) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF6F9),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: highlights
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: BloomColors.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item,
                                style: GoogleFonts.roboto(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: BloomColors.textDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
          const SizedBox(height: 22),
          BloomDarkButton(
            label: 'Unlock Bloom Premium',
            icon: const Icon(
              Icons.workspace_premium_rounded,
              size: 18,
              color: Colors.white,
            ),
            onPressed: () => PremiumGate.openPlans(context),
          ),
        ],
      ),
    );
  }
}

class _PremiumUpgradeSheet extends StatelessWidget {
  final String featureName;
  final String description;
  final IconData icon;

  const _PremiumUpgradeSheet({
    required this.featureName,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE6DCE0),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [BloomColors.primary, BloomColors.gradientMid],
                ),
              ),
              child: Icon(icon, size: 28, color: Colors.white),
            ),
            const SizedBox(height: 14),
            const PremiumCrownBadge(label: 'BLOOM PREMIUM'),
            const SizedBox(height: 10),
            Text(
              featureName,
              textAlign: TextAlign.center,
              style: GoogleFonts.roboto(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: BloomColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              textAlign: TextAlign.center,
              style: GoogleFonts.roboto(
                fontSize: 13.5,
                color: BloomColors.textDark.withValues(alpha: 0.65),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            BloomDarkButton(
              label: 'Unlock Bloom Premium',
              icon: const Icon(
                Icons.workspace_premium_rounded,
                size: 18,
                color: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context);
                PremiumGate.openPlans(context);
              },
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Maybe later',
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: BloomColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
