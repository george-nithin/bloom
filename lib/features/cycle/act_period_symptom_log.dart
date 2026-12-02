import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/daily_log.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../state/partner_state.dart';
import '../../theme/bloom_theme.dart';
import 'package:provider/provider.dart';

// ─── Data ──────────────────────────────────────────────────────────────────

class _FlowLevel {
  final String id;
  final String label;
  final String emoji;
  final Color color;
  const _FlowLevel(this.id, this.label, this.emoji, this.color);
}

class _SymptomItem {
  final String label;
  final IconData icon;
  const _SymptomItem(this.label, this.icon);
}

class _MoodItem {
  final String label;
  final String emoji;
  const _MoodItem(this.label, this.emoji);
}

// ─── Screen ────────────────────────────────────────────────────────────────

class PeriodSymptomLogScreen extends StatefulWidget {
  final DateTime date;

  const PeriodSymptomLogScreen({
    Key? key,
    required this.date}) : super(key: key);

  @override
  State<PeriodSymptomLogScreen> createState() =>
      _PeriodSymptomLogScreenState();
}

class _PeriodSymptomLogScreenState extends State<PeriodSymptomLogScreen>
    with TickerProviderStateMixin {
  late DailyLog _log;
  String? _selectedFlow;
  double _painLevel = 0;
  final Set<String> _selectedSymptoms = {};
  String? _selectedMood;
  final _notesController = TextEditingController();
  bool _saving = false;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  // ── Data constants ──────────────────────────────────────────────────────

  static const _flows = [
    _FlowLevel('spotting', 'Spotting', '💧', Color(0xFFFFADD2)),
    _FlowLevel('light', 'Light', '🩸', Color(0xFFFF85A1)),
    _FlowLevel('medium', 'Medium', '🩸', Color(0xFFFC5C82)),
    _FlowLevel('heavy', 'Heavy', '🩸', Color(0xFFCC1F52)),
  ];

  static const _symptoms = [
    _SymptomItem('Cramps', Icons.crop_rotate),
    _SymptomItem('Headache', Icons.psychology),
    _SymptomItem('Bloating', Icons.bubble_chart),
    _SymptomItem('Backache', Icons.accessibility_new),
    _SymptomItem('Fatigue', Icons.battery_2_bar),
    _SymptomItem('Nausea', Icons.sick),
    _SymptomItem('Tender Breasts', Icons.favorite_border),
    _SymptomItem('Mood Swings', Icons.swap_vert),
    _SymptomItem('Insomnia', Icons.nightlight),
    _SymptomItem('Dizziness', Icons.rotate_right),
    _SymptomItem('Acne', Icons.face_retouching_natural),
    _SymptomItem('Chills', Icons.ac_unit),
  ];

  static const _moods = [
    _MoodItem('Calm', '😌'),
    _MoodItem('Happy', '😊'),
    _MoodItem('Energetic', '⚡'),
    _MoodItem('Sad', '😢'),
    _MoodItem('Anxious', '😰'),
    _MoodItem('Irritated', '😤'),
    _MoodItem('Tired', '😴'),
    _MoodItem('Frisky', '🥰'),
  ];

  // ── Init ─────────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    final dateStr = widget.date.toIso8601String().split('T')[0];
    _log = context.read<BloomState>().getDailyLog(dateStr);
    _selectedFlow = _log.flow;
    _painLevel = (_log.painLevel ?? 0).toDouble();
    _selectedSymptoms.addAll(_log.symptoms);
    _selectedMood = _log.mood;
    _notesController.text =
        _log.notes.isNotEmpty ? _log.notes.first.text : '';

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnim =
        Tween<double>(begin: 0.95, end: 1.05).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  int? get _periodDayNumber {
    final dateStr = widget.date.toIso8601String().split('T')[0];
    for (final cycle in context.read<BloomState>().cycles) {
      final start = DateTime.parse(cycle.startDate);
      final end =
          cycle.endDate != null ? DateTime.parse(cycle.endDate!) : null;
      if (!widget.date.isBefore(start) &&
          (end == null || !widget.date.isAfter(end))) {
        return widget.date.difference(start).inDays + 1;
      }
    }
    return null;
  }

  Color get _painColor {
    if (_painLevel <= 2) return const Color(0xFF1DD1A1);
    if (_painLevel <= 5) return const Color(0xFFFECA57);
    if (_painLevel <= 7) return const Color(0xFFFF9F43);
    return const Color(0xFFFF6B6B);
  }

  String get _painEmoji {
    if (_painLevel == 0) return '😊';
    if (_painLevel <= 2) return '🙂';
    if (_painLevel <= 4) return '😐';
    if (_painLevel <= 6) return '😣';
    if (_painLevel <= 8) return '😖';
    return '🤯';
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final dateStr = widget.date.toIso8601String().split('T')[0];
    final notes = _notesController.text.trim().isNotEmpty
        ? [NoteEntry(text: _notesController.text.trim(), timestamp: DateTime.now().toIso8601String())]
        : _log.notes;

    final updated = _log.copyWith(
      flow: _selectedFlow,
      painLevel: _painLevel.round(),
      symptoms: _selectedSymptoms.toList(),
      mood: _selectedMood,
      notes: notes,
      updatedAt: DateTime.now().toIso8601String(),
    );
    await context.read<CycleState>().addOrUpdateDailyLog(
      updated,
      context.read<BloomState>().currentUser?.id,
    );
    try {
      context.read<PartnerState>().broadcastHealthDataUpdated();
    } catch (_) {}
    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${DateFormat("MMM d").format(widget.date)} logged! 🩸',
            style: GoogleFonts.roboto(color: Colors.white),
          ),
          backgroundColor: const Color(0xFFFC5C82),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.pop(context);
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
    final dayNum = _periodDayNumber;
    final isFuture = widget.date.isAfter(DateTime.now());

    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      body: Stack(
        children: [
          // Ambient gradient background
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(-0.3, -0.6),
                  radius: 1.2,
                  colors: [Color(0xFFFFD6E8), Color(0xFFFFF0F5), Color(0xFFFFF8F0)],
                ),
              ),
            ),
          ),

          // Floating orbs
          Positioned(
            top: -40,
            right: -40,
            child: AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, __) => Transform.scale(
                scale: _pulseAnim.value,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      const Color(0xFFFC5C82).withOpacity(0.25),
                      Colors.transparent,
                    ]),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  const Color(0xFFFFA751).withOpacity(0.15),
                  Colors.transparent,
                ]),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                _buildHeader(dayNum),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        if (isFuture)
                          _buildFutureWarning()
                        else ...[
                          _buildFlowSection(),
                          const SizedBox(height: 24),
                          _buildPainSection(),
                          const SizedBox(height: 24),
                          _buildSymptomsSection(),
                          const SizedBox(height: 24),
                          _buildMoodSection(),
                          const SizedBox(height: 24),
                          _buildNotesSection(),
                          const SizedBox(height: 32),
                          _buildSaveButton(),
                          const SizedBox(height: 32),
                        ],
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

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader(int? dayNum) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Color(0xFF2D1B14)),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, MMMM d').format(widget.date),
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2D1B14),
                  ),
                ),
                if (dayNum != null)
                  Text(
                    'Period Day $dayNum',
                    style: GoogleFonts.roboto(
                      fontSize: 13,
                      color: const Color(0xFFFC5C82),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFC5C82), Color(0xFFFFA751)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('🩸', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  // ── Future Warning ────────────────────────────────────────────────────────

  Widget _buildFutureWarning() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(
          children: [
            const Text('🚫', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text(
              'Cannot log future dates',
              style: GoogleFonts.roboto(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D1B14),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You can only log symptoms for today\nor past dates.',
              textAlign: TextAlign.center,
              style: GoogleFonts.roboto(
                fontSize: 14,
                color: const Color(0xFFA89B94),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section Title ─────────────────────────────────────────────────────────

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFFFC5C82)),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.roboto(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D1B14),
          ),
        ),
      ],
    );
  }

  // ── Flow Section ──────────────────────────────────────────────────────────

  Widget _buildFlowSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Flow Intensity', Icons.water_drop),
        const SizedBox(height: 12),
        Row(
          children: _flows.map((f) {
            final selected = _selectedFlow == f.id;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedFlow = selected ? null : f.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: selected ? f.color : Colors.white.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected ? f.color : const Color(0xFFFFD6E8),
                      width: selected ? 2 : 1,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: f.color.withOpacity(0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            )
                          ]
                        : [],
                  ),
                  child: Column(
                    children: [
                      Text(f.emoji, style: const TextStyle(fontSize: 18)),
                      const SizedBox(height: 4),
                      Text(
                        f.label,
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : const Color(0xFF6B5E59),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── Pain Section ──────────────────────────────────────────────────────────

  Widget _buildPainSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Pain Level', Icons.sentiment_very_dissatisfied),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.55),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.6)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _painEmoji,
                        style: const TextStyle(fontSize: 40),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_painLevel.round()}',
                            style: GoogleFonts.roboto(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: _painColor,
                            ),
                          ),
                          Text(
                            'out of 10',
                            style: GoogleFonts.roboto(
                              fontSize: 12,
                              color: const Color(0xFFA89B94),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 8,
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 12),
                      overlayShape:
                          const RoundSliderOverlayShape(overlayRadius: 20),
                      activeTrackColor: _painColor,
                      inactiveTrackColor: _painColor.withOpacity(0.2),
                      thumbColor: _painColor,
                      overlayColor: _painColor.withOpacity(0.15),
                    ),
                    child: Slider(
                      value: _painLevel,
                      min: 0,
                      max: 10,
                      divisions: 10,
                      onChanged: (v) => setState(() => _painLevel = v),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('No pain',
                          style: GoogleFonts.roboto(
                              fontSize: 11, color: const Color(0xFFA89B94))),
                      Text('Extreme',
                          style: GoogleFonts.roboto(
                              fontSize: 11, color: const Color(0xFFA89B94))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Symptoms Section ──────────────────────────────────────────────────────

  Widget _buildSymptomsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Symptoms', Icons.medical_services_outlined),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _symptoms.map((s) {
            final selected = _selectedSymptoms.contains(s.label);
            return GestureDetector(
              onTap: () => setState(() {
                if (selected) {
                  _selectedSymptoms.remove(s.label);
                } else {
                  _selectedSymptoms.add(s.label);
                }
              }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(
                          colors: [Color(0xFFFC5C82), Color(0xFFFF8FAB)],
                        )
                      : null,
                  color: selected ? null : Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: selected
                        ? const Color(0xFFFC5C82)
                        : const Color(0xFFFFD6E8),
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: const Color(0xFFFC5C82).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      s.icon,
                      size: 14,
                      color: selected ? Colors.white : const Color(0xFFFC5C82),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      s.label,
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color:
                            selected ? Colors.white : const Color(0xFF6B5E59),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── Mood Section ──────────────────────────────────────────────────────────

  Widget _buildMoodSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('How are you feeling?', Icons.emoji_emotions_outlined),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _moods.map((m) {
            final selected = _selectedMood == m.label;
            return GestureDetector(
              onTap: () =>
                  setState(() => _selectedMood = selected ? null : m.label),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFFFFA751).withOpacity(0.15)
                      : Colors.white.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: selected
                        ? const Color(0xFFFFA751)
                        : const Color(0xFFFFD6E8),
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Text(
                  '${m.emoji} ${m.label}',
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    fontWeight:
                        selected ? FontWeight.bold : FontWeight.normal,
                    color: selected
                        ? const Color(0xFFB06020)
                        : const Color(0xFF6B5E59),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── Notes Section ─────────────────────────────────────────────────────────

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Notes', Icons.edit_note_rounded),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.55),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.6)),
              ),
              child: TextField(
                controller: _notesController,
                maxLines: 3,
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  color: const Color(0xFF2D1B14),
                ),
                decoration: InputDecoration(
                  hintText: 'Add any notes about how you\'re feeling...',
                  hintStyle: GoogleFonts.roboto(
                    fontSize: 14,
                    color: const Color(0xFFA89B94),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Save Button ───────────────────────────────────────────────────────────

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: GestureDetector(
        onTap: _saving ? null : _save,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFC5C82), Color(0xFFFFA751)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFC5C82).withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: _saving
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_outline,
                        color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Save Log',
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
