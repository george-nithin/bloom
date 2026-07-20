import 'package:flutter/material.dart';
import '../services/hydration_state.dart';
import '../models/hydration_models.dart';

class HydrationSettingsScreen extends StatefulWidget {
  final HydrationState hydrationState;

  const HydrationSettingsScreen({Key? key, required this.hydrationState}) : super(key: key);

  @override
  State<HydrationSettingsScreen> createState() => _HydrationSettingsScreenState();
}

class _HydrationSettingsScreenState extends State<HydrationSettingsScreen> {
  late bool _remindersEnabled;
  late int _reminderIntervalMinutes;
  late int _defaultCupSizeMl;
  late TextEditingController _goalController;

  @override
  void initState() {
    super.initState();
    final settings = widget.hydrationState.settings;
    _remindersEnabled = settings.remindersEnabled;
    _reminderIntervalMinutes = settings.reminderIntervalMinutes;
    _defaultCupSizeMl = settings.defaultCupSizeMl;
    _goalController = TextEditingController(text: settings.customGoalMl?.toString() ?? widget.hydrationState.today.recommendedGoalMl.toString());
  }

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  void _saveSettings() {
    final customGoal = int.tryParse(_goalController.text.trim());
    final updated = HydrationSettings(
      customGoalMl: customGoal,
      defaultCupSizeMl: _defaultCupSizeMl,
      remindersEnabled: _remindersEnabled,
      reminderIntervalMinutes: _reminderIntervalMinutes,
    );
    widget.hydrationState.updateSettings(updated);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        title: const Text('Hydration Settings', style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          TextButton(
            onPressed: _saveSettings,
            child: const Text('Save', style: TextStyle(color: Color(0xFF4A34E8), fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            "Target Goal",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _goalController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Daily Target (ml)",
              border: OutlineInputBorder(),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Color(0xFF4A34E8))),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Leave blank or match the recommended goal to let Bloom automatically adjust it based on your cycle and pregnancy.",
            style: TextStyle(color: Colors.black54, fontSize: 13),
          ),
          const SizedBox(height: 40),
          const Text(
            "Reminders",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Enable Reminders'),
            subtitle: const Text('Get notified to drink water'),
            value: _remindersEnabled,
            activeThumbColor: const Color(0xFF4A34E8),
            onChanged: (val) {
              setState(() {
                _remindersEnabled = val;
              });
            },
            contentPadding: EdgeInsets.zero,
          ),
          if (_remindersEnabled) ...[
            const SizedBox(height: 16),
            const Text("Reminder Interval"),
            Slider(
              value: _reminderIntervalMinutes.toDouble(),
              min: 30,
              max: 240,
              divisions: 7,
              activeColor: const Color(0xFF4A34E8),
              label: "${_reminderIntervalMinutes ~/ 60}h ${_reminderIntervalMinutes % 60}m",
              onChanged: (val) {
                setState(() {
                  _reminderIntervalMinutes = val.toInt();
                });
              },
            ),
            Center(child: Text("Every ${_reminderIntervalMinutes ~/ 60}h ${_reminderIntervalMinutes % 60 == 0 ? '' : '${_reminderIntervalMinutes % 60}m'}")),
          ],
          const SizedBox(height: 40),
          const Text(
            "Preferences",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
          const SizedBox(height: 16),
          ListTile(
            title: const Text("Default Cup Size"),
            subtitle: Text("$_defaultCupSizeMl ml"),
            contentPadding: EdgeInsets.zero,
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Show cup size picker
            },
          ),
        ],
      ),
    );
  }
}
