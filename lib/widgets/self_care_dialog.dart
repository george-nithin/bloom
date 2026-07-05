import '../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import '../models/self_care_log.dart';
import '../state/bloom_state.dart';

class AddSelfCareDialog extends StatefulWidget {
  final BloomState state;

  const AddSelfCareDialog({Key? key, required this.state}) : super(key: key);

  @override
  State<AddSelfCareDialog> createState() => _AddSelfCareDialogState();
}

class _AddSelfCareDialogState extends State<AddSelfCareDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String _category = 'custom';
  double _frequencyDays = 7.0;

  final List<Map<String, dynamic>> _categories = [
    {'id': 'face', 'label': 'Face Care', 'icon': Icons.face_retouching_natural, 'color': BloomColors.primary},
    {'id': 'hair', 'label': 'Hair Care', 'icon': Icons.spa, 'color': BloomColors.gradientBottom},
    {'id': 'nail', 'label': 'Nails', 'icon': Icons.brush, 'color': Color(0xFFB07FD4)},
    {'id': 'body', 'label': 'Body Care', 'icon': Icons.bathtub, 'color': Color(0xFF6BCB9B)},
    {'id': 'workout', 'label': 'Workout', 'icon': Icons.directions_run, 'color': Color(0xFF6B9FD4)},
    {'id': 'custom', 'label': 'Other', 'icon': Icons.star, 'color': Color(0xFFA89B94)},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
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
              "Schedule a Self-Care Routine",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2D1B14),
              ),
            ),
            const SizedBox(height: 14),

            // Category selector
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

            // Routine name
            const Text(
              "ROUTINE NAME",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA89B94),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 14,
                color: Color(0xFF2D1B14),
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "e.g., hair oiling, skin mask, hydration...",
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

            // Repeat frequency slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "REPEAT FREQUENCY (DAYS)",
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFA89B94),
                  ),
                ),
                Text(
                  "Every ${_frequencyDays.round()} days",
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: BloomColors.primary,
                  ),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: BloomColors.primary,
                inactiveTrackColor: const Color(0xFFF0E0DA),
                thumbColor: BloomColors.primary,
                overlayColor: BloomColors.primary.withOpacity(0.2),
                trackHeight: 3,
              ),
              child: Slider(
                value: _frequencyDays,
                min: 1.0,
                max: 30.0,
                onChanged: (val) {
                  setState(() {
                    _frequencyDays = val;
                  });
                },
              ),
            ),
            const SizedBox(height: 14),

            // Notes
            const Text(
              "ROUTINE NOTES",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA89B94),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _notesController,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 13,
                color: Color(0xFF2D1B14),
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "optional instructions, product name...",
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
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                final name = _nameController.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("What routine are we doing, bestie?")),
                  );
                  return;
                }

                final todayStr = DateTime.now().toIso8601String().split("T")[0];
                final freq = _frequencyDays.round();
                final dueStr = DateTime.now().add(Duration(days: freq)).toIso8601String().split("T")[0];

                final activity = SelfCareLog(
                  id: "sc_${DateTime.now().millisecondsSinceEpoch}",
                  activityName: name,
                  category: _category,
                  lastDone: todayStr,
                  nextDue: dueStr,
                  frequencyDays: freq,
                  photoUrls: [],
                  notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
                );

                widget.state.addOrUpdateSelfCareLog(activity);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
              ),
              child: const Text(
                "Save Routine",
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
