import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/reproductive/reproductive.dart';
import '../../intelligence/engines/notification_intelligence_engine.dart';
import '../../intelligence/engines/pms_engine.dart';
import '../../intelligence/models/health_data_snapshot.dart';
import '../../models/partner_model.dart';
import '../../state/bloom_state.dart';
import '../../state/partner_state.dart';
import '../../theme/bloom_theme.dart';
import '../cycle/act_daily_health_log.dart';
import '../partner/screens/partner_quiz_screen.dart';
import '../reminders/act_reminders.dart';

enum NotificationCategory { cycle, reminders, partner }

class AppNotificationItem {
  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final NotificationCategory category;
  final IconData icon;
  final Color accentColor;
  final Color iconBg;
  final String? actionRoute;

  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.category,
    required this.icon,
    required this.accentColor,
    required this.iconBg,
    this.actionRoute,
  });
}

/// Builds the live unified notifications feed from Cycle Intelligence,
/// active Reminders, and Partner activity.
class NotificationFeedBuilder {
  @visibleForTesting
  static int debugFeedBuildCount = 0;

  static String _todayKey(DateTime now) =>
      '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

  static List<AppNotificationItem> buildAll(
    BloomState bloomState, {
    PartnerState? partnerState,
    DateTime? now,
  }) {
    final todayCal = now != null
        ? CalendarDate.fromDateTime(now)
        : bloomState.currentReproductiveDate;
    final current = DateTime(todayCal.year, todayCal.month, todayCal.day);
    final todayStr = _todayKey(current);
    final items = <AppNotificationItem>[];

    debugFeedBuildCount++;
    // 1. Cycle & Pregnancy Smart Notifications (SSOT-anchored via HealthDataSnapshot)
    bool hasSmartDailyLogReminder = false;
    try {
      final snapshot = HealthDataSnapshot.fromBloomState(
        bloomState,
        asOfOverride: now != null ? todayCal : null,
      );
      final notificationEngine = NotificationIntelligenceEngine(
        snapshot: snapshot,
        pmsEngine: PMSEngine(snapshot: snapshot),
      );
      final smartNotifs = notificationEngine.generateForToday();

      for (int i = 0; i < smartNotifs.length; i++) {
        final n = smartNotifs[i];
        final isDailyLog = n.title == 'Daily Log Reminder';
        if (isDailyLog) {
          hasSmartDailyLogReminder = true;
        }
        final cleanTitle = isDailyLog
            ? 'Daily check-in'
            : n.title.replaceAll(RegExp(r'[^\x00-\x7F]+'), '').trim();
        items.add(
          AppNotificationItem(
            id: isDailyLog ? 'daily_checkin_$todayStr' : 'smart_${todayStr}_$i',
            title: cleanTitle.isEmpty ? n.title : cleanTitle,
            body: n.body,
            timeLabel: DateFormat('h:mm a').format(n.scheduledTime),
            category: NotificationCategory.cycle,
            icon: Icons.water_drop_rounded,
            accentColor: BloomColors.primary,
            iconBg: const Color(0xFFFFEDF4),
            actionRoute: n.actionRoute,
          ),
        );
      }
    } catch (e) {
      debugPrint('NotificationFeedBuilder smart error: $e');
    }

    // Pregnancy weekly check-in notification (SSOT displayWeek, honors confirmed EDD)
    final pregStatus = bloomState.resolvePregnancyStatus(asOf: todayCal).value;
    if (pregStatus != null && pregStatus.isPregnant) {
      final week = (pregStatus.gestationalAge?.displayWeek ?? 1).clamp(1, 42);
      items.add(
        AppNotificationItem(
          id: 'preg_week_${week}_$todayStr',
          title: 'Week $week Pregnancy Update',
          body: 'Review this week’s baby growth milestone and log how you feel today.',
          timeLabel: 'Today',
          category: NotificationCategory.cycle,
          icon: Icons.child_friendly_rounded,
          accentColor: const Color(0xFFE85D8A),
          iconBg: const Color(0xFFFFEEF4),
          actionRoute: '/log',
        ),
      );
    } else if (pregStatus != null && pregStatus.isPostpartum) {
      final ppWeek = pregStatus.postpartumWeeks ?? 0;
      items.add(
        AppNotificationItem(
          id: 'postpartum_week_${ppWeek}_$todayStr',
          title: 'Week $ppWeek Postpartum Check-In',
          body: 'Take a gentle moment to log your recovery and mood today.',
          timeLabel: 'Today',
          category: NotificationCategory.cycle,
          icon: Icons.favorite_rounded,
          accentColor: const Color(0xFF788BFF),
          iconBg: const Color(0xFFEEF1FF),
          actionRoute: '/log',
        ),
      );
    }

    // 2. Partner Activity Notifications
    final latestNudge = partnerState?.latestNudge;
    if (latestNudge != null) {
      final isHug = latestNudge.type == 'hug';
      items.add(
        AppNotificationItem(
          id: 'partner_nudge_${latestNudge.timestamp.millisecondsSinceEpoch}',
          title: isHug
              ? '${latestNudge.senderName} sent you a warm hug'
              : '${latestNudge.senderName} misses you',
          body: latestNudge.message,
          timeLabel: DateFormat('h:mm a').format(latestNudge.timestamp),
          category: NotificationCategory.partner,
          icon: isHug ? Icons.volunteer_activism_rounded : Icons.favorite_rounded,
          accentColor: BloomColors.primary,
          iconBg: const Color(0xFFFFEDF4),
          actionRoute: '/partner_quiz',
        ),
      );
    }

    if (bloomState.partner.status == PartnerStatus.connected ||
        (partnerState?.hasPartner ?? false)) {
      items.add(
        AppNotificationItem(
          id: 'daily_couple_quiz_$todayStr',
          title: 'Daily Couple Quiz is ready',
          body: 'Answer today’s fresh question together and see how well you align.',
          timeLabel: 'Today',
          category: NotificationCategory.partner,
          icon: Icons.quiz_rounded,
          accentColor: const Color(0xFFE85D8A),
          iconBg: const Color(0xFFFFF0F5),
          actionRoute: '/partner_quiz',
        ),
      );
    }

    // 3. Active Self-Care & Medication Reminders
    final activeReminders =
        bloomState.reminders.where((r) => r.is_active).toList();
    for (final r in activeReminders) {
      final timeDisplay = _formatScheduledTime(r.scheduled_time);
      items.add(
        AppNotificationItem(
          id: 'rem_${r.id}_$todayStr',
          title: r.title,
          body: r.repeat_interval == 'daily'
              ? 'Scheduled daily at $timeDisplay'
              : 'Reminder scheduled for $timeDisplay',
          timeLabel: timeDisplay,
          category: NotificationCategory.reminders,
          icon: _reminderIcon(r.category),
          accentColor: _reminderColor(r.category),
          iconBg: _reminderBg(r.category),
          actionRoute: '/reminders',
        ),
      );
    }

    // 4. Fallback daily log prompt ONLY if smart notifications did not already emit one
    if (!hasSmartDailyLogReminder && bloomState.dailyLogs[todayStr] == null) {
      final isPregOrPp = (pregStatus?.isPregnant ?? false) ||
          (pregStatus?.isPostpartum ?? false);
      items.add(
        AppNotificationItem(
          id: 'daily_checkin_$todayStr',
          title: 'Daily check-in',
          body: isPregOrPp
              ? 'Take a moment to log how you’re feeling today.'
              : 'Log today’s mood or symptoms to keep your cycle predictions sharp.',
          timeLabel: 'Today',
          category: NotificationCategory.cycle,
          icon: Icons.edit_calendar_rounded,
          accentColor: const Color(0xFFE68A5C),
          iconBg: const Color(0xFFFFF3EC),
          actionRoute: '/log',
        ),
      );
    }

    return items;
  }

  static String _formatScheduledTime(String raw) {
    final parts = raw.split(':');
    if (parts.length >= 2) {
      final h = int.tryParse(parts[0]) ?? 9;
      final m = int.tryParse(parts[1]) ?? 0;
      final dt = DateTime(2026, 1, 1, h, m);
      return DateFormat('h:mm a').format(dt);
    }
    return raw;
  }

  static IconData _reminderIcon(String category) {
    switch (category) {
      case 'water':
        return Icons.water_drop_rounded;
      case 'medicine':
        return Icons.medication_rounded;
      case 'exercise':
        return Icons.self_improvement_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  static Color _reminderColor(String category) {
    switch (category) {
      case 'water':
        return const Color(0xFF4A90D9);
      case 'medicine':
        return const Color(0xFFE05A7A);
      case 'exercise':
        return const Color(0xFF4EB89B);
      default:
        return BloomColors.primary;
    }
  }

  static Color _reminderBg(String category) {
    switch (category) {
      case 'water':
        return const Color(0xFFEBF4FC);
      case 'medicine':
        return const Color(0xFFFFEEF3);
      case 'exercise':
        return const Color(0xFFE8F7F2);
      default:
        return const Color(0xFFFFEDF4);
    }
  }
}

/// Full Notifications Inbox screen showing all cycle alerts, reminders,
/// and partner updates with category filtering and read-state persistence.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  static const String prefKeyReadIds = 'read_notification_ids';

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedFilter = 'all'; // 'all' | 'cycle' | 'reminders' | 'partner'
  Set<String> _readIds = {};

  @override
  void initState() {
    super.initState();
    _loadReadIds();
  }

  String _readKey(BuildContext context) {
    final uid = context.read<BloomState>().currentUser?.id ?? 'local';
    return '${NotificationsScreen.prefKeyReadIds}_$uid';
  }

  Future<void> _loadReadIds() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final saved = prefs.getStringList(_readKey(context)) ?? [];
    if (mounted) {
      setState(() => _readIds = saved.toSet());
    }
  }

  Future<void> _markRead(String id) async {
    if (_readIds.contains(id)) return;
    setState(() => _readIds.add(id));
    final key = _readKey(context);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, _readIds.toList());
  }

  Future<void> _markAllRead(List<AppNotificationItem> all) async {
    HapticFeedback.lightImpact();
    setState(() {
      _readIds.addAll(all.map((e) => e.id));
    });
    final key = _readKey(context);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, _readIds.toList());
  }

  void _handleItemTap(AppNotificationItem item) {
    HapticFeedback.selectionClick();
    _markRead(item.id);
    switch (item.actionRoute) {
      case '/reminders':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => RemindersScreen()),
        );
        break;
      case '/log':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DailyHealthLogScreen(initialDate: DateTime.now()),
          ),
        );
        break;
      case '/partner_quiz':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PartnerDailyQuizScreen()),
        );
        break;
      default:
        break;
    }
  }

  List<AppNotificationItem>? _cachedFeed;
  String? _cachedFeedKey;

  String _computeFeedKey(BloomState bloomState, PartnerState? partnerState) {
    final activeRemSig = bloomState.reminders
        .where((r) => r.is_active)
        .map((r) => '${r.id}:${r.scheduled_time}:${r.title}')
        .join(',');
    final nudgeTs = partnerState?.latestNudge?.timestamp.millisecondsSinceEpoch;
    return '${bloomState.reproductiveDataRevision}|'
        '${bloomState.currentReproductiveDate.toIsoDateString()}|'
        '${bloomState.partner.status.name}|'
        '${partnerState?.hasPartner}|'
        '$nudgeTs|'
        '$activeRemSig';
  }

  @override
  Widget build(BuildContext context) {
    final bloomState = context.watch<BloomState>();
    PartnerState? partnerState;
    try {
      partnerState = context.watch<PartnerState>();
    } catch (_) {}

    final feedKey = _computeFeedKey(bloomState, partnerState);
    if (_cachedFeed == null || _cachedFeedKey != feedKey) {
      _cachedFeed = NotificationFeedBuilder.buildAll(
        bloomState,
        partnerState: partnerState,
      );
      _cachedFeedKey = feedKey;
    }
    final allItems = _cachedFeed!;

    final filtered = allItems.where((item) {
      if (_selectedFilter == 'all') return true;
      if (_selectedFilter == 'cycle') {
        return item.category == NotificationCategory.cycle;
      }
      if (_selectedFilter == 'reminders') {
        return item.category == NotificationCategory.reminders;
      }
      if (_selectedFilter == 'partner') {
        return item.category == NotificationCategory.partner;
      }
      return true;
    }).toList();

    final unreadCount =
        allItems.where((item) => !_readIds.contains(item.id)).length;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF8FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: BloomColors.textDark,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [
              BloomColors.primary,
              Color(0xFFE85D8A),
              BloomColors.gradientBottom,
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ).createShader(bounds),
          child: Text(
            'Notifications',
            style: GoogleFonts.roboto(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: () => _markAllRead(allItems),
              child: Text(
                'Mark all read',
                style: GoogleFonts.roboto(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: BloomColors.primary,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildFilterChip('all', 'All (${allItems.length})'),
                const SizedBox(width: 8),
                _buildFilterChip('cycle', 'Cycle'),
                const SizedBox(width: 8),
                _buildFilterChip('reminders', 'Reminders'),
                const SizedBox(width: 8),
                _buildFilterChip('partner', 'Partner'),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Notification list
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFEEF5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.notifications_none_rounded,
                              size: 32,
                              color: BloomColors.primary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'All caught up',
                            style: GoogleFonts.roboto(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: BloomColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'No notifications in this category right now.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.roboto(
                              fontSize: 13,
                              color: const Color(0xFF7B6B68),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final isUnread = !_readIds.contains(item.id);
                      return _NotificationCard(
                        item: item,
                        isUnread: isUnread,
                        onTap: () => _handleItemTap(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String id, String label) {
    final selected = _selectedFilter == id;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _selectedFilter = id);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  colors: [BloomColors.primary, Color(0xFFE85D8A)],
                )
              : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? Colors.transparent
                : const Color(0xFFF3E2E8),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.roboto(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : const Color(0xFF6B5E59),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final AppNotificationItem item;
  final bool isUnread;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.item,
    required this.isUnread,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey('notification_item_${item.id}'),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isUnread ? Colors.white : const Color(0xFFFCF9FA),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isUnread
                ? BloomColors.primary.withValues(alpha: 0.24)
                : const Color(0xFFF2E6EA),
          ),
          boxShadow: isUnread
              ? [
                  BoxShadow(
                    color: BloomColors.primary.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: item.iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(item.icon, color: item.accentColor, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.roboto(
                            fontSize: 14.5,
                            fontWeight:
                                isUnread ? FontWeight.w800 : FontWeight.w600,
                            color: BloomColors.textDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.timeLabel,
                        style: GoogleFonts.roboto(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF9C8B88),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.body,
                    style: GoogleFonts.roboto(
                      fontSize: 12.5,
                      color: const Color(0xFF6B5E59),
                      height: 1.38,
                    ),
                  ),
                ],
              ),
            ),
            if (isUnread) ...[
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(top: 6),
                decoration: const BoxDecoration(
                  color: BloomColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
