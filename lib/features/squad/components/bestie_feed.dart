import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';
import '../../../state/bloom_state.dart';
import 'package:provider/provider.dart';

class BestieFeedView extends StatefulWidget {
  final Function(int) onTabSelect;

  const BestieFeedView({
    Key? key,
    required this.onTabSelect}) : super(key: key);

  @override
  State<BestieFeedView> createState() => _BestieFeedViewState();
}

class _BestieFeedViewState extends State<BestieFeedView> {
  bool _showNotifications = false;

  final List<Map<String, dynamic>> _activities = [
    {"user": "Nithin", "action": "shared a product", "meta": "Calming Centella Moisturizer", "time": "Just now", "avatarColor": 0xFF6B9FD4},
    {"user": "Nancy", "action": "logged period", "meta": "Flow: Medium • Cramps: Low", "time": "2 hrs ago", "avatarColor": 0xFFE85D75},
    {"user": "Ashley", "action": "reached goal weight", "meta": "58.0 kg (Lost 2.0 kg! 🎉)", "time": "4 hrs ago", "avatarColor": 0xFFF4A261},
    {"user": "John", "action": "created Shopping Event", "meta": "Weekend Grocery Run", "time": "Yesterday", "avatarColor": 0xFF6BCB9B},
    {"user": "Sara", "action": "shared live location", "meta": "📍 Nearby (300m away)", "time": "Yesterday", "avatarColor": 0xFFB07FD4},
    {"user": "Nancy", "action": "voted YES", "meta": "Poll: Where should we go?", "time": "2 days ago", "avatarColor": 0xFFE85D75},
  ];

  final List<Map<String, dynamic>> _notifications = [
    {"title": "Nancy shared a product", "body": "Check out Centella Moisturizer under Products tab!", "time": "Just now", "unread": true},
    {"title": "Ashley joined the circle", "body": "Nancy invited her using the group code.", "time": "3 hrs ago", "unread": true},
    {"title": "John voted YES", "body": "On poll: Where should we go?", "time": "1 day ago", "unread": false},
    {"title": "Movie Night starts in 1 hour", "body": "Event details synced to your shared calendar.", "time": "1 day ago", "unread": false},
  ];

  final List<Map<String, dynamic>> _stories = [
    {"name": "Nithin", "status": "Busy 🍕", "color": 0xFF6B9FD4, "detail": "Today's Mood"},
    {"name": "Nancy", "status": "Period Day 2", "color": 0xFFE85D75, "detail": "Cycle Day 2"},
    {"name": "Ashley", "status": "Active 🏃‍♀️", "color": 0xFFF4A261, "detail": "Workout"},
    {"name": "John", "status": "Shopping 🛍️", "color": 0xFF6BCB9B, "detail": "Shopping"},
    {"name": "Sara", "status": "Glow 🌟", "color": 0xFFB07FD4, "detail": "Products"},
  ];

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    if (_showNotifications) {
      return _buildNotificationsCenter();
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.read<BloomState>().squadGroupName ?? "BESTIE CIRCLE",
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF2D1B14)),
                  ),
                  const SizedBox(height: 2),
                  const Text("Life is better together ❤️", style: TextStyle(fontSize: 12, color: Color(0xFFA89B94))),
                ],
              ),
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined, size: 26, color: Color(0xFF2D1B14)),
                    onPressed: () => setState(() => _showNotifications = true),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: BloomColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Stories Row
          SizedBox(
            height: 94,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _stories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, idx) {
                final s = _stories[idx];
                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: BloomColors.primary, width: 2),
                      ),
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: Color(s["color"]),
                        child: Text(
                          s["name"].substring(0, 2).toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s["name"],
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
                    ),
                    Text(
                      s["status"],
                      style: const TextStyle(fontSize: 9, color: Color(0xFFA89B94)),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // Overview Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFE4EC), Color(0xFFFFF0E6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: BloomColors.primary.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "NEXT SQUAD EVENT",
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: BloomColors.primary, letterSpacing: 1.2),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "🍿 Movie Night Out",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Saturday, 7:00 PM • 5 Going",
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: () => widget.onTabSelect(1), // Calendar Tab
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: BloomColors.primary,
                    elevation: 0,
                    minimumSize: const Size(64, 36),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text("RSVP", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Activity Feed Title
          const Text(
            "ACTIVITY FEED",
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFA89B94), letterSpacing: 1.2),
          ),
          const SizedBox(height: 12),

          // Feed List
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _activities.length,
            itemBuilder: (context, idx) {
              final act = _activities[idx];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFF0E0DA)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Color(act["avatarColor"]),
                      child: Text(
                        act["user"].substring(0, 2).toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(fontSize: 13, color: Color(0xFF2D1B14)),
                              children: [
                                TextSpan(text: act["user"], style: const TextStyle(fontWeight: FontWeight.bold)),
                                const TextSpan(text: " "),
                                TextSpan(text: act["action"], style: const TextStyle(color: Color(0xFFA89B94))),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            act["meta"],
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            act["time"],
                            style: const TextStyle(fontSize: 10, color: Color(0xFFA89B94)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsCenter() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                onPressed: () => setState(() => _showNotifications = false),
              ),
              const SizedBox(width: 8),
              const Text(
                "Notifications Center",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _notifications.length,
            separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF0E0DA)),
            itemBuilder: (context, idx) {
              final n = _notifications[idx];
              return Container(
                color: n["unread"] ? const Color(0xFFFFE4EC).withOpacity(0.2) : Colors.transparent,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(top: 6, right: 12),
                      decoration: BoxDecoration(
                        color: n["unread"] ? BloomColors.primary : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n["title"], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D1B14))),
                          const SizedBox(height: 2),
                          Text(n["body"], style: const TextStyle(fontSize: 12, color: Color(0xFFA89B94))),
                          const SizedBox(height: 4),
                          Text(n["time"], style: const TextStyle(fontSize: 10, color: Color(0xFFA89B94))),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
