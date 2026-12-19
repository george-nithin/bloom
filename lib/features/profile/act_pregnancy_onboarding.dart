import 'dart:ui';

import 'package:bloom/domain/reproductive/reproductive.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:animate_do/animate_do.dart';
// import 'package:lottie/lottie.dart'; // Uncomment if you have lottie package

// If you don't have BloomState, use this placeholder
// Or import your actual BloomState file
import '../../state/bloom_state.dart'; // Keep your existing import

class PregnancyOnboardingScreen extends StatefulWidget {
  const PregnancyOnboardingScreen({Key? key}) : super(key: key);

  @override
  State<PregnancyOnboardingScreen> createState() =>
      _PregnancyOnboardingScreenState();
}

class _PregnancyOnboardingScreenState extends State<PregnancyOnboardingScreen>
    with SingleTickerProviderStateMixin {
  BloomState get state => context.read<BloomState>();

  int _currentStep = 0;
  late AnimationController _stepController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  DateTime? _lmpDate;
  DateTime? _confirmationDate;
  DateTime? _estimatedDueDate;
  String _confirmationMethod = 'Home pregnancy test';
  String? _validationError;
  bool _isTransitioning = false;

  final List<String> _methods = [
    'Home pregnancy test',
    'Blood test',
    'Ultrasound',
    'Doctor confirmed',
    'Prefer not to say',
  ];

  // Icons for methods
  final Map<String, IconData> _methodIcons = {
    'Home pregnancy test': Icons.science_outlined,
    'Blood test': Icons.bloodtype_outlined,
    'Ultrasound': Icons.medical_services_outlined,
    'Doctor confirmed': Icons.local_hospital_outlined,
    'Prefer not to say': Icons.lock_outline,
  };

  @override
  void initState() {
    super.initState();
    _stepController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _stepController, curve: Curves.easeInOut),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0.3, 0), end: Offset.zero).animate(
          CurvedAnimation(parent: _stepController, curve: Curves.easeOutCubic),
        );

    final state = context.read<BloomState>();
    if (state.cycles.isNotEmpty) {
      final sorted = [...state.cycles]
        ..sort((a, b) => b.startDate.compareTo(a.startDate));
      _lmpDate = DateTime.tryParse(sorted.first.startDate);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _stepController.forward();
    });
  }

  @override
  void dispose() {
    _stepController.dispose();
    super.dispose();
  }

  /// Computes the onboarding preview EDD via the authoritative SSOT
  /// [GestationalAgeCalculator] without duplicating the 280-day formula in UI.
  DateTime _computeSsotEstimatedDueDate(DateTime lmp) {
    final lmpCal = CalendarDate.fromDateTime(lmp);
    final res = const GestationalAgeCalculator().resolve(
      PregnancyInput(isPregnant: true, lmpDate: lmpCal),
      asOf: lmpCal,
    );
    final edd = res.value?.estimatedDueDate?.value ?? lmpCal.addDays(280);
    return DateTime(edd.year, edd.month, edd.day);
  }

  void _nextStep() async {
    if (_isTransitioning) return;

    setState(() {
      _validationError = null;
      _isTransitioning = true;
    });

    // Validate current step
    if (_currentStep == 1) {
      if (_lmpDate == null) {
        setState(() {
          _validationError = 'Please provide your Last Menstrual Period date.';
          _isTransitioning = false;
        });
        return;
      }
      if (_lmpDate!.isAfter(DateTime.now())) {
        setState(() {
          _validationError = 'LMP cannot be in the future.';
          _isTransitioning = false;
        });
        return;
      }
    }

    if (_currentStep == 2) {
      if (_confirmationDate == null) {
        setState(() {
          _validationError = 'Please provide the confirmation date.';
          _isTransitioning = false;
        });
        return;
      }
      if (_confirmationDate!.isBefore(_lmpDate!)) {
        setState(() {
          _validationError = 'Confirmation date must be after LMP.';
          _isTransitioning = false;
        });
        return;
      }
      if (_confirmationDate!.isAfter(DateTime.now())) {
        setState(() {
          _validationError = 'Confirmation date cannot be in the future.';
          _isTransitioning = false;
        });
        return;
      }
    }

    if (_currentStep == 3) {
      // Calculate preview EDD through the authoritative SSOT GestationalAgeCalculator.
      _estimatedDueDate = _computeSsotEstimatedDueDate(_lmpDate!);
    }

    // Animate transition
    await _stepController.reverse();
    if (!mounted) return;

    if (_currentStep < 4) {
      setState(() {
        _currentStep++;
        _isTransitioning = false;
      });
      _stepController.forward();
    } else {
      _submit();
    }
  }

  void _submit() async {
    // FIXED: Handle BloomState properly
    final state = context.read<BloomState>();
    await state.startPregnancy(
      startDate: _lmpDate!,
      confirmationDate: _confirmationDate!,
      estimatedDueDate: _estimatedDueDate,
      confirmationMethod: _confirmationMethod,
    );

    if (!mounted) return;

    setState(() {
      _currentStep = 5;
      _isTransitioning = false;
    });
    _stepController.forward();
  }

  // --- AESTHETIC DIALOG CALENDAR ---
  Future<void> _pickDate(
    BuildContext context,
    DateTime? initial,
    ValueChanged<DateTime> onPicked, {
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate:
          firstDate ?? DateTime.now().subtract(const Duration(days: 365)),
      lastDate: lastDate ?? DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFE4647A),
            ), // Updated to your button color
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFF5F7), Color(0xFFF7F0FF)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: child!,
          ),
        );
      },
    );
    if (picked != null) {
      setState(() {
        onPicked(picked);
      });
    }
  }

  Widget _buildBackground() {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topLeft,
              radius: 0.8,
              colors: [Color(0xFFFFEAF4), Color(0xFFFFFFFF), Color(0xFFF3ECFF)],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
        ),
        Positioned(
          top: -80,
          right: -60,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              gradient: const RadialGradient(
                colors: [Color(0xFFFFB1CD), Colors.transparent],
                stops: [0.0, 0.7],
              ),
              borderRadius: BorderRadius.circular(150),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(color: Colors.transparent),
            ),
          ),
        ),
        Positioned(
          bottom: -60,
          left: -80,
          child: Container(
            width: 350,
            height: 350,
            decoration: BoxDecoration(
              gradient: const RadialGradient(
                colors: [Color(0xFFD4BFFF), Colors.transparent],
                stops: [0.0, 0.6],
              ),
              borderRadius: BorderRadius.circular(175),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
              child: Container(color: Colors.transparent),
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).size.height * 0.3,
          left: MediaQuery.of(context).size.width * 0.2,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              gradient: const RadialGradient(
                colors: [Colors.white, Colors.transparent],
                stops: [0.0, 0.5],
              ),
              borderRadius: BorderRadius.circular(100),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: Container(color: Colors.transparent),
            ),
          ),
        ),
        ...List.generate(6, (index) {
          return Positioned(
            top: 50 + (index * 70) % 400,
            left: 20 + (index * 120) % 300,
            child: _buildParticle(index),
          );
        }),
      ],
    );
  }

  Widget _buildParticle(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(seconds: 3 + index),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset((value * 20).toDouble(), (value * 15).toDouble()),
          child: Opacity(opacity: 0.3 + (value * 0.3), child: child),
        );
      },
      child: Icon(
        [Icons.star, Icons.circle, Icons.favorite, Icons.spa][index % 4],
        size: 8 + (index % 3) * 4,
        color: [
          const Color(0xFFFFB1CD),
          const Color(0xFFD4BFFF),
          const Color(0xFFFF8DA9),
          const Color(0xFFB39DDB),
        ][index % 4],
      ),
    );
  }

  // --- TOP NUMBERS (UPDATED TO MATCH BUTTON COLOR) ---
  Widget _buildProgressIndicator() {
    const color = Color(0xFFE4647A); // YOUR EXACT BUTTON COLOR

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(5, (index) {
            final isActive = index <= _currentStep;
            final isCompleted = index < _currentStep;

            return Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive ? color : Colors.white,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      isCompleted ? '✓' : '${index + 1}',
                      style: TextStyle(
                        color: isActive ? Colors.white : color,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                if (index < 4)
                  Container(
                    width: 16,
                    height: 2,
                    color: isCompleted ? color : Colors.grey.withOpacity(0.3),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Column(
              children: [
                // Custom App Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Color(0xFF2D1B14)),
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      if (_currentStep < 5)
                        Text(
                          '${((_currentStep + 1) / 5 * 100).round()}%',
                          style: GoogleFonts.roboto(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF8A55C8),
                          ),
                        ),
                    ],
                  ),
                ),
                // Progress Indicator
                if (_currentStep < 5) _buildProgressIndicator(),
                // Content
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: FadeTransition(
                      key: ValueKey(_currentStep),
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.all(24),
                          child: _buildCurrentStep(),
                        ),
                      ),
                    ),
                  ),
                ),
                // Floating Bottom Button
                if (_currentStep < 5)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: FadeInUp(
                      duration: const Duration(milliseconds: 400),
                      child: _buildFloatingButton(),
                    ),
                  ),
                if (_currentStep == 5)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: _buildSuccessButton(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- FLOATING BUTTON (UPDATED EXACTLY AS YOUR IMAGE) ---
  Widget _buildFloatingButton() {
    const Color btnColor = Color(0xFFE4647A); // EXACT PINK FROM YOUR IMAGE

    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        color: btnColor,
        borderRadius: BorderRadius.circular(50),
        boxShadow: [
          BoxShadow(
            color: btnColor.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _nextStep,
          borderRadius: BorderRadius.circular(50),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.shopping_bag_outlined, // Bag icon like the image
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                _currentStep == 4
                    ? 'Begin Journey'
                    : 'Add to bag', // Using text from image
                style: GoogleFonts.roboto(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildWelcomeStep();
      case 1:
        return _buildLMPStep();
      case 2:
        return _buildConfirmationDateStep();
      case 3:
        return _buildEDDStep();
      case 4:
        return _buildMethodStep();
      case 5:
        return _buildSuccessStep();
      default:
        return const SizedBox.shrink();
    }
  }

  // ===== STEP 0: WELCOME (ILLUSTRATION ADDED) =====
  Widget _buildWelcomeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          'Your Pregnancy',
          style: GoogleFonts.roboto(
            fontSize: 28, // SMALLER
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1E1B2E),
            height: 1.1,
          ),
        ),
        Text(
          'Journey Begins Here',
          style: GoogleFonts.roboto(
            fontSize: 28, // SMALLER
            fontWeight: FontWeight.bold,
            // GRADIENT COLORS
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [Color(0xFFE4647A), Color(0xFFB36DFF)],
              ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
            height: 1.1,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "We'll use a few details to accurately calculate your pregnancy timeline and personalize your experience.",
          style: GoogleFonts.roboto(
            fontSize: 16,
            color: const Color(0xFF4A4A4A),
            height: 1.6,
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: Container(
            height: 180,
            width: 180,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE4647A).withOpacity(0.1),
                  blurRadius: 40,
                ),
              ],
            ),
            // REPLACING ICON WITH ILLUSTRATION
            child: ClipOval(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Image.asset(
                  'assets/illustrations/pregnancy_welcome.png',
                  fit: BoxFit.contain,
                  // If you don't have the asset yet, use placeholder:
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.pregnant_woman,
                    size: 70,
                    color: Color(0xFFE4647A),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildInfoCard(
          icon: Icons.lightbulb_outline,
          title: 'Why we ask this',
          content:
              'Your last period helps us estimate your baby\'s growth and due date with greater accuracy.',
        ),
      ],
    );
  }

  // ===== STEP 1: LMP =====
  Widget _buildLMPStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          'First day of',
          style: GoogleFonts.roboto(
            fontSize: 28, // SMALLER
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1E1B2E),
            height: 1.1,
          ),
        ),
        Text(
          'your last period?',
          style: GoogleFonts.roboto(
            fontSize: 28, // SMALLER
            fontWeight: FontWeight.bold,
            // GRADIENT COLORS
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [Color(0xFFE4647A), Color(0xFFB36DFF)],
              ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
            height: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "This is the most accurate way to calculate your current week.",
          style: GoogleFonts.roboto(
            fontSize: 16,
            color: const Color(0xFF4A4A4A),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 32),
        _buildAestheticDatePicker(
          label: 'First day of last period',
          date: _lmpDate,
          hint: 'Select date',
          icon: Icons.calendar_month,
          onTap: () => _pickDate(context, _lmpDate, (d) {
            setState(() => _lmpDate = d);
          }),
        ),
        const SizedBox(height: 16),
        _buildInfoCard(
          icon: Icons.info_outline,
          title: 'Don\'t remember exactly?',
          content: 'An approximate date is fine. We\'ll refine as we go.',
        ),
        if (_validationError != null) ...[
          const SizedBox(height: 16),
          _buildErrorWidget(),
        ],
      ],
    );
  }

  // ===== STEP 2: CONFIRMATION DATE =====
  Widget _buildConfirmationDateStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          'When did you',
          style: GoogleFonts.roboto(
            fontSize: 28, // SMALLER
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1E1B2E),
            height: 1.1,
          ),
        ),
        Text(
          'find out?',
          style: GoogleFonts.roboto(
            fontSize: 28, // SMALLER
            fontWeight: FontWeight.bold,
            // GRADIENT COLORS
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [Color(0xFFB36DFF), Color(0xFFE4647A)],
              ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
            height: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "The day you received your positive test or doctor confirmation.",
          style: GoogleFonts.roboto(
            fontSize: 16,
            color: const Color(0xFF4A4A4A),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 32),
        _buildAestheticDatePicker(
          label: 'Confirmation date',
          date: _confirmationDate,
          hint: 'Select date',
          icon: Icons.calendar_month,
          onTap: () => _pickDate(
            context,
            _confirmationDate,
            (d) => setState(() => _confirmationDate = d),
            firstDate:
                _lmpDate ?? DateTime.now().subtract(const Duration(days: 30)),
          ),
        ),
        if (_validationError != null) ...[
          const SizedBox(height: 16),
          _buildErrorWidget(),
        ],
      ],
    );
  }

  // ===== STEP 3: EDD (REMOVED MANUAL INPUT) =====
  Widget _buildEDDStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          'Estimated',
          style: GoogleFonts.roboto(
            fontSize: 28, // SMALLER
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1E1B2E),
            height: 1.1,
          ),
        ),
        Text(
          'Due Date',
          style: GoogleFonts.roboto(
            fontSize: 28, // SMALLER
            fontWeight: FontWeight.bold,
            // GRADIENT COLORS
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [Color(0xFFE4647A), Color(0xFF8A55C8)],
              ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
            height: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "Based on your LMP date, we have successfully calculated your estimated due date for you.",
          style: GoogleFonts.roboto(
            fontSize: 16,
            color: const Color(0xFF4A4A4A),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 32),
        // Show AUTO-CALCULATED date
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE4647A).withOpacity(0.2)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.check_circle,
                color: Color(0xFFE4647A),
                size: 30,
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Automatically Calculated",
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _lmpDate != null
                        ? DateFormat(
                            'MMMM d, yyyy',
                          ).format(_computeSsotEstimatedDueDate(_lmpDate!))
                        : "Please go back and select LMP",
                    style: GoogleFonts.roboto(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFE4647A),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_validationError != null) ...[
          const SizedBox(height: 16),
          _buildErrorWidget(),
        ],
      ],
    );
  }

  // ===== STEP 4: METHOD =====
  Widget _buildMethodStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          'How was your',
          style: GoogleFonts.roboto(
            fontSize: 28, // SMALLER
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1E1B2E),
            height: 1.1,
          ),
        ),
        Text(
          'pregnancy confirmed?',
          style: GoogleFonts.roboto(
            fontSize: 28, // SMALLER
            fontWeight: FontWeight.bold,
            // GRADIENT COLORS
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [Color(0xFF8A55C8), Color(0xFFE4647A)],
              ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
            height: 1.1,
          ),
        ),
        const SizedBox(height: 24),
        ..._methods.map((method) {
          final isSelected = _confirmationMethod == method;
          final icon = _methodIcons[method] ?? Icons.help_outline;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildMethodCard(
              method: method,
              icon: icon,
              isSelected: isSelected,
              onTap: () {
                setState(() {
                  _confirmationMethod = method;
                });
              },
            ),
          );
        }).toList(),
        if (_validationError != null) ...[
          const SizedBox(height: 16),
          _buildErrorWidget(),
        ],
      ],
    );
  }

  // ===== STEP 5: SUCCESS (ILLUSTRATION ADDED) =====
  Widget _buildSuccessStep() {
    final bloom = context.watch<BloomState>();
    final ssotStatus = bloom.currentPregnancyStatus;
    final weeks = ssotStatus?.gestationalAge?.displayWeek ?? 1;
    final ssotEdd = ssotStatus?.estimatedDueDate?.value;
    final dueDate = ssotEdd != null
        ? DateTime(ssotEdd.year, ssotEdd.month, ssotEdd.day)
        : _estimatedDueDate;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 20),
        ElasticIn(
          duration: const Duration(milliseconds: 800),
          child: Container(
            height: 140,
            width: 140,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE4647A).withOpacity(0.15),
                  blurRadius: 30,
                ),
              ],
            ),
            // REPLACING ICON WITH ILLUSTRATION
            child: ClipOval(
              child: Padding(
                padding: const EdgeInsets.all(25.0),
                child: Image.asset(
                  'assets/illustrations/pregnancy_success.png',
                  fit: BoxFit.contain,
                  // If you don't have the asset yet, use placeholder:
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.favorite,
                    size: 70,
                    color: Color(0xFFE4647A),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          "You're all set! 🎉",
          style: GoogleFonts.roboto(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            // GRADIENT COLORS for the title
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [Color(0xFFE4647A), Color(0xFFB36DFF)],
              ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFFEAF4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Week $weeks',
                style: GoogleFonts.roboto(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFE4647A), // UPDATED COLOR
                ),
              ),
              const SizedBox(width: 16),
              Container(width: 1, height: 20, color: const Color(0xFFE8D5FF)),
              const SizedBox(width: 16),
              Text(
                'Due ${dueDate != null ? DateFormat('MMM d').format(dueDate) : 'TBD'}',
                style: GoogleFonts.roboto(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF8A55C8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===== CUSTOM WIDGETS =====

  // --- NEW AESTHETIC DATE PICKER CARD ---
  Widget _buildAestheticDatePicker({
    required String label,
    required DateTime? date,
    required String hint,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFEAF4), Color(0xFFF3ECFF)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: const Color(0xFFE4647A), size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: GoogleFonts.roboto(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFA89B94),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        date != null
                            ? DateFormat('MMMM d, yyyy').format(date!)
                            : hint,
                        style: GoogleFonts.roboto(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: date != null
                              ? const Color(0xFF2D1B14)
                              : const Color(0xFFA89B94),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4647A).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.calendar_today_outlined,
                    color: Color(0xFFE4647A),
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.55),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: child,
        ),
      ),
    );
  }

  Widget _buildMethodCard({
    required String method,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: isSelected
            ? Colors.white.withOpacity(0.7)
            : Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected
              ? const Color(0xFFE4647A)
              : Colors.white.withOpacity(0.2),
          width: isSelected ? 2 : 1,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: const Color(0xFFE4647A).withOpacity(0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFE4647A).withOpacity(0.1)
                        : Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: isSelected
                        ? const Color(0xFFE4647A)
                        : const Color(0xFFA89B94),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    method,
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: isSelected
                          ? const Color(0xFF2D1B14)
                          : const Color(0xFFA89B94),
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE4647A),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD4BFFF).withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF3ECFF),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF8A55C8), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2D1B14),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    color: const Color(0xFF6B5B54),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFCDD2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFD32F2F), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _validationError!,
              style: GoogleFonts.roboto(
                color: const Color(0xFFD32F2F),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessButton() {
    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFFE4647A),
              Color(0xFFB36DFF),
            ], // UPDATED STARTING COLOR
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE4647A).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Text(
            'Continue to Dashboard →',
            style: GoogleFonts.roboto(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
