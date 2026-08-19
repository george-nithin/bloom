import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/reminder.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../reminders/act_add_reminder.dart';
import 'package:provider/provider.dart';

// ─────────────────────────────────────────────────────────────────
// Category config — icon, colour, label
// ─────────────────────────────────────────────────────────────────
class _CatConfig {
  final IconData icon;
  final Color accent;
  final Color bg;
  final String label;
  const _CatConfig({required this.icon, required this.accent, required this.bg, required this.label});
}

const Map<String, _CatConfig> _catMap = {
  'water':      _CatConfig(icon: Icons.water_drop_rounded,            accent: Color(0xFF48CAE4), bg: Color(0xFFE0F7FF), label: 'Hydration'),
  'medicine':   _CatConfig(icon: Icons.medication_rounded,            accent: Color(0xFF9D4EDD), bg: Color(0xFFF0E6FF), label: 'Medicine'),
  'doctor':     _CatConfig(icon: Icons.medical_services_rounded,      accent: Color(0xFFEA8E4A), bg: Color(0xFFFFF0E6), label: 'Doctor'),
  'exercise':   _CatConfig(icon: Icons.directions_run_rounded,        accent: Color(0xFF6BCB9B), bg: Color(0xFFE6F5EF), label: 'Exercise'),
  'journal':    _CatConfig(icon: Icons.edit_note_rounded,             accent: Color(0xFF7B5EA7), bg: Color(0xFFF0E6FF), label: 'Journal'),
  'meditation': _CatConfig(icon: Icons.self_improvement_rounded,      accent: Color(0xFFD97FB0), bg: Color(0xFFFFE4F0), label: 'Meditation'),
  'self_care':  _CatConfig(icon: Icons.spa_rounded,                   accent: Color(0xFFE85D75), bg: Color(0xFFFFE4EC), label: 'Self-Care'),
  'custom':     _CatConfig(icon: Icons.star_rounded,                  accent: Color(0xFFF4A261), bg: Color(0xFFFFF0E6), label: 'Custom')};

_CatConfig _cfg(String cat) =>
    _catMap[cat] ?? const _CatConfig(icon: Icons.star_rounded, accent: Color(0xFFF4A261), bg: Color(0xFFFFF0E6), label: 'Activity');

// ─────────────────────────────────────────────────────────────────
// SCREEN
// ─────────────────────────────────────────────────────────────────
class DailyActivitiesScreen extends StatefulWidget {
  const DailyActivitiesScreen({Key? key}) : super(key: key);

  @override
  State<DailyActivitiesScreen> createState() => _DailyActivitiesScreenState();
}

class _DailyActivitiesScreenState extends State<DailyActivitiesScreen>
    with TickerProviderStateMixin {

  late AnimationController _doneAnim;
  final Set<String> _done = {}; // reminder ids

  String get _todayStr => DateTime.now().toIso8601String().split('T')[0];

  // Pending = active, not completed today
  List<Reminder> get _pendingReminders => context.read<BloomState>().reminders
      .where((r) => r.is_active && !_done.contains(r.id) && !r.completed_dates.contains(_todayStr))
      .toList()
    ..sort((a, b) => a.scheduled_time.compareTo(b.scheduled_time));

  // Done = either completed via swipe today or already completed
  List<Reminder> get _doneReminders => context.read<BloomState>().reminders
      .where((r) => _done.contains(r.id) || r.completed_dates.contains(_todayStr))
      .toList()
    ..sort((a, b) => a.scheduled_time.compareTo(b.scheduled_time));

  @override
  void initState() {
    super.initState();
    _doneAnim = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
  }

  @override
  void dispose() {
    _doneAnim.dispose();
    super.dispose();
  }

  void _markDone(Reminder r) {
    HapticFeedback.mediumImpact();
    setState(() => _done.add(r.id));
  }

  String _formatTime(String t) {
    final parts = t.split(':');
    if (parts.length < 2) return t;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = parts[1];
    final period = h >= 12 ? 'PM' : 'AM';
    final hour = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    return '$hour:$m $period';
  }

  String _todayLabel() {
    final now = DateTime.now();
    const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final pending = _pendingReminders;
    final done = _doneReminders;

    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      floatingActionButton: _AddReminderFAB(
        onTap: () async {
          HapticFeedback.lightImpact();
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddReminderScreen(),
            ),
          );
          setState(() {});
        },
      ),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [

            // ── App Bar ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded, size: 20, color: BloomColors.textDark),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [BloomColors.gradientTop, BloomColors.gradientMid],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 13),
                          const SizedBox(width: 6),
                          Text(
                            _todayLabel(),
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Title ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's Activities",
                      style: TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800, color: BloomColors.textDark, height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${pending.length} pending · ${done.length} completed",
                      style: TextStyle(fontSize: 13, color: BloomColors.textMuted),
                    ),
                  ],
                ),
              ),
            ),

            // ── Swipe hint ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
                child: _HintBadge(),
              ),
            ),

            // ── PENDING section ──
            if (pending.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: _EmptyState(
                    icon: Icons.check_circle_rounded,
                    title: "All done! 🌸",
                    subtitle: "You've completed everything on your list today.",
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate((context, i) {
                  final r = pending[i];
                  return _PendingCard(
                    key: ValueKey(r.id),
                    reminder: r,
                    onDone: () => _markDone(r),
                    onTap: () => _showReminderSheet(r),
                    formatTime: _formatTime,
                  );
                }, childCount: pending.length),
              ),

            // ── DONE section ──
            if (done.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 6, height: 6,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF6BCB9B)),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Completed",
                        style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700, color: BloomColors.textMuted, letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${done.length}',
                        style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF6BCB9B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate((context, i) {
                  final r = done[i];
                  return _DoneCard(
                    key: ValueKey('done_${r.id}'),
                    reminder: r,
                    onTap: () => _showReminderSheet(r),
                    formatTime: _formatTime,
                  );
                }, childCount: done.length),
              ),
            ],

            // ── Add Reminder bottom section ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 4),
                child: GestureDetector(
                  onTap: () async {
                    HapticFeedback.lightImpact();
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddReminderScreen(),
                      ),
                    );
                    setState(() {});
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: BloomColors.primaryLight.withOpacity(0.4),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: BloomColors.gradientTop.withOpacity(0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [BloomColors.gradientTop, BloomColors.gradientMid],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Add New Reminder',
                                style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700, color: BloomColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Set time, repeat schedule & category',
                                style: TextStyle(fontSize: 12, color: BloomColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: BloomColors.textMuted),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  void _showReminderSheet(Reminder r) {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ReminderDetailSheet(reminder: r, formatTime: _formatTime, isDone: _done.contains(r.id) || r.completed_dates.contains(_todayStr), onMarkDone: () {
        Navigator.pop(context);
        _markDone(r);
      }),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// PENDING CARD — swipe-up to complete
// ─────────────────────────────────────────────────────────────────
class _PendingCard extends StatefulWidget {
  final Reminder reminder;
  final VoidCallback onDone;
  final VoidCallback onTap;
  final String Function(String) formatTime;

  const _PendingCard({
    Key? key,
    required this.reminder,
    required this.onDone,
    required this.onTap,
    required this.formatTime}) : super(key: key);

  @override
  State<_PendingCard> createState() => _PendingCardState();
}

class _PendingCardState extends State<_PendingCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  double _dragY = 0.0;
  static const double _threshold = -72.0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (d.delta.dy < 0) {
      setState(() => _dragY = (_dragY + d.delta.dy).clamp(-120.0, 0.0));
    }
  }

  void _onPanEnd(DragEndDetails d) {
    if (_dragY < _threshold) {
      widget.onDone();
    } else {
      // Snap back
      final start = _dragY;
      _ctrl.reset();
      _ctrl.forward();
      _ctrl.addListener(() {
        if (mounted) setState(() => _dragY = start * (1.0 - _ctrl.value));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final cfg = _cfg(widget.reminder.category);
    final progress = (_dragY / _threshold).clamp(0.0, 1.0);

    return GestureDetector(
      onTap: widget.onTap,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(0, _dragY, 0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Stack(
            children: [
              // Card
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: cfg.accent.withOpacity(0.10),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Accent left bar
                    Container(
                      width: 5,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [cfg.accent, cfg.accent.withOpacity(0.5)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomLeft: Radius.circular(20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Icon
                    Container(
                      width: 46, height: 46,
                      decoration: BoxDecoration(color: cfg.bg, borderRadius: BorderRadius.circular(14)),
                      child: Icon(cfg.icon, color: cfg.accent, size: 22),
                    ),
                    const SizedBox(width: 14),
                    // Text
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            widget.reminder.title,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: BloomColors.textDark),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(Icons.schedule_rounded, size: 12, color: BloomColors.textMuted),
                              const SizedBox(width: 4),
                              Text(
                                widget.formatTime(widget.reminder.scheduled_time),
                                style: TextStyle(fontSize: 12, color: BloomColors.textMuted),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: cfg.bg,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  cfg.label,
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: cfg.accent),
                                ),
                              ),
                            ],
                          ),
                          if (widget.reminder.description != null && widget.reminder.description!.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              widget.reminder.description!,
                              style: TextStyle(fontSize: 11, color: BloomColors.textMuted),
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Chevron
                    Padding(
                      padding: const EdgeInsets.only(right: 14),
                      child: Icon(Icons.chevron_right_rounded, color: BloomColors.textMuted.withOpacity(0.5), size: 20),
                    ),
                  ],
                ),
              ),

              // Swipe progress overlay
              if (progress > 0)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      alignment: Alignment.topCenter,
                      padding: const EdgeInsets.only(top: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6BCB9B).withOpacity(progress * 0.92),
                      ),
                      child: Opacity(
                        opacity: progress,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 28),
                            const SizedBox(height: 2),
                            Text("Mark Done", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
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
// DONE CARD — greyed out, strikethrough
// ─────────────────────────────────────────────────────────────────
class _DoneCard extends StatelessWidget {
  final Reminder reminder;
  final VoidCallback onTap;
  final String Function(String) formatTime;

  const _DoneCard({Key? key, required this.reminder, required this.onTap, required this.formatTime}) : super(key: key);

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final cfg = _cfg(reminder.category);
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8F6FB),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEFE8F5)),
          ),
          child: Row(
            children: [
              // Done indicator bar
              Container(
                width: 5, height: 70,
                decoration: const BoxDecoration(
                  color: Color(0xFF6BCB9B),
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(18), bottomLeft: Radius.circular(18)),
                ),
              ),
              const SizedBox(width: 14),
              // Icon (dimmed)
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: cfg.bg.withOpacity(0.5), borderRadius: BorderRadius.circular(12)),
                child: Icon(cfg.icon, color: cfg.accent.withOpacity(0.4), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      reminder.title,
                      style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600,
                        color: BloomColors.textMuted,
                        decoration: TextDecoration.lineThrough,
                        decorationColor: BloomColors.textMuted,
                      ),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatTime(reminder.scheduled_time),
                      style: TextStyle(fontSize: 11, color: BloomColors.textMuted.withOpacity(0.6)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: const Icon(Icons.check_circle_rounded, color: Color(0xFF6BCB9B), size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// REMINDER DETAIL BOTTOM SHEET
// ─────────────────────────────────────────────────────────────────
class _ReminderDetailSheet extends StatelessWidget {
  final Reminder reminder;
  final String Function(String) formatTime;
  final bool isDone;
  final VoidCallback onMarkDone;

  const _ReminderDetailSheet({
    required this.reminder,
    required this.formatTime,
    required this.isDone,
    required this.onMarkDone});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    final cfg = _cfg(reminder.category);
    final repeatLabel = {
      'once': 'One time',
      'daily': 'Every day',
      'weekly': 'Every week',
      'monthly': 'Every month',
      'yearly': 'Every year'}[reminder.repeat_interval] ?? reminder.repeat_interval;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle + header row
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: const Color(0xFFE0D6ED), borderRadius: BorderRadius.circular(4)),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  // Large icon
                  Container(
                    width: 60, height: 60,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [cfg.bg, cfg.bg.withOpacity(0.6)]),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [BoxShadow(color: cfg.accent.withOpacity(0.15), blurRadius: 12, offset: const Offset(0, 4))],
                    ),
                    child: Icon(cfg.icon, color: cfg.accent, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cfg.label.toUpperCase(),
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: cfg.accent, letterSpacing: 1.2),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          reminder.title,
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: BloomColors.textDark, height: 1.2),
                        ),
                      ],
                    ),
                  ),
                  if (isDone)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6FAF0),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded, color: Color(0xFF6BCB9B), size: 14),
                          const SizedBox(width: 4),
                          Text('Done', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF6BCB9B))),
                        ],
                      ),
                    ),
                ],
              ),

              if (reminder.description != null && reminder.description!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  reminder.description!,
                  style: TextStyle(fontSize: 14, color: BloomColors.textMuted, height: 1.5),
                ),
              ],

              const SizedBox(height: 20),

              // Info chips
              Wrap(
                spacing: 10, runSpacing: 10,
                children: [
                  _InfoChip(icon: Icons.schedule_rounded, label: formatTime(reminder.scheduled_time)),
                  _InfoChip(icon: Icons.repeat_rounded, label: repeatLabel),
                  _InfoChip(
                    icon: reminder.notifications_enabled ? Icons.notifications_active_rounded : Icons.notifications_off_rounded,
                    label: reminder.notifications_enabled ? 'Alerts on' : 'Silent',
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Action button
              if (!isDone)
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: onMarkDone,
                    child: Container(
                      height: 54,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF6BCB9B), Color(0xFF48CAE4)]),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: const Color(0xFF6BCB9B).withOpacity(0.35), blurRadius: 16, offset: const Offset(0, 6))],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_rounded, color: Colors.white, size: 22),
                          const SizedBox(width: 10),
                          Text('Mark as Done', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Close', style: TextStyle(fontSize: 14, color: BloomColors.textMuted)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: BloomColors.scaffoldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEFE8F5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: BloomColors.primary),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BloomColors.textDark)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// HINT BADGE
// ─────────────────────────────────────────────────────────────────
class _HintBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          BloomColors.gradientTop.withOpacity(0.10),
          BloomColors.gradientBottom.withOpacity(0.10),
        ]),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BloomColors.primaryLight.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.swipe_up_rounded, size: 16, color: BloomColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Swipe up on a card to mark it done, or tap to view details.',
              style: TextStyle(fontSize: 12, color: BloomColors.textDark, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// EMPTY STATE
// ─────────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _EmptyState({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 40),
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [BloomColors.gradientTop, BloomColors.gradientMid]),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 38),
          ),
          const SizedBox(height: 18),
          Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: BloomColors.textDark)),
          const SizedBox(height: 6),
          Text(subtitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: BloomColors.textMuted, height: 1.5)),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// FLOATING ACTION BUTTON
// ─────────────────────────────────────────────────────────────────
class _AddReminderFAB extends StatefulWidget {
  final VoidCallback onTap;
  const _AddReminderFAB({required this.onTap});

  @override
  State<_AddReminderFAB> createState() => _AddReminderFABState();
}

class _AddReminderFABState extends State<_AddReminderFAB>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.92)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [BloomColors.gradientTop, BloomColors.gradientMid],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: BloomColors.gradientMid.withOpacity(0.4),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 8),
              Text(
                'Add Reminder',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
