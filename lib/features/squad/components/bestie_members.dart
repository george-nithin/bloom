import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';
import '../../../state/bloom_state.dart';
import 'package:provider/provider.dart';

class BestieMembersView extends StatefulWidget {

  const BestieMembersView({
    Key? key}) : super(key: key);

  @override
  State<BestieMembersView> createState() => _BestieMembersViewState();
}

class _BestieMembersViewState extends State<BestieMembersView> {
  Map<String, dynamic>? _selectedMember;
  final TextEditingController _nicknameController = TextEditingController();

  // Mock list of members
  final List<Map<String, dynamic>> _members = [
    {
      "id": "1",
      "realName": "Nancy Adams",
      "nickname": "🌸 Sleepy Panda",
      "role": "Owner",
      "status": "Busy 🍕",
      "location": "📍 Nearby (300m away)",
      "joined": "Joined Since: July 2025",
      "visibility": "Visible",
      "avatarColor": 0xFFE85D75,
      "stats": {"weight": "58.4 kg", "cycle": "Menstrual Phase • Day 2", "sharedCount": 14, "events": 8}
    },
    {
      "id": "2",
      "realName": "Ashley Green",
      "nickname": "🍕 Food Queen",
      "role": "Member",
      "status": "Online",
      "location": "📍 2.5 km away",
      "joined": "Joined Since: Aug 2025",
      "visibility": "Visible",
      "avatarColor": 0xFFF4A261,
      "stats": {"weight": "62.0 kg", "cycle": "Follicular Phase • Day 8", "sharedCount": 21, "events": 12}
    },
    {
      "id": "3",
      "realName": "Sara Connor",
      "nickname": "🦋 Tiny Monster",
      "role": "Member",
      "status": "Away",
      "location": "📍 Nearby (1.2 km away)",
      "joined": "Joined Since: Sept 2025",
      "visibility": "Hidden",
      "avatarColor": 0xFFB07FD4,
      "stats": {"weight": "55.2 kg", "cycle": "Hidden", "sharedCount": 8, "events": 4}
    },
  ];

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    if (_selectedMember != null) {
      return _buildMemberProfile(_selectedMember!);
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "BESTIE CIRCLE MEMBERS",
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFA89B94), letterSpacing: 1.2),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _members.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, idx) {
              final m = _members[idx];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedMember = m;
                    _nicknameController.text = m["nickname"];
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFF0E0DA)),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Color(m["avatarColor"]),
                        child: Text(
                          m["realName"].substring(0, 2).toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        m["nickname"],
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D1B14)),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE4EC),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          m["role"],
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: BloomColors.primary),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        m["status"],
                        style: const TextStyle(fontSize: 11, color: Color(0xFFA89B94)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMemberProfile(Map<String, dynamic> member) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                onPressed: () => setState(() => _selectedMember = null),
              ),
              const SizedBox(width: 8),
              const Text("Member Profile", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14))),
            ],
          ),
          const SizedBox(height: 24),

          // Main Card
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 46,
                  backgroundColor: Color(member["avatarColor"]),
                  child: Text(
                    member["realName"].substring(0, 2).toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(member["nickname"], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14))),
                    const SizedBox(width: 6),
                    IconButton(
                      icon: const Icon(Icons.edit_note_rounded, color: BloomColors.primary),
                      onPressed: () => _showEditNicknameDialog(context),
                    ),
                  ],
                ),
                Text(member["realName"], style: const TextStyle(fontSize: 14, color: Color(0xFFA89B94))),
                Text(member["joined"], style: const TextStyle(fontSize: 12, color: Color(0xFFA89B94))),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Shared Stats
          const Text("Shared Statistics", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D1B14))),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF0E0DA)),
            ),
            child: Column(
              children: [
                _buildStatRow("Current Cycle", member["stats"]["cycle"]),
                const Divider(height: 24, color: Color(0xFFF0E0DA)),
                _buildStatRow("Weight Trend", member["stats"]["weight"]),
                const Divider(height: 24, color: Color(0xFFF0E0DA)),
                _buildStatRow("Products Shared", "${member["stats"]["sharedCount"]} Products"),
                const Divider(height: 24, color: Color(0xFFF0E0DA)),
                _buildStatRow("Events Joined", "${member["stats"]["events"]} Outings"),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Location
          const Text("Live Location", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D1B14))),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F5F0),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF6BCB9B).withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.my_location_rounded, color: Color(0xFF6BCB9B)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    member["location"],
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFFA89B94), fontSize: 13)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF2D1B14))),
      ],
    );
  }

  void _showEditNicknameDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Bestie Nickname", style: TextStyle(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: _nicknameController,
            decoration: InputDecoration(
              hintText: "Enter custom nickname...",
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _selectedMember!["nickname"] = _nicknameController.text;
                });
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: BloomColors.primary),
              child: const Text("Save", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
