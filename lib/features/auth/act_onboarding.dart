import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../models/cycle.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../widgets/bloom_controls.dart';
import '../../widgets/bloom_components.dart';
import '../../widgets/bloom_dialog.dart';
import '../legal/act_data_privacy_consent.dart';
import '../../widgets/bloom_optimizing_screen.dart';
import '../partner/act_partner_onboarding.dart';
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
  DateTime _dob = DateTime.now().subtract(const Duration(days: 365 * 25)); // Default to 25yo

  bool _heightInCm = true;
  double _selectedHeightCm = 165.0;
  bool _weightInKg = true;
  double _selectedWeightKg = 60.0;

  int _selectedStressLevel = 2; // 0 = Extreme ... 4 = Calm

  bool _showRoleSelect = true; // show "who are you?" gate first
  bool _hasAcceptedPrivacy = false;

  @override
  void initState() {
    super.initState();
    _loadPrivacyConsent();
  }

  Future<void> _loadPrivacyConsent() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final accepted = prefs.getBool('privacy_consent_accepted') ?? false;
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
    bloomState.updateHeightWeight(_selectedHeightCm, _selectedWeightKg);
    bloomState.updateStressLevel(_selectedStressLevel);
    bloomState.updateCyclePreferences(_selectedPeriodLength, cycleLength: 28);
    bloomState.updateDob(_dob.toIso8601String().split('T')[0]);
    // Only enable "Get Pregnant" / conception tracking if the user explicitly chose it
    bloomState.setTryingToConceive(_isPregnant ? false : _tryingToConceive);
    
    if (_isPregnant) {
      bloomState.updatePregnancyState(true, _lastPeriodDate);
    } else {
      // Create the initial cycle from Step 2
      final cycle = Cycle(
        id: const Uuid().v4(),
        startDate: _lastPeriodDate.toIso8601String().split('T')[0],
        endDate: _lastPeriodDate.add(Duration(days: _selectedPeriodLength - 1)).toIso8601String().split('T')[0],
        periodLength: _selectedPeriodLength,
        cycleLength: 28,
        createdAt: DateTime.now().toIso8601String(),
      );
      bloomState.addOrUpdateCycle(cycle);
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

    // ── Step 0: Role selector ──────────────────────────────────────────
    if (_showRoleSelect) {
      return _RoleSelectScreen(
        onTrackMyCycle: () => setState(() => _showRoleSelect = false),
        onPartnerCode: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PartnerOnboardingScreen()),
        ),
      );
    }

    // ── Normal onboarding flow ─────────────────────────────────────────
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFC0CC),
              Color(0xFFE8B8FF),
              Color(0xFFFFF0F5),
              Color(0xFFFFFFFF),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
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
                            color: Color(0xFF191822),
                          ),
                        ),
                      )
                    else
                      GestureDetector(
                        onTap: () => setState(() => _showRoleSelect = true),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.7),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: Color(0xFF191822)),
                        ),
                      ),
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
                      onChanged: (d) => setState(() => _lastPeriodDate = d),
                      onNext: _nextPage,
                    ),
                    _Step3HeightWeight(
                      heightCm: _selectedHeightCm,
                      weightKg: _selectedWeightKg,
                      heightInCm: _heightInCm,
                      weightInKg: _weightInKg,
                      onHeightChanged: (v) => setState(() => _selectedHeightCm = v),
                      onWeightChanged: (v) => setState(() => _selectedWeightKg = v),
                      onHeightUnitToggle: () => setState(() => _heightInCm = !_heightInCm),
                      onWeightUnitToggle: () => setState(() => _weightInKg = !_weightInKg),
                      onNext: _nextPage,
                    ),
                    _Step4StressLevel(
                      selected: _selectedStressLevel,
                      onChanged: (v) => setState(() => _selectedStressLevel = v),
                      onNext: _nextPage,
                    ),
                    _Step5DOB(
                      selected: _dob,
                      onChanged: (d) => setState(() => _dob = d),
                      onNext: _finishOnboarding,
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

// ─────────────────────────────────────────────────────────────────
// ROLE SELECTOR (Step 0) - Reference Mesh Gradient Design
// ─────────────────────────────────────────────────────────────────
class _RoleSelectScreen extends StatefulWidget {
  final VoidCallback onTrackMyCycle;
  final VoidCallback onPartnerCode;
  const _RoleSelectScreen({required this.onTrackMyCycle, required this.onPartnerCode});

  @override
  State<_RoleSelectScreen> createState() => _RoleSelectScreenState();
}

class _RoleSelectScreenState extends State<_RoleSelectScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  int _selectedRole = 0; // 0 = Track My Cycle, 1 = Partner Code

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

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Scaffold(
      backgroundColor: const Color(0xFF090A12),
      body: Stack(
        children: [
          // Ambient backdrop glows
          Positioned(
            top: -100,
            left: -80,
            child: AnimatedBuilder(
              animation: _anim,
              builder: (_, __) => ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
                child: Container(
                  width: 320,
                  height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFC5C82).withValues(alpha: 0.18 + 0.05 * math.sin(_anim.value * math.pi)),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            right: -60,
            child: AnimatedBuilder(
              animation: _anim,
              builder: (_, __) => ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.15 + 0.05 * math.cos(_anim.value * math.pi)),
                  ),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  if (Navigator.canPop(context))
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Text(
                    _getUserName().isNotEmpty ? 'Welcome, ${_getUserName()}' : 'Welcome to Bloom',
                    style: GoogleFonts.roboto(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Who are you joining as?',
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFFA1A1AA),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Option 1: Pink/Magenta Iridescent Squercle
                  Expanded(
                    child: _IridescentSquercleCard(
                      anim: _anim,
                      title: "I'm tracking my cycle",
                      subtitle: "Period tracking, pregnancy, ovulation & personal health insights",
                      imageAsset: "assets/images/woman_3d.jpg",
                      isSelected: _selectedRole == 0,
                      isPink: true,
                      onTap: () {
                        setState(() => _selectedRole = 0);
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Option 2: Electric Blue Squercle
                  Expanded(
                    child: _IridescentSquercleCard(
                      anim: _anim,
                      title: "I have a partner code",
                      subtitle: "View cycle status, pregnancy progress & support her day to day",
                      imageAsset: "assets/images/partner_3d.jpg",
                      isSelected: _selectedRole == 1,
                      isPink: false,
                      onTap: () {
                        setState(() => _selectedRole = 1);
                      },
                    ),
                  ),

                  const SizedBox(height: 28),
                  
                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_selectedRole == 0) {
                          widget.onTrackMyCycle();
                        } else {
                          widget.onPartnerCode();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _selectedRole == 0 ? const Color(0xFFE84393) : const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        _selectedRole == 0 ? "Continue with Cycle Tracking" : "Continue with Partner Code",
                        style: GoogleFonts.roboto(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'Bloom is private & end-to-end encrypted 🔒',
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF71717A),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Iridescent animated squercle card inspired by high-end UI design references
class _IridescentSquercleCard extends StatelessWidget {
  final AnimationController anim;
  final String title;
  final String subtitle;
  final String imageAsset;
  final bool isSelected;
  final bool isPink;
  final VoidCallback onTap;

  const _IridescentSquercleCard({
    required this.anim,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.isSelected,
    required this.isPink,
    required this.onTap});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return GestureDetector(
      onTap: onTap,
      child: AnimatedBuilder(
        animation: anim,
        builder: (context, child) {
          final progress = anim.value;
          final shiftX = math.sin(progress * math.pi * 2) * 0.15;
          final shiftY = math.cos(progress * math.pi * 2) * 0.15;

          final pinkGradients = [
            const Color(0xFFFF4D8D),
            const Color(0xFFE84393),
            const Color(0xFFFF7E98),
            const Color(0xFFC752A5),
            const Color(0xFFE0C3FC),
          ];

          final blueGradients = [
            const Color(0xFF2563EB),
            const Color(0xFF3B82F6),
            const Color(0xFF00D2FF),
            const Color(0xFF4F46E5),
            const Color(0xFF93C5FD),
          ];

          final colors = isPink ? pinkGradients : blueGradients;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: isSelected
                    ? (isPink ? const Color(0xFFFF7E98) : const Color(0xFF60A5FA))
                    : Colors.white.withValues(alpha: 0.15),
                width: isSelected ? 2.5 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: isSelected
                      ? (isPink
                          ? const Color(0xFFFF4D8D).withValues(alpha: 0.4)
                          : const Color(0xFF3B82F6).withValues(alpha: 0.4))
                      : Colors.black.withValues(alpha: 0.25),
                  blurRadius: isSelected ? 24 : 12,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: Stack(
                children: [
                  // Animated glowing inner mesh gradient
                  Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(shiftX, shiftY - 0.2),
                        radius: 1.3,
                        colors: [
                          colors[0],
                          colors[1],
                          colors[2].withValues(alpha: 0.8),
                          colors[3].withValues(alpha: 0.6),
                          colors[4].withValues(alpha: 0.3),
                        ],
                        stops: const [0.0, 0.3, 0.6, 0.85, 1.0],
                      ),
                    ),
                  ),

                  // Inner animated glowing orb light
                  Positioned(
                    top: isPink ? 20 + shiftY * 30 : null,
                    bottom: !isPink ? 20 + shiftY * 30 : null,
                    right: 20 + shiftX * 40,
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                  ),

                  // Dynamic animated vector arc/waves
                  CustomPaint(
                    size: const Size(double.infinity, double.infinity),
                    painter: _ArcVectorPainter(progress: progress, isPink: isPink),
                  ),

                  // Sleek Modern 3D Illustration Background
                  Positioned(
                    bottom: -20,
                    right: -20,
                    child: ShaderMask(
                      shaderCallback: (bounds) {
                        return const RadialGradient(
                          center: Alignment.center,
                          radius: 0.55,
                          colors: [Colors.white, Colors.transparent],
                          stops: [0.4, 1.0],
                        ).createShader(bounds);
                      },
                      blendMode: BlendMode.dstIn,
                      child: Opacity(
                        opacity: 0.95,
                        child: Image.asset(
                          imageAsset,
                          width: 175,
                          height: 175,
                          fit: BoxFit.cover,
                          colorBlendMode: BlendMode.screen,
                        ),
                      ),
                    ),
                  ),

                  // Frosted glass overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.2),
                          Colors.white.withValues(alpha: 0.02),
                        ],
                      ),
                    ),
                  ),

                  // Card Content
                  Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Selection Radio Circle
                        Align(
                          alignment: Alignment.topRight,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.15),
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: isPink ? const Color(0xFFE84393) : const Color(0xFF2563EB),
                                  )
                                : null,
                          ),
                        ),

                        // Text content with GoogleFonts.roboto
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: GoogleFonts.roboto(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              subtitle,
                              style: GoogleFonts.roboto(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w400,
                                color: Colors.white.withValues(alpha: 0.88),
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// CustomPainter drawing the sleek animated curved vector line from the reference image
class _ArcVectorPainter extends CustomPainter {
  final double progress;
  final bool isPink;
  _ArcVectorPainter({required this.progress, required this.isPink});

  @override
  void paint(Canvas canvas, Size size) {
    final waveOffset = progress * math.pi * 2;
    final alphaMultiplier = 0.5 + 0.3 * math.sin(waveOffset);
    
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: alphaMultiplier)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final glowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15 + 0.1 * math.sin(waveOffset))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);

    if (isPink) {
      // Flowing cycle wave
      final path = Path();
      path.moveTo(0, size.height * 0.3);
      for (double i = 0; i <= size.width; i++) {
        final y = size.height * 0.3 + math.sin((i / size.width) * math.pi * 1.5 + waveOffset) * 25;
        path.lineTo(i, y);
      }
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, paint);
      
      // Node
      final nodePaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
      final nodeX = size.width * 0.7;
      final nodeY = size.height * 0.3 + math.sin((nodeX / size.width) * math.pi * 1.5 + waveOffset) * 25;
      canvas.drawCircle(Offset(nodeX, nodeY), 4 + 1.5 * math.sin(waveOffset), nodePaint);
    } else {
      // Connecting partner waves
      final startY = size.height * 0.4;
      
      final path1 = Path();
      path1.moveTo(0, startY);
      path1.quadraticBezierTo(
        size.width * 0.5,
        startY - 40 * math.cos(waveOffset),
        size.width,
        startY,
      );
      
      final path2 = Path();
      path2.moveTo(0, startY);
      path2.quadraticBezierTo(
        size.width * 0.5,
        startY + 40 * math.cos(waveOffset),
        size.width,
        startY,
      );

      canvas.drawPath(path1, glowPaint);
      canvas.drawPath(path1, paint);
      canvas.drawPath(path2, glowPaint);
      canvas.drawPath(path2, paint);
      
      // Connecting node at center
      final nodePaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
      canvas.drawCircle(Offset(size.width * 0.5, startY), 5 + 2 * math.sin(waveOffset), nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ArcVectorPainter oldDelegate) => 
    oldDelegate.progress != progress || oldDelegate.isPink != isPink;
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
                        Color(0xFFFF7E98),
                        Color(0xFFC752A5),
                      ],
                    )
                  : null,
              color: active ? null : Colors.white.withValues(alpha: 0.5),
            ),
          ),
        );
      }),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// AURA RINGS PAINTER (Reference Design)
// ─────────────────────────────────────────────────────────────────
class _AuraRingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.42);
    final baseRadius = math.min(size.width, size.height) * 0.35;

    // Outer Soft Glowing Aura Circle
    final auraPaint1 = Paint()
      ..color = const Color(0xFFFFD6E4).withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, baseRadius * 1.35, auraPaint1);

    // Mid Translucent Lavender Ring
    final auraPaint2 = Paint()
      ..color = const Color(0xFFEAD0FF).withValues(alpha: 0.40)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, baseRadius * 1.15, auraPaint2);

    // Concentric Fine Line Ring
    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, baseRadius * 1.25, ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
              color: const Color(0xFFC752A5),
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
              color: const Color(0xFF191822),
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
                color: const Color(0xFF5E5666),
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
              child: ElevatedButton(
                onPressed: onPrimaryPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF191822),
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shadowColor: Colors.black.withValues(alpha: 0.15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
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
                  color: const Color(0xFF7A7280),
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
        color: const Color(0xFFFFF0F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFC0CC).withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFFFF7E98)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.roboto(
                fontSize: 12,
                color: const Color(0xFF2D1B14),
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
              color: const Color(0xFFC752A5).withValues(alpha: 0.15),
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
  final ValueChanged<DateTime> onChanged;
  final VoidCallback onNext;
  const _Step2LastPeriod({
    required this.isPregnant,
    required this.onPregnantChanged,
    required this.selected,
    required this.onChanged,
    required this.onNext});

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
              border: Border.all(color: const Color(0xFFFFC0CC)),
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
                          colors: [Color(0xFFFF9A9E), Color(0xFFFECFEF)],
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
                        color: const Color(0xFF191822),
                      ),
                    ),
                  ],
                ),
                Switch(
                  value: widget.isPregnant,
                  onChanged: widget.onPregnantChanged,
                  activeThumbColor: const Color(0xFFFF7E98),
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
                colors: [Color(0xFFFF7E98), Color(0xFFC752A5)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFC752A5).withValues(alpha: 0.3),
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
                        child: const Icon(Icons.chevron_left_rounded, color: Color(0xFFC752A5)),
                      ),
                      Text(
                        '${_months[_viewMonth.month - 1]} ${_viewMonth.year}',
                        style: GoogleFonts.roboto(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF191822),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _changeMonth(1),
                        child: const Icon(Icons.chevron_right_rounded, color: Color(0xFFC752A5)),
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
                                    color: const Color(0xFF8E8896),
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
                                      colors: [Color(0xFFFF7E98), Color(0xFFC752A5)],
                                    )
                                  : null,
                              color: sel
                                  ? null
                                  : today
                                      ? const Color(0xFFFFF0F5)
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
                                          ? Colors.grey.withValues(alpha: 0.4)
                                          : const Color(0xFF191822),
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
      onPrimaryPressed: widget.onNext,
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
  final VoidCallback onHeightUnitToggle, onWeightUnitToggle, onNext;

  const _Step3HeightWeight({
    required this.heightCm,
    required this.weightKg,
    required this.heightInCm,
    required this.weightInKg,
    required this.onHeightChanged,
    required this.onWeightChanged,
    required this.onHeightUnitToggle,
    required this.onWeightUnitToggle,
    required this.onNext});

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
            bgColor: const Color(0xFF191822),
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
            bgColor: const Color(0xFF2C243B),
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
      onSecondaryPressed: widget.onNext,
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
    {'label': 'Extreme', 'emoji': '🤯', 'color': Color(0xFFFF6B6B)},
    {'label': 'High', 'emoji': '😣', 'color': Color(0xFFFF9F43)},
    {'label': 'Moderate', 'emoji': '😐', 'color': Color(0xFFFECA57)},
    {'label': 'Mild', 'emoji': '😊', 'color': Color(0xFF1DD1A1)},
    {'label': 'Calm', 'emoji': '😌', 'color': Color(0xFF48DBFB)},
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
                      color: const Color(0xFF191822),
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
                        color: isSel ? color : const Color(0xFFD0C9D6),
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

  const _Step5DOB({
    required this.selected,
    required this.onChanged,
    required this.onNext});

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
        iconColor: const Color(0xFFFF7E98),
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
                        primary: Color(0xFFFF7E98),
                        onPrimary: Colors.white,
                        onSurface: Color(0xFF191822),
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
                border: Border.all(color: const Color(0xFFFF7E98).withValues(alpha: 0.4)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF7E98).withValues(alpha: 0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cake_outlined, color: Color(0xFFFF7E98), size: 24),
                  const SizedBox(width: 12),
                  Text(
                    "${widget.selected.year}-${widget.selected.month.toString().padLeft(2, '0')}-${widget.selected.day.toString().padLeft(2, '0')}",
                    style: GoogleFonts.roboto(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF191822),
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
              color: const Color(0xFFFFF0F5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$ageYears years young ✨',
              style: GoogleFonts.roboto(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFC752A5),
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
                activeColor: const Color(0xFFFF7E98),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
              Text(
                'I am 18 years or older',
                style: GoogleFonts.roboto(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF191822),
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
      iconBg: Color(0xFFFFE5EE),
      iconColor: BloomColors.primary,
      isPrimaryMode: true,
    ),
    _GoalOption(
      id: 'get_pregnant',
      title: 'Get pregnant',
      badgeText: 'FERTILITY & OVULATION TRACKING',
      icon: Icons.favorite_rounded,
      iconBg: Color(0xFFFFEDE8),
      iconColor: Color(0xFFE86F51),
      isPrimaryMode: true,
    ),
    _GoalOption(
      id: 'pregnant',
      title: 'Track my pregnancy',
      badgeText: 'WEEK-BY-WEEK BABY & TRIMESTER CARE',
      icon: Icons.child_friendly_rounded,
      iconBg: Color(0xFFFFEBF4),
      iconColor: Color(0xFFD94B8A),
      isPrimaryMode: true,
    ),
    _GoalOption(
      id: 'understand_body',
      title: 'Understand my body & symptoms',
      badgeText: 'MOOD, PAIN & CYCLE INSIGHTS',
      icon: Icons.spa_rounded,
      iconBg: Color(0xFFE8F7F2),
      iconColor: Color(0xFF2B9A78),
    ),
    _GoalOption(
      id: 'cycle_workout',
      title: 'Work out according to my cycle',
      badgeText: 'PHASE-SYNCED YOGA & FLOW',
      icon: Icons.self_improvement_rounded,
      iconBg: Color(0xFFFFF4E5),
      iconColor: Color(0xFFE08A2E),
    ),
    _GoalOption(
      id: 'cycle_nutrition',
      title: 'Eat & hydrate with my cycle',
      badgeText: 'NUTRITION & HYDRATION GOALS',
      icon: Icons.local_dining_rounded,
      iconBg: Color(0xFFEBF4FF),
      iconColor: Color(0xFF3B82C4),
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
              color: const Color(0xFF6B5E59),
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
            child: ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: Text(
                'Next',
                style: GoogleFonts.roboto(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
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
                : const Color(0xFFEBE2E7),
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
                    ? const Color(0xFFFFE5F0)
                    : const Color(0xFFF5F2F4),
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
                              : const Color(0xFF7D7177),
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
