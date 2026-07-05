import '../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/bestie.dart';
import '../models/shared_event.dart';
import '../models/reminder.dart';
import '../state/bloom_state.dart';
import 'package:url_launcher/url_launcher.dart';

class EditNameDialog extends StatefulWidget {
  final BloomState state;

  const EditNameDialog({Key? key, required this.state}) : super(key: key);

  @override
  State<EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<EditNameDialog> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.state.name;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _getInitials(String name) {
    if (name.isEmpty) return "?";
    final parts = name.split(" ");
    String res = "";
    for (var part in parts) {
      if (part.isNotEmpty) res += part[0];
    }
    return res.toUpperCase().substring(0, res.length.clamp(0, 2));
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.state.currentUser;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 10,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      decoration: const BoxDecoration(
        color: BloomColors.scaffoldBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 40,
              height: 5,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: const Color(0xFFF0E0DA),
                borderRadius: BorderRadius.circular(2.5),
              ),
            ),
          ),
          
          // Profile Header Area
          Center(
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [BloomColors.primary, BloomColors.gradientBottom],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: BloomColors.primary.withOpacity(0.2),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _getInitials(widget.state.name),
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.state.name.isNotEmpty ? widget.state.name : "Bestie",
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2D1B14),
                  ),
                ),
                Text(
                  user != null ? "Google Connected" : "Guest Account",
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: user != null ? const Color(0xFF6BCB9B) : const Color(0xFFA89B94),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Card: Level and Streaks (Gamification)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [BloomColors.primary, BloomColors.gradientBottom],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: BloomColors.primary.withOpacity(0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "LEVEL ${widget.state.level}",
                      style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Icon(Icons.star, color: Colors.white, size: 20),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: (widget.state.xp % 100) / 100.0,
                    backgroundColor: Colors.white.withOpacity(0.3),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${widget.state.xp % 100} / 100 XP to next level",
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 10,
                        color: Colors.white.withOpacity(0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "Level up rewards unlocked! 🌸",
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 9,
                        color: Colors.white.withOpacity(0.8),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Card: Display Name Editor
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: BloomColors.primary.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "YOUR DISPLAY NAME",
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFA89B94),
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 14,
                    color: Color(0xFF2D1B14),
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: BloomColors.scaffoldBg,
                    hintText: "Enter your name, bestie",
                    hintStyle: const TextStyle(color: Color(0xFFE0D0C8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: Color(0xFFF0E0DA), width: 1.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: BloomColors.primary, width: 1.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    final newName = _nameController.text.trim();
                    if (newName.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Enter a name, bestie")),
                      );
                      return;
                    }
                    widget.state.updateName(newName);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Name updated successfully!")),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 44),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text(
                    "Save Name",
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Card: Notification Settings
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: BloomColors.primary.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: SwitchListTile(
              title: const Text(
                "Push Notifications",
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D1B14),
                ),
              ),
              subtitle: const Text(
                "Receive reminders and squad updates",
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 11,
                  color: Color(0xFFA89B94),
                ),
              ),
              value: widget.state.notificationsEnabled,
              activeColor: BloomColors.primary,
              contentPadding: EdgeInsets.zero,
              onChanged: (bool value) {
                widget.state.updateNotificationsEnabled(value);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(value ? "Notifications enabled! 🌸" : "Notifications paused 🤫")),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Card: Google Sync Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: BloomColors.primary.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "GOOGLE SYNC STATUS",
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFA89B94),
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 10),
                if (user != null) ...[
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Color(0xFFECFDF5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.link, color: Color(0xFF10B981), size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.email ?? "Connected",
                              style: const TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 13,
                                color: Color(0xFF2D1B14),
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Text(
                              "Backing up logs dynamically",
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 11,
                                color: Color(0xFFA89B94),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      widget.state.signOut();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Signed out of Google")),
                      );
                    },
                    icon: const Icon(Icons.logout, size: 16),
                    label: const Text(
                      "Sign Out of Google",
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFF0F3),
                      foregroundColor: BloomColors.primary,
                      minimumSize: const Size(double.infinity, 44),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ] else ...[
                  const Text(
                    "Sign in with Google to sync your journals, custom hardcover themes, and period history.",
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 12,
                      color: Color(0xFFA89B94),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: () {
                      widget.state.signInWithGoogle();
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.login, size: 16),
                    label: const Text(
                      "Sign In with Google",
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFF0F3),
                      foregroundColor: BloomColors.primary,
                      minimumSize: const Size(double.infinity, 44),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class ShareSquadDialog extends StatelessWidget {
  const ShareSquadDialog({Key? key}) : super(key: key);

  void _sharePlatform(BuildContext context, String platform) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Opening $platform, go invite the squad!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    const link = "https://bloom.app/join/squad-xyz123";
    
    return Container(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 24),
      decoration: const BoxDecoration(
        color: BloomColors.scaffoldBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 32,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFF0E0DA),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const Text(
            "Share the Vibe",
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2D1B14),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Send this to your besties so they can join the squad",
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: 12,
              color: Color(0xFFA89B94),
            ),
          ),
          const SizedBox(height: 18),
          
          // Social buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildShareButton(context, "WhatsApp", Icons.chat, const Color(0xFF25D366)),
              _buildShareButton(context, "Instagram", Icons.camera_alt, const Color(0xFFE1306C)),
              _buildShareButton(context, "Snapchat", Icons.snapchat, const Color(0xFFFFFC00), labelColor: Colors.black87),
              _buildShareButton(context, "X", Icons.close, const Color(0xFF000000)),
            ],
          ),
          const SizedBox(height: 18),

          const Text(
            "OR COPY THE LINK",
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFFA89B94),
            ),
          ),
          const SizedBox(height: 6),
          
          // Copy box
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFF0E0DA), width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: 11),
                    child: Text(
                      link,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 12,
                        color: Color(0xFF2D1B14),
                      ),
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Clipboard.setData(const ClipboardData(text: link));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Link copied to clipboard, bestie!")),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BloomColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                  child: const Text(
                    "Copy",
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFFFFE4EC),
              foregroundColor: BloomColors.primary,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
            ),
            child: const Text(
              "Done",
              style: TextStyle(fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShareButton(BuildContext context, String name, IconData icon, Color color, {Color? labelColor}) {
    return GestureDetector(
      onTap: () => _sharePlatform(context, name),
      child: Container(
        width: 70,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFF0E0DA)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 5),
            Text(
              name,
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: labelColor ?? const Color(0xFFA89B94),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EventDetailsDialog extends StatelessWidget {
  final SharedEvent event;
  final BloomState state;

  const EventDetailsDialog({Key? key, required this.event, required this.state}) : super(key: key);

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
      default: return Icons.event;
    }
  }

  @override
  Widget build(BuildContext context) {
    final evColor = _parseHexColor(event.color);
    final evBg = _parseHexColor(event.bg);
    final user = state.currentUser;
    final userId = user?.id ?? "You";
    final myResponse = event.responses[userId] ?? "invited";

    // Build RSVP list
    List<Widget> rsvpWidgets = [];
    if (state.friends.isEmpty) {
      rsvpWidgets.add(
        const Text(
          "No other members in the squad yet.",
          style: TextStyle(fontFamily: 'Outfit', fontSize: 11, color: Color(0xFFA89B94)),
        ),
      );
    } else {
      for (var f in state.friends) {
        final status = event.responses[f.id] ?? "invited";
        
        IconData statusIcon = Icons.help_outline;
        Color statusColor = const Color(0xFFA89B94);
        if (status == "going") {
          statusIcon = Icons.check_circle;
          statusColor = const Color(0xFF6BCB9B);
        } else if (status == "maybe") {
          statusIcon = Icons.help;
          statusColor = BloomColors.gradientBottom;
        } else if (status == "declined") {
          statusIcon = Icons.cancel;
          statusColor = const Color(0xFFD94F4F);
        }

        rsvpWidgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 6.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  f.name,
                  style: const TextStyle(fontFamily: 'Outfit', fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
                ),
                Row(
                  children: [
                    Text(
                      status.toUpperCase(),
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.bold, color: statusColor),
                    ),
                    const SizedBox(width: 4),
                    Icon(statusIcon, size: 14, color: statusColor),
                  ],
                ),
              ],
            ),
          ),
        );
      }
    }

    return Container(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 24),
      decoration: const BoxDecoration(
        color: BloomColors.scaffoldBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 32,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0E0DA),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            Text(
              event.title,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2D1B14),
              ),
            ),
            const SizedBox(height: 12),

            // Date & Time Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF0E0DA)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: evBg, borderRadius: BorderRadius.circular(10)),
                    child: Icon(_mapIcon(event.icon), color: evColor, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.date,
                          style: const TextStyle(fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Time: ${event.event_time.substring(0, 5)}",
                          style: const TextStyle(fontFamily: 'Outfit', fontSize: 11, color: Color(0xFFA89B94)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (event.location != null && event.location!.isNotEmpty) ...[
              const Text(
                "LOCATION",
                style: TextStyle(fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFFA89B94)),
              ),
              const SizedBox(height: 4),
              Text(
                event.location!,
                style: const TextStyle(fontFamily: 'Outfit', fontSize: 13, color: Color(0xFF2D1B14)),
              ),
              const SizedBox(height: 12),
            ],

            if (event.notes != null && event.notes!.isNotEmpty) ...[
              const Text(
                "NOTES",
                style: TextStyle(fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFFA89B94)),
              ),
              const SizedBox(height: 4),
              Text(
                event.notes!,
                style: const TextStyle(fontFamily: 'Outfit', fontSize: 12, color: Color(0xFF2D1B14), height: 1.4),
              ),
              const SizedBox(height: 12),
            ],

            const Text(
              "SQUAD RSVPS",
              style: TextStyle(fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFA89B94)),
            ),
            const SizedBox(height: 6),
            ...rsvpWidgets,
            const SizedBox(height: 18),

            const Text(
              "YOUR RSVP",
              style: TextStyle(fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFA89B94)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      state.respondToEvent(event.id, 'going');
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.check, size: 14, color: myResponse == 'going' ? Colors.white : const Color(0xFF6BCB9B)),
                    label: const Text("Going", style: TextStyle(fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: myResponse == 'going' ? const Color(0xFF6BCB9B) : Colors.white,
                      foregroundColor: myResponse == 'going' ? Colors.white : const Color(0xFF6BCB9B),
                      side: const BorderSide(color: Color(0xFF6BCB9B), width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      state.respondToEvent(event.id, 'maybe');
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.help_outline, size: 14, color: myResponse == 'maybe' ? Colors.white : BloomColors.gradientBottom),
                    label: const Text("Maybe", style: TextStyle(fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: myResponse == 'maybe' ? BloomColors.gradientBottom : Colors.white,
                      foregroundColor: myResponse == 'maybe' ? Colors.white : BloomColors.gradientBottom,
                      side: const BorderSide(color: BloomColors.gradientBottom, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      state.respondToEvent(event.id, 'declined');
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.close, size: 14, color: myResponse == 'declined' ? Colors.white : const Color(0xFFD94F4F)),
                    label: const Text("No", style: TextStyle(fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: myResponse == 'declined' ? const Color(0xFFD94F4F) : Colors.white,
                      foregroundColor: myResponse == 'declined' ? Colors.white : const Color(0xFFD94F4F),
                      side: const BorderSide(color: Color(0xFFD94F4F), width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AddFriendDialog extends StatefulWidget {
  final BloomState state;

  const AddFriendDialog({Key? key, required this.state}) : super(key: key);

  @override
  State<AddFriendDialog> createState() => _AddFriendDialogState();
}

class _AddFriendDialogState extends State<AddFriendDialog> {
  final TextEditingController _friendController = TextEditingController();

  @override
  void dispose() {
    _friendController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 10,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: BloomColors.scaffoldBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 32,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFF0E0DA),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const Text(
            "Add a Bestie",
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2D1B14),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            "THEIR NAME",
            style: TextStyle(
              fontFamily: 'Outfit',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFFA89B94),
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _friendController,
            style: const TextStyle(
              fontFamily: 'Outfit',
              fontSize: 14,
              color: Color(0xFF2D1B14),
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              hintText: "what's their name?",
              hintStyle: const TextStyle(color: Color(0xFFE0D0C8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Color(0xFFF0E0DA), width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: BloomColors.primary, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () {
              final n = _friendController.text.trim();
              if (n.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("what's their name tho")),
                );
                return;
              }
              final activeCt = widget.state.friends.where((f) => f.on).length;
              if (activeCt >= 5) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("squad is full, max 5 besties")),
                );
                return;
              }
              final duplicate = widget.state.friends.any(
                (f) => f.name.toLowerCase() == n.toLowerCase(),
              );
              if (duplicate) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("they're already in the squad")),
                );
                return;
              }

              final colors = ["#E85D75", "#F4A261", "#6BCB9B", "#6B9FD4", "#B07FD4"];
              final color = colors[activeCt % colors.length];
              
              final bestie = Bestie(
                id: "f${DateTime.now().millisecondsSinceEpoch}",
                name: n,
                color: color,
                status: "just joined",
                st: "good",
                on: true,
              );
              
              widget.state.addBestie(bestie);
              Navigator.pop(context, n);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: BloomColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
            ),
            child: const Text(
              "Send Squad Invite",
              style: TextStyle(fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFFFFE4EC),
              foregroundColor: BloomColors.primary,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
            ),
            child: const Text(
              "Maybe Later",
              style: TextStyle(fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class AddReminderDialog extends StatefulWidget {
  final BloomState state;

  const AddReminderDialog({Key? key, required this.state}) : super(key: key);

  @override
  State<AddReminderDialog> createState() => _AddReminderDialogState();
}

class _AddReminderDialogState extends State<AddReminderDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  String _category = 'custom';
  String _repeatInterval = 'daily';
  TimeOfDay _selectedTime = const TimeOfDay(hour: 8, minute: 0);

  final List<Map<String, dynamic>> _categories = [
    {'id': 'water', 'label': 'Water', 'icon': Icons.local_drink, 'color': Color(0xFF6B9FD4)},
    {'id': 'medicine', 'label': 'Medicine', 'icon': Icons.medical_services, 'color': Color(0xFFD94F4F)},
    {'id': 'self_care', 'label': 'Self Care', 'icon': Icons.spa, 'color': BloomColors.primary},
    {'id': 'exercise', 'label': 'Workout', 'icon': Icons.directions_run, 'color': Color(0xFF6BCB9B)},
    {'id': 'custom', 'label': 'Other', 'icon': Icons.alarm, 'color': Color(0xFFA89B94)},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeStr = "${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}:00";
    
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 10,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: BloomColors.scaffoldBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 32,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0E0DA),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              "Schedule a Reminder",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2D1B14),
              ),
            ),
            const SizedBox(height: 14),
            
            // Category Buttons
            const Text(
              "CATEGORY",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA89B94),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 54,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, idx) {
                  final cat = _categories[idx];
                  final isSelected = _category == cat['id'];
                  final Color itemColor = cat['color'];
                  
                  return GestureDetector(
                    onTap: () => setState(() => _category = cat['id']),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8, bottom: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? itemColor.withOpacity(0.12) : Colors.white,
                        border: Border.all(
                          color: isSelected ? itemColor : const Color(0xFFF0E0DA),
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        children: [
                          Icon(cat['icon'], color: isSelected ? itemColor : const Color(0xFFA89B94), size: 16),
                          const SizedBox(width: 6),
                          Text(
                            cat['label'],
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? itemColor : const Color(0xFFA89B94),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
  
            // Repeat Interval & Time Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "REPEAT INTERVAL",
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFA89B94),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: const Color(0xFFF0E0DA), width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _repeatInterval,
                            isExpanded: true,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _repeatInterval = val;
                                });
                              }
                            },
                            items: const [
                              DropdownMenuItem(value: 'once', child: Text("Once", style: TextStyle(fontFamily: 'Outfit', fontSize: 13))),
                              DropdownMenuItem(value: 'daily', child: Text("Daily", style: TextStyle(fontFamily: 'Outfit', fontSize: 13))),
                              DropdownMenuItem(value: 'weekly', child: Text("Weekly", style: TextStyle(fontFamily: 'Outfit', fontSize: 13))),
                              DropdownMenuItem(value: 'monthly', child: Text("Monthly", style: TextStyle(fontFamily: 'Outfit', fontSize: 13))),
                              DropdownMenuItem(value: 'yearly', child: Text("Yearly", style: TextStyle(fontFamily: 'Outfit', fontSize: 13))),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "TIME",
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFA89B94),
                        ),
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: _pickTime,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: const Color(0xFFF0E0DA), width: 2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _selectedTime.format(context),
                                style: const TextStyle(fontFamily: 'Outfit', fontSize: 13, color: Color(0xFF2D1B14)),
                              ),
                              const Icon(Icons.access_time, size: 16, color: BloomColors.primary),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
  
            const Text(
              "TITLE",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA89B94),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _titleController,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 14,
                color: Color(0xFF2D1B14),
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "e.g., drink water, log journal...",
                hintStyle: const TextStyle(color: Color(0xFFE0D0C8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFFF0E0DA), width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: BloomColors.primary, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 14),

            const Text(
              "DESCRIPTION",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA89B94),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _descController,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 13,
                color: Color(0xFF2D1B14),
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "optional reminder notes...",
                hintStyle: const TextStyle(color: Color(0xFFE0D0C8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFFF0E0DA), width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: BloomColors.primary, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 18),
            
            ElevatedButton(
              onPressed: () {
                final t = _titleController.text.trim();
                if (t.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("What are we reminding you about, bestie?")),
                  );
                  return;
                }
                
                final reminder = Reminder(
                  id: "rem_${DateTime.now().millisecondsSinceEpoch}",
                  title: t,
                  description: _descController.text.trim().isNotEmpty ? _descController.text.trim() : null,
                  category: _category,
                  repeat_interval: _repeatInterval,
                  scheduled_time: timeStr,
                  notifications_enabled: true,
                  is_active: true,
                  completed_dates: [],
                  skipped_dates: [],
                  missed_dates: [],
                  created_at: DateTime.now().toIso8601String(),
                );
                
                widget.state.addReminder(reminder);
                Navigator.pop(context, t);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
              ),
              child: const Text(
                "Save Reminder",
                style: TextStyle(fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFFFE4EC),
                foregroundColor: BloomColors.primary,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
              ),
              child: const Text(
                "Cancel",
                style: TextStyle(fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class JournalThemeDialog extends StatefulWidget {
  final BloomState state;

  const JournalThemeDialog({Key? key, required this.state}) : super(key: key);

  @override
  State<JournalThemeDialog> createState() => _JournalThemeDialogState();
}

class _JournalThemeDialogState extends State<JournalThemeDialog> {
  late String _selectedThemeId;
  final TextEditingController _bgImageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedThemeId = widget.state.journalThemeId;
    _bgImageController.text = widget.state.journalBgImage ?? '';
  }

  @override
  void dispose() {
    _bgImageController.dispose();
    super.dispose();
  }

  Color _parseHexColor(String hexStr) {
    final hex = hexStr.replaceFirst('#', '');
    return Color(int.parse("FF$hex", radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 10,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: BloomColors.scaffoldBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 32,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0E0DA),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              "Diary Theme & Cover",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2D1B14),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              "choose a hardcover notebook design or add a custom background",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 12,
                color: Color(0xFFA89B94),
              ),
            ),
            const SizedBox(height: 18),

            // Predefined Themes List
            const Text(
              "PRESETS",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA89B94),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 75,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: widget.state.themesDb.length,
                itemBuilder: (context, idx) {
                  final th = widget.state.themesDb[idx];
                  final isSelected = _selectedThemeId == th.id;
                  final coverColor = _parseHexColor(th.coverColor);
                  final pageColor = _parseHexColor(th.pageColor);
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedThemeId = th.id;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 12, top: 4, bottom: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: isSelected ? BloomColors.primary : const Color(0xFFF0E0DA),
                          width: isSelected ? 2.5 : 1.5,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Mini book spine preview
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: coverColor.withOpacity(0.9),
                                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(2)),
                                ),
                              ),
                              Container(
                                width: 14,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: pageColor,
                                  borderRadius: const BorderRadius.horizontal(right: Radius.circular(2)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            th.name,
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 9,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                              color: isSelected ? const Color(0xFF2D1B14) : const Color(0xFFA89B94),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            // Custom Background URL Input
            const Text(
              "CUSTOM BACKGROUND IMAGE URL",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA89B94),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _bgImageController,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 13,
                color: Color(0xFF2D1B14),
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "paste Unsplash or Pinterest direct image URL...",
                hintStyle: const TextStyle(color: Color(0xFFE0D0C8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, size: 16),
                  onPressed: () => _bgImageController.clear(),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFFF0E0DA), width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: BloomColors.primary, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Actions Buttons
            ElevatedButton(
              onPressed: () {
                final customBg = _bgImageController.text.trim();
                widget.state.updateJournalTheme(
                  _selectedThemeId,
                  customBg.isEmpty ? null : customBg,
                );
                Navigator.pop(context, "updated");
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
              ),
              child: const Text(
                "Save Design Preferences",
                style: TextStyle(fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFFFE4EC),
                foregroundColor: BloomColors.primary,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
              ),
              child: const Text(
                "Cancel",
                style: TextStyle(fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductDetailsDialog extends StatefulWidget {
  final CuratedProduct product;
  final BloomState state;

  const ProductDetailsDialog({
    Key? key,
    required this.product,
    required this.state,
  }) : super(key: key);

  @override
  State<ProductDetailsDialog> createState() => _ProductDetailsDialogState();
}

class _ProductDetailsDialogState extends State<ProductDetailsDialog> {
  late CuratedProduct _currentProduct;

  @override
  void initState() {
    super.initState();
    _currentProduct = widget.product;
  }

  IconData _mapIcon(String name) {
    switch (name) {
      case 'spa': return Icons.spa;
      case 'favorite': return Icons.favorite;
      case 'directions_walk': return Icons.directions_walk;
      case 'movie': return Icons.movie;
      case 'restaurant': return Icons.restaurant;
      case 'soap': return Icons.soap;
      case 'auto_awesome': return Icons.auto_awesome;
      case 'face_retouching_natural': return Icons.face_retouching_natural;
      case 'style': return Icons.style;
      case 'weekend': return Icons.weekend;
      default: return Icons.star;
    }
  }

  Future<void> _launchProductUrl(String urlStr) async {
    final Uri url = Uri.parse(urlStr);
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Could not open shop link, bestie")),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to open link")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Phase → accent + hero bg color
    Color accent  = const Color(0xFFFC5C82);
    Color heroBg  = const Color(0xFFFFE4EC);
    if (_currentProduct.phase == 'follicular') {
      accent = const Color(0xFFE8834A); heroBg = const Color(0xFFFFF0E6);
    } else if (_currentProduct.phase == 'ovulation') {
      accent = const Color(0xFF6BCB9B); heroBg = const Color(0xFFE6F5EF);
    } else if (_currentProduct.phase == 'luteal') {
      accent = const Color(0xFFB07FD4); heroBg = const Color(0xFFF0E6FF);
    }

    final similar = widget.state.productsDb
        .where((p) => p.category == _currentProduct.category && p.name != _currentProduct.name)
        .toList();

    final screenH = MediaQuery.of(context).size.height;

    return Container(
      height: screenH * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          // ── HERO ──
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: heroBg,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Icon(_mapIcon(_currentProduct.imagePath), size: 130, color: accent.withOpacity(0.85)),
                      const SizedBox(height: 16),
                      // Page indicator dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(width: 8, height: 8, decoration: BoxDecoration(color: accent, shape: BoxShape.circle)),
                          const SizedBox(width: 5),
                          Container(width: 8, height: 8, decoration: BoxDecoration(color: accent.withOpacity(0.25), shape: BoxShape.circle)),
                          const SizedBox(width: 5),
                          Container(width: 8, height: 8, decoration: BoxDecoration(color: accent.withOpacity(0.25), shape: BoxShape.circle)),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
                // Back + phase badge overlay
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 38, height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
                            ),
                            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: Color(0xFF2D1B14)),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _currentProduct.suitability.contains(':')
                                ? _currentProduct.suitability.split(':').last.trim()
                                : _currentProduct.suitability,
                            style: TextStyle(fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.w700, color: accent),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            widget.state.toggleSavedProduct(_currentProduct.name);
                            setState(() {}); // refresh dialog state
                          },
                          child: Container(
                            width: 38, height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              shape: BoxShape.circle,
                              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
                            ),
                            child: Icon(
                              widget.state.savedProductIds.contains(_currentProduct.name)
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              size: 18,
                              color: widget.state.savedProductIds.contains(_currentProduct.name)
                                  ? const Color(0xFFFC5C82)
                                  : const Color(0xFFA89B94),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── INFO CARD ──
          Expanded(
            flex: 6,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Brand
                    Text(
                      _currentProduct.brand.toUpperCase(),
                      style: const TextStyle(fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.w700,
                        letterSpacing: 1.4, color: Color(0xFFA89B94)),
                    ),
                    const SizedBox(height: 4),
                    // Name
                    Text(
                      _currentProduct.name,
                      style: const TextStyle(fontFamily: 'Outfit', fontSize: 22, fontWeight: FontWeight.w800,
                        color: Color(0xFF2D1B14), height: 1.2),
                    ),
                    const SizedBox(height: 10),
                    // Description
                    Text(
                      _currentProduct.description,
                      style: const TextStyle(fontFamily: 'Outfit', fontSize: 13, color: Color(0xFF8A7A74), height: 1.55),
                    ),
                    const SizedBox(height: 16),

                    // Price row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _currentProduct.price,
                          style: TextStyle(fontFamily: 'Outfit', fontSize: 28, fontWeight: FontWeight.w900, color: accent),
                        ),
                        const SizedBox(width: 6),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 5),
                          child: Text('only',
                            style: TextStyle(fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.w500, color: accent.withOpacity(0.8))),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Stars + buyer avatars
                    Row(
                      children: [
                        ...List.generate(5, (i) => Icon(
                          i < 4 ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: const Color(0xFFFFC107), size: 18,
                        )),
                        const SizedBox(width: 6),
                        const Text('(28)', style: TextStyle(fontFamily: 'Outfit', fontSize: 12, color: Color(0xFFA89B94))),
                        const Spacer(),
                        SizedBox(
                          width: 76, height: 28,
                          child: Stack(
                            children: List.generate(3, (i) => Positioned(
                              left: i * 22.0,
                              child: Container(
                                width: 28, height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                  color: [const Color(0xFFFC5C82), const Color(0xFF9D4EDD), const Color(0xFFF4A261)][i],
                                ),
                                child: Center(child: Text(['A','S','M'][i],
                                  style: const TextStyle(fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white))),
                              ),
                            )),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Info pills
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      _PillChip(label: _currentProduct.skinType, icon: Icons.face_retouching_natural, accent: accent),
                      _PillChip(
                        label: _currentProduct.whoItIsFor.length > 42
                            ? '${_currentProduct.whoItIsFor.substring(0, 42)}…'
                            : _currentProduct.whoItIsFor,
                        icon: Icons.people_rounded, accent: accent),
                    ]),
                    const SizedBox(height: 24),

                    // Similar picks
                    if (similar.isNotEmpty) ...[
                      const Text('SIMILAR PICKS', style: TextStyle(fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.w800,
                        letterSpacing: 1.2, color: Color(0xFFA89B94))),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 76,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: similar.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (ctx, i) {
                            final item = similar[i];
                            Color sa = const Color(0xFFFC5C82), sb = const Color(0xFFFFE4EC);
                            if (item.phase == 'follicular') { sa = const Color(0xFFE8834A); sb = const Color(0xFFFFF0E6); }
                            else if (item.phase == 'ovulation') { sa = const Color(0xFF6BCB9B); sb = const Color(0xFFE6F5EF); }
                            else if (item.phase == 'luteal') { sa = const Color(0xFFB07FD4); sb = const Color(0xFFF0E6FF); }
                            return GestureDetector(
                              onTap: () => setState(() => _currentProduct = item),
                              child: Container(
                                width: 160, padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: sb.withOpacity(0.5), borderRadius: BorderRadius.circular(14), border: Border.all(color: sb)),
                                child: Row(children: [
                                  Icon(_mapIcon(item.imagePath), color: sa, size: 26),
                                  const SizedBox(width: 8),
                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                                    Text(item.brand, style: TextStyle(fontFamily: 'Outfit', fontSize: 9, color: sa, fontWeight: FontWeight.w700)),
                                    Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF2D1B14), height: 1.2)),
                                  ])),
                                ]),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Add to Bag CTA
                    GestureDetector(
                      onTap: () => _launchProductUrl(_currentProduct.url),
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFC5C82),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [BoxShadow(color: const Color(0xFFFC5C82).withOpacity(0.38), blurRadius: 18, offset: const Offset(0, 7))],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.shopping_bag_rounded, color: Colors.white, size: 22),
                            SizedBox(width: 10),
                            Text('Add to bag', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                          ],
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
    );
  }
}

// ── Info pill chip ──
class _PillChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color accent;
  const _PillChip({required this.label, required this.icon, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEFE8F5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: accent),
          const SizedBox(width: 5),
          Flexible(child: Text(label, style: const TextStyle(fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF2D1B14)))),
        ],
      ),
    );
  }
}

class DailySuggestions {
  final String songTitle;
  final String songArtist;
  final String songUrl;
  final CuratedProduct bestProduct;
  final String newProductTitle;
  final String newProductBrand;
  final String newProductDesc;
  final String newProductPrice;
  final String newProductUrl;
  final String reviewText;
  final String reviewerName;

  DailySuggestions({
    required this.songTitle,
    required this.songArtist,
    required this.songUrl,
    required this.bestProduct,
    required this.newProductTitle,
    required this.newProductBrand,
    required this.newProductDesc,
    required this.newProductPrice,
    required this.newProductUrl,
    required this.reviewText,
    required this.reviewerName,
  });
}

class DailySuggestionsDialog extends StatefulWidget {
  final BloomState state;

  const DailySuggestionsDialog({Key? key, required this.state}) : super(key: key);

  @override
  State<DailySuggestionsDialog> createState() => _DailySuggestionsDialogState();
}

class _DailySuggestionsDialogState extends State<DailySuggestionsDialog> {

  IconData _mapIcon(String name) {
    switch (name) {
      case 'spa': return Icons.spa;
      case 'favorite': return Icons.favorite;
      case 'directions_walk': return Icons.directions_walk;
      case 'movie': return Icons.movie;
      case 'restaurant': return Icons.restaurant;
      case 'soap': return Icons.soap;
      case 'auto_awesome': return Icons.auto_awesome;
      case 'face_retouching_natural': return Icons.face_retouching_natural;
      case 'style': return Icons.style;
      case 'weekend': return Icons.weekend;
      default: return Icons.star;
    }
  }

  String _getNormalizedPhase(String rawPhase) {
    final upper = rawPhase.toUpperCase();
    if (upper.contains("PERIOD")) return "period";
    if (upper.contains("FOLLICULAR") || upper.contains("BUILDING")) return "follicular";
    if (upper.contains("OVULATION")) return "ovulation";
    if (upper.contains("LUTEAL")) return "luteal";
    return "ovulation"; // fallback
  }

  DailySuggestions _getSuggestions(String phase) {
    // Get matching product from catalog
    final product = CURATED_PRODUCTS.firstWhere(
      (p) => p.phase == phase,
      orElse: () => CURATED_PRODUCTS.first,
    );

    switch (phase) {
      case 'period':
        return DailySuggestions(
          songTitle: "cardigan",
          songArtist: "Taylor Swift",
          songUrl: "https://open.spotify.com/search/cardigan%20taylor%20swift",
          bestProduct: product,
          newProductTitle: "Holographic pH Lip Oil",
          newProductBrand: "Dewy Muse",
          newProductDesc: "A high-shine lip oil that reacts to your lips' natural pH to create a perfect custom rose tint.",
          newProductPrice: r"$15.00",
          newProductUrl: "https://www.sephora.com",
          reviewText: "The Centella Moisturizer has literally saved my skin this week. My period redness is completely gone!",
          reviewerName: "Mia",
        );
      case 'follicular':
        return DailySuggestions(
          songTitle: "Espresso",
          songArtist: "Sabrina Carpenter",
          songUrl: "https://open.spotify.com/search/espresso%20sabrina%20carpenter",
          bestProduct: product,
          newProductTitle: "Watermelon Glow Drops",
          newProductBrand: "Dewy Muse",
          newProductDesc: "A niacinamide-infused highlighting serum that delivers a dewy skin glow without mica or glitter.",
          newProductPrice: r"$24.00",
          newProductUrl: "https://www.sephora.com",
          reviewText: "The Vitamin C Serum combined with my follicular energy boost has made my skin look glassy and flawless.",
          reviewerName: "Lily",
        );
      case 'ovulation':
        return DailySuggestions(
          songTitle: "Cruel Summer",
          songArtist: "Taylor Swift",
          songUrl: "https://open.spotify.com/search/cruel%20summer%20taylor%20swift",
          bestProduct: product,
          newProductTitle: "Liquid Silk Body Highlighter",
          newProductBrand: "Dewy Muse",
          newProductDesc: "A weightless body gel-serum that gives a gorgeous sun-kissed bronzy glow for high-vibe nights out.",
          newProductPrice: r"$28.00",
          newProductUrl: "https://www.sephora.com",
          reviewText: "The Rose Soap smells so luxurious! I've been pampering myself with it daily during my ovulation peak.",
          reviewerName: "Zara",
        );
      case 'luteal':
      default:
        return DailySuggestions(
          songTitle: "Good Luck, Babe!",
          songArtist: "Chappell Roan",
          songUrl: "https://open.spotify.com/search/good%20luck%20babe%20chappell%20roan",
          bestProduct: product,
          newProductTitle: "Acne Healing Dot Patches",
          newProductBrand: "Dewy Muse",
          newProductDesc: "Hydrocolloid stickers infused with salicylic acid to flatten PMS blemishes overnight.",
          newProductPrice: r"$12.00",
          newProductUrl: "https://www.sephora.com",
          reviewText: "The Clay Mask is a total lifesaver for my pre-period chin breakouts. Highly recommend!",
          reviewerName: "Mia",
        );
    }
  }

  Future<void> _launchUrl(String urlStr) async {
    final Uri url = Uri.parse(urlStr);
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Could not open link, bestie")),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to open link")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rawPhase = widget.state.cycInfo().phase;
    final normalized = _getNormalizedPhase(rawPhase);
    final suggestions = _getSuggestions(normalized);

    // Map phase colors
    Color themeColor = BloomColors.primary;
    Color themeBg = const Color(0xFFFFE4EC);
    if (normalized == 'follicular') {
      themeColor = BloomColors.gradientBottom;
      themeBg = const Color(0xFFFFF0E6);
    } else if (normalized == 'ovulation') {
      themeColor = const Color(0xFF6BCB9B);
      themeBg = const Color(0xFFE6F5F0);
    } else if (normalized == 'luteal') {
      themeColor = const Color(0xFFB07FD4);
      themeBg = const Color(0xFFF0E6FF);
    }

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 10,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: BloomColors.scaffoldBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 32,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0E0DA),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            // Header
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: themeBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.auto_awesome, color: themeColor, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Bestie's Suggestions",
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2D1B14),
                        ),
                      ),
                      Text(
                        "Today's picks synced for your: ${rawPhase.toLowerCase()}",
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 11,
                          color: Color(0xFFA89B94),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 1. Song of the Day (Cassette style card)
            const Text(
              "TODAY'S MOOD TRACK",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Color(0xFFA89B94),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFF0E0DA)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: themeBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.music_note, color: themeColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          suggestions.songTitle,
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D1B14),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          suggestions.songArtist,
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 10.5,
                            color: Color(0xFFA89B94),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.play_circle_fill, color: themeColor, size: 36),
                    onPressed: () => _launchUrl(suggestions.songUrl),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 2. Best Product Match (Phase suitability)
            const Text(
              "CYCLE MATCH PRODUCT",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Color(0xFFA89B94),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFF0E0DA)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: themeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _mapIcon(suggestions.bestProduct.imagePath),
                      color: themeColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          suggestions.bestProduct.brand.toUpperCase(),
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFA89B94),
                          ),
                        ),
                        Text(
                          suggestions.bestProduct.name,
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D1B14),
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: () {
                            Navigator.pop(context); // close sheet
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (ctx) => ProductDetailsDialog(
                                product: suggestions.bestProduct,
                                state: widget.state,
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: themeColor,
                            side: BorderSide(color: themeColor, width: 1.5),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text("View Details", style: TextStyle(fontSize: 10)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 3. New Product in Town
            const Text(
              "NEW PRODUCT IN TOWN",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Color(0xFFA89B94),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFF0E0DA)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE4EC),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          "TRENDING",
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: BloomColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    suggestions.newProductBrand.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 8.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFA89B94),
                    ),
                  ),
                  Text(
                    suggestions.newProductTitle,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D1B14),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    suggestions.newProductDesc,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 11,
                      height: 1.4,
                      color: Color(0xFFA89B94),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        suggestions.newProductPrice,
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF2D1B14),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _launchUrl(suggestions.newProductUrl),
                        icon: const Icon(Icons.open_in_new, size: 10),
                        label: const Text("View Store", style: TextStyle(fontSize: 10)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: BloomColors.primary,
                          side: const BorderSide(color: BloomColors.primary, width: 1.5),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 4. Bestie Review Quote Bubble
            const Text(
              "NEW PRODUCT REVIEW",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Color(0xFFA89B94),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: BloomColors.scaffoldBg,
                border: Border.all(color: const Color(0xFFF0E0DA)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [BloomColors.primary, BloomColors.gradientBottom],
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          "B",
                          style: TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "${suggestions.reviewerName} (Your Squad Bestie)",
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D1B14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "“${suggestions.reviewText}”",
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                      color: Color(0xFF2D1B14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
              ),
              child: const Text(
                "Got it, Bestie!",
                style: TextStyle(fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
