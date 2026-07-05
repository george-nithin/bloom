import '../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import '../models/shared_event.dart';
import '../state/bloom_state.dart';

class AddEventDialog extends StatefulWidget {
  final BloomState state;

  const AddEventDialog({Key? key, required this.state}) : super(key: key);

  @override
  State<AddEventDialog> createState() => _AddEventDialogState();
}

class _AddEventDialogState extends State<AddEventDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _locController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  String _category = 'outing';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);

  final List<Map<String, dynamic>> _categories = [
    {'id': 'spa', 'label': 'Spa/Pamper', 'icon': Icons.spa, 'color': BloomColors.primary},
    {'id': 'dinner', 'label': 'Dinner/Brunch', 'icon': Icons.restaurant, 'color': BloomColors.gradientBottom},
    {'id': 'movie', 'label': 'Movie Night', 'icon': Icons.movie, 'color': Color(0xFF6B9FD4)},
    {'id': 'shopping', 'label': 'Shopping', 'icon': Icons.shopping_bag, 'color': Color(0xFFB07FD4)},
    {'id': 'outing', 'label': 'Outing/Walk', 'icon': Icons.directions_walk, 'color': Color(0xFF6BCB9B)},
    {'id': 'custom', 'label': 'Other', 'icon': Icons.star, 'color': Color(0xFFA89B94)},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _locController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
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

  String _formatDate(DateTime d) {
    return "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";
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
              "Plan a Squad Outing",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2D1B14),
              ),
            ),
            const SizedBox(height: 14),

            // Category Chips
            const Text(
              "EVENT CATEGORY",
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

            // Outing Title
            const Text(
              "OUTING TITLE",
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
                hintText: "e.g., Spa day at Bliss, Pizza dinner...",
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

            // Date & Time pickers row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "DATE",
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFA89B94),
                        ),
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: _pickDate,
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
                                dateStr,
                                style: const TextStyle(fontFamily: 'Outfit', fontSize: 13, color: Color(0xFF2D1B14)),
                              ),
                              const Icon(Icons.calendar_today, size: 16, color: BloomColors.primary),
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

            // Location
            const Text(
              "LOCATION (OPTIONAL)",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA89B94),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _locController,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 13,
                color: Color(0xFF2D1B14),
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "e.g., Central Park, Starbucks on 5th...",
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

            // Notes
            const Text(
              "OUTING DETAILS / NOTES (OPTIONAL)",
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
              maxLines: 2,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 13,
                color: Color(0xFF2D1B14),
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "What are the plans, besties?",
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
                final title = _titleController.text.trim();
                if (title.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("What are we planning, bestie?")),
                  );
                  return;
                }

                final event = SharedEvent(
                  id: "ev_${DateTime.now().millisecondsSinceEpoch}",
                  group_id: widget.state.squadGroupId ?? "group1",
                  creator_id: widget.state.currentUser?.id ?? "You",
                  title: title,
                  category: _category,
                  event_date: dateStr,
                  event_time: timeStr,
                  location: _locController.text.trim().isNotEmpty ? _locController.text.trim() : null,
                  notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
                  attachment_urls: const [],
                  created_at: DateTime.now().toIso8601String(),
                  responses: const {},
                );

                widget.state.addSharedEvent(event);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
              ),
              child: const Text(
                "Post to Squad",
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
