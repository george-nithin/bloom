import '../../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../state/bloom_state.dart';
import '../auth/act_onboarding.dart';
import '../../widgets/generic_modals.dart';
import '../../widgets/add_event_dialog.dart';
import '../../widgets/create_join_squad_dialog.dart';
import 'package:share_plus/share_plus.dart';
class SquadTab extends StatelessWidget {
  final BloomState state;

  const SquadTab({Key? key, required this.state}) : super(key: key);

  Color _parseHexColor(String hexStr) {
    final hex = hexStr.replaceFirst('#', '');
    return Color(int.parse("FF$hex", radix: 16));
  }

  IconData _mapIcon(String name) {
    switch (name) {
      case 'spa': return Icons.spa;
      case 'favorite':
      case 'heart': return Icons.favorite;
      case 'directions_walk':
      case 'walk': return Icons.directions_walk;
      case 'movie':
      case 'film': return Icons.movie;
      case 'restaurant':
      case 'mug-hot': return Icons.restaurant;
      default: return Icons.star;
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeFriends = state.friends;
    final cnt = activeFriends.length;

    // Build friends list UI
    List<Widget> friendItems = [];
    for (var f in activeFriends) {
      final color = _parseHexColor(f.color);
      final statusColor = f.st == "period"
          ? BloomColors.primary
          : (f.st == "ovu" ? BloomColors.gradientBottom : const Color(0xFF6BCB9B));

      friendItems.add(
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFF0E0DA)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: color,
                child: Text(
                  f.name.substring(0, f.name.length.clamp(0, 2)).toUpperCase(),
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.name,
                      style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D1B14),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Row(
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          f.status,
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 11,
                            color: Color(0xFFA89B94),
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
    }

    // Shared plans
    final sortedEvents = List.from(state.events)
      ..sort((a, b) => a.date.compareTo(b.date));

    // If squad group is empty/null, show Squad Setup Hub
    if (state.squadGroupId == null) {
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGoogleSyncBanner(context),
            const SizedBox(height: 24),
            
            // Premium Card for creating/joining squads
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFF0E0DA)),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2D1B14).withOpacity(0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                children: [
                  const Text("👯‍♀️", style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 14),
                  const Text(
                    "Bloom Squad Planner",
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF2D1B14),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "Create or join a private group to coordinate events, check cycle alignment, and sync activities with your inner circle.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 12,
                      height: 1.6,
                      color: Color(0xFFA89B94),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  ElevatedButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => CreateJoinSquadDialog(state: state),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BloomColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 46),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Setup My Squad",
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildGoogleSyncBanner(context),
          const SizedBox(height: 16),
          
          // Header info displaying active Squad
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFE4EC), Color(0xFFFFF0E6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: BloomColors.primary.withOpacity(0.12)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.squadGroupName?.toUpperCase() ?? "MY SQUAD",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: BloomColors.primary,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            "Invite Code: ${state.squadInviteCode}",
                            style: const TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D1B14),
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: state.squadInviteCode ?? ''));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Invite code copied to clipboard! 🌸")),
                              );
                            },
                            child: const Icon(Icons.copy, size: 14, color: BloomColors.primary),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              final code = state.squadInviteCode ?? '';
                              if (code.isNotEmpty) {
                                Share.share('Join my Squad on Bloom! Use my invite code: $code 🌸');
                              }
                            },
                            child: const Icon(Icons.send_rounded, size: 14, color: BloomColors.primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "$cnt members",
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D1B14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Inner Circle Header
          const Text(
            "INNER CIRCLE ROSTER",
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFFA89B94),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),

          // Friend items
          ...friendItems,
          const SizedBox(height: 24),

          // Plans header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.calendar_month, size: 14, color: BloomColors.primary),
                  SizedBox(width: 8),
                  Text(
                    "Shared Plans",
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D1B14),
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => AddEventDialog(state: state),
                  );
                },
                icon: const Icon(Icons.add, size: 12),
                label: const Text("Plan Outing", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BloomColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Shared Events list
          if (sortedEvents.isNotEmpty) ...[
            ...sortedEvents.map((ev) {
              final evColor = _parseHexColor(ev.color);
              final evBg = _parseHexColor(ev.bg);
              
              final today = DateTime.now();
              final evDate = DateTime.parse(ev.date);
              final daysLeft = evDate.difference(DateTime(today.year, today.month, today.day)).inDays;
              final timeLabel = daysLeft == 0
                  ? "today"
                  : (daysLeft == 1 ? "tomorrow" : (daysLeft < 0 ? "${daysLeft.abs()}d ago" : "in $daysLeft days"));
                  
              String dateLabel = ev.date;
              try {
                final d = DateTime.parse(ev.date);
                final weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
                final months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
                dateLabel = "${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}";
              } catch (_) {}

              return GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => EventDetailsDialog(event: ev, state: state),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFF0E0DA)),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2D1B14).withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: evBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          _mapIcon(ev.icon),
                          color: evColor,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ev.title,
                              style: const TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2D1B14),
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              "$dateLabel — $timeLabel",
                              style: const TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 10,
                                color: Color(0xFFA89B94),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              "posted by ${ev.by}",
                              style: const TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 10,
                                color: BloomColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList()
          ] else ...[
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 36.0),
                child: Column(
                  children: [
                    Icon(Icons.event_busy, size: 44, color: const Color(0xFFF0E0DA)),
                    const SizedBox(height: 14),
                    const Text(
                      "No shared events yet.\nPlan something with your squad.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 13,
                        height: 1.6,
                        color: Color(0xFFA89B94),
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        ],
      ),
    );
  }

  Widget _buildGoogleSyncBanner(BuildContext context) {
    final user = state.currentUser;

    if (user != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFE6F5F0), Color(0xFFE8F0F8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: const Color(0xFF6BCB9B).withOpacity(0.3)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF6BCB9B), size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "CONNECTED TO GOOGLE",
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6BCB9B),
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.email ?? '',
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D1B14),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFE4EC), Color(0xFFFFF0E6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: BloomColors.primary.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.sync, color: BloomColors.primary, size: 16),
              ),
              const SizedBox(width: 8),
              const Text(
                "Connect to Google Cloud",
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2D1B14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            "Link your Google account to back up cycle logs, track active habits, and sync hardcover diaries with the server.",
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: 11,
              color: Color(0xFFA89B94),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () async {
              await state.signInWithGoogle();
            },
            icon: const Icon(Icons.login, size: 14),
            label: const Text(
              "Sign In with Google Account",
              style: TextStyle(fontFamily: 'Outfit', fontSize: 12, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: BloomColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(double.infinity, 38),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}
