import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import '../../../theme/bloom_theme.dart';
import '../../../state/bloom_state.dart';
import 'package:provider/provider.dart';

class BestieOnboardingView extends StatefulWidget {
  final Function(String groupName, String emoji, String code) onGroupCreated;
  final Function(String code) onGroupJoined;

  const BestieOnboardingView({
    Key? key,
    required this.onGroupCreated,
    required this.onGroupJoined}) : super(key: key);

  @override
  State<BestieOnboardingView> createState() => _BestieOnboardingViewState();
}

class _BestieOnboardingViewState extends State<BestieOnboardingView> {
  int _currentScreen = 1; // 1: Empty State, 2: Create Group, 3: Success, 4: Join Group
  
  // Create Group Form
  final _createFormKey = GlobalKey<FormState>();
  final _groupNameController = TextEditingController(text: "Weekend Queens");
  String _selectedEmoji = "🌸";
  bool _isInviteOnly = true;
  int _maxMembers = 10;

  // Generated Info
  String _generatedGroupId = "";
  String _generatedInviteCode = "";

  // Join Group Form
  final _joinController = TextEditingController();
  String? _joinError;

  // Sent Invites List (Mock)
  final List<Map<String, dynamic>> _sentInvites = [
    {"name": "Nancy", "status": "Waiting", "time": "12 min ago"},
    {"name": "Ashley", "status": "Waiting", "time": "2 hrs ago"},
  ];

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    switch (_currentScreen) {
      case 1:
        return _buildEmptyState();
      case 2:
        return _buildCreateGroup();
      case 3:
        return _buildSuccessState();
      case 4:
        return _buildJoinGroup();
      default:
        return _buildEmptyState();
    }
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE4EC).withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: const Text(
              "❤️",
              style: TextStyle(fontSize: 72),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            "Life is better together",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2D1B14),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "Create a private Bestie Circle to sync cycle calendars, share location, coordinate shopping lists, and stay connected with your inner circle.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: Color(0xFFA89B94),
            ),
          ),
          const SizedBox(height: 48),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _currentScreen = 2;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: BloomColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: const Text(
              "Create Bestie Group",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () {
              setState(() {
                _currentScreen = 4;
              });
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Color(0xFF2D1B14),
              side: const BorderSide(color: Color(0xFFF0E0DA), width: 1.5),
              minimumSize: const Size(double.infinity, 54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text(
              "Join Existing Group",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateGroup() {
    final suggestions = ["Weekend Queens", "Gym Bros", "Travel Gang", "Bloom Girls"];
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _createFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                  onPressed: () => setState(() => _currentScreen = 1),
                ),
                const SizedBox(width: 8),
                const Text(
                  "Create Bestie Group",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2D1B14)),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Name
            const Text("Group Name", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14))),
            const SizedBox(height: 8),
            TextFormField(
              controller: _groupNameController,
              validator: (v) => v == null || v.isEmpty ? "Please enter a group name" : null,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "Enter name...",
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFF0E0DA))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: BloomColors.primary)),
              ),
            ),
            const SizedBox(height: 12),
            
            // Suggestions
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: suggestions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  return ChoiceChip(
                    label: Text(suggestions[idx]),
                    selected: _groupNameController.text == suggestions[idx],
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _groupNameController.text = suggestions[idx];
                        });
                      }
                    },
                    selectedColor: const Color(0xFFFFE4EC),
                    backgroundColor: Colors.white,
                    side: BorderSide(color: const Color(0xFFF0E0DA)),
                    labelStyle: TextStyle(color: const Color(0xFF2D1B14), fontSize: 12),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Emoji
            const Text("Group Emoji (Optional)", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14))),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ["🌸", "👯‍♀️", "🍕", "✈️", "🏋️‍♀️", "🤰"].map((emoji) {
                final isSelected = emoji == _selectedEmoji;
                return GestureDetector(
                  onTap: () => setState(() => _selectedEmoji = emoji),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFFFE4EC) : Colors.white,
                      border: Border.all(color: isSelected ? BloomColors.primary : const Color(0xFFF0E0DA), width: 1.5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(emoji, style: const TextStyle(fontSize: 20)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Privacy
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF0E0DA)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text("Invite Only", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D1B14))),
                          SizedBox(height: 2),
                          Text("Only approved members can join", style: TextStyle(fontSize: 11, color: Color(0xFFA89B94))),
                        ],
                      ),
                      Switch(
                        value: _isInviteOnly,
                        activeThumbColor: BloomColors.primary,
                        onChanged: (v) => setState(() => _isInviteOnly = v),
                      ),
                    ],
                  ),
                  const Divider(height: 24, color: Color(0xFFF0E0DA)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Maximum Members", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D1B14))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE4EC),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text("$_maxMembers Members", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: BloomColors.primary)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: () {
                if (_createFormKey.currentState?.validate() ?? false) {
                  final code = "BESTIE-${_generateRandomCode(5)}";
                  final gid = "BG-${_generateRandomCode(6)}";
                  setState(() {
                    _generatedGroupId = gid;
                    _generatedInviteCode = code;
                    _currentScreen = 3;
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text("Continue", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessState() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text("🎉", style: TextStyle(fontSize: 72)),
          const SizedBox(height: 16),
          const Text(
            "Bestie Circle Created!",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF2D1B14)),
          ),
          const SizedBox(height: 8),
          Text(
            "Your group \"${_groupNameController.text}\" is ready to roll.",
            style: const TextStyle(color: Color(0xFFA89B94), fontSize: 14),
          ),
          const SizedBox(height: 32),

          // Code Container
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF0E0DA)),
            ),
            child: Column(
              children: [
                const Text("INVITE CODE", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFA89B94), letterSpacing: 1.2)),
                const SizedBox(height: 8),
                Text(
                  _generatedInviteCode,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: BloomColors.primary, letterSpacing: 1.5),
                ),
                const SizedBox(height: 16),
                Container(
                  width: 140,
                  height: 140,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFF0E0DA)),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Image.network(
                    "https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=$_generatedInviteCode",
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _generatedInviteCode));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Invite code copied! 🌸")),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18, color: BloomColors.primary),
                      label: const Text("Copy Code", style: TextStyle(color: BloomColors.primary, fontWeight: FontWeight.bold)),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: "Join my Bestie Group on Bloom! Code: $_generatedInviteCode"));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Link copied to clipboard! 🌸")),
                        );
                      },
                      icon: const Icon(Icons.share_rounded, size: 18, color: BloomColors.primary),
                      label: const Text("Share Link", style: TextStyle(color: BloomColors.primary, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          ElevatedButton(
            onPressed: () {
              widget.onGroupCreated(_groupNameController.text, _selectedEmoji, _generatedInviteCode);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6BCB9B),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: const Text("Launch Circle 🚀", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 24),
          
          // Sent Invites Log
          const Align(
            alignment: Alignment.centerLeft,
            child: Text("Pending Invitations", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D1B14))),
          ),
          const SizedBox(height: 10),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _sentInvites.length,
            itemBuilder: (context, idx) {
              final invite = _sentInvites[idx];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF0E0DA)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(invite["name"], style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2D1B14))),
                        Text("Sent ${invite["time"]}", style: const TextStyle(fontSize: 11, color: Color(0xFFA89B94))),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0E6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(invite["status"], style: const TextStyle(color: Color(0xFFF4A261), fontSize: 10, fontWeight: FontWeight.bold)),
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

  Widget _buildJoinGroup() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                onPressed: () => setState(() => _currentScreen = 1),
              ),
              const SizedBox(width: 8),
              const Text(
                "Join Bestie Group",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2D1B14)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            "Enter Invite Code",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2D1B14)),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _joinController,
                  decoration: InputDecoration(
                    hintText: "BESTIE-XXXXX",
                    errorText: _joinError,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFF0E0DA))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: BloomColors.primary)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                icon: const Icon(Icons.qr_code_scanner_rounded, color: BloomColors.primary),
                onPressed: () {
                  // Mock scan QR
                  _joinController.text = "BESTIE-BLOOM9";
                },
              ),
            ],
          ),
          const SizedBox(height: 32),

          ElevatedButton(
            onPressed: () {
              final code = _joinController.text.trim().toUpperCase();
              if (code.isEmpty) {
                setState(() => _joinError = "Please enter an invite code");
                return;
              }
              // Validation
              if (code == "FULL") {
                setState(() => _joinError = "Group is full! (Max 10 members)");
              } else if (code == "DELETED") {
                setState(() => _joinError = "Group has been dissolved");
              } else {
                // If user is already in a group, show leave confirm popup
                if (context.read<BloomState>().squadGroupId != null) {
                  _showAlreadyInGroupPopup(context, code);
                } else {
                  widget.onGroupJoined(code);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: BloomColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 54),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: const Text("Join Group", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showAlreadyInGroupPopup(BuildContext context, String code) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Join another Bestie Circle?", style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text("You can only belong to one Bestie Group at a time. Joining this group will:"),
              SizedBox(height: 12),
              Text("• Leave your current group"),
              Text("• Delete your current group if you're the owner"),
              Text("• Remove all pending invitations"),
              Text("• Stop location and group reminders"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                widget.onGroupJoined(code);
              },
              style: ElevatedButton.styleFrom(backgroundColor: BloomColors.primary),
              child: const Text("Join New Group", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  String _generateRandomCode(int len) {
    final r = Random();
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return List.generate(len, (_) => chars[r.nextInt(chars.length)]).join();
  }
}
