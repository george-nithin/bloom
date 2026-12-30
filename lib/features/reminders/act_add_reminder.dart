import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/reminder.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../utils/calendar_utils.dart';
import 'dart:math';
import 'package:provider/provider.dart';

// ─────────────────────────────────────────────────────────────────
// Category model
// ─────────────────────────────────────────────────────────────────
class _Category {
  final String id;
  final String label;
  final IconData icon;
  final Color accent;
  final Color bg;
  const _Category({required this.id, required this.label, required this.icon, required this.accent, required this.bg});
}

const List<_Category> _categories = [
  _Category(id: 'water',      label: 'Hydration',  icon: Icons.water_drop_rounded,           accent: Color(0xFF48CAE4), bg: Color(0xFFE0F7FF)),
  _Category(id: 'medicine',   label: 'Medicine',   icon: Icons.medication_rounded,            accent: Color(0xFF9D4EDD), bg: Color(0xFFF0E6FF)),
  _Category(id: 'doctor',     label: 'Doctor',     icon: Icons.medical_services_rounded,      accent: Color(0xFFEA8E4A), bg: Color(0xFFFFF0E6)),
  _Category(id: 'exercise',   label: 'Exercise',   icon: Icons.directions_run_rounded,        accent: Color(0xFF6BCB9B), bg: Color(0xFFE6F5EF)),
  _Category(id: 'journal',    label: 'Journal',    icon: Icons.edit_note_rounded,             accent: Color(0xFF7B5EA7), bg: Color(0xFFF0E6FF)),
  _Category(id: 'meditation', label: 'Meditation', icon: Icons.self_improvement_rounded,      accent: Color(0xFFD97FB0), bg: Color(0xFFFFE4F0)),
  _Category(id: 'self_care',  label: 'Self-Care',  icon: Icons.spa_rounded,                  accent: Color(0xFFE85D75), bg: Color(0xFFFFE4EC)),
  _Category(id: 'custom',     label: 'Custom',     icon: Icons.star_rounded,                 accent: Color(0xFFF4A261), bg: Color(0xFFFFF0E6)),
];

// ─────────────────────────────────────────────────────────────────
// Repeat options
// ─────────────────────────────────────────────────────────────────
class _Repeat {
  final String id;
  final String label;
  final String sublabel;
  final IconData icon;
  const _Repeat({required this.id, required this.label, required this.sublabel, required this.icon});
}

const List<_Repeat> _repeats = [
  _Repeat(id: 'once',    label: 'Once',        sublabel: 'Remind me one time',         icon: Icons.looks_one_rounded),
  _Repeat(id: 'daily',   label: 'Daily',       sublabel: 'Every day at this time',     icon: Icons.today_rounded),
  _Repeat(id: 'weekly',  label: 'Weekly',      sublabel: 'Once every week',            icon: Icons.date_range_rounded),
  _Repeat(id: 'monthly', label: 'Monthly',     sublabel: 'Same day every month',       icon: Icons.calendar_month_rounded),
  _Repeat(id: 'yearly',  label: 'Yearly',      sublabel: 'Once a year on this date',   icon: Icons.event_repeat_rounded),
];

// ─────────────────────────────────────────────────────────────────
// SCREEN
// ─────────────────────────────────────────────────────────────────
class AddReminderScreen extends StatefulWidget {
  final Reminder? editReminder;

  const AddReminderScreen({Key? key, this.editReminder}) : super(key: key);

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen>
    with SingleTickerProviderStateMixin {

  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  final _formKey   = GlobalKey<FormState>();

  late AnimationController _saveAnim;

  String    _selectedCategory = 'water';
  String    _selectedRepeat   = 'daily';
  TimeOfDay _selectedTime     = TimeOfDay.now();
  bool      _notifEnabled     = true;
  bool      _exportToExternalCalendar = false;
  bool      _saving           = false;

  bool get _isEdit => widget.editReminder != null;

  @override
  void initState() {
    super.initState();
    _saveAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
    if (_isEdit) {
      final r = widget.editReminder!;
      _titleCtrl.text   = r.title;
      _descCtrl.text    = r.description ?? '';
      _selectedCategory = r.category;
      _selectedRepeat   = r.repeat_interval;
      _notifEnabled     = r.notifications_enabled;
      final tp = r.scheduled_time.split(':');
      _selectedTime     = TimeOfDay(
        hour:   int.tryParse(tp[0]) ?? 8,
        minute: int.tryParse(tp.length > 1 ? tp[1] : '0') ?? 0,
      );
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _saveAnim.dispose();
    super.dispose();
  }

  _Category get _cat => _categories.firstWhere((c) => c.id == _selectedCategory);

  Future<void> _pickTime() async {
    HapticFeedback.lightImpact();
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: BloomColors.primary,
            onPrimary: Colors.white,
            surface: Colors.white,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: BloomColors.primary),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_saving) return;

    HapticFeedback.mediumImpact();
    setState(() => _saving = true);

    final h = _selectedTime.hour.toString().padLeft(2, '0');
    final m = _selectedTime.minute.toString().padLeft(2, '0');
    final timeStr = '$h:$m:00';

    final reminder = Reminder(
      id:                    _isEdit ? widget.editReminder!.id : _uuid(),
      title:                 _titleCtrl.text.trim(),
      description:           _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      category:              _selectedCategory,
      repeat_interval:       _selectedRepeat,
      scheduled_time:        timeStr,
      notifications_enabled: _notifEnabled,
      is_active:             true,
      completed_dates:       _isEdit ? widget.editReminder!.completed_dates : [],
      skipped_dates:         _isEdit ? widget.editReminder!.skipped_dates   : [],
      missed_dates:          _isEdit ? widget.editReminder!.missed_dates    : [],
      created_at:            _isEdit ? widget.editReminder!.created_at      : DateTime.now().toIso8601String(),
    );

    context.read<BloomState>().addReminder(reminder);

    if (_exportToExternalCalendar) {
      await _syncReminderToGoogleCalendar(reminder);
    }

    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _syncReminderToGoogleCalendar(Reminder r) async {
    final now = DateTime.now();
    final timeParts = r.scheduled_time.split(':');
    int hour = 9;
    int minute = 0;
    if (timeParts.length >= 2) {
      hour = int.tryParse(timeParts[0]) ?? 9;
      minute = int.tryParse(timeParts[1]) ?? 0;
    }
    
    final startDateTime = DateTime(now.year, now.month, now.day, hour, minute);
    final endDateTime = startDateTime.add(const Duration(minutes: 30));
    
    String? recurParam;
    if (r.repeat_interval == 'daily') {
      recurParam = 'FREQ=DAILY';
    } else if (r.repeat_interval == 'weekly') {
      recurParam = 'FREQ=WEEKLY';
    } else if (r.repeat_interval == 'monthly') {
      recurParam = 'FREQ=MONTHLY';
    } else if (r.repeat_interval == 'yearly') {
      recurParam = 'FREQ=YEARLY';
    }
    
    // Privacy-safe generic title/description so sensitive health details
    // are not sent to external calendar URLs/apps by default.
    const title = "Bloom Wellness Reminder";
    const description = "Scheduled reminder from Bloom App.";
    
    await CalendarUtils.syncEvent(
      title: title,
      description: description,
      startDate: startDateTime,
      endDate: endDateTime,
      recurrenceRule: recurParam,
    );
  }

  String _uuid() {
    final rng = Random.secure();
    final chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(16, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  String _formatTime() {
    final h = _selectedTime.hour;
    final m = _selectedTime.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final hour = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    return '$hour:$m $period';
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      body: SafeArea(
        child: Column(
          children: [
            // ── App Bar ──
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_rounded, size: 20, color: BloomColors.textDark),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  Text(
                    _isEdit ? 'Edit Reminder' : 'New Reminder',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: BloomColors.textDark),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // ── Scrollable body ──
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ── Section: Category ──
                      _sectionLabel('Category'),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 96,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: _categories.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (context, i) {
                            final cat = _categories[i];
                            final sel = cat.id == _selectedCategory;
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedCategory = cat.id);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 78,
                                decoration: BoxDecoration(
                                  color: sel ? cat.accent : Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: sel ? cat.accent : const Color(0xFFEFE8F5),
                                    width: sel ? 2 : 1,
                                  ),
                                  boxShadow: sel ? [
                                    BoxShadow(
                                      color: cat.accent.withOpacity(0.3),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ] : [],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(cat.icon, color: sel ? Colors.white : cat.accent, size: 26),
                                    const SizedBox(height: 6),
                                    Text(
                                      cat.label,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: sel ? Colors.white : BloomColors.textMuted,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Section: Title ──
                      _sectionLabel('Reminder Title'),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _titleCtrl,
                        maxLength: 60,
                        style: TextStyle(fontSize: 14, color: BloomColors.textDark),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'A title is required' : null,
                        decoration: _fieldDecoration('e.g. Drink 500ml of water'),
                      ),

                      const SizedBox(height: 20),

                      // ── Section: Description ──
                      _sectionLabel('Description (optional)'),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 3,
                        style: TextStyle(fontSize: 14, color: BloomColors.textDark),
                        decoration: _fieldDecoration('Add extra details…'),
                      ),

                      const SizedBox(height: 24),

                      // ── Section: Time ──
                      _sectionLabel('Time'),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: _pickTime,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFEFE8F5)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40, height: 40,
                                decoration: BoxDecoration(
                                  color: BloomColors.primaryLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.schedule_rounded, color: BloomColors.primary, size: 20),
                              ),
                              const SizedBox(width: 14),
                              Text(
                                _formatTime(),
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: BloomColors.textDark,
                                ),
                              ),
                              const Spacer(),
                              Text('Tap to change',
                                style: TextStyle(fontSize: 12, color: BloomColors.textMuted)),
                              const SizedBox(width: 4),
                              const Icon(Icons.chevron_right_rounded, color: BloomColors.textMuted, size: 18),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Section: Repeat ──
                      _sectionLabel('How often?'),
                      const SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFEFE8F5)),
                        ),
                        child: Column(
                          children: List.generate(_repeats.length, (i) {
                            final rep = _repeats[i];
                            final sel = rep.id == _selectedRepeat;
                            final isLast = i == _repeats.length - 1;
                            return Column(
                              children: [
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _selectedRepeat = rep.id);
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                    decoration: BoxDecoration(
                                      color: sel ? BloomColors.primaryLight : Colors.transparent,
                                      borderRadius: BorderRadius.vertical(
                                        top: i == 0 ? const Radius.circular(17) : Radius.zero,
                                        bottom: isLast ? const Radius.circular(17) : Radius.zero,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 150),
                                          width: 36, height: 36,
                                          decoration: BoxDecoration(
                                            color: sel ? BloomColors.primary : const Color(0xFFF4F0FA),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Icon(rep.icon,
                                            color: sel ? Colors.white : BloomColors.textMuted,
                                            size: 18),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(rep.label,
                                                style: TextStyle(
                                                  fontSize: 14, fontWeight: FontWeight.w700,
                                                  color: sel ? BloomColors.primary : BloomColors.textDark,
                                                )),
                                              Text(rep.sublabel,
                                                style: TextStyle(fontSize: 11, color: BloomColors.textMuted)),
                                            ],
                                          ),
                                        ),
                                        if (sel)
                                          const Icon(Icons.check_circle_rounded, color: BloomColors.primary, size: 20),
                                      ],
                                    ),
                                  ),
                                ),
                                if (!isLast)
                                  const Divider(height: 1, color: Color(0xFFEFE8F5), indent: 16, endIndent: 16),
                              ],
                            );
                          }),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Section: Notifications ──
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFEFE8F5)),
                        ),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: _notifEnabled ? const Color(0xFFFFE4EC) : const Color(0xFFF4F0FA),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _notifEnabled
                                    ? Icons.notifications_active_rounded
                                    : Icons.notifications_off_rounded,
                                color: _notifEnabled ? BloomColors.primary : BloomColors.textMuted,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Push Notifications',
                                    style: TextStyle(
                                      fontSize: 14, fontWeight: FontWeight.w700, color: BloomColors.textDark,
                                    )),
                                  Text(
                                    _notifEnabled
                                        ? 'You will be notified at the set time'
                                        : 'Silent — no alerts',
                                    style: TextStyle(fontSize: 11, color: BloomColors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                            Switch.adaptive(
                              value: _notifEnabled,
                              onChanged: (v) {
                                HapticFeedback.selectionClick();
                                setState(() => _notifEnabled = v);
                              },
                              activeColor: BloomColors.primary,
                            ),
                          ],
                        ),
                      ),

                      if (!_isEdit) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: BloomColors.primary.withOpacity(0.1)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: _cat.bg,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Icon(Icons.event_available_rounded, color: _cat.accent, size: 19),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Export to Device Calendar',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                                    ),
                                    Text(
                                      'Opt-in: adds a generic reminder event',
                                      style: TextStyle(fontSize: 11, color: BloomColors.textMuted),
                                    ),
                                  ],
                                ),
                              ),
                              Switch.adaptive(
                                value: _exportToExternalCalendar,
                                onChanged: (v) {
                                  HapticFeedback.selectionClick();
                                  setState(() => _exportToExternalCalendar = v);
                                },
                                activeColor: BloomColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 32),

                      // ── Save Button ──
                      GestureDetector(
                        onTap: _saving ? null : _save,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: _saving
                                ? null
                                : LinearGradient(
                                    colors: [_cat.accent, BloomColors.gradientMid],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                            color: _saving ? const Color(0xFFEFE8F5) : null,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: _saving
                                ? []
                                : [
                                    BoxShadow(
                                      color: _cat.accent.withOpacity(0.35),
                                      blurRadius: 18,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                          ),
                          child: Center(
                            child: _saving
                                ? const SizedBox(
                                    width: 22, height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: BloomColors.primary,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.check_rounded, color: Colors.white, size: 22),
                                      const SizedBox(width: 8),
                                      Text(
                                        _isEdit ? 'Save Changes' : 'Create Reminder',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 13, fontWeight: FontWeight.w700,
      color: BloomColors.textDark, letterSpacing: 0.3,
    ),
  );

  InputDecoration _fieldDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(fontSize: 14, color: BloomColors.textMuted),
    filled: true,
    fillColor: Colors.white,
    counterText: '',
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFEFE8F5)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: BloomColors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFE85D75)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFE85D75), width: 1.5),
    ),
  );
}
