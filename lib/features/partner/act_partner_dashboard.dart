import'dart:async';
import'package:flutter/material.dart';
import'package:flutter/services.dart';
import'package:google_fonts/google_fonts.dart';
import'package:provider/provider.dart';
import'../../models/partner_model.dart';
import'../../state/bloom_state.dart';
import'../../state/partner_state.dart';
import'../../theme/bloom_theme.dart';
import'../../widgets/bloom_dialog.dart';
import'../shop/frag_shop.dart';
import'widgets/partner_ui_kit.dart';

/// Refined Partner Space screen shown to the Individual user once connected with her partner.
/// Focuses on connection status, quick care gestures (Miss You & Hug), shared wishlist / saved
/// products, transparent privacy & sync controls, and safe disconnection.
class PartnerDashboardScreen extends StatefulWidget {
  const PartnerDashboardScreen({super.key});

  @override
  State<PartnerDashboardScreen> createState() => _PartnerDashboardScreenState();
}

class _PartnerDashboardScreenState extends State<PartnerDashboardScreen> {
  bool _missYouSent = false;
  bool _hugSent = false;
  Timer? _missYouTimer;
  Timer? _hugTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        context.read<PartnerState>().refreshPartnerData().catchError((_) {});
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _missYouTimer?.cancel();
    _hugTimer?.cancel();
    super.dispose();
  }

  String _initials(String raw) {
    final parts = raw.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return'B';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return'${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _sendMissYou(String partnerName) async {
    HapticFeedback.mediumImpact();
    setState(() => _missYouSent = true);
    _missYouTimer?.cancel();
    _missYouTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _missYouSent = false);
    });

    final partnerState = context.read<PartnerState>();
    final bloomState = context.read<BloomState>();
    await partnerState.sendPartnerMessage('Thinking of you right now','miss_you');
    await bloomState.sendMissYou();

    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
'Sent a"Miss You"note to $partnerName',
          style: GoogleFonts.roboto(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: BloomColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _sendHug(String partnerName) async {
    HapticFeedback.mediumImpact();
    setState(() => _hugSent = true);
    _hugTimer?.cancel();
    _hugTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _hugSent = false);
    });

    await context
        .read<PartnerState>()
        .sendPartnerMessage('Sending you a big warm hug','hug');

    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
'Warm hug sent to $partnerName',
          style: GoogleFonts.roboto(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: PartnerTheme.rose,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _updatePrivacy(PartnerPrivacySettings next) {
    HapticFeedback.selectionClick();
    context.read<PartnerState>().updatePartnerPrivacy(next);
  }

  void _onDisconnect(String partnerName) {
    showBloomDialog(
      context: context,
      icon: Icons.link_off_rounded,
      iconColor: BloomColors.primary,
      title:'Disconnect from $partnerName?',
      description:
'This will immediately stop syncing your wellness updates and saved wishlist with $partnerName. You can reconnect anytime with a new code.',
      secondaryButtonLabel:'Keep connected',
      onSecondaryPressed: () => Navigator.pop(context),
      primaryButtonLabel:'Disconnect',
      onPrimaryPressed: () async {
        await context.read<PartnerState>().disconnectPartner();
        if (!mounted) return;
        Navigator.pop(context);
      },
    );
  }

  void _openShop(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
          backgroundColor: BloomColors.scaffoldBg,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: BloomColors.textDark),
              onPressed: () => Navigator.pop(ctx),
            ),
            title: Text(
'Bloom Shop',
              style: GoogleFonts.roboto(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: BloomColors.textDark,
              ),
            ),
          ),
          body: const ShopTab(),
        ),
      ),
    );
  }

  int _countSharedItems(PartnerPrivacySettings p) {
    final flags = [
      p.showCyclePhase,
      p.showMoment,
      p.showSymptoms,
      p.showCravings,
      p.showSavedProducts,
      p.showWaterIntake,
      p.showPregnancyChance,
      p.showMedications,
      p.showAppointments,
      p.showJournal,
    ];
    return flags.where((v) => v).length;
  }

  @override
  Widget build(BuildContext context) {
    final bloomState = context.watch<BloomState>();
    final partnerState = context.watch<PartnerState>();
    final partner = partnerState.partner;
    final privacy = partner.privacy;
    final partnerName = (partner.partnerName?.trim().isNotEmpty == true)
        ? partner.partnerName!.trim()
        : (partner.partnerData?.name.trim().isNotEmpty == true
            ? partner.partnerData!.name.trim()
            :'Your Partner');
    final partnerEmail = partner.partnerData?.email;
    final myName = bloomState.name.trim().isNotEmpty ? bloomState.name.trim() :'You';
    final sharedCount = _countSharedItems(privacy);

    final savedProducts = bloomState.productsDb
        .where((p) => bloomState.savedProductIds.contains(p.name))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFBF8FA),
      body: Stack(
        children: [
          // Soft ambient brand glow
          Positioned(
            top: -90,
            right: -70,
            child: _AmbientGlow(
              size: 280,
              color: BloomColors.gradientTop.withValues(alpha: 0.24),
            ),
          ),
          Positioned(
            top: 220,
            left: -90,
            child: _AmbientGlow(
              size: 220,
              color: BloomColors.gradientBottom.withValues(alpha: 0.16),
            ),
          ),

          RefreshIndicator(
            onRefresh: context.read<PartnerState>().refreshPartnerData,
            color: BloomColors.primary,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                // ── Top App Bar ───────────────────────────────────────────
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  pinned: false,
                  centerTitle: false,
                  leading: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: BloomColors.textDark,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  title: Text(
'Partner Space',
                    style: GoogleFonts.roboto(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                      letterSpacing: -0.3,
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: TextButton.icon(
                        onPressed: () => _onDisconnect(partnerName),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFD14B72),
                          backgroundColor: const Color(0xFFFFEEF3),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        icon: const Icon(Icons.link_off_rounded, size: 15),
                        label: Text(
'Disconnect',
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── 1. Connected Partner Hero Card ────────────────
                        PartnerReveal(
                          delayMs: 0,
                          child: _ConnectedPartnerHeroCard(
                            myInitials: _initials(myName),
                            partnerInitials: _initials(partnerName),
                            partnerName: partnerName,
                            partnerEmail: partnerEmail,
                            sharedCount: sharedCount,
                            totalCount: 10,
                          ),
                        ),

                        const SizedBox(height: 22),

                        // ── 2. Quick Care Gestures (Miss You & Hug) ───────
                        PartnerReveal(
                          delayMs: 70,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _SectionHeader(
                                title:'Send a Little Love',
                                subtitle:'Instant gentle nudges to $partnerName',
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _QuickGestureCard(
                                      title: _missYouSent ?'Sent!':'Miss You',
                                      subtitle: _missYouSent
                                          ?'Delivered to $partnerName'
                                          :'Send a sweet note',
                                      icon: _missYouSent
                                          ? Icons.check_circle_rounded
                                          : Icons.favorite_rounded,
                                      accentColor: BloomColors.primary,
                                      gradientColors: const [
                                        Color(0xFFFFF0F5),
                                        Color(0xFFFFE2EC),
                                      ],
                                      borderColor: const Color(0xFFFFC9DC),
                                      isActive: _missYouSent,
                                      onTap: () => _sendMissYou(partnerName),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _QuickGestureCard(
                                      title: _hugSent ?'Hug Sent!':'Send a Hug',
                                      subtitle: _hugSent
                                          ?'Wrapped with care'
                                          :'Warm virtual embrace',
                                      icon: _hugSent
                                          ? Icons.check_circle_rounded
                                          : Icons.volunteer_activism_rounded,
                                      accentColor: const Color(0xFFE86F51),
                                      gradientColors: const [
                                        Color(0xFFFFF4EE),
                                        Color(0xFFFFE5DA),
                                      ],
                                      borderColor: const Color(0xFFFFCDB8),
                                      isActive: _hugSent,
                                      onTap: () => _sendHug(partnerName),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 26),

                        // ── 3. Shared Wishlist / Saved Products ───────────
                        PartnerReveal(
                          delayMs: 130,
                          child: _SavedProductsShareCard(
                            partnerName: partnerName,
                            isShared: privacy.showSavedProducts,
                            savedProducts: savedProducts,
                            onToggleShare: (val) => _updatePrivacy(
                              privacy.copyWith(showSavedProducts: val),
                            ),
                            onBrowseShop: () => _openShop(context),
                          ),
                        ),

                        const SizedBox(height: 26),

                        // ── 4. Sharing & Sync Controls ────────────────────
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Expanded(
                              child: _SectionHeader(
                                title:'What You Share',
                                subtitle:'Choose what stays synced vs. private',
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: PartnerTheme.blushBg,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
'$sharedCount / 10 synced',
                                style: GoogleFonts.roboto(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: BloomColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        _SyncSettingsCard(
                          items: [
                            _SyncSettingItem(
                              icon: Icons.calendar_month_rounded,
                              iconColor: BloomColors.primary,
                              iconBg: const Color(0xFFFFEBF3),
                              title:'Cycle Phase & Predictions',
                              subtitle:'Current phase, cycle day & upcoming window',
                              value: privacy.showCyclePhase,
                              onChanged: (v) =>
                                  _updatePrivacy(privacy.copyWith(showCyclePhase: v)),
                            ),
                            _SyncSettingItem(
                              icon: Icons.mood_rounded,
                              iconColor: const Color(0xFFE07A5F),
                              iconBg: const Color(0xFFFFF0EB),
                              title:'Mood & Emotional Check-ins',
                              subtitle:'How you’re feeling emotionally today',
                              value: privacy.showMoment,
                              onChanged: (v) =>
                                  _updatePrivacy(privacy.copyWith(showMoment: v)),
                            ),
                            _SyncSettingItem(
                              icon: Icons.healing_rounded,
                              iconColor: const Color(0xFFD97FB0),
                              iconBg: const Color(0xFFFDF0F7),
                              title:'Symptoms & Comfort Needs',
                              subtitle:'Cramps, fatigue & physical comfort signals',
                              value: privacy.showSymptoms,
                              onChanged: (v) =>
                                  _updatePrivacy(privacy.copyWith(showSymptoms: v)),
                            ),
                            _SyncSettingItem(
                              icon: Icons.cookie_outlined,
                              iconColor: const Color(0xFFD9822B),
                              iconBg: const Color(0xFFFFF4E6),
                              title:'Cravings & Care Requests',
                              subtitle:'Comfort foods and small treats you’re craving',
                              value: privacy.showCravings,
                              onChanged: (v) =>
                                  _updatePrivacy(privacy.copyWith(showCravings: v)),
                            ),
                            _SyncSettingItem(
                              icon: Icons.shopping_bag_outlined,
                              iconColor: const Color(0xFF9C59B6),
                              iconBg: const Color(0xFFF5ECFA),
                              title:'Saved Products & Wishlist',
                              subtitle:'Wellness items you’ve saved and need',
                              value: privacy.showSavedProducts,
                              onChanged: (v) => _updatePrivacy(
                                privacy.copyWith(showSavedProducts: v),
                              ),
                            ),
                            _SyncSettingItem(
                              icon: Icons.water_drop_outlined,
                              iconColor: const Color(0xFF3B82C4),
                              iconBg: const Color(0xFFEAF4FC),
                              title:'Hydration & Daily Wellness',
                              subtitle:'Daily water intake progress',
                              value: privacy.showWaterIntake,
                              onChanged: (v) =>
                                  _updatePrivacy(privacy.copyWith(showWaterIntake: v)),
                            ),
                            _SyncSettingItem(
                              icon: Icons.spa_outlined,
                              iconColor: const Color(0xFF3B9B7B),
                              iconBg: const Color(0xFFE9F7F2),
                              title:'Fertility Window',
                              subtitle:'Daily chance of pregnancy & ovulation window',
                              value: privacy.showPregnancyChance,
                              onChanged: (v) => _updatePrivacy(
                                privacy.copyWith(showPregnancyChance: v),
                              ),
                            ),
                            _SyncSettingItem(
                              icon: Icons.medication_outlined,
                              iconColor: const Color(0xFFD64F6C),
                              iconBg: const Color(0xFFFFEDF1),
                              title:'Medications & Supplements',
                              subtitle:'Active pills or daily supplements logged',
                              value: privacy.showMedications,
                              onChanged: (v) =>
                                  _updatePrivacy(privacy.copyWith(showMedications: v)),
                            ),
                            _SyncSettingItem(
                              icon: Icons.event_available_rounded,
                              iconColor: const Color(0xFF6B63D6),
                              iconBg: const Color(0xFFF0EFFD),
                              title:'Doctor Appointments',
                              subtitle:'Upcoming check-ups & clinic visits',
                              value: privacy.showAppointments,
                              onChanged: (v) => _updatePrivacy(
                                privacy.copyWith(showAppointments: v),
                              ),
                            ),
                            _SyncSettingItem(
                              icon: Icons.menu_book_rounded,
                              iconColor: const Color(0xFF8C6D62),
                              iconBg: const Color(0xFFF5F0EE),
                              title:'Diary Snippets',
                              subtitle:'Optional short reflections from your journal',
                              value: privacy.showJournal,
                              onChanged: (v) =>
                                  _updatePrivacy(privacy.copyWith(showJournal: v)),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // ── 5. Disconnect Partner Card ────────────────────
                        Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () => _onDisconnect(partnerName),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: const Color(0xFFFFD8E4),
                                  width: 1.2,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFEEF3),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.link_off_rounded,
                                      color: Color(0xFFD14B72),
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
'Disconnect from $partnerName',
                                          style: GoogleFonts.roboto(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFFD14B72),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
'Immediately pauses all partner syncing',
                                          style: GoogleFonts.roboto(
                                            fontSize: 12,
                                            color: BloomColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    color: Color(0xFFD14B72),
                                    size: 20,
                                  ),
                                ],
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
        ],
      ),
    );
  }
}

// ─── Connected Partner Hero Card ──────────────────────────────────────────────

class _ConnectedPartnerHeroCard extends StatelessWidget {
  final String myInitials;
  final String partnerInitials;
  final String partnerName;
  final String? partnerEmail;
  final int sharedCount;
  final int totalCount;

  const _ConnectedPartnerHeroCard({
    required this.myInitials,
    required this.partnerInitials,
    required this.partnerName,
    required this.partnerEmail,
    required this.sharedCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: PartnerTheme.heroGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned(
              right: -12,
              bottom: -14,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.26,
                  child: Image.asset(
'assets/images/partner_flat.webp',
                    height: 128,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Positioned(
              left: -24,
              bottom: -36,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Live connection badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.24),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFF7CF2B5),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
'Connected & Synced',
                              style: GoogleFonts.roboto(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Dual linked monogram avatars
                      SizedBox(
                        width: 78,
                        height: 44,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              left: 0,
                              child: _MonogramCircle(
                                label: myInitials,
                                bg: Colors.white.withValues(alpha: 0.28),
                              ),
                            ),
                            Positioned(
                              left: 34,
                              child: _MonogramCircle(
                                label: partnerInitials,
                                bg: BloomColors.buttonDark.withValues(alpha: 0.45),
                              ),
                            ),
                            Positioned(
                              left: 24,
                              bottom: -2,
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.favorite_rounded,
                                  size: 12,
                                  color: BloomColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
'Connected with',
                    style: GoogleFonts.roboto(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.88),
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    partnerName,
                    style: GoogleFonts.roboto(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  if (partnerEmail != null && partnerEmail!.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      partnerEmail!,
                      style: GoogleFonts.roboto(
                        fontSize: 12.5,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.shield_outlined,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
'You are in full control · $sharedCount of $totalCount details shared',
                            style: GoogleFonts.roboto(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonogramCircle extends StatelessWidget {
  final String label;
  final Color bg;

  const _MonogramCircle({required this.label, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: GoogleFonts.roboto(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}

// ─── Tactile Quick Gesture Card (Miss You / Send a Hug) ──────────────────────

class _QuickGestureCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final List<Color> gradientColors;
  final Color borderColor;
  final bool isActive;
  final VoidCallback onTap;

  const _QuickGestureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.gradientColors,
    required this.borderColor,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_QuickGestureCard> createState() => _QuickGestureCardState();
}

class _QuickGestureCardState extends State<_QuickGestureCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.95 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: widget.gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: widget.isActive ? widget.accentColor : widget.borderColor,
                width: widget.isActive ? 1.6 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.accentColor.withValues(alpha: 0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: PartnerGradientIcon(
                    widget.icon,
                    size: 22,
                    gradient: LinearGradient(
                      colors: [
                        widget.accentColor,
                        BloomColors.gradientBottom,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  widget.title,
                  style: GoogleFonts.roboto(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    color: const Color(0xFF6B5B64),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Saved Products / Shared Wishlist Card ───────────────────────────────────

class _SavedProductsShareCard extends StatelessWidget {
  final String partnerName;
  final bool isShared;
  final List<CuratedProduct> savedProducts;
  final ValueChanged<bool> onToggleShare;
  final VoidCallback onBrowseShop;

  const _SavedProductsShareCard({
    required this.partnerName,
    required this.isShared,
    required this.savedProducts,
    required this.onToggleShare,
    required this.onBrowseShop,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF3E4EE)),
        boxShadow: [
          BoxShadow(
            color: BloomColors.gradientMid.withValues(alpha: 0.08),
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
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFEDF4), Color(0xFFF4EAFA)],
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.card_giftcard_rounded,
                  color: BloomColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
'Wishlist & Saved Products',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                      ),
                    ),
                    Text(
'Let $partnerName see items you like & need',
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        color: BloomColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: isShared,
                onChanged: onToggleShare,
                activeThumbColor: Colors.white,
                activeTrackColor: BloomColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (!isShared)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9F6F8),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: BloomColors.textMuted,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
'Wishlist sharing is off — only you can see your saved products.',
                      style: GoogleFonts.roboto(
                        fontSize: 12.5,
                        color: const Color(0xFF6B5E59),
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (savedProducts.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7FA),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFFDCE8)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
'No saved products yet',
                          style: GoogleFonts.roboto(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: BloomColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
'Save skincare or cycle essentials in Bloom Shop so $partnerName knows what you’d love.',
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            color: const Color(0xFF6E5D64),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: onBrowseShop,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BloomColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
'Explore',
                      style: GoogleFonts.roboto(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: savedProducts.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (ctx, i) {
                  final prod = savedProducts[i];
                  return Container(
                    width: 190,
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFF8FB), Color(0xFFF8F2FC)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFF2DFEC)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                prod.category.toUpperCase(),
                                style: GoogleFonts.roboto(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: BloomColors.primary,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                            Text(
                              prod.price,
                              style: GoogleFonts.roboto(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: BloomColors.textDark,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prod.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.roboto(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: BloomColors.textDark,
                              ),
                            ),
                            Text(
                              prod.brand,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.roboto(
                                fontSize: 11.5,
                                color: BloomColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onBrowseShop,
                style: TextButton.styleFrom(
                  foregroundColor: BloomColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 15),
                label: Text(
'Add more from Bloom Shop',
                  style: GoogleFonts.roboto(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Inline Privacy & Sync Settings Card ─────────────────────────────────────

class _SyncSettingItem {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SyncSettingItem({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
}

class _SyncSettingsCard extends StatelessWidget {
  final List<_SyncSettingItem> items;

  const _SyncSettingsCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF3E4EE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: List.generate(items.length, (i) {
          final item = items[i];
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: item.iconBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: PartnerGradientIcon(
                        item.icon,
                        size: 19,
                        gradient: LinearGradient(
                          colors: [item.iconColor, BloomColors.primary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  item.title,
                                  style: GoogleFonts.roboto(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: BloomColors.textDark,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: item.value
                                      ? const Color(0xFFEAF8F1)
                                      : const Color(0xFFF3F0F2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  item.value ?'Shared':'Private',
                                  style: GoogleFonts.roboto(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: item.value
                                        ? const Color(0xFF2B8A5B)
                                        : const Color(0xFF8C7E84),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.subtitle,
                            style: GoogleFonts.roboto(
                              fontSize: 12,
                              color: BloomColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: item.value,
                      onChanged: item.onChanged,
                      activeThumbColor: Colors.white,
                      activeTrackColor: BloomColors.primary,
                    ),
                  ],
                ),
              ),
              if (i < items.length - 1)
                const Divider(
                  height: 1,
                  indent: 66,
                  endIndent: 16,
                  color: Color(0xFFF6ECF2),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.roboto(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: BloomColors.textDark,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: GoogleFonts.roboto(
            fontSize: 12.5,
            color: BloomColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class _AmbientGlow extends StatelessWidget {
  final double size;
  final Color color;

  const _AmbientGlow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
