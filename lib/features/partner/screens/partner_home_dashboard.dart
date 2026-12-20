import 'dart:async';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../models/partner_model.dart';
import '../../../state/bloom_state.dart';
import '../../../state/partner_state.dart';
import '../../../theme/bloom_theme.dart';
import '../widgets/partner_ui_kit.dart';
import '../widgets/partner_home_featured_widgets.dart';
import 'partner_cycle_timeline.dart';
import 'partner_gifting_screen.dart';
import 'partner_pregnancy_view.dart';
import 'partner_quiz_screen.dart';
import 'partner_support_hub.dart';

class PartnerHomeDashboard extends StatefulWidget {
  const PartnerHomeDashboard({super.key});

  @override
  State<PartnerHomeDashboard> createState() => _PartnerHomeDashboardState();
}

class _PartnerHomeDashboardState extends State<PartnerHomeDashboard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  bool _hugSent = false;
  bool _missYouSent = false;
  Timer? _gestureTimer;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        context.read<PartnerState>().refreshPartnerData().catchError((_) {});
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _gestureTimer?.cancel();
    super.dispose();
  }

  String get _greeting {
    final h = TimeOfDay.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  IconData _phaseIcon(String phase) {
    switch (phase.toLowerCase()) {
      case 'period':
      case 'menstrual':
        return Icons.water_drop_rounded;
      case 'follicular':
        return Icons.eco_rounded;
      case 'ovulation':
        return Icons.wb_sunny_rounded;
      case 'luteal':
        return Icons.nights_stay_rounded;
      default:
        return Icons.favorite_rounded;
    }
  }

  String _phaseIllustration(String phase) {
    switch (phase.toLowerCase()) {
      case 'period':
      case 'menstrual':
        return 'assets/images/periods/hotwaterbag.svg';
      case 'luteal':
        return 'assets/images/periods/moodswings.svg';
      default:
        return 'assets/images/periods/hotwaterbag.svg';
    }
  }

  String _supportTip(PartnerData data, String name) {
    if (data.isPregnant) {
      final wk = data.pregnancyWeek ?? 1;
      // ACOG display-week trimester boundaries: T1 <= 14 (0w0d..13w6d), T2 <= 28 (14w0d..27w6d), T3 >= 29 (28w0d+)
      if (wk <= 14) {
        return 'First trimester fatigue is real — surprise $name with light snacks, warm tea, and extra rest without her having to ask.';
      }
      if (wk <= 28) {
        return 'Second trimester glow! Plan a relaxed date night or a gentle evening walk together to celebrate this milestone.';
      }
      return 'Third trimester comfort matters most — offer a gentle back massage, help with daily tasks, and keep her hospital checklist ready.';
    }
    switch (data.cyclePhase.toLowerCase()) {
      case 'period':
      case 'menstrual':
        return 'Bring $name a warm heating pad or her favorite comfort treat. Extra patience and quiet cuddles go a long way today.';
      case 'follicular':
        return '$name’s energy is rising — it is a wonderful week to try a new cafe, go for a walk, or plan something fun together.';
      case 'ovulation':
        return 'Peak energy and social days — a thoughtful surprise dinner or spontaneous outing would be ideal right now.';
      case 'luteal':
        return '$name may appreciate extra reassurance and calm presence this week. Listen warmly and take small chores off her plate.';
      default:
        return 'Check in with $name today — a simple, warm message can brighten her entire afternoon.';
    }
  }

  Future<void> _sendHug(String name) async {
    HapticFeedback.mediumImpact();
    setState(() => _hugSent = true);
    _gestureTimer?.cancel();
    _gestureTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _hugSent = false);
    });
    await context
        .read<PartnerState>()
        .sendPartnerMessage('Sending you the biggest warm hug', 'hug');
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Warm hug sent to $name',
          style: GoogleFonts.roboto(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: PartnerTheme.rose,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Future<void> _sendMissYou(String name) async {
    HapticFeedback.mediumImpact();
    setState(() => _missYouSent = true);
    _gestureTimer?.cancel();
    _gestureTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _missYouSent = false);
    });
    await context
        .read<PartnerState>()
        .sendPartnerMessage('Thinking of you right now', 'miss_you');
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Sent a "Miss You" note to $name',
          style: GoogleFonts.roboto(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: BloomColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final partnerState = context.watch<PartnerState>();
    final bloomState = context.watch<BloomState>();
    final partner = partnerState.partner;
    final data = partner.partnerData;
    final privacy = partner.privacy;
    final name = partnerState.partnerNickname.trim().isNotEmpty
        ? partnerState.partnerNickname.trim()
        : (partner.partnerName?.trim().isNotEmpty == true
            ? partner.partnerName!.trim()
            : 'Your Partner');
    final myName = bloomState.name.trim().isEmpty ? 'You' : bloomState.name.trim();

    return Scaffold(
      backgroundColor: PartnerTheme.surfaceBg,
      body: RefreshIndicator(
        onRefresh: () async {
          try {
            await context.read<PartnerState>().refreshPartnerData();
          } catch (_) {}
        },
        color: BloomColors.primary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            // ── 1. Illustrated Couple Hero Section (No "Day X" block) ────
            SliverToBoxAdapter(
              child: FadeInDown(
                duration: const Duration(milliseconds: 450),
                from: 16,
                child: _CoupleHeroSection(
                  greeting: _greeting,
                  myName: myName,
                  partnerName: name,
                  data: data,
                  floatAnimation: _floatCtrl,
                  phaseIcon: data != null
                      ? (data.isPregnant
                          ? Icons.child_friendly_rounded
                          : _phaseIcon(data.cyclePhase))
                      : Icons.favorite_rounded,
                  onPrimaryTap: data == null
                      ? null
                      : () {
                          if (data.isPregnant) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PartnerPregnancyView(),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PartnerCycleTimeline(),
                              ),
                            );
                          }
                        },
                ),
              ),
            ),

            // ── 2. Body Content ──────────────────────────────────────────
            if (data == null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 110,
                          child: Image.asset(
                            'assets/images/partner_flat.webp',
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const CircularProgressIndicator(
                          color: BloomColors.primary,
                          strokeWidth: 2.5,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Syncing $name’s updates…',
                          style: GoogleFonts.roboto(
                            color: BloomColors.textDark,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pull down anytime to refresh',
                          style: GoogleFonts.roboto(
                            color: BloomColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Sub-Hero Phase / Pregnancy Tracker Card ──────────
                      PartnerReveal(
                        delayMs: 40,
                        child: PartnerSubHeroTrackerCard(
                          data: data,
                          partnerName: name,
                          privacy: privacy,
                          onTap: () {
                            if (data.isPregnant && privacy.showPregnancy) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PartnerPregnancyView(),
                                ),
                              );
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const PartnerCycleTimeline(),
                                ),
                              );
                            }
                          },
                        ),
                      ),

                      // ── Partner Mood Today & 7-Day History Widget ────────
                      if (privacy.showMoment) ...[
                        const SizedBox(height: 18),
                        PartnerReveal(
                          delayMs: 70,
                          child: PartnerMoodStreakWidget(
                            data: data,
                            partnerName: name,
                            privacy: privacy,
                          ),
                        ),
                      ],

                      const SizedBox(height: 18),

                      // ── Daily Couple Quiz Card (Random Daily Question) ───
                      PartnerReveal(
                        delayMs: 90,
                        child: _DailyQuizHomeCard(
                          partnerName: name,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PartnerDailyQuizScreen(),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // ── Send Care Gestures (Hug & Miss You) ──────────────
                      PartnerReveal(
                        delayMs: 130,
                        child: _QuickCareGesturesRow(
                          partnerName: name,
                          hugSent: _hugSent,
                          missYouSent: _missYouSent,
                          onHug: () => _sendHug(name),
                          onMissYou: () => _sendMissYou(name),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // ── Illustrated Support Tip Card ─────────────────────
                      PartnerReveal(
                        delayMs: 170,
                        child: _IllustratedTipCard(
                          title: data.isPregnant
                              ? 'Partner Pregnancy Care Tip'
                              : 'How to Support $name Today',
                          tip: _supportTip(data, name),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Live Shared Snapshot Grid (All Gradient Icons) ───
                      PartnerReveal(
                        delayMs: 200,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Shared Today',
                              style: GoogleFonts.roboto(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: BloomColors.textDark,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Live wellness details $name chose to share',
                              style: GoogleFonts.roboto(
                                fontSize: 12.5,
                                color: BloomColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 14),
                            GridView.count(
                              crossAxisCount: 2,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 1.32,
                              children: [
                                if (privacy.showMoment)
                                  _SnapshotTile(
                                    icon: Icons.mood_rounded,
                                    label: 'Mood',
                                    value: data.moment ?? 'Not logged yet',
                                    tint: const Color(0xFFFFF0F5),
                                    onTap: () => _showDetailBottomSheet(
                                      context,
                                      icon: Icons.mood_rounded,
                                      title: '$name’s Mood',
                                      body: data.moment != null
                                          ? '$name is feeling ${data.moment} today.'
                                          : '$name hasn’t logged a mood yet today.',
                                    ),
                                  ),
                                if (privacy.showSymptoms)
                                  _SnapshotTile(
                                    icon: Icons.healing_rounded,
                                    label: 'Symptoms',
                                    value: data.symptoms.isEmpty
                                        ? 'Feeling steady'
                                        : '${data.symptoms.length} logged',
                                    tint: const Color(0xFFFFF4EE),
                                    onTap: () => _showListBottomSheet(
                                      context,
                                      icon: Icons.healing_rounded,
                                      title: '$name’s Symptoms',
                                      items: data.symptoms,
                                      emptyText: 'No symptoms logged today.',
                                    ),
                                  ),
                                if (privacy.showCravings)
                                  _SnapshotTile(
                                    icon: Icons.local_dining_rounded,
                                    label: 'Cravings',
                                    value: data.cravings.isEmpty
                                        ? 'None today'
                                        : data.cravings.first.foodName,
                                    tint: const Color(0xFFFFF2F7),
                                    onTap: () => _showListBottomSheet(
                                      context,
                                      icon: Icons.local_dining_rounded,
                                      title: '$name’s Cravings',
                                      items: data.cravings
                                          .map((c) => c.foodName)
                                          .toList(),
                                      emptyText: 'No cravings logged yet today.',
                                    ),
                                  ),
                                if (privacy.showWaterIntake)
                                  _SnapshotTile(
                                    icon: Icons.water_drop_rounded,
                                    label: 'Hydration',
                                    value: data.waterIntakeMl > 0
                                        ? '${(data.waterIntakeMl / 1000).toStringAsFixed(1)} L'
                                        : 'Not tracked yet',
                                    tint: const Color(0xFFF0F7FF),
                                    onTap: null,
                                  ),
                                if (privacy.showAppointments &&
                                    data.appointments.isNotEmpty)
                                  _SnapshotTile(
                                    icon: Icons.event_available_rounded,
                                    label: 'Next Visit',
                                    value: DateFormat('MMM d')
                                        .format(data.appointments.first.dateTime),
                                    tint: const Color(0xFFFFF5F0),
                                    onTap: () => _showListBottomSheet(
                                      context,
                                      icon: Icons.event_available_rounded,
                                      title: 'Upcoming Visits',
                                      items: data.appointments
                                          .map((a) =>
                                              '${a.title} · ${DateFormat('MMM d, h:mm a').format(a.dateTime)}')
                                          .toList(),
                                      emptyText: 'No upcoming appointments.',
                                    ),
                                  ),
                                if (privacy.showMedications &&
                                    data.medications.isNotEmpty)
                                  _SnapshotTile(
                                    icon: Icons.medication_rounded,
                                    label: 'Medications',
                                    value: '${data.medications.length} active',
                                    tint: const Color(0xFFFFEFF4),
                                    onTap: () => _showListBottomSheet(
                                      context,
                                      icon: Icons.medication_rounded,
                                      title: 'Medications Today',
                                      items: data.medications,
                                      emptyText: 'No medications logged.',
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // ── Gifting Banner with Illustration ─────────────────
                      PartnerReveal(
                        delayMs: 240,
                        child: _IllustratedGiftingCard(
                          partnerName: name,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PartnerGiftingScreen(),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // ── Support Hub & Timeline / Pregnancy Shortcuts ─────
                      PartnerReveal(
                        delayMs: 270,
                        child: _IllustratedNavCard(
                          icon: Icons.volunteer_activism_rounded,
                          title: 'Partner Support Hub',
                          subtitle: 'Thoughtful care ideas & relationship tips',
                          isPrimary: true,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PartnerSupportHub(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      PartnerReveal(
                        delayMs: 300,
                        child: _IllustratedNavCard(
                          icon: data.isPregnant
                              ? Icons.child_friendly_rounded
                              : Icons.calendar_month_rounded,
                          title: data.isPregnant
                              ? 'Pregnancy Journey'
                              : 'Cycle Calendar',
                          subtitle: data.isPregnant
                              ? 'Track milestones, trimesters & checklists'
                              : 'See upcoming phases and key dates',
                          isPrimary: false,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => data.isPregnant
                                  ? const PartnerPregnancyView()
                                  : const PartnerCycleTimeline(),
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
    );
  }

  void _showDetailBottomSheet(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String body,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PartnerIconBadge(icon: icon),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              body,
              style: GoogleFonts.roboto(
                fontSize: 14.5,
                color: const Color(0xFF5D4F5A),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }

  void _showListBottomSheet(
    BuildContext context, {
    required IconData icon,
    required String title,
    required List<String> items,
    required String emptyText,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PartnerIconBadge(icon: icon),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BloomColors.textDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              Text(
                emptyText,
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  color: BloomColors.textMuted,
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: items
                    .map(
                      (item) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: PartnerTheme.blushBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: PartnerTheme.borderSoft),
                        ),
                        child: Text(
                          item,
                          style: GoogleFonts.roboto(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: BloomColors.textDark,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ─── 1. Illustrated Couple Hero Section ──────────────────────────────────────

class _CoupleHeroSection extends StatelessWidget {
  final String greeting;
  final String myName;
  final String partnerName;
  final PartnerData? data;
  final Animation<double> floatAnimation;
  final IconData phaseIcon;
  final VoidCallback? onPrimaryTap;

  const _CoupleHeroSection({
    required this.greeting,
    required this.myName,
    required this.partnerName,
    required this.data,
    required this.floatAnimation,
    required this.phaseIcon,
    required this.onPrimaryTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPregnant = data?.isPregnant ?? false;
    final statusBadge = data == null
        ? 'Connected & Synced'
        : (isPregnant
            ? 'Pregnancy Journey · Week ${data!.pregnancyWeek ?? 1}'
            : '${data!.cyclePhase} Phase');

    return Container(
      margin: EdgeInsets.fromLTRB(
        16,
        MediaQuery.of(context).padding.top + 12,
        16,
        0,
      ),
      decoration: BoxDecoration(
        gradient: PartnerTheme.heroGradient,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.28),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          children: [
            // Soft luminous background circles
            Positioned(
              right: -34,
              top: -34,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
            ),
            Positioned(
              left: -28,
              bottom: -40,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
              ),
            ),

            // Gentle floating couple illustration on the right
            Positioned(
              right: 4,
              bottom: -6,
              child: AnimatedBuilder(
                animation: floatAnimation,
                builder: (_, child) => Transform.translate(
                  offset: Offset(0, -6 * floatAnimation.value),
                  child: child,
                ),
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/partner_flat.webp',
                    height: 132,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),

            // Foreground editorial typography & live mode pill
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.32),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.favorite_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '$myName & $partnerName',
                              style: GoogleFonts.roboto(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '$greeting, $myName',
                    style: GoogleFonts.roboto(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(right: 96),
                    child: Text(
                      'Caring for $partnerName',
                      style: GoogleFonts.roboto(
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.5,
                        height: 1.15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: onPrimaryTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PartnerGradientIcon(phaseIcon, size: 17),
                          const SizedBox(width: 8),
                          Text(
                            statusBadge,
                            style: GoogleFonts.roboto(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: BloomColors.textDark,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 12,
                            color: BloomColors.primary,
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
      ),
    );
  }
}

// ─── 2A. Pregnancy Mode Card (Shown when Partner is Pregnant) ────────────────

class _PregnancyModeCard extends StatelessWidget {
  final PartnerData data;
  final String name;
  final VoidCallback onTap;

  const _PregnancyModeCard({
    required this.data,
    required this.name,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final week = (data.pregnancyWeek ?? 1).clamp(1, 42);
    final progress = (week / 40.0).clamp(0.0, 1.0);
    final trimester = week <= 13
        ? '1st Trimester'
        : (week <= 26 ? '2nd Trimester' : '3rd Trimester');

    return PartnerTactileTap(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: PartnerTheme.borderSoft),
          boxShadow: [
            BoxShadow(
              color: BloomColors.primary.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned(
                right: -6,
                bottom: -8,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.9,
                    child: Image.asset(
                      'assets/images/woman_flat.webp',
                      height: 112,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const PartnerIconBadge(
                          icon: Icons.child_friendly_rounded,
                          boxSize: 40,
                          iconSize: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Week $week of Pregnancy',
                                style: GoogleFonts.roboto(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: BloomColors.textDark,
                                ),
                              ),
                              Text(
                                '$trimester${data.pregnancyDueDate != null ? ' · Due ${data.pregnancyDueDate}' : ''}',
                                style: GoogleFonts.roboto(
                                  fontSize: 12.5,
                                  color: BloomColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.only(right: 88),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              backgroundColor: PartnerTheme.blushBg,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                BloomColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${(40 - week).clamp(0, 40)} weeks to go · Tap for full guide',
                            style: GoogleFonts.roboto(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: BloomColors.primary,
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
      ),
    );
  }
}

// ─── 2B. Menstrual Cycle Mode Card (Shown when Tracking Cycle) ───────────────

class _MenstrualCycleModeCard extends StatelessWidget {
  final PartnerData data;
  final String name;
  final PartnerPrivacySettings privacy;
  final IconData phaseIcon;
  final String illustrationPath;
  final VoidCallback onTap;

  const _MenstrualCycleModeCard({
    required this.data,
    required this.name,
    required this.privacy,
    required this.phaseIcon,
    required this.illustrationPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fertilityLabel = data.pregnancyChance >= 0.6
        ? 'High fertility window'
        : (data.pregnancyChance >= 0.3
            ? 'Moderate fertility'
            : 'Low fertility window');

    return PartnerTactileTap(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: PartnerTheme.borderSoft),
          boxShadow: [
            BoxShadow(
              color: BloomColors.primary.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned(
                right: 6,
                bottom: -10,
                child: IgnorePointer(
                  child: Transform.rotate(
                    angle: -0.12,
                    child: SvgPicture.asset(
                      illustrationPath,
                      height: 86,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PartnerIconBadge(
                          icon: phaseIcon,
                          boxSize: 42,
                          iconSize: 21,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${data.cyclePhase} Phase',
                                style: GoogleFonts.roboto(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: BloomColors.textDark,
                                ),
                              ),
                              Text(
                                data.nextPeriodDate != null
                                    ? 'Next period expected around ${data.nextPeriodDate}'
                                    : 'Synced with $name’s cycle calendar',
                                style: GoogleFonts.roboto(
                                  fontSize: 12.5,
                                  color: BloomColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.only(right: 70),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if (privacy.showPregnancyChance)
                            _InfoPill(
                              icon: Icons.spa_rounded,
                              text: fertilityLabel,
                            ),
                          if (data.ovulationDaysLeft != null)
                            _InfoPill(
                              icon: Icons.wb_sunny_outlined,
                              text: data.ovulationDaysLeft == 0
                                  ? 'Ovulation today'
                                  : 'Ovulation in ${data.ovulationDaysLeft}d',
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
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: PartnerTheme.blushBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PartnerGradientIcon(icon, size: 14),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.roboto(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: BloomColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── 3. Daily Couple Quiz Home Card (1 Randomized Question Daily) ────────────

class _DailyQuizHomeCard extends StatelessWidget {
  final String partnerName;
  final VoidCallback onTap;

  const _DailyQuizHomeCard({
    required this.partnerName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bloom = context.watch<BloomState>();
    final quiz = bloom.currentDailyQuiz;
    final answer = bloom.getQuizAnswer(quiz.id);
    final answered = answer != null && answer.userAnswer.isNotEmpty;

    return PartnerTactileTap(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: PartnerTheme.borderSoft),
          boxShadow: [
            BoxShadow(
              color: BloomColors.primary.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white,
                        const Color(0xFFFFF5F8),
                        const Color(0xFFFFDCE8).withValues(alpha: 0.65),
                      ],
                      stops: const [0.0, 0.6, 1.0],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -4,
                bottom: -10,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/woman_flat.webp',
                    height: 98,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const PartnerIconBadge(
                          icon: Icons.quiz_rounded,
                          boxSize: 36,
                          iconSize: 18,
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: PartnerTheme.blushBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            answered ? 'ANSWERED TODAY' : 'DAILY COUPLE QUIZ',
                            style: GoogleFonts.roboto(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: BloomColors.primary,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.only(right: 76),
                      child: Text(
                        quiz.question,
                        style: GoogleFonts.roboto(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: BloomColors.textDark,
                          height: 1.3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: PartnerTheme.heroGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            answered
                                ? 'View $partnerName’s Answer'
                                : 'Answer Today’s Question',
                            style: GoogleFonts.roboto(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 15,
                            color: Colors.white,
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
      ),
    );
  }
}

// ─── 4. Quick Care Gestures (Send Hug & Miss You) ────────────────────────────

class _QuickCareGesturesRow extends StatelessWidget {
  final String partnerName;
  final bool hugSent;
  final bool missYouSent;
  final VoidCallback onHug;
  final VoidCallback onMissYou;

  const _QuickCareGesturesRow({
    required this.partnerName,
    required this.hugSent,
    required this.missYouSent,
    required this.onHug,
    required this.onMissYou,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: PartnerTactileTap(
            onTap: onMissYou,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFF0F5), Color(0xFFFFE2EC)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: missYouSent
                      ? BloomColors.primary
                      : const Color(0xFFFFC9DC),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PartnerIconBadge(
                    icon: missYouSent
                        ? Icons.check_circle_rounded
                        : Icons.favorite_rounded,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    missYouSent ? 'Note Sent!' : 'Miss You',
                    style: GoogleFonts.roboto(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                    ),
                  ),
                  Text(
                    'Nudge $partnerName',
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
        const SizedBox(width: 12),
        Expanded(
          child: PartnerTactileTap(
            onTap: onHug,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFF4EE), Color(0xFFFFE5DA)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: hugSent
                      ? const Color(0xFFE86F51)
                      : const Color(0xFFFFCDB8),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PartnerIconBadge(
                    icon: hugSent
                        ? Icons.check_circle_rounded
                        : Icons.volunteer_activism_rounded,
                    backgroundColor: Colors.white,
                    iconGradient: PartnerTheme.warmIconGradient,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    hugSent ? 'Hug Sent!' : 'Send a Hug',
                    style: GoogleFonts.roboto(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                    ),
                  ),
                  Text(
                    'Warm embrace',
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
      ],
    );
  }
}

// ─── 5. Illustrated Support Tip Card ─────────────────────────────────────────

class _IllustratedTipCard extends StatelessWidget {
  final String title;
  final String tip;

  const _IllustratedTipCard({required this.title, required this.tip});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: PartnerTheme.borderSoft),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: 8,
              bottom: -6,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.85,
                  child: SvgPicture.asset(
                    'assets/images/periods/moodswings.svg',
                    height: 74,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 84, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const PartnerGradientIcon(
                        Icons.tips_and_updates_rounded,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.roboto(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: BloomColors.textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tip,
                    style: GoogleFonts.roboto(
                      fontSize: 13.5,
                      color: const Color(0xFF5D4F5A),
                      height: 1.45,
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

// ─── 6. Shared Snapshot Grid Tile ────────────────────────────────────────────

class _SnapshotTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color tint;
  final VoidCallback? onTap;

  const _SnapshotTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PartnerTheme.borderSoft),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PartnerIconBadge(
                icon: icon,
                boxSize: 36,
                iconSize: 18,
                backgroundColor: tint,
              ),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: BloomColors.textMuted,
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.roboto(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: BloomColors.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.roboto(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: BloomColors.textDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (onTap == null) return card;
    return PartnerTactileTap(onTap: onTap!, child: card);
  }
}

// ─── 7. Illustrated Gifting Card ─────────────────────────────────────────────

class _IllustratedGiftingCard extends StatelessWidget {
  final String partnerName;
  final VoidCallback onTap;

  const _IllustratedGiftingCard({
    required this.partnerName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PartnerTactileTap(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFF4F8), Color(0xFFFFE5EE)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFFFCCE0)),
        ),
        child: Row(
          children: [
            const PartnerIconBadge(
              icon: Icons.card_giftcard_rounded,
              boxSize: 48,
              iconSize: 24,
              backgroundColor: Colors.white,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Surprise $partnerName',
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: BloomColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Curated comfort treats, skincare & saved wishes',
                    style: GoogleFonts.roboto(
                      fontSize: 12.5,
                      color: const Color(0xFF6B5B64),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 15,
              color: BloomColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── 8. Illustrated Navigation Shortcut Card ─────────────────────────────────

class _IllustratedNavCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isPrimary;
  final VoidCallback onTap;

  const _IllustratedNavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PartnerTactileTap(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: isPrimary ? PartnerTheme.heroGradient : null,
          color: isPrimary ? null : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: isPrimary ? null : Border.all(color: PartnerTheme.borderSoft),
          boxShadow: [
            BoxShadow(
              color: (isPrimary ? BloomColors.primary : Colors.black)
                  .withValues(alpha: isPrimary ? 0.2 : 0.03),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isPrimary
                    ? Colors.white.withValues(alpha: 0.22)
                    : PartnerTheme.blushBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: isPrimary
                  ? Icon(icon, color: Colors.white, size: 22)
                  : PartnerGradientIcon(icon, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.roboto(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: isPrimary ? Colors.white : BloomColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.roboto(
                      fontSize: 12.5,
                      color: isPrimary
                          ? Colors.white.withValues(alpha: 0.88)
                          : BloomColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: isPrimary ? Colors.white : BloomColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
