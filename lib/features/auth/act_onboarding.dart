import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/account_type.dart';
import '../../models/cycle.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../widgets/bloom_controls.dart';
import '../../widgets/bloom_components.dart';
import '../../widgets/bloom_dialog.dart';
import '../legal/act_data_privacy_consent.dart';
import '../../widgets/bloom_optimizing_screen.dart';
import 'account_type_scenes.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─────────────────────────────────────────────────────────────────
// ONBOARDING SCREEN
// ─────────────────────────────────────────────────────────────────
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isOptimizing = false;

  bool _isPregnant = false;
  bool _tryingToConceive = false;
  String _selectedPrimaryGoal = 'track_cycle'; // 'track_cycle' | 'get_pregnant' | 'pregnant'
  final Set<String> _selectedExtraGoals = {};
  int _selectedPeriodLength = 5;
  DateTime _lastPeriodDate = DateTime.now().subtract(const Duration(days: 15));
  bool _hasConfirmedLastPeriodDate = false;
  bool _skippedLastPeriodDate = false;
  DateTime _dob = DateTime.now().subtract(const Duration(days: 365 * 25)); // Default to 25yo
  bool _hasConfirmedDob = false;
  bool _skippedDob = false;

  bool _heightInCm = true;
  double _selectedHeightCm = 165.0;
  bool _weightInKg = true;
  double _selectedWeightKg = 60.0;
  bool _skippedHeightWeight = false;

  int _selectedStressLevel = 2; // 0 = Extreme ... 4 = Calm

  bool _hasAcceptedPrivacy = false;

  @override
  void initState() {
    super.initState();
    _loadPrivacyConsent();
  }

  Future<void> _loadPrivacyConsent() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = Supabase.instance.client.auth.currentUser?.id ?? 'local';
      final accepted = prefs.getBool('privacy_consent_accepted_$uid') ?? false;
      if (mounted && accepted) {
        setState(() => _hasAcceptedPrivacy = true);
      }
    } catch (_) {}
  }

  void _selectPrimaryGoal(String goalId) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedPrimaryGoal = goalId;
      _isPregnant = goalId == 'pregnant';
      _tryingToConceive = goalId == 'get_pregnant';
    });
  }

  void _toggleExtraGoal(String goalId) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedExtraGoals.contains(goalId)) {
        _selectedExtraGoals.remove(goalId);
      } else {
        _selectedExtraGoals.add(goalId);
      }
    });
  }

  void _nextPage() {
    if (_currentPage < 5) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _finishOnboarding() {
    final bloomState = context.read<BloomState>();
    if (!_skippedHeightWeight) {
      bloomState.updateHeightWeight(_selectedHeightCm, _selectedWeightKg);
    } else {
      bloomState.updateHeightWeight(null, null);
    }
    bloomState.updateStressLevel(_selectedStressLevel);
    bloomState.updateCyclePreferences(_selectedPeriodLength, cycleLength: 28);
    if (_hasConfirmedDob && !_skippedDob) {
      bloomState.updateDob(_dob.toIso8601String().split('T')[0]);
    }
    // Only enable "Get Pregnant" / conception tracking if the user explicitly chose it
    bloomState.setTryingToConceive(_isPregnant ? false : _tryingToConceive);

    final confirmedDate =
        (_hasConfirmedLastPeriodDate && !_skippedLastPeriodDate)
            ? _lastPeriodDate
            : null;

    if (_isPregnant) {
      bloomState.updatePregnancyState(true, confirmedDate);
    } else {
      if (confirmedDate != null) {
        // Create the initial cycle from Step 2 using DST-safe UTC date math
        final startUtc = DateTime.utc(
          confirmedDate.year,
          confirmedDate.month,
          confirmedDate.day,
        );
        final safePeriodLen = _selectedPeriodLength.clamp(1, 15);
        final endUtc = DateTime.utc(
          startUtc.year,
          startUtc.month,
          startUtc.day + safePeriodLen - 1,
        );
        String fmtUtc(DateTime d) =>
            '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
        final cycle = Cycle(
          id: const Uuid().v4(),
          startDate: fmtUtc(startUtc),
          endDate: fmtUtc(endUtc),
          periodLength: safePeriodLen,
          cycleLength: 28,
          createdAt: DateTime.now().toIso8601String(),
        );
        bloomState.addOrUpdateCycle(cycle);
      }
      bloomState.updatePregnancyState(false, null);
    }

    setState(() => _isOptimizing = true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    // ── Post-Onboarding Optimizing Transition ──────────────────────────
    if (_isOptimizing) {
      return BloomOptimizingScreen(
        titlePrefix: 'Personalizing ',
        titleHighlight: 'Bloom',
        titleSuffix: '\nfor your unique rhythm',
        onComplete: () {
          if (!mounted) return;
          context.read<BloomState>().completeOnboarding();
        },
      );
    }

    // ── Pre-Onboarding Gate: Data Privacy & Legal Consent ──────────────
    if (!_hasAcceptedPrivacy) {
      return DataPrivacyConsentScreen(
        onAccepted: () => setState(() => _hasAcceptedPrivacy = true),
      );
    }

    // ── Individual onboarding flow (never asks for partner code) ───────
    return BloomGradientScaffold(
      soft: true,
      child: SafeArea(
        child: Column(
          children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    if (_currentPage > 0)
                      GestureDetector(
                        onTap: _previousPage,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.7),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 16,
                            color: BloomColors.textDark,
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ProgressBar(currentPage: _currentPage, total: 6),
                    ),
                    const SizedBox(width: 32),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (idx) => setState(() => _currentPage = idx),
                  children: [
                    _Step0GoalSelection(
                      selectedPrimaryGoal: _selectedPrimaryGoal,
                      selectedExtraGoals: _selectedExtraGoals,
                      onSelectPrimary: _selectPrimaryGoal,
                      onToggleExtra: _toggleExtraGoal,
                      onNext: _nextPage,
                    ),
                    _Step1PeriodLength(
                      selected: _selectedPeriodLength,
                      onChanged: (v) => setState(() => _selectedPeriodLength = v),
                      onNext: _nextPage,
                    ),
                    _Step2LastPeriod(
                      isPregnant: _isPregnant,
                      onPregnantChanged: (v) => setState(() {
                        _isPregnant = v;
                        if (v) {
                          _selectedPrimaryGoal = 'pregnant';
                          _tryingToConceive = false;
                        } else if (_selectedPrimaryGoal == 'pregnant') {
                          _selectedPrimaryGoal = 'track_cycle';
                        }
                      }),
                      selected: _lastPeriodDate,
                      hasConfirmedDate: _hasConfirmedLastPeriodDate,
                      onChanged: (d) => setState(() {
                        _lastPeriodDate = d;
                        _hasConfirmedLastPeriodDate = true;
                        _skippedLastPeriodDate = false;
                      }),
                      onConfirmDate: () {
                        setState(() {
                          _hasConfirmedLastPeriodDate = true;
                          _skippedLastPeriodDate = false;
                        });
                        _nextPage();
                      },
                      onSkipDate: () {
                        setState(() {
                          _hasConfirmedLastPeriodDate = false;
                          _skippedLastPeriodDate = true;
                        });
                        _nextPage();
                      },
                    ),
                    _Step3HeightWeight(
                      heightCm: _selectedHeightCm,
                      weightKg: _selectedWeightKg,
                      heightInCm: _heightInCm,
                      weightInKg: _weightInKg,
                      onHeightChanged: (v) => setState(() {
                        _selectedHeightCm = v;
                        _skippedHeightWeight = false;
                      }),
                      onWeightChanged: (v) => setState(() {
                        _selectedWeightKg = v;
                        _skippedHeightWeight = false;
                      }),
                      onHeightUnitToggle: () => setState(() => _heightInCm = !_heightInCm),
                      onWeightUnitToggle: () => setState(() => _weightInKg = !_weightInKg),
                      onNext: () {
                        setState(() => _skippedHeightWeight = false);
                        _nextPage();
                      },
                      onSkip: () {
                        setState(() => _skippedHeightWeight = true);
                        _nextPage();
                      },
                    ),
                    _Step4StressLevel(
                      selected: _selectedStressLevel,
                      onChanged: (v) => setState(() => _selectedStressLevel = v),
                      onNext: _nextPage,
                    ),
                    _Step5DOB(
                      selected: _dob,
                      onChanged: (d) => setState(() {
                        _dob = d;
                        _hasConfirmedDob = true;
                        _skippedDob = false;
                      }),
                      onNext: () {
                        setState(() {
                          _hasConfirmedDob = true;
                          _skippedDob = false;
                        });
                        _finishOnboarding();
                      },
                      onSkip: () {
                        setState(() {
                          _hasConfirmedDob = false;
                          _skippedDob = true;
                        });
                        _finishOnboarding();
                      },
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

// ─────────────────────────────────────────────────────────────────
// ACCOUNT TYPE SELECTION SCREEN (Explicit, Permanent Role Choice)
// ─────────────────────────────────────────────────────────────────
class AccountTypeSelectionScreen extends StatefulWidget {
  final void Function(AccountType selected)? onAssigned;
  const AccountTypeSelectionScreen({super.key, this.onAssigned});

  @override
  State<AccountTypeSelectionScreen> createState() =>
      _AccountTypeSelectionScreenState();
}

class _AccountTypeSelectionScreenState
    extends State<AccountTypeSelectionScreen> {
  AccountType? _selectedType; // Null until explicitly chosen — no default!
  bool _isSubmitting = false;
  String? _errorMessage;

  static const Color _partnerAccent = Color(0xFF8B5FD1);

  String _getUserName() {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final meta = user.userMetadata;
        if (meta != null && meta['name'] != null) {
          final name = meta['name'].toString().split(' ').first;
          if (name.isNotEmpty) return name;
        }
        if (meta != null && meta['full_name'] != null) {
          final name = meta['full_name'].toString().split(' ').first;
          if (name.isNotEmpty) return name;
        }
        if (user.email != null) {
          final name = user.email!.split('@').first;
          if (name.isNotEmpty) return name;
        }
      }
    } catch (_) {}
    return '';
  }

  Future<void> _confirmSelection() async {
    final chosen = _selectedType;
    if (chosen == null || _isSubmitting) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final result = await context.read<BloomState>().assignAccountType(chosen);
    if (!mounted) return;

    setState(() => _isSubmitting = false);
    if (result.ok && result.assignedType != null) {
      widget.onAssigned?.call(result.assignedType!);
    } else {
      setState(() {
        _errorMessage =
            result.error ?? 'Could not save your account type. Please try again.';
      });
    }
  }

  void _select(AccountType type) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedType = type;
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userName = _getUserName();
    final bool canConfirm = _selectedType != null && !_isSubmitting;
    final double heroH =
        (MediaQuery.of(context).size.height * 0.34).clamp(235.0, 310.0);

    return BloomGradientScaffold(
      soft: true,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),

                      // Top bar — balanced left/right alignment
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (userName.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.72),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Welcome, $userName',
                                style: GoogleFonts.roboto(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: BloomColors.textDark,
                                ),
                              ),
                            )
                          else
                            const SizedBox.shrink(),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Top hero animation stage (matches reference layout)
                      AccountHeroAnimation(
                        height: heroH,
                        selectedType: _selectedType,
                      ),

                      const SizedBox(height: 20),

                      // Centered title & subtitle directly below the animation
                      Text(
                        'How would you like to use Bloom?',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.roboto(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.textDark,
                          letterSpacing: -0.4,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Your account type is permanently linked to your Bloom account.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.roboto(
                          fontSize: 13,
                          color: const Color(0xFF6B5E68),
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Cleanly aligned, equal-structure role cards
                      _AccountTypeOptionCard(
                        title: 'Individual',
                        description:
                            'Track your cycle, pregnancy & daily wellness.',
                        accentColor: BloomColors.primary,
                        icon: Icons.favorite_rounded,
                        isSelected: _selectedType == AccountType.individual,
                        onTap: _isSubmitting
                            ? null
                            : () => _select(AccountType.individual),
                      ),
                      const SizedBox(height: 10),
                      _AccountTypeOptionCard(
                        title: 'Partner',
                        description:
                            'Join with an invite code and support your partner.',
                        accentColor: _partnerAccent,
                        icon: Icons.people_alt_rounded,
                        isSelected: _selectedType == AccountType.partner,
                        onTap: _isSubmitting
                            ? null
                            : () => _select(AccountType.partner),
                      ),

                      if (_errorMessage != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: BloomColors.primary.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: BloomColors.primary.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: BloomColors.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: GoogleFonts.roboto(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: BloomColors.textDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const Spacer(),
                      const SizedBox(height: 24),

                      // Bloom signature pill CTA button
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: canConfirm
                                ? BloomColors.buttonGradient
                                : null,
                            color: canConfirm
                                ? null
                                : BloomColors.buttonDark.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: canConfirm
                                ? [
                                    BoxShadow(
                                      color: BloomColors.buttonDark
                                          .withValues(alpha: 0.28),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6),
                                    ),
                                  ]
                                : null,
                          ),
                          child: ElevatedButton(
                            onPressed: canConfirm ? _confirmSelection : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              disabledBackgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              disabledForegroundColor:
                                  Colors.white.withValues(alpha: 0.85),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(32),
                              ),
                              elevation: 0,
                            ),
                            child: _isSubmitting
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    _selectedType == null
                                        ? 'Select an Account Type'
                                        : _selectedType ==
                                                AccountType.individual
                                            ? 'Confirm Individual Account'
                                            : 'Confirm Partner Account',
                                    style: GoogleFonts.roboto(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),
                      Center(
                        child: Text(
                          'Bloom is private & end-to-end encrypted',
                          style: GoogleFonts.roboto(
                            fontSize: 12,
                            color: const Color(0xFF7A6D76),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AccountTypeOptionCard extends StatelessWidget {
  final String title;
  final String description;
  final Color accentColor;
  final IconData icon;
  final bool isSelected;
  final VoidCallback? onTap;

  const _AccountTypeOptionCard({
    required this.title,
    required this.description,
    required this.accentColor,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        constraints: const BoxConstraints(minHeight: 88),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white
              : Colors.white.withValues(alpha: 0.84),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected
                ? accentColor
                : Colors.white.withValues(alpha: 0.95),
            width: isSelected ? 2 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? accentColor.withValues(alpha: 0.18)
                  : BloomColors.textDark.withValues(alpha: 0.05),
              blurRadius: isSelected ? 18 : 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: isSelected ? 0.16 : 0.10),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: accentColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.roboto(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: BloomColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: GoogleFonts.roboto(
                      fontSize: 13,
                      color: const Color(0xFF6B5E68),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isSelected
                  ? accentColor
                  : BloomColors.textMuted.withValues(alpha: 0.55),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// PROGRESS BAR
// ─────────────────────────────────────────────────────────────────
class _ProgressBar extends StatelessWidget {
  final int currentPage;
  final int total;
  const _ProgressBar({required this.currentPage, required this.total});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Row(
      children: List.generate(total, (i) {
        final active = i <= currentPage;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            height: 5,
            margin: EdgeInsets.only(right: i < total - 1 ? 6 : 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: active
                  ? const LinearGradient(
                      colors: [
                        BloomColors.primary,
                        BloomColors.gradientMid,
                      ],
                    )
                  : null,
              color: active ? null : Colors.white.withValues(alpha: 0.55),
            ),
          ),
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// ONBOARDING SHELL LAYOUT (Reference Design)
// ─────────────────────────────────────────────────────────────────
class _OnboardingShellLayout extends StatelessWidget {
  final Widget centerVisual;
  final String stepNumber;
  final String totalSteps;
  final String title;
  final String? subtitle;
  final Widget? insightBadge;
  final String primaryButtonLabel;
  final VoidCallback onPrimaryPressed;
  final String? secondaryButtonLabel;
  final VoidCallback? onSecondaryPressed;

  const _OnboardingShellLayout({
    required this.centerVisual,
    required this.stepNumber,
    required this.totalSteps,
    required this.title,
    this.subtitle,
    this.insightBadge,
    required this.primaryButtonLabel,
    required this.onPrimaryPressed,
    this.secondaryButtonLabel,
    this.onSecondaryPressed});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          const SizedBox(height: 12),
          // Step Counter Badge
          Text(
            'STEP $stepNumber OF $totalSteps',
            style: GoogleFonts.roboto(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: BloomColors.primary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),

          // Title
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: BloomColors.textDark,
              height: 1.25,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: GoogleFonts.roboto(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: BloomColors.textDark.withValues(alpha: 0.65),
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 16),

          // Central Visual Canvas with Glowing Aura Rings
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Central Visual Canvas with Glowing Aura Rings removed as requested
                Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: centerVisual,
                  ),
                ),
              ],
            ),
          ),

          // Bottom Floating Action Section (No blocky container obstacle)
          const SizedBox(height: 12),
          if (insightBadge != null) insightBadge!,
          const SizedBox(height: 16),

          // Primary Action Button (Continuous Pulse animation for Next Page navigation)
          BloomPulseButton(
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: BloomColors.buttonGradient,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: BloomColors.buttonDark.withValues(alpha: 0.28),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: onPrimaryPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(32),
                    ),
                  ),
                  child: Text(
                    primaryButtonLabel,
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Secondary Text Button
          if (secondaryButtonLabel != null && onSecondaryPressed != null) ...[
            const SizedBox(height: 4),
            TextButton(
              onPressed: onSecondaryPressed,
              child: Text(
                secondaryButtonLabel!,
                style: GoogleFonts.roboto(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: BloomColors.textDark.withValues(alpha: 0.55),
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// INSIGHT BADGE
// ─────────────────────────────────────────────────────────────────
class _InsightBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InsightBadge({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: BloomColors.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: BloomColors.primaryLight.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: BloomColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.roboto(
                fontSize: 12,
                color: BloomColors.textDark,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// STEP 1 — Period Length (Arc Dial)
// ─────────────────────────────────────────────────────────────────
class _Step1PeriodLength extends StatefulWidget {
  final int selected;
  final ValueChanged<int> onChanged;
  final VoidCallback onNext;
  const _Step1PeriodLength({
    required this.selected,
    required this.onChanged,
    required this.onNext});

  @override
  State<_Step1PeriodLength> createState() => _Step1PeriodLengthState();
}

class _Step1PeriodLengthState extends State<_Step1PeriodLength>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(
      begin: 0.97,
      end: 1.03,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return _OnboardingShellLayout(
      stepNumber: '1',
      totalSteps: '5',
      title: 'How many days does your\nperiod usually last?',
      subtitle: 'This helps us predict your cycle phases and personalize your experience.',
      centerVisual: Container(
        width: 240,
        height: 240,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: BloomColors.gradientMid.withValues(alpha: 0.18),
              blurRadius: 30,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: ArcDial(
            value: widget.selected,
            min: 1,
            max: 15,
            pulseAnim: _pulseAnim,
            onChanged: (v) {
              HapticFeedback.selectionClick();
              widget.onChanged(v);
            },
          ),
        ),
      ),
      insightBadge: const _InsightBadge(
        icon: Icons.auto_awesome_rounded,
        text: 'Most cycles last 1–10 days. The average is 5 days.',
      ),
      primaryButtonLabel: 'Continue',
      onPrimaryPressed: widget.onNext,
      secondaryButtonLabel: "I'm not sure",
      onSecondaryPressed: widget.onNext,
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// STEP 2 — Last Period Date (Custom Calendar)
// ─────────────────────────────────────────────────────────────────
class _Step2LastPeriod extends StatefulWidget {
  final bool isPregnant;
  final ValueChanged<bool> onPregnantChanged;
  final DateTime selected;
  final bool hasConfirmedDate;
  final ValueChanged<DateTime> onChanged;
  final VoidCallback onConfirmDate;
  final VoidCallback onSkipDate;
  const _Step2LastPeriod({
    required this.isPregnant,
    required this.onPregnantChanged,
    required this.selected,
    required this.hasConfirmedDate,
    required this.onChanged,
    required this.onConfirmDate,
    required this.onSkipDate});

  @override
  State<_Step2LastPeriod> createState() => _Step2LastPeriodState();
}

class _Step2LastPeriodState extends State<_Step2LastPeriod>
    with SingleTickerProviderStateMixin {
  late DateTime _viewMonth;
  late AnimationController _slideCtrl;

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _viewMonth = DateTime(widget.selected.year, widget.selected.month);
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  void didUpdateWidget(_Step2LastPeriod oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected.month != oldWidget.selected.month ||
        widget.selected.year != oldWidget.selected.year) {
      _viewMonth = DateTime(widget.selected.year, widget.selected.month);
    }
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    super.dispose();
  }

  void _changeMonth(int dir) {
    setState(() {
      _viewMonth = DateTime(_viewMonth.year, _viewMonth.month + dir);
    });
    _slideCtrl
      ..reset()
      ..forward();
    HapticFeedback.lightImpact();
  }

  List<DateTime?> _buildDays() {
    final first = DateTime(_viewMonth.year, _viewMonth.month, 1);
    final last = DateTime(_viewMonth.year, _viewMonth.month + 1, 0);
    final pad = (first.weekday - 1) % 7;
    return [
      ...List.filled(pad, null),
      ...List.generate(
        last.day,
        (i) => DateTime(_viewMonth.year, _viewMonth.month, i + 1),
      ),
    ];
  }

  bool _isToday(DateTime d) {
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }

  bool _isSel(DateTime d) =>
      d.year == widget.selected.year &&
      d.month == widget.selected.month &&
      d.day == widget.selected.day;

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final days = _buildDays();
    final selStr =
        '${widget.selected.day} ${_months[widget.selected.month - 1]} ${widget.selected.year}';

    return _OnboardingShellLayout(
      stepNumber: '2',
      totalSteps: '5',
      title: widget.isPregnant 
          ? 'When was the first day of your last period?'
          : 'When did your last period start?',
      subtitle: widget.isPregnant 
          ? 'This helps us calculate your due date & weekly pregnancy progress.'
          : 'Select the start date of your most recent cycle.',
      centerVisual: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Pregnancy Toggle Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: BloomColors.primaryLight.withValues(alpha: 0.6),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [BloomColors.gradientMid, BloomColors.primary],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.pregnant_woman_rounded, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'I am pregnant',
                      style: GoogleFonts.roboto(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: BloomColors.textDark,
                      ),
                    ),
                  ],
                ),
                Switch(
                  value: widget.isPregnant,
                  onChanged: widget.onPregnantChanged,
                  activeThumbColor: BloomColors.primary,
                  activeTrackColor: BloomColors.primaryLight.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Selected Date Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [BloomColors.primary, BloomColors.gradientMid],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: BloomColors.primary.withValues(alpha: 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              selStr,
              style: GoogleFonts.roboto(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Calendar Glass Card
          Container(
            height: 310,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                // Month Nav
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => _changeMonth(-1),
                        child: const Icon(Icons.chevron_left_rounded, color: BloomColors.primary),
                      ),
                      Text(
                        '${_months[_viewMonth.month - 1]} ${_viewMonth.year}',
                        style: GoogleFonts.roboto(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: BloomColors.textDark,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _changeMonth(1),
                        child: const Icon(Icons.chevron_right_rounded, color: BloomColors.primary),
                      ),
                    ],
                  ),
                ),
                // Day Headers
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: _days
                        .map((d) => Expanded(
                              child: Center(
                                child: Text(
                                  d,
                                  style: GoogleFonts.roboto(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: BloomColors.textMuted,
                                  ),
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 4),
                // Calendar Grid
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: GridView.count(
                      crossAxisCount: 7,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: days.map((d) {
                        if (d == null) return const SizedBox.shrink();
                        final sel = _isSel(d);
                        final today = _isToday(d);
                        final now = DateTime.now();
                        final disabled = d.isAfter(DateTime(now.year, now.month, now.day));

                        return GestureDetector(
                          onTap: disabled ? null : () => widget.onChanged(d),
                          child: Container(
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: sel
                                  ? const LinearGradient(
                                      colors: [BloomColors.primary, BloomColors.gradientMid],
                                    )
                                  : null,
                              color: sel
                                  ? null
                                  : today
                                      ? BloomColors.primary.withValues(alpha: 0.10)
                                      : null,
                            ),
                            child: Center(
                              child: Text(
                                '${d.day}',
                                style: GoogleFonts.roboto(
                                  fontSize: 12,
                                  fontWeight: sel || today ? FontWeight.bold : FontWeight.normal,
                                  color: sel
                                      ? Colors.white
                                      : disabled
                                          ? BloomColors.textMuted.withValues(alpha: 0.45)
                                          : BloomColors.textDark,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      insightBadge: const _InsightBadge(
        icon: Icons.lightbulb_outline_rounded,
        text: 'This helps us calculate your next cycle and fertile window.',
      ),
      primaryButtonLabel: 'Continue',
      onPrimaryPressed: () {
        if (widget.hasConfirmedDate) {
          widget.onConfirmDate();
          return;
        }
        final formatted =
            '${_months[widget.selected.month - 1]} ${widget.selected.day}, ${widget.selected.year}';
        showBloomDialog(
          context: context,
          icon: Icons.calendar_today_rounded,
          iconColor: BloomColors.primary,
          title: widget.isPregnant
              ? 'Confirm Pregnancy Start Date'
              : 'Confirm Last Period Date',
          description:
              'Use $formatted as your ${widget.isPregnant ? 'pregnancy start date' : 'last period start date'}, or skip if you are unsure.',
          secondaryButtonLabel: 'Not sure (Skip)',
          onSecondaryPressed: () {
            Navigator.pop(context);
            widget.onSkipDate();
          },
          primaryButtonLabel: 'Confirm Date',
          onPrimaryPressed: () {
            Navigator.pop(context);
            widget.onConfirmDate();
          },
        );
      },
      secondaryButtonLabel: 'Not sure / Skip',
      onSecondaryPressed: widget.onSkipDate,
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// STEP 3 — Height & Weight
// ─────────────────────────────────────────────────────────────────
class _Step3HeightWeight extends StatefulWidget {
  final double heightCm, weightKg;
  final bool heightInCm, weightInKg;
  final ValueChanged<double> onHeightChanged, onWeightChanged;
  final VoidCallback onHeightUnitToggle, onWeightUnitToggle, onNext, onSkip;

  const _Step3HeightWeight({
    required this.heightCm,
    required this.weightKg,
    required this.heightInCm,
    required this.weightInKg,
    required this.onHeightChanged,
    required this.onWeightChanged,
    required this.onHeightUnitToggle,
    required this.onWeightUnitToggle,
    required this.onNext,
    required this.onSkip});

  @override
  State<_Step3HeightWeight> createState() => _Step3HeightWeightState();
}

class _Step3HeightWeightState extends State<_Step3HeightWeight> {
  late ScrollController _hScroll, _wScroll;

  static const double _hMin = 100, _hMax = 220, _hStep = 1;
  static const double _wMin = 30, _wMax = 200, _wStep = 0.5;
  static const double _itemExtent = 44.0;

  @override
  void initState() {
    super.initState();
    _hScroll = ScrollController(
      initialScrollOffset: ((widget.heightCm - _hMin) / _hStep) * _itemExtent,
    );
    _wScroll = ScrollController(
      initialScrollOffset: ((widget.weightKg - _wMin) / _wStep) * _itemExtent,
    );
    _hScroll.addListener(_onHScroll);
    _wScroll.addListener(_onWScroll);
  }

  void _onHScroll() {
    final idx = (_hScroll.offset / _itemExtent).round();
    final val = (_hMin + idx * _hStep).clamp(_hMin, _hMax);
    if (val != widget.heightCm) {
      HapticFeedback.selectionClick();
      widget.onHeightChanged(val);
    }
  }

  void _onWScroll() {
    final idx = (_wScroll.offset / _itemExtent).round();
    final val = (_wMin + idx * _wStep).clamp(_wMin, _wMax);
    if (val != widget.weightKg) {
      HapticFeedback.selectionClick();
      widget.onWeightChanged(val);
    }
  }

  @override
  void dispose() {
    _hScroll.removeListener(_onHScroll);
    _wScroll.removeListener(_onWScroll);
    _hScroll.dispose();
    _wScroll.dispose();
    super.dispose();
  }

  String get _hDisplay {
    if (widget.heightInCm) return '${widget.heightCm.toStringAsFixed(0)} cm';
    final inches = widget.heightCm / 2.54;
    return "${inches ~/ 12}' ${(inches % 12).round()}\"";
  }

  String get _wDisplay => widget.weightInKg
      ? '${widget.weightKg.toStringAsFixed(1)} kg'
      : '${(widget.weightKg * 2.20462).toStringAsFixed(1)} lbs';

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return _OnboardingShellLayout(
      stepNumber: '3',
      totalSteps: '5',
      title: 'What is your height & weight?',
      subtitle: 'We use this to calculate your BMI and personalize body metrics.',
      centerVisual: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BubbleRulerCard(
            label: 'Weight',
            displayValue: _wDisplay,
            bgColor: BloomColors.buttonDark,
            scrollController: _wScroll,
            itemCount: ((_wMax - _wMin) / _wStep).round() + 1,
            itemExtent: _itemExtent,
            itemBuilder: (i) {
              final val = _wMin + i * _wStep;
              return HorizontalRulerTick(
                label: val % 1 == 0 ? '${val.toInt()}' : null,
                isMajor: val % 1 == 0,
                isMid: val % 0.5 == 0,
              );
            },
          ),
          const SizedBox(height: 24),
          BubbleRulerCard(
            label: 'Height',
            displayValue: _hDisplay,
            bgColor: BloomColors.buttonDarkSecond,
            scrollController: _hScroll,
            itemCount: ((_hMax - _hMin) / _hStep).round() + 1,
            itemExtent: _itemExtent,
            itemBuilder: (i) {
              final val = _hMin + i * _hStep;
              return HorizontalRulerTick(
                label: val % 10 == 0 ? '${val.toInt()}' : null,
                isMajor: val % 10 == 0,
                isMid: val % 5 == 0,
              );
            },
          ),
        ],
      ),
      insightBadge: const _InsightBadge(
        icon: Icons.lock_outline_rounded,
        text: 'Your health data is encrypted and kept 100% private.',
      ),
      primaryButtonLabel: 'Continue',
      onPrimaryPressed: widget.onNext,
      secondaryButtonLabel: 'Skip for now',
      onSecondaryPressed: widget.onSkip,
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// STEP 4 — Stress Level
// ─────────────────────────────────────────────────────────────────
class _Step4StressLevel extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;
  final VoidCallback onNext;

  const _Step4StressLevel({
    required this.selected,
    required this.onChanged,
    required this.onNext});

  static const _moods = [
    {'label': 'Extreme', 'emoji': '🤯', 'color': BloomColors.primary},
    {'label': 'High', 'emoji': '😣', 'color': BloomColors.gradientBottom},
    {'label': 'Moderate', 'emoji': '😐', 'color': BloomColors.gradientMid},
    {'label': 'Mild', 'emoji': '😊', 'color': BloomColors.secondary},
    {'label': 'Calm', 'emoji': '😌', 'color': BloomColors.gradientTop},
  ];

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return _OnboardingShellLayout(
      stepNumber: '4',
      totalSteps: '5',
      title: 'How would you rate your\nstress level?',
      subtitle: 'Stress impacts cycle regularity and symptom intensity.',
      centerVisual: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(_moods.length, (i) {
          final m = _moods[i];
          final isSel = i == selected;
          final color = m['color'] as Color;

          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(i);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: isSel ? Colors.white : Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSel ? color : Colors.transparent,
                  width: 2,
                ),
                boxShadow: isSel
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                children: [
                  Text(m['emoji'] as String, style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 16),
                  Text(
                    m['label'] as String,
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: isSel ? FontWeight.bold : FontWeight.w500,
                      color: BloomColors.textDark,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSel ? color : Colors.transparent,
                      border: Border.all(
                        color: isSel
                            ? color
                            : BloomColors.textMuted.withValues(alpha: 0.45),
                        width: 2,
                      ),
                    ),
                    child: isSel
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
      insightBadge: const _InsightBadge(
        icon: Icons.favorite_outline_rounded,
        text: 'Tracking stress helps Bloom tailor mindfulness and self-care tips.',
      ),
      primaryButtonLabel: 'Continue',
      onPrimaryPressed: onNext,
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// STEP 5 — Date of Birth
// ─────────────────────────────────────────────────────────────────
class _Step5DOB extends StatefulWidget {
  final DateTime selected;
  final ValueChanged<DateTime> onChanged;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const _Step5DOB({
    required this.selected,
    required this.onChanged,
    required this.onNext,
    required this.onSkip});

  @override
  State<_Step5DOB> createState() => _Step5DOBState();
}

class _Step5DOBState extends State<_Step5DOB> {
  bool _is18Plus = false;

  void _handleFinish(BuildContext context) {
    final ageInDays = DateTime.now().difference(widget.selected).inDays;
    final ageInYears = ageInDays / 365.25;

    if (ageInYears >= 18 && !_is18Plus) {
      showBloomDialog(
        context: context,
        icon: Icons.verified_user_outlined,
        iconColor: BloomColors.primary,
        title: 'Confirm Age',
        description:
            'Your date of birth indicates you are 18 or older. Please confirm to proceed.',
        secondaryButtonLabel: 'Cancel',
        onSecondaryPressed: () => Navigator.pop(context),
        primaryButtonLabel: 'Confirm & Proceed',
        onPrimaryPressed: () {
          Navigator.pop(context);
          setState(() => _is18Plus = true);
          widget.onNext();
        },
      );
    } else {
      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final ageYears = (DateTime.now().difference(widget.selected).inDays / 365.25).floor();

    return _OnboardingShellLayout(
      stepNumber: '5',
      totalSteps: '5',
      title: 'When is your birthday?',
      subtitle: 'We use this to tailor content and insights to your life stage.',
      centerVisual: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Birthday Display Glass Card
          GestureDetector(
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: widget.selected,
                firstDate: DateTime(1920),
                lastDate: DateTime.now(),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: BloomColors.primary,
                        onPrimary: Colors.white,
                        onSurface: BloomColors.textDark,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null && picked != widget.selected) {
                widget.onChanged(picked);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: BloomColors.primary.withValues(alpha: 0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: BloomColors.primary.withValues(alpha: 0.14),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cake_outlined, color: BloomColors.primary, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    "${widget.selected.year}-${widget.selected.month.toString().padLeft(2, '0')}-${widget.selected.day.toString().padLeft(2, '0')}",
                    style: GoogleFonts.roboto(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: BloomColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Age pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: BloomColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$ageYears years young ✨',
              style: GoogleFonts.roboto(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: BloomColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 18+ Checkbox
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Checkbox(
                value: _is18Plus,
                onChanged: (val) {
                  setState(() {
                    _is18Plus = val ?? false;
                  });
                },
                activeColor: BloomColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              Text(
                'I am 18 years or older',
                style: GoogleFonts.roboto(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: BloomColors.textDark,
                ),
              ),
            ],
          ),
        ],
      ),
      insightBadge: const _InsightBadge(
        icon: Icons.shield_outlined,
        text: 'Your privacy is guaranteed. Data is encrypted on your device.',
      ),
      primaryButtonLabel: 'Get Started',
      onPrimaryPressed: () => _handleFinish(context),
      secondaryButtonLabel: 'Skip for now',
      onSecondaryPressed: widget.onSkip,
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// STEP 0: WHAT CAN WE HELP YOU DO? (Goal & Tracking Mode Selector)
// ─────────────────────────────────────────────────────────────────

class _GoalOption {
  final String id;
  final String title;
  final String badgeText;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final bool isPrimaryMode;

  const _GoalOption({
    required this.id,
    required this.title,
    required this.badgeText,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    this.isPrimaryMode = false,
  });
}

class _Step0GoalSelection extends StatelessWidget {
  final String selectedPrimaryGoal;
  final Set<String> selectedExtraGoals;
  final ValueChanged<String> onSelectPrimary;
  final ValueChanged<String> onToggleExtra;
  final VoidCallback onNext;

  const _Step0GoalSelection({
    required this.selectedPrimaryGoal,
    required this.selectedExtraGoals,
    required this.onSelectPrimary,
    required this.onToggleExtra,
    required this.onNext,
  });

  static const List<_GoalOption> _options = [
    _GoalOption(
      id: 'track_cycle',
      title: 'Track my menstrual cycle',
      badgeText: 'MOST POPULAR · PERIODS & PHASES',
      icon: Icons.calendar_month_rounded,
      iconBg: Color(0xFFFDE8F1),
      iconColor: BloomColors.primary,
      isPrimaryMode: true,
    ),
    _GoalOption(
      id: 'get_pregnant',
      title: 'Get pregnant',
      badgeText: 'FERTILITY & OVULATION TRACKING',
      icon: Icons.favorite_rounded,
      iconBg: Color(0xFFFDECE7),
      iconColor: BloomColors.gradientBottom,
      isPrimaryMode: true,
    ),
    _GoalOption(
      id: 'pregnant',
      title: 'Track my pregnancy',
      badgeText: 'WEEK-BY-WEEK BABY & TRIMESTER CARE',
      icon: Icons.child_friendly_rounded,
      iconBg: Color(0xFFF8E8F2),
      iconColor: BloomColors.gradientMid,
      isPrimaryMode: true,
    ),
    _GoalOption(
      id: 'understand_body',
      title: 'Understand my body & symptoms',
      badgeText: 'MOOD, PAIN & CYCLE INSIGHTS',
      icon: Icons.spa_rounded,
      iconBg: Color(0xFFF1E8FA),
      iconColor: BloomColors.gradientTop,
    ),
    _GoalOption(
      id: 'cycle_workout',
      title: 'Work out according to my cycle',
      badgeText: 'PHASE-SYNCED YOGA & FLOW',
      icon: Icons.self_improvement_rounded,
      iconBg: Color(0xFFF5E8FD),
      iconColor: BloomColors.secondary,
    ),
    _GoalOption(
      id: 'cycle_nutrition',
      title: 'Eat & hydrate with my cycle',
      badgeText: 'NUTRITION & HYDRATION GOALS',
      icon: Icons.local_dining_rounded,
      iconBg: Color(0xFFFCE9F3),
      iconColor: BloomColors.gradientMid,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: Column(
        children: [
          const SizedBox(height: 6),
          Text(
            'What can we help you do?',
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: BloomColors.textDark,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Choose your tracking mode & any extra goals',
            textAlign: TextAlign.center,
            style: GoogleFonts.roboto(
              fontSize: 14,
              color: BloomColors.textDark.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 12),
              itemCount: _options.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final opt = _options[index];
                final isSelected = opt.isPrimaryMode
                    ? (selectedPrimaryGoal == opt.id ||
                        (selectedPrimaryGoal == 'get_pregnant' &&
                            opt.id == 'track_cycle'))
                    : selectedExtraGoals.contains(opt.id);

                return _GoalSelectionCard(
                  option: opt,
                  isSelected: isSelected,
                  onTap: () {
                    if (opt.isPrimaryMode) {
                      onSelectPrimary(opt.id);
                    } else {
                      onToggleExtra(opt.id);
                    }
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: BloomColors.buttonGradient,
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: BloomColors.buttonDark.withValues(alpha: 0.28),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                ),
                child: Text(
                  'Next',
                  style: GoogleFonts.roboto(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalSelectionCard extends StatelessWidget {
  final _GoalOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _GoalSelectionCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? BloomColors.primary
                : BloomColors.primaryLight.withValues(alpha: 0.45),
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? BloomColors.primary.withValues(alpha: 0.14)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: isSelected ? 14 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: option.iconBg,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        option.icon,
                        color: option.iconColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        option.title,
                        style: GoogleFonts.roboto(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: BloomColors.primary,
                        size: 20,
                      ),
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                color: isSelected
                    ? BloomColors.primary.withValues(alpha: 0.10)
                    : BloomColors.scaffoldBg,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isSelected) ...[
                      const Icon(
                        Icons.favorite_rounded,
                        size: 11,
                        color: BloomColors.primary,
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        option.badgeText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.roboto(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                          color: isSelected
                              ? BloomColors.primary
                              : BloomColors.textMuted,
                        ),
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.favorite_rounded,
                        size: 11,
                        color: BloomColors.primary,
                      ),
                    ],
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
