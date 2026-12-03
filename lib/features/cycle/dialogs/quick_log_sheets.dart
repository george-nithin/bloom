import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../state/bloom_state.dart';
import '../../../theme/bloom_theme.dart';

// ── Shared Data Definitions ─────────────────────────────────────────────────

class _QuickOption {
  final String value;
  final String label;
  final IconData icon;
  const _QuickOption(this.value, this.label, this.icon);
}

const List<_QuickOption> _ovulationTestOptions = [
  _QuickOption('didnt_take', "Didn't take tests", Icons.block_rounded),
  _QuickOption('positive', 'Test: positive', Icons.check_circle_outline_rounded),
  _QuickOption('negative', 'Test: negative', Icons.remove_circle_outline_rounded),
  _QuickOption('my_method', 'Ovulation: my method', Icons.science_outlined),
];

const List<_QuickOption> _pregnancyTestOptions = [
  _QuickOption('didnt_take', "Didn't take tests", Icons.block_rounded),
  _QuickOption('positive', 'Positive', Icons.add_circle_outline_rounded),
  _QuickOption('negative', 'Negative', Icons.remove_circle_outline_rounded),
  _QuickOption('faint_line', 'Faint line', Icons.blur_on_rounded),
];

const List<_QuickOption> _sexOptions = [
  _QuickOption("Didn't have sex", "Didn't have sex", Icons.heart_broken_outlined),
  _QuickOption('Protected sex', 'Protected sex', Icons.lock_rounded),
  _QuickOption('Unprotected sex', 'Unprotected sex', Icons.lock_open_rounded),
  _QuickOption('Oral sex', 'Oral sex', Icons.favorite_outline_rounded),
  _QuickOption('Anal sex', 'Anal sex', Icons.circle_outlined),
  _QuickOption('Masturbation', 'Masturbation', Icons.spa_rounded),
  _QuickOption('Sensual touch', 'Sensual touch', Icons.volunteer_activism_rounded),
  _QuickOption('Sex toys', 'Sex toys', Icons.auto_awesome_rounded),
  _QuickOption('Orgasm', 'Orgasm', Icons.flare_rounded),
  _QuickOption('High sex drive', 'High sex drive', Icons.favorite_rounded),
  _QuickOption('Neutral sex drive', 'Neutral sex drive', Icons.favorite_border_rounded),
  _QuickOption('Low sex drive', 'Low sex drive', Icons.heart_broken_rounded),
];

const Set<String> _partneredSexTags = {
  'Protected sex',
  'Unprotected sex',
  'Oral sex',
  'Anal sex',
};

const Map<String, String> _sexDriveToLibido = {
  'High sex drive': 'high',
  'Neutral sex drive': 'normal',
  'Low sex drive': 'low',
};

const List<_QuickOption> _symptomOptions = [
  _QuickOption('Everything is fine', 'Everything is fine', Icons.thumb_up_alt_outlined),
  _QuickOption('Cramps', 'Cramps', Icons.waves_rounded),
  _QuickOption('Tender breasts', 'Tender breasts', Icons.favorite_border_rounded),
  _QuickOption('Headache', 'Headache', Icons.psychology_outlined),
  _QuickOption('Acne', 'Acne', Icons.face_retouching_natural_rounded),
  _QuickOption('Backache', 'Backache', Icons.accessibility_new_rounded),
  _QuickOption('Fatigue', 'Fatigue', Icons.battery_2_bar_rounded),
  _QuickOption('Bloating', 'Bloating', Icons.bubble_chart_outlined),
  _QuickOption('Cravings', 'Cravings', Icons.cookie_outlined),
  _QuickOption('Insomnia', 'Insomnia', Icons.bedtime_outlined),
  _QuickOption('Abdominal pain', 'Abdominal pain', Icons.healing_rounded),
  _QuickOption('Nausea', 'Nausea', Icons.sick_outlined),
];

const List<_QuickOption> _moodOptions = [
  _QuickOption('Calm', 'Calm', Icons.sentiment_satisfied_rounded),
  _QuickOption('Happy', 'Happy', Icons.sentiment_very_satisfied_rounded),
  _QuickOption('Energetic', 'Energetic', Icons.bolt_rounded),
  _QuickOption('Mood swings', 'Mood swings', Icons.swap_vert_rounded),
  _QuickOption('Irritated', 'Irritated', Icons.sentiment_dissatisfied_rounded),
  _QuickOption('Sad', 'Sad', Icons.mood_bad_rounded),
  _QuickOption('Anxious', 'Anxious', Icons.psychology_alt_rounded),
  _QuickOption('Low energy', 'Low energy', Icons.battery_1_bar_rounded),
];

const List<_QuickOption> _dischargeOptions = [
  _QuickOption('dry', 'No discharge', Icons.block_rounded),
  _QuickOption('creamy', 'Creamy', Icons.water_drop_outlined),
  _QuickOption('sticky', 'Sticky', Icons.opacity_rounded),
  _QuickOption('watery', 'Watery', Icons.water_rounded),
  _QuickOption('egg_white', 'Egg white', Icons.blur_circular_rounded),
];

const List<_QuickOption> _activityOptions = [
  _QuickOption("Didn't exercise", "Didn't exercise", Icons.do_not_disturb_on_outlined),
  _QuickOption('Yoga', 'Yoga', Icons.self_improvement_rounded),
  _QuickOption('Walking', 'Walking', Icons.directions_walk_rounded),
  _QuickOption('Running', 'Running', Icons.directions_run_rounded),
  _QuickOption('Gym', 'Gym', Icons.fitness_center_rounded),
  _QuickOption('Cycling', 'Cycling', Icons.directions_bike_rounded),
  _QuickOption('Swimming', 'Swimming', Icons.pool_rounded),
];

const Color _sheetBg = Color(0xFFF6F2F4);
const Color _mutedText = Color(0xFF7D6B72);
const Color _tealAccent = Color(0xFF3DA6A6);
const Color _tealTint = Color(0xFFE7F5F5);
const Color _peachAccent = Color(0xFFE59A6E);
const Color _peachTint = Color(0xFFFFF1E8);
const Color _roseAccent = Color(0xFFE8527B);
const Color _roseTint = Color(0xFFFFEDF2);
const Color _purpleAccent = Color(0xFF9B6BC9);
const Color _purpleTint = Color(0xFFF4ECFB);
const Color _amberAccent = Color(0xFFE89B3C);
const Color _amberTint = Color(0xFFFFF4E4);
const Color _sageAccent = Color(0xFF56A86B);
const Color _sageTint = Color(0xFFEAF7EE);

String _dateKeyFor(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

int _cycleDayForDate(BloomState state, DateTime date) {
  final target = DateTime(date.year, date.month, date.day);
  if (state.cycles.isEmpty) return 1;
  DateTime? anchor;
  for (final c in state.cycles) {
    final parsed = DateTime.tryParse(c.startDate);
    if (parsed == null) continue;
    final norm = DateTime(parsed.year, parsed.month, parsed.day);
    if (!norm.isAfter(target)) {
      if (anchor == null || norm.isAfter(anchor)) {
        anchor = norm;
      }
    }
  }
  anchor ??= DateTime.tryParse(state.cycles.first.startDate);
  if (anchor == null) return 1;
  final len = state.cyLen > 0 ? state.cyLen : 28;
  final diff = target.difference(anchor).inDays;
  if (diff < 0) return 1;
  return (diff % len) + 1;
}

String _dayHeaderTitle(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final norm = DateTime(date.year, date.month, date.day);
  final diff = today.difference(norm).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  return DateFormat('d MMM').format(norm);
}

// ── Public Entry Points ─────────────────────────────────────────────────────

/// Opens the Flo-inspired Test bottom sheet (Ovulation test + Pregnancy test).
Future<void> showTestLogBottomSheet(
  BuildContext context, {
  DateTime? initialDate,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _TestLogBottomSheet(
      date: initialDate ?? DateTime.now(),
    ),
  );
}

/// Opens the Flo-inspired Sex and sex drive bottom sheet.
Future<void> showSexLogBottomSheet(
  BuildContext context, {
  DateTime? initialDate,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SexLogBottomSheet(
      date: initialDate ?? DateTime.now(),
    ),
  );
}

/// Opens the Flo-inspired full Symptoms & Categories bottom sheet.
Future<void> showSymptomsLogBottomSheet(
  BuildContext context, {
  DateTime? initialDate,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SymptomsLogBottomSheet(
      initialDate: initialDate ?? DateTime.now(),
    ),
  );
}

// ── 1. Test Bottom Sheet ────────────────────────────────────────────────────

class _TestLogBottomSheet extends StatefulWidget {
  final DateTime date;
  const _TestLogBottomSheet({required this.date});

  @override
  State<_TestLogBottomSheet> createState() => _TestLogBottomSheetState();
}

class _TestLogBottomSheetState extends State<_TestLogBottomSheet> {
  String? _ovulationTest;
  String? _pregnancyTest;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<BloomState>();
    final log = state.getDailyLog(_dateKeyFor(widget.date));
    _ovulationTest = log.lhTestResult;
    _pregnancyTest = log.pregnancyTestResult;
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final state = context.read<BloomState>();
    final existing = state.getDailyLog(_dateKeyFor(widget.date));
    final updated = existing.copyWith(
      lhTestResult: _ovulationTest,
      clearLhTestResult: _ovulationTest == null,
      pregnancyTestResult: _pregnancyTest,
      clearPregnancyTestResult: _pregnancyTest == null,
    );
    await state.saveDailyLog(updated);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Test results saved',
          style: GoogleFonts.roboto(fontWeight: FontWeight.w500),
        ),
        backgroundColor: BloomColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final cycleDay = _cycleDayForDate(state, widget.date);

    return _QuickSheetShell(
      key: const ValueKey('test_log_bottom_sheet'),
      title: _dayHeaderTitle(widget.date),
      subtitle: 'Cycle day $cycleDay',
      onClose: () => Navigator.of(context).pop(),
      onSave: _save,
      saving: _saving,
      child: Column(
        children: [
          _SectionCard(
            title: 'Ovulation test',
            subtitle: 'Log them to know when you ovulate',
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _ovulationTestOptions.map((opt) {
                final selected = _ovulationTest == opt.value;
                return _OptionPill(
                  label: opt.label,
                  icon: opt.icon,
                  accentColor: _tealAccent,
                  tintColor: _tealTint,
                  selected: selected,
                  onTap: () {
                    setState(() {
                      _ovulationTest = selected ? null : opt.value;
                    });
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          _SectionCard(
            title: 'Pregnancy test',
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _pregnancyTestOptions.map((opt) {
                final selected = _pregnancyTest == opt.value;
                return _OptionPill(
                  label: opt.label,
                  icon: opt.icon,
                  accentColor: _peachAccent,
                  tintColor: _peachTint,
                  selected: selected,
                  onTap: () {
                    setState(() {
                      _pregnancyTest = selected ? null : opt.value;
                    });
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// ── 2. Sex Bottom Sheet ─────────────────────────────────────────────────────

class _SexLogBottomSheet extends StatefulWidget {
  final DateTime date;
  const _SexLogBottomSheet({required this.date});

  @override
  State<_SexLogBottomSheet> createState() => _SexLogBottomSheetState();
}

class _SexLogBottomSheetState extends State<_SexLogBottomSheet> {
  late Set<String> _selectedTags;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<BloomState>();
    final log = state.getDailyLog(_dateKeyFor(widget.date));
    _selectedTags = Set<String>.from(log.sexActivities);
    // Hydrate from legacy libido field if sexActivities wasn't populated yet
    if (!_selectedTags.any(_sexDriveToLibido.containsKey) &&
        log.libido != null) {
      for (final entry in _sexDriveToLibido.entries) {
        if (entry.value == log.libido) {
          _selectedTags.add(entry.key);
        }
      }
    }
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
        return;
      }
      if (tag == "Didn't have sex") {
        _selectedTags.removeAll(_partneredSexTags);
      } else if (_partneredSexTags.contains(tag)) {
        _selectedTags.remove("Didn't have sex");
      }
      if (_sexDriveToLibido.containsKey(tag)) {
        _selectedTags.removeAll(_sexDriveToLibido.keys);
      }
      _selectedTags.add(tag);
    });
  }

  String? _derivedLibido() {
    for (final entry in _sexDriveToLibido.entries) {
      if (_selectedTags.contains(entry.key)) return entry.value;
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final state = context.read<BloomState>();
    final existing = state.getDailyLog(_dateKeyFor(widget.date));
    final libido = _derivedLibido();
    final updated = existing.copyWith(
      sexActivities: _selectedTags.toList(),
      libido: libido,
      clearLibido: libido == null,
    );
    await state.saveDailyLog(updated);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Intimacy log saved',
          style: GoogleFonts.roboto(fontWeight: FontWeight.w500),
        ),
        backgroundColor: BloomColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final cycleDay = _cycleDayForDate(state, widget.date);

    return _QuickSheetShell(
      key: const ValueKey('sex_log_bottom_sheet'),
      title: _dayHeaderTitle(widget.date),
      subtitle: 'Cycle day $cycleDay',
      onClose: () => Navigator.of(context).pop(),
      onSave: _save,
      saving: _saving,
      child: _SectionCard(
        title: 'Sex and sex drive',
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _sexOptions.map((opt) {
            final selected = _selectedTags.contains(opt.value);
            return _OptionPill(
              label: opt.label,
              icon: opt.icon,
              accentColor: _roseAccent,
              tintColor: _roseTint,
              selected: selected,
              onTap: () => _toggleTag(opt.value),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ── 3. Symptoms & Categories Bottom Sheet ───────────────────────────────────

class _SymptomsLogBottomSheet extends StatefulWidget {
  final DateTime initialDate;
  const _SymptomsLogBottomSheet({required this.initialDate});

  @override
  State<_SymptomsLogBottomSheet> createState() =>
      _SymptomsLogBottomSheetState();
}

class _SymptomsLogBottomSheetState extends State<_SymptomsLogBottomSheet> {
  late DateTime _selectedDate;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  bool _saving = false;

  late Set<String> _symptoms;
  late Set<String> _sexTags;
  String? _mood;
  String? _ovulationTest;
  String? _pregnancyTest;
  String? _discharge;
  String? _activity;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
    _loadForDate(_selectedDate);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadForDate(DateTime date) {
    final state = context.read<BloomState>();
    final log = state.getDailyLog(_dateKeyFor(date));
    _symptoms = Set<String>.from(log.symptoms);
    _sexTags = Set<String>.from(log.sexActivities);
    if (!_sexTags.any(_sexDriveToLibido.containsKey) && log.libido != null) {
      for (final entry in _sexDriveToLibido.entries) {
        if (entry.value == log.libido) _sexTags.add(entry.key);
      }
    }
    _mood = log.mood;
    _ovulationTest = log.lhTestResult;
    _pregnancyTest = log.pregnancyTestResult;
    _discharge = log.cervicalMucus;
    _activity = log.activity;
  }

  void _stepDate(int deltaDays) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final next = _selectedDate.add(Duration(days: deltaDays));
    if (next.isAfter(today)) return;
    setState(() {
      _selectedDate = next;
      _loadForDate(next);
    });
  }

  void _toggleSymptom(String label) {
    setState(() {
      if (_symptoms.contains(label)) {
        _symptoms.remove(label);
      } else {
        if (label == 'Everything is fine') {
          _symptoms
            ..clear()
            ..add(label);
        } else {
          _symptoms.remove('Everything is fine');
          _symptoms.add(label);
        }
      }
    });
  }

  void _toggleSexTag(String tag) {
    setState(() {
      if (_sexTags.contains(tag)) {
        _sexTags.remove(tag);
        return;
      }
      if (tag == "Didn't have sex") {
        _sexTags.removeAll(_partneredSexTags);
      } else if (_partneredSexTags.contains(tag)) {
        _sexTags.remove("Didn't have sex");
      }
      if (_sexDriveToLibido.containsKey(tag)) {
        _sexTags.removeAll(_sexDriveToLibido.keys);
      }
      _sexTags.add(tag);
    });
  }

  String? _derivedLibido() {
    for (final entry in _sexDriveToLibido.entries) {
      if (_sexTags.contains(entry.key)) return entry.value;
    }
    return null;
  }

  bool _matchesQuery(String label) {
    if (_query.isEmpty) return true;
    return label.toLowerCase().contains(_query);
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final state = context.read<BloomState>();
    final existing = state.getDailyLog(_dateKeyFor(_selectedDate));
    final libido = _derivedLibido();
    final updated = existing.copyWith(
      symptoms: _symptoms.toList(),
      mood: _mood,
      lhTestResult: _ovulationTest,
      clearLhTestResult: _ovulationTest == null,
      pregnancyTestResult: _pregnancyTest,
      clearPregnancyTestResult: _pregnancyTest == null,
      sexActivities: _sexTags.toList(),
      libido: libido,
      clearLibido: libido == null,
      cervicalMucus: _discharge,
      activity: _activity,
    );
    await state.saveDailyLog(updated);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Daily log saved',
          style: GoogleFonts.roboto(fontWeight: FontWeight.w500),
        ),
        backgroundColor: BloomColors.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final cycleDay = _cycleDayForDate(state, _selectedDate);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final canGoForward = _selectedDate.isBefore(today);

    final filteredOvulation =
        _ovulationTestOptions.where((o) => _matchesQuery(o.label)).toList();
    final filteredPregnancy =
        _pregnancyTestOptions.where((o) => _matchesQuery(o.label)).toList();
    final filteredSex =
        _sexOptions.where((o) => _matchesQuery(o.label)).toList();
    final filteredSymptoms =
        _symptomOptions.where((o) => _matchesQuery(o.label)).toList();
    final filteredMoods =
        _moodOptions.where((o) => _matchesQuery(o.label)).toList();
    final filteredDischarge =
        _dischargeOptions.where((o) => _matchesQuery(o.label)).toList();
    final filteredActivity =
        _activityOptions.where((o) => _matchesQuery(o.label)).toList();

    return Container(
      key: const ValueKey('symptoms_log_bottom_sheet'),
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: _sheetBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD6C8CE),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Top bar with close button
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: BloomColors.textDark,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                ],
              ),
            ),
            // Date stepper row (< Today / Cycle day N >)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: BloomColors.textDark,
                    ),
                    onPressed: () => _stepDate(-1),
                  ),
                  Column(
                    children: [
                      Text(
                        _dayHeaderTitle(_selectedDate),
                        style: GoogleFonts.roboto(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Cycle day $cycleDay',
                        style: GoogleFonts.roboto(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: _mutedText,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.chevron_right_rounded,
                      color: canGoForward
                          ? BloomColors.textDark
                          : const Color(0xFFD0C5CA),
                    ),
                    onPressed: canGoForward ? () => _stepDate(1) : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Search box
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFECE6E9),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) =>
                      setState(() => _query = val.trim().toLowerCase()),
                  style: GoogleFonts.roboto(
                    fontSize: 15,
                    color: BloomColors.textDark,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search',
                    hintStyle: GoogleFonts.roboto(
                      fontSize: 15,
                      color: _mutedText,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: _mutedText,
                      size: 22,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: _mutedText,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            // Scrollable body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_query.isEmpty) ...[
                      _SectionCard(
                        title: 'What are you feeling today?',
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _QuickFeelingTile(
                              label: 'Cramps',
                              icon: Icons.waves_rounded,
                              accent: _roseAccent,
                              tint: _roseTint,
                              selected: _symptoms.contains('Cramps'),
                              onTap: () => _toggleSymptom('Cramps'),
                            ),
                            _QuickFeelingTile(
                              label: 'Fatigue',
                              icon: Icons.battery_2_bar_rounded,
                              accent: _purpleAccent,
                              tint: _purpleTint,
                              selected: _symptoms.contains('Fatigue'),
                              onTap: () => _toggleSymptom('Fatigue'),
                            ),
                            _QuickFeelingTile(
                              label: 'Bloating',
                              icon: Icons.bubble_chart_outlined,
                              accent: _purpleAccent,
                              tint: _purpleTint,
                              selected: _symptoms.contains('Bloating'),
                              onTap: () => _toggleSymptom('Bloating'),
                            ),
                            _QuickFeelingTile(
                              label: 'Calm',
                              icon: Icons.sentiment_satisfied_rounded,
                              accent: _amberAccent,
                              tint: _amberTint,
                              selected: _mood == 'Calm',
                              onTap: () => setState(
                                () => _mood = _mood == 'Calm' ? null : 'Calm',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Categories',
                        style: GoogleFonts.roboto(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: BloomColors.textDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (filteredOvulation.isNotEmpty) ...[
                      _SectionCard(
                        title: 'Ovulation test',
                        subtitle: 'Log them to know when you ovulate',
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: filteredOvulation.map((opt) {
                            final selected = _ovulationTest == opt.value;
                            return _OptionPill(
                              label: opt.label,
                              icon: opt.icon,
                              accentColor: _tealAccent,
                              tintColor: _tealTint,
                              selected: selected,
                              onTap: () => setState(() {
                                _ovulationTest = selected ? null : opt.value;
                              }),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (filteredPregnancy.isNotEmpty) ...[
                      _SectionCard(
                        title: 'Pregnancy test',
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: filteredPregnancy.map((opt) {
                            final selected = _pregnancyTest == opt.value;
                            return _OptionPill(
                              label: opt.label,
                              icon: opt.icon,
                              accentColor: _peachAccent,
                              tintColor: _peachTint,
                              selected: selected,
                              onTap: () => setState(() {
                                _pregnancyTest = selected ? null : opt.value;
                              }),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (filteredSex.isNotEmpty) ...[
                      _SectionCard(
                        title: 'Sex and sex drive',
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: filteredSex.map((opt) {
                            final selected = _sexTags.contains(opt.value);
                            return _OptionPill(
                              label: opt.label,
                              icon: opt.icon,
                              accentColor: _roseAccent,
                              tintColor: _roseTint,
                              selected: selected,
                              onTap: () => _toggleSexTag(opt.value),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (filteredSymptoms.isNotEmpty) ...[
                      _SectionCard(
                        title: 'Symptoms',
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: filteredSymptoms.map((opt) {
                            final selected = _symptoms.contains(opt.value);
                            return _OptionPill(
                              label: opt.label,
                              icon: opt.icon,
                              accentColor: BloomColors.primary,
                              tintColor: _roseTint,
                              selected: selected,
                              onTap: () => _toggleSymptom(opt.value),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (filteredMoods.isNotEmpty) ...[
                      _SectionCard(
                        title: 'Mood',
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: filteredMoods.map((opt) {
                            final selected = _mood == opt.value;
                            return _OptionPill(
                              label: opt.label,
                              icon: opt.icon,
                              accentColor: _amberAccent,
                              tintColor: _amberTint,
                              selected: selected,
                              onTap: () => setState(() {
                                _mood = selected ? null : opt.value;
                              }),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (filteredDischarge.isNotEmpty) ...[
                      _SectionCard(
                        title: 'Vaginal discharge',
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: filteredDischarge.map((opt) {
                            final selected = _discharge == opt.value;
                            return _OptionPill(
                              label: opt.label,
                              icon: opt.icon,
                              accentColor: _purpleAccent,
                              tintColor: _purpleTint,
                              selected: selected,
                              onTap: () => setState(() {
                                _discharge = selected ? null : opt.value;
                              }),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (filteredActivity.isNotEmpty) ...[
                      _SectionCard(
                        title: 'Physical activity',
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: filteredActivity.map((opt) {
                            final selected = _activity == opt.value;
                            return _OptionPill(
                              label: opt.label,
                              icon: opt.icon,
                              accentColor: _sageAccent,
                              tintColor: _sageTint,
                              selected: selected,
                              onTap: () => setState(() {
                                _activity = selected ? null : opt.value;
                              }),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Pinned Save button
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: BoxDecoration(
                color: _sheetBg,
                border: Border(
                  top: BorderSide(
                    color: BloomColors.primary.withValues(alpha: 0.08),
                  ),
                ),
              ),
              child: _SaveGradientButton(
                label: 'Apply & Save',
                saving: _saving,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared UI Primitives ────────────────────────────────────────────────────

class _QuickSheetShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onClose;
  final VoidCallback onSave;
  final bool saving;
  final Widget child;

  const _QuickSheetShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onClose,
    required this.onSave,
    required this.saving,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.85;
    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: _sheetBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD6C8CE),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 16, 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: BloomColors.textDark,
                      size: 24,
                    ),
                    onPressed: onClose,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.roboto(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: BloomColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: GoogleFonts.roboto(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: child,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: _SaveGradientButton(
                label: 'Save',
                saving: saving,
                onPressed: onSave,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const _SectionCard({
    required this.title,
    this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D1B14).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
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
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: GoogleFonts.roboto(
                fontSize: 13,
                color: _mutedText,
              ),
            ),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _OptionPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accentColor;
  final Color tintColor;
  final bool selected;
  final VoidCallback onTap;

  const _OptionPill({
    required this.label,
    required this.icon,
    required this.accentColor,
    required this.tintColor,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
        decoration: BoxDecoration(
          color: selected ? accentColor : tintColor,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: selected
                ? accentColor
                : accentColor.withValues(alpha: 0.14),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected
                    ? Colors.white.withValues(alpha: 0.24)
                    : accentColor.withValues(alpha: 0.18),
              ),
              child: Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : accentColor,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.roboto(
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? Colors.white : BloomColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickFeelingTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accent;
  final Color tint;
  final bool selected;
  final VoidCallback onTap;

  const _QuickFeelingTile({
    required this.label,
    required this.icon,
    required this.accent,
    required this.tint,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? accent : tint,
              border: Border.all(
                color: selected ? accent : accent.withValues(alpha: 0.15),
                width: 1.5,
              ),
            ),
            child: Icon(
              icon,
              size: 26,
              color: selected ? Colors.white : accent,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? accent : BloomColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveGradientButton extends StatelessWidget {
  final String label;
  final bool saving;
  final VoidCallback onPressed;

  const _SaveGradientButton({
    required this.label,
    required this.saving,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [BloomColors.primary, Color(0xFFFF6B9D)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: BloomColors.primary.withValues(alpha: 0.28),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: saving ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          child: saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  label,
                  style: GoogleFonts.roboto(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }
}
