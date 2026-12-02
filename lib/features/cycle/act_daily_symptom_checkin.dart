import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../state/partner_state.dart';
import '../../theme/bloom_theme.dart';

class _SymptomOption {
  final String label;
  final String? svgAsset;
  final IconData fallbackIcon;
  final Color accentColor;
  final Color tileBg;
  final bool isNone;

  const _SymptomOption({
    required this.label,
    this.svgAsset,
    required this.fallbackIcon,
    required this.accentColor,
    required this.tileBg,
    this.isNone = false,
  });
}

/// First-open-of-the-day quick symptom check-in screen ("How do you feel today?").
/// Records the user's selected symptoms directly into today's [DailyLog]
/// and syncs with Supabase & Partner Mode.
class DailySymptomCheckinScreen extends StatefulWidget {
  final DateTime? referenceDate;

  const DailySymptomCheckinScreen({
    super.key,
    this.referenceDate,
  });

  static const String prefKeyLastCheckinDate = 'last_daily_symptom_checkin_date';

  static String formatDateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  /// Returns `true` if the user has not yet seen/completed today's quick
  /// symptom check-in and has not already logged symptoms for today.
  static Future<bool> shouldShowToday(
    BloomState state, {
    DateTime? now,
  }) async {
    if (!state.hasCompletedOnboarding || state.isPartnerUser) return false;
    final todayKey = formatDateKey(now ?? DateTime.now());
    final existingLog = state.dailyLogs[todayKey];
    if (existingLog != null && existingLog.symptoms.isNotEmpty) {
      return false;
    }
    final prefs = await SharedPreferences.getInstance();
    final lastShown = prefs.getString(prefKeyLastCheckinDate);
    return lastShown != todayKey;
  }

  /// Marks today's check-in as handled so it will not prompt again until tomorrow.
  static Future<void> markShownToday({DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      prefKeyLastCheckinDate,
      formatDateKey(now ?? DateTime.now()),
    );
  }

  @override
  State<DailySymptomCheckinScreen> createState() =>
      _DailySymptomCheckinScreenState();
}

class _DailySymptomCheckinScreenState extends State<DailySymptomCheckinScreen> {
  static const List<_SymptomOption> _options = [
    _SymptomOption(
      label: 'Acne',
      svgAsset: 'assets/images/periods/acne.svg',
      fallbackIcon: Icons.face_retouching_natural_rounded,
      accentColor: Color(0xFFE85D8A),
      tileBg: Color(0xFFFFF1F5),
    ),
    _SymptomOption(
      label: 'Headache',
      fallbackIcon: Icons.bolt_rounded,
      accentColor: Color(0xFFE05A7A),
      tileBg: Color(0xFFFFEEF3),
    ),
    _SymptomOption(
      label: 'Backache',
      fallbackIcon: Icons.accessibility_new_rounded,
      accentColor: Color(0xFFE87A64),
      tileBg: Color(0xFFFFF2EE),
    ),
    _SymptomOption(
      label: 'Breast sensitivity',
      fallbackIcon: Icons.favorite_rounded,
      accentColor: BloomColors.primary,
      tileBg: Color(0xFFFFEDF5),
    ),
    _SymptomOption(
      label: 'Cramps',
      svgAsset: 'assets/images/periods/hotwaterbag.svg',
      fallbackIcon: Icons.local_fire_department_rounded,
      accentColor: Color(0xFFF0557A),
      tileBg: Color(0xFFFFEEF2),
    ),
    _SymptomOption(
      label: 'None of these',
      fallbackIcon: Icons.block_rounded,
      accentColor: Color(0xFF9C8E89),
      tileBg: Color(0xFFF4F1F2),
      isNone: true,
    ),
  ];

  final Set<String> _selected = {};
  bool _saving = false;

  void _toggleOption(_SymptomOption option) {
    HapticFeedback.selectionClick();
    setState(() {
      if (option.isNone) {
        if (_selected.contains(option.label)) {
          _selected.remove(option.label);
        } else {
          _selected
            ..clear()
            ..add(option.label);
        }
        return;
      }

      _selected.remove('None of these');
      if (_selected.contains(option.label)) {
        _selected.remove(option.label);
      } else {
        _selected.add(option.label);
      }
    });
  }

  Future<void> _handleSkip() async {
    HapticFeedback.lightImpact();
    await DailySymptomCheckinScreen.markShownToday(now: widget.referenceDate);
    if (!mounted) return;
    Navigator.of(context).pop(const <String>[]);
  }

  Future<void> _handleApply() async {
    if (_selected.isEmpty || _saving) return;
    setState(() => _saving = true);
    HapticFeedback.mediumImpact();

    final today = widget.referenceDate ?? DateTime.now();
    final todayKey = DailySymptomCheckinScreen.formatDateKey(today);
    final chosenSymptoms = _selected
        .where((s) => s != 'None of these')
        .toList();

    if (chosenSymptoms.isNotEmpty) {
      final bloomState = context.read<BloomState>();
      final cycleState = context.read<CycleState>();
      final existing = bloomState.getDailyLog(todayKey);
      final merged = <String>{...existing.symptoms, ...chosenSymptoms}.toList();
      final updatedLog = existing.copyWith(
        symptoms: merged,
        updatedAt: DateTime.now().toIso8601String(),
      );
      cycleState.addOrUpdateDailyLog(
        updatedLog,
        bloomState.currentUser?.id,
      );
      try {
        context.read<PartnerState>().broadcastHealthDataUpdated();
      } catch (_) {}
    }

    await DailySymptomCheckinScreen.markShownToday(now: today);

    if (!mounted) return;
    Navigator.of(context).pop(chosenSymptoms);
  }

  @override
  Widget build(BuildContext context) {
    final isPregnant = context.select<BloomState, bool>((s) => s.isPregnant);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: Back / Close + Skip
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: BloomColors.textDark,
                    ),
                    onPressed: _handleSkip,
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _handleSkip,
                    child: Text(
                      'Skip',
                      style: GoogleFonts.roboto(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF7B6B68),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    FadeInDown(
                      duration: const Duration(milliseconds: 320),
                      from: 10,
                      child: Column(
                        children: [
                          Text(
                            'How do you feel today?',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.roboto(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: BloomColors.textDark,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isPregnant
                                ? 'Tracking daily symptoms helps personalize your care'
                                : 'Your cycle can impact how you feel',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.roboto(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF7B6B68),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    Text(
                      'Select your symptoms',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.roboto(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: BloomColors.textDark,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 3x2 visual symptom grid matching reference
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _options.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.82,
                        ),
                        itemBuilder: (context, index) {
                          final option = _options[index];
                          final isSelected = _selected.contains(option.label);

                          return FadeInUp(
                            duration: const Duration(milliseconds: 300),
                            delay: Duration(milliseconds: index * 45),
                            from: 10,
                            child: _SymptomGridTile(
                              option: option,
                              isSelected: isSelected,
                              onTap: () => _toggleOption(option),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Sticky bottom Apply button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selected.isEmpty || _saving ? null : _handleApply,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    disabledBackgroundColor: const Color(0xFFF3C6DA),
                    foregroundColor: Colors.white,
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    _saving ? 'Saving...' : 'Apply',
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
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

class _SymptomGridTile extends StatelessWidget {
  final _SymptomOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _SymptomGridTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey('daily_symptom_tile_${option.label}'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 84,
                height: 84,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFFFEEF5)
                      : option.tileBg,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: isSelected
                        ? BloomColors.primary
                        : option.accentColor.withValues(alpha: 0.14),
                    width: isSelected ? 2.2 : 1.0,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: BloomColors.primary.withValues(alpha: 0.18),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ]
                      : null,
                ),
                child: option.svgAsset != null
                    ? SvgPicture.asset(
                        option.svgAsset!,
                        fit: BoxFit.contain,
                      )
                    : Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: option.isNone
                              ? null
                              : LinearGradient(
                                  colors: [
                                    option.accentColor,
                                    option.accentColor.withValues(alpha: 0.72),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                        ),
                        child: Icon(
                          option.fallbackIcon,
                          size: option.isNone ? 36 : 30,
                          color: option.isNone
                              ? const Color(0xFFB5A9A5)
                              : Colors.white,
                        ),
                      ),
              ),
              if (isSelected)
                Positioned(
                  top: -5,
                  right: -5,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: BloomColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            option.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.roboto(
              fontSize: 12.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? BloomColors.primary : BloomColors.textDark,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
