import '../theme/bloom_theme.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import '../state/bloom_state.dart';

/// Generates a random UUID v4 compatible with Supabase's uuid column type.
String _generateUuid() {
  final rng = Random.secure();
  final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
  bytes[8] = (bytes[8] & 0x3f) | 0x80; // variant bits
  String hex(int n) => n.toRadixString(16).padLeft(2, '0');
  return '${hex(bytes[0])}${hex(bytes[1])}${hex(bytes[2])}${hex(bytes[3])}'
      '-${hex(bytes[4])}${hex(bytes[5])}'
      '-${hex(bytes[6])}${hex(bytes[7])}'
      '-${hex(bytes[8])}${hex(bytes[9])}'
      '-${hex(bytes[10])}${hex(bytes[11])}${hex(bytes[12])}${hex(bytes[13])}${hex(bytes[14])}${hex(bytes[15])}';
}

class JournalDialog extends StatefulWidget {
  final BloomState state;

  const JournalDialog({
    Key? key,
    required this.state,
  }) : super(key: key);

  @override
  State<JournalDialog> createState() => _JournalDialogState();
}

class _JournalDialogState extends State<JournalDialog> {
  DateTime _selectedDate = DateTime.now();
  String _selectedEmotion = "happy";
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();
  String _selectedWeather = "Sunny";

  final List<Map<String, String>> _emotions = [
    {"id": "happy", "label": "Slaying", "emoji": "🤩", "color": "#F4A261", "bg": "#FFF0E6"},
    {"id": "sad", "label": "In My Feels", "emoji": "🥺", "color": "#6B9FD4", "bg": "#E8F0F8"},
    {"id": "anxious", "label": "Overthinking", "emoji": "🤯", "color": "#E85D75", "bg": "#FFE4EC"},
    {"id": "calm", "label": "Peaceful Era", "emoji": "😌", "color": "#6BCB9B", "bg": "#E6F5F0"},
    {"id": "angry", "label": "Big Mad", "emoji": "😡", "color": "#D94F4F", "bg": "#FDE8E8"},
    {"id": "tired", "label": "Burnt Out", "emoji": "🥱", "color": "#A89B94", "bg": "#F0ECE8"},
    {"id": "love", "label": "Obsessed", "emoji": "😍", "color": "#E85D75", "bg": "#FFE4EC"},
    {"id": "confident", "label": "Main Character", "emoji": "💅", "color": "#F4A261", "bg": "#FFF0E6"},
  ];

  final List<Map<String, String>> _weatherOptions = [
    {"id": "Sunny", "emoji": "☀️"},
    {"id": "Rainy", "emoji": "🌧️"},
    {"id": "Cloudy", "emoji": "☁️"},
    {"id": "Windy", "emoji": "💨"},
    {"id": "Snowy", "emoji": "❄️"},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _locationController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: BloomColors.primary,
              onPrimary: Colors.white,
              onSurface: Color(0xFF2D1B14),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Color _parseHexColor(String hexStr) {
    final hex = hexStr.replaceFirst('#', '');
    return Color(int.parse("FF$hex", radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = _selectedDate.toIso8601String().split("T")[0];
    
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
            // Handle bar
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
              "Spill Your Diary Vibe",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF2D1B14),
              ),
            ),
            const SizedBox(height: 14),

            // Date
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
                      style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 14,
                        color: Color(0xFF2D1B14),
                      ),
                    ),
                    const Icon(Icons.calendar_today, size: 16, color: BloomColors.primary),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Vibe Check (Emotions Row)
            const Text(
              "VIBE CHECK",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA89B94),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 75,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _emotions.length,
                itemBuilder: (context, idx) {
                  final em = _emotions[idx];
                  final isSelected = _selectedEmotion == em['id'];
                  final emBg = _parseHexColor(em['bg']!);
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedEmotion = em['id']!;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 10, top: 4, bottom: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : Colors.transparent,
                        border: Border.all(
                          color: isSelected ? const Color(0xFF2D1B14) : Colors.transparent,
                          width: 2.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: emBg,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              em['emoji']!,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            em['label']!,
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 8,
                              fontWeight: FontWeight.w600,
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
            const SizedBox(height: 14),

            // Weather & Location Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "WEATHER",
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
                            value: _selectedWeather,
                            isExpanded: true,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedWeather = val;
                                });
                              }
                            },
                            items: _weatherOptions.map((w) {
                              return DropdownMenuItem(
                                value: w['id'],
                                child: Text("${w['emoji']} ${w['id']}", style: const TextStyle(fontFamily: 'Outfit', fontSize: 13)),
                              );
                            }).toList(),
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
                        "LOCATION",
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFA89B94),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _locationController,
                        style: const TextStyle(fontFamily: 'Outfit', fontSize: 13, color: Color(0xFF2D1B14)),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          hintText: "e.g. Starbucks",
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
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Tags Field
            const Text(
              "TAGS (COMMA SEPARATED)",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA89B94),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _tagsController,
              style: const TextStyle(fontFamily: 'Outfit', fontSize: 13, color: Color(0xFF2D1B14)),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "e.g. vent, manifest, gratitude",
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

            // Title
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
                hintText: "what's the headline, bestie?",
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

            // Spill It
            const Text(
              "SPILL IT",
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
              maxLines: 4,
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 14,
                color: Color(0xFF2D1B14),
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: "this is your safe space, no judgment here...",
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

            // Buttons
            ElevatedButton(
              onPressed: () {
                final t = _titleController.text.trim();
                final d = _descController.text.trim();
                if (t.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Give it a title, bestie")),
                  );
                  return;
                }
                if (d.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Spill something, even a little")),
                  );
                  return;
                }

                final List<String> tagsList = _tagsController.text.trim().isNotEmpty
                    ? _tagsController.text.split(',').map((s) => s.trim().toLowerCase()).where((s) => s.isNotEmpty).toList()
                    : [];

                final entry = JournalEntry(
                  id: _generateUuid(),
                  date: dateStr,
                  mood: _selectedEmotion,
                  title: t,
                  desc: d,
                  photo_urls: [],
                  voice_note_url: null,
                  tags: tagsList,
                  weather: _selectedWeather,
                  location: _locationController.text.trim().isNotEmpty ? _locationController.text.trim() : null,
                );
                widget.state.addJournalEntryV2(entry);
                Navigator.pop(context, "saved");
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                foregroundColor: Colors.white,
                shadowColor: BloomColors.primary.withOpacity(0.25),
                elevation: 4,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
              ),
              child: const Text(
                "Save to My Diary",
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
