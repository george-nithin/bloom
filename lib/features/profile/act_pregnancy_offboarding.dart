import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../models/pregnancy_outcome.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PregnancyOffboardingScreen extends StatefulWidget {

  const PregnancyOffboardingScreen({Key? key})
    : super(key: key);

  @override
  State<PregnancyOffboardingScreen> createState() =>
      _PregnancyOffboardingScreenState();
}

class _PregnancyOffboardingScreenState
    extends State<PregnancyOffboardingScreen> {
  int _currentStep = 0;

  String? _selectedReason;

  // Toggle state
  bool _otherReasonToggle = false;

  String? _validationError;

  // Categories
  final List<String> _birthReasons = [
    'Baby was born',
    'Baby was born early (Preterm)',
  ];
  final List<String> _medicalReasons = [
    'Pregnancy was medically terminated',
    'Doctor advised ending the pregnancy',
  ];
  final List<String> _lossReasons = [
    'Miscarriage',
    'Missed miscarriage',
    'Ectopic pregnancy',
    'Molar pregnancy',
  ];
  final List<String> _errorReasons = [
    'I entered pregnancy by mistake',
    'Wrong pregnancy dates',
  ];

  @override
  void initState() {
    super.initState();
  }

  bool _isEarlyExit() {
    final bloom = context.read<BloomState>();
    final edd = bloom.effectiveEstimatedDueDate;
    if (edd == null) return false;
    return bloom.currentReproductiveDate.isBefore(edd.subtractDays(21));
  }

  void _nextStep() {
    setState(() => _validationError = null);

    if (_currentStep == 1) {
      if (_selectedReason == null) {
        setState(() => _validationError = 'Please select a reason.');
        return;
      }
    }

    if (_currentStep < 3) {
      setState(() => _currentStep++);
    } else {
      _submit();
    }
  }

  void _submit() async {
    String actualOutcome = 'Unknown';
    if (_lossReasons.contains(_selectedReason))
      actualOutcome = 'Loss';
    else if (_medicalReasons.contains(_selectedReason))
      actualOutcome = 'Medical Decision';
    else if (_birthReasons.contains(_selectedReason))
      actualOutcome = 'Birth';
    else if (_errorReasons.contains(_selectedReason))
      actualOutcome = 'Error';

    if (actualOutcome == 'Error') {
      // Just clear the pregnancy state without logging an outcome
      await context.read<BloomState>().updatePregnancyState(false, null);
      if (!mounted) return;
      Navigator.of(context).pop();
      return;
    }

    final bloomState = context.read<BloomState>();
    final startDate = bloomState.pregnancyStartDate ?? DateTime.now();
    final endDate = DateTime.now();
    final gestationalWeeks = BloomState.calculateGestationalAgeWeeks(
      startDate: startDate,
      endDate: endDate,
      confirmedDueDate:
          bloomState.isDueDateConfirmed ? bloomState.estimatedDueDate : null,
    );

    final outcome = PregnancyOutcome(
      startDate: startDate,
      endDate: endDate,
      gestationalAgeAtEnd: gestationalWeeks,
      expectedDueDate: bloomState.estimatedDueDate,
      actualOutcome: actualOutcome,
      userSelectedReason: _selectedReason ?? 'Other',
      additionalNotes: '',
      recoveryJourneyStarted:
          actualOutcome == 'Loss' || actualOutcome == 'Medical Decision',
      postpartumJourneyStarted: actualOutcome == 'Birth',
    );

    await bloomState.endPregnancy(outcome);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    const Color btnColor = Color(0xFFE4647A); // EXACT PINK COLOR

    return Scaffold(
      backgroundColor: const Color(0xFFFBF5FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF2D1B14)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: LinearProgressIndicator(
                value: (_currentStep + 1) / 4.0,
                backgroundColor: const Color(0xFFE8D5FF),
                valueColor: const AlwaysStoppedAnimation<Color>(btnColor),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _buildCurrentStep(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: ElevatedButton(
                onPressed: _nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: btnColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                  elevation: 0,
                  shadowColor: btnColor.withOpacity(0.3),
                ),
                child: Text(
                  _currentStep == 3 ? 'Save & Complete' : 'Continue',
                  style: GoogleFonts.roboto(
                    fontSize: 16,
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

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildConfirmation();
      case 1:
        return _buildReasons();
      case 2:
        return _buildAIRecoveryEngine();
      case 3:
        return _buildSaveStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildError() {
    if (_validationError == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0F0),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFFCDD2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFD32F2F), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _validationError!,
                style: GoogleFonts.roboto(
                  color: const Color(0xFFD32F2F),
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===== STEP 0 =====
  Widget _buildConfirmation() {
    final isEarly = _isEarlyExit();
    const Color textColor = Color(0xFF1E1B2E);
    const Color pinkColor = Color(0xFFE4647A);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "You're about to end",
          style: GoogleFonts.roboto(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: textColor,
            height: 1.2,
          ),
        ),
        Text(
          "Pregnancy Mode.",
          style: GoogleFonts.roboto(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [pinkColor, Color(0xFFB36DFF)],
              ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
            height: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "This will update your health journey and may change your predictions, insights, and recommendations.",
          style: GoogleFonts.roboto(
            fontSize: 16,
            color: const Color(0xFF4A4A4A),
            height: 1.5,
          ),
        ),
        if (isEarly) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF4E5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFCC80)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: Color(0xFFED6C02)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "You are exiting Pregnancy Mode before your expected due date. We'd like to ask a few questions to ensure your future health predictions remain accurate.",
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      color: const Color(0xFFB74D00),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // ===== STEP 1 =====
  Widget _buildReasons() {
    const Color textColor = Color(0xFF1E1B2E);
    const Color pinkColor = Color(0xFFE4647A);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Can you tell us",
          style: GoogleFonts.roboto(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: textColor,
            height: 1.2,
          ),
        ),
        Text(
          "what happened?",
          style: GoogleFonts.roboto(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [pinkColor, Color(0xFFB36DFF)],
              ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Your response helps us tailor your recovery journey and future insights.",
          style: GoogleFonts.roboto(
            fontSize: 14,
            color: const Color(0xFF4A4A4A),
          ),
        ),
        const SizedBox(height: 24),

        // 1. BIRTH BOX (Always Visible)
        _buildBirthGroup(),

        // 2. TOGGLE CONTROLLED BOXES (Only visible if toggle is ON)
        if (_otherReasonToggle) ...[
          const SizedBox(height: 12),
          _buildReasonGroup('Medical Decision', _medicalReasons),
          const SizedBox(height: 12),
          _buildReasonGroup('Pregnancy Loss', _lossReasons),
          const SizedBox(height: 12),
          _buildReasonGroup('Incorrect Information', _errorReasons),
        ],

        _buildError(),
      ],
    );
  }

  Widget _buildBirthGroup() {
    const Color pinkColor = Color(0xFFE4647A);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8D5FF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Birth',
            style: GoogleFonts.roboto(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF8A55C8),
            ),
          ),
          const SizedBox(height: 12),
          ..._birthReasons
              .map(
                (option) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _selectedReason = option;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: _selectedReason == option
                            ? const Color(0xFFF3EEFF)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedReason == option
                              ? pinkColor
                              : Colors.transparent,
                          width: _selectedReason == option ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _selectedReason == option
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: _selectedReason == option
                                ? pinkColor
                                : Colors.grey,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              option,
                              style: GoogleFonts.roboto(
                                fontSize: 15,
                                fontWeight: _selectedReason == option
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: const Color(0xFF2D1B14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),

          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),

          // THE TOGGLE WITH TEXT AT THE BOTTOM OF BIRTH BOX
          Row(
            children: [
              Transform.scale(
                scale: 0.9,
                child: Switch(
                  value: _otherReasonToggle,
                  onChanged: (val) {
                    setState(() {
                      _otherReasonToggle = val;
                      // If user toggles OFF, we must deselect any hidden options that are currently selected
                      if (!val) {
                        if (_medicalReasons.contains(_selectedReason) ||
                            _lossReasons.contains(_selectedReason) ||
                            _errorReasons.contains(_selectedReason)) {
                          _selectedReason = null;
                        }
                      }
                    });
                  },
                  activeColor: Colors.white,
                  activeTrackColor: pinkColor,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: const Color(0xFFE8D5FF),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "Another reason",
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2D1B14),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReasonGroup(String title, List<String> options) {
    const Color pinkColor = Color(0xFFE4647A);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8D5FF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.roboto(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF8A55C8),
            ),
          ),
          const SizedBox(height: 12),
          ...options
              .map(
                (option) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => setState(() => _selectedReason = option),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: _selectedReason == option
                            ? const Color(0xFFF3EEFF)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedReason == option
                              ? pinkColor
                              : Colors.transparent,
                          width: _selectedReason == option ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _selectedReason == option
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: _selectedReason == option
                                ? pinkColor
                                : Colors.grey,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              option,
                              style: GoogleFonts.roboto(
                                fontSize: 15,
                                fontWeight: _selectedReason == option
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: const Color(0xFF2D1B14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  // ===== STEP 2 =====
  Widget _buildAIRecoveryEngine() {
    const Color pinkColor = Color(0xFFE4647A);

    if (_errorReasons.contains(_selectedReason)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Correcting your record",
            style: GoogleFonts.roboto(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E1B2E),
              foreground: Paint()
                ..shader = const LinearGradient(
                  colors: [pinkColor, Color(0xFFB36DFF)],
                ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "We will remove the current pregnancy record from your health history and switch you back to Cycle Tracking. No recovery insights will be generated.",
            style: GoogleFonts.roboto(
              fontSize: 16,
              color: const Color(0xFF4A4A4A),
            ),
          ),
        ],
      );
    }

    String title = "Your Recovery Journey";
    String description =
        "Based on your response, our AI engine has personalized your upcoming experience.";
    List<String> bullets = [];

    if (_lossReasons.contains(_selectedReason) ||
        _medicalReasons.contains(_selectedReason)) {
      bullets = [
        "Gentle recovery guidance and physical expectations",
        "Emotional support resources and wellness tracking",
        "Personalized cycle restart prediction (usually 4-6 weeks)",
        "Warning signs requiring medical attention",
      ];
    } else if (_birthReasons.contains(_selectedReason)) {
      title = "Welcome to Postpartum";
      bullets = [
        "Postpartum physical recovery insights",
        "Hormonal rebalancing timelines",
        "Mental wellness screening check-ins",
        "Sleep and nutrition support",
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Center(child: Text('✨', style: TextStyle(fontSize: 48))),
        const SizedBox(height: 16),
        Center(
          child: Text(
            title,
            style: GoogleFonts.roboto(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              foreground: Paint()
                ..shader = const LinearGradient(
                  colors: [pinkColor, Color(0xFFB36DFF)],
                ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          description,
          style: GoogleFonts.roboto(
            fontSize: 16,
            color: const Color(0xFF4A4A4A),
            height: 1.4,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE8D5FF)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "What to expect:",
                style: GoogleFonts.roboto(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              ...bullets
                  .map(
                    (bullet) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check,
                            color: Color(0xFF8A55C8),
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              bullet,
                              style: GoogleFonts.roboto(
                                fontSize: 14,
                                color: const Color(0xFF2D1B14),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ],
          ),
        ),
      ],
    );
  }

  // ===== STEP 3 =====
  Widget _buildSaveStep() {
    const Color pinkColor = Color(0xFFE4647A);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 40),
        Container(
          height: 100,
          width: 100,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: pinkColor.withOpacity(0.15), blurRadius: 30),
            ],
          ),
          child: const Icon(Icons.check, size: 50, color: pinkColor),
        ),
        const SizedBox(height: 32),
        Text(
          "All Set!",
          style: GoogleFonts.roboto(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            foreground: Paint()
              ..shader = const LinearGradient(
                colors: [pinkColor, Color(0xFFB36DFF)],
              ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          "Your changes have been saved successfully.",
          style: GoogleFonts.roboto(
            fontSize: 16,
            color: const Color(0xFF4A4A4A),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
