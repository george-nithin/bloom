import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';
import '../../../state/bloom_state.dart';
import '../../../widgets/bloom_dialog.dart';
import 'package:provider/provider.dart';

class BestieSettingsView extends StatefulWidget {
  final VoidCallback onGroupDissolved;

  const BestieSettingsView({
    Key? key,
    required this.onGroupDissolved}) : super(key: key);

  @override
  State<BestieSettingsView> createState() => _BestieSettingsViewState();
}

class _BestieSettingsViewState extends State<BestieSettingsView> {
  bool _membersCanInvite = true;
  bool _membersCanCreateEvents = true;
  bool _membersCanEditShoppingList = true;
  bool _membersCanShareLocation = true;
  bool _membersCanSeeCycle = true;
  bool _membersCanSeeWeight = false;

  final List<String> _admins = ["Nithin"];
  final List<String> _members = ["Nancy", "Ashley", "Sara", "John", "Mia", "Zara", "Lily"];

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Settings Label
          const Text(
            "GROUP PERMISSIONS (OWNER)",
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFA89B94), letterSpacing: 1.2),
          ),
          const SizedBox(height: 12),

          // Permissions switches
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFF0E0DA)),
            ),
            child: Column(
              children: [
                _buildPermissionSwitch("Members can invite others", _membersCanInvite, (v) => setState(() => _membersCanInvite = v)),
                const Divider(height: 24, color: Color(0xFFF0E0DA)),
                _buildPermissionSwitch("Members can create events", _membersCanCreateEvents, (v) => setState(() => _membersCanCreateEvents = v)),
                const Divider(height: 24, color: Color(0xFFF0E0DA)),
                _buildPermissionSwitch("Members can edit shopping lists", _membersCanEditShoppingList, (v) => setState(() => _membersCanEditShoppingList = v)),
                const Divider(height: 24, color: Color(0xFFF0E0DA)),
                _buildPermissionSwitch("Members can share live location", _membersCanShareLocation, (v) => setState(() => _membersCanShareLocation = v)),
                const Divider(height: 24, color: Color(0xFFF0E0DA)),
                _buildPermissionSwitch("Members can see cycle metrics", _membersCanSeeCycle, (v) => setState(() => _membersCanSeeCycle = v)),
                const Divider(height: 24, color: Color(0xFFF0E0DA)),
                _buildPermissionSwitch("Members can see weight metrics", _membersCanSeeWeight, (v) => setState(() => _membersCanSeeWeight = v)),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Transfer Ownership
          const Text("MANAGEMENT", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFA89B94), letterSpacing: 1.2)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showTransferOwnershipDialog(context),
              icon: const Icon(Icons.swap_horiz_rounded),
              label: const Text("Transfer Ownership", style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFF0E6),
                foregroundColor: const Color(0xFFF4A261),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Leave / Dissolve Actions
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showLeaveConfirmPopup(context),
              icon: const Icon(Icons.logout_rounded),
              label: const Text("Leave Group", style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFF0F3),
                foregroundColor: const Color(0xFFE85D75),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showDeleteConfirmPopup(context),
              icon: const Icon(Icons.delete_forever_rounded),
              label: const Text("Dissolve & Delete Group", style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFDE8E8),
                foregroundColor: const Color(0xFFD94F4F),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionSwitch(String label, bool val, Function(bool) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF2D1B14))),
        Switch(
          value: val,
          activeThumbColor: BloomColors.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }

  void _showTransferOwnershipDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return BloomDialog(
          icon: Icons.workspace_premium_rounded,
          iconColor: const Color(0xFFC752A5),
          title: "Transfer Ownership",
          description: "Select a member to transfer ownership of the Bestie Circle:",
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: _members.map((m) {
              return ListTile(
                title: Text(m),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Ownership transferred successfully to $m! 👑")),
                  );
                },
              );
            }).toList(),
          ),
          secondaryButtonLabel: "Cancel",
          onSecondaryPressed: () => Navigator.pop(context),
        );
      },
    );
  }

  void _showLeaveConfirmPopup(BuildContext context) {
    showBloomDialog(
      context: context,
      icon: Icons.exit_to_app_rounded,
      iconColor: const Color(0xFFFF7E98),
      title: "Leave Bestie Group?",
      description:
          "Leaving this Bestie Group will remove shared reminders, calendars, locations, chats, events, and shopping lists.\n\nYou'll need another invite to rejoin.",
      secondaryButtonLabel: "Stay",
      onSecondaryPressed: () => Navigator.pop(context),
      primaryButtonLabel: "Leave",
      onPrimaryPressed: () {
        Navigator.pop(context);
        widget.onGroupDissolved();
      },
    );
  }

  void _showDeleteConfirmPopup(BuildContext context) {
    showBloomDialog(
      context: context,
      icon: Icons.delete_forever_rounded,
      iconColor: const Color(0xFFFF7E98),
      title: "Dissolve Bestie Group?",
      description:
          "Are you sure you want to permanently dissolve this Bestie Circle? This action cannot be undone, and will delete the group for all members.",
      secondaryButtonLabel: "Cancel",
      onSecondaryPressed: () => Navigator.pop(context),
      primaryButtonLabel: "Dissolve",
      onPrimaryPressed: () {
        Navigator.pop(context);
        widget.onGroupDissolved();
      },
    );
  }
}
