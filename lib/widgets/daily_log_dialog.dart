import 'package:flutter/material.dart';
import '../theme/bloom_theme.dart';
import '../models/daily_log.dart';
import '../state/bloom_state.dart';

class DailyLogDialog extends StatefulWidget {
  final BloomState state;
  final String date;

  const DailyLogDialog({Key? key, required this.state, required this.date})
      : super(key: key);

  @override
  State<DailyLogDialog> createState() => _DailyLogDialogState();
}

class _DailyLogDialogState extends State<DailyLogDialog> {
  late DailyLog _log;
  final TextEditingController _notesController = TextEditingController();

  final List<_SymptomOption> _availableSymptoms = const [
    _SymptomOption("Cramps", Icons.bolt_rounded),
    _SymptomOption("Bloating", Icons.blur_circular_rounded),
    _SymptomOption("Headache", Icons.psychology_alt_rounded),
    _SymptomOption("Mood Swings", Icons.mood_rounded),
    _SymptomOption("Fatigue", Icons.battery_2_bar_rounded),
    _SymptomOption("Cravings", Icons.icecream_rounded),
    _SymptomOption("Back Pain", Icons.accessibility_new_rounded),
    _SymptomOption("Acne", Icons.face_retouching_natural_rounded),
    _SymptomOption("Nausea", Icons.sick_rounded),
    _SymptomOption("Insomnia", Icons.bedtime_rounded),
    _SymptomOption("Tender Breasts", Icons.favorite_rounded),
    _SymptomOption("Dizziness", Icons.blur_on_rounded),
  ];

  final List<_FlowOption> _flowOptions = const [
    _FlowOption("spotting", "Spotting", 22),
    _FlowOption("light", "Light", 28),
    _FlowOption("medium", "Medium", 34),
    _FlowOption("heavy", "Heavy", 40),
  ];

  @override
  void initState() {
    super.initState();
    _log = widget.state.getDailyLog(widget.date);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _saveLog() {
    widget.state.addOrUpdateDailyLog(_log);
    Navigator.pop(context);
  }

  void _addNote(String text) {
    if (text.isEmpty) return;
    setState(() {
      _log = _log.copyWith(notes: [
        ..._log.notes,
        NoteEntry(text: text, timestamp: DateTime.now().toIso8601String())
      ]);
    });
    _notesController.clear();
  }

  void _removeNote(int index) {
    setState(() {
      final newNotes = List<NoteEntry>.from(_log.notes);
      newNotes.removeAt(index);
      _log = _log.copyWith(notes: newNotes);
    });
  }

  String _formatTime(String isoTime) {
    final t = DateTime.parse(isoTime);
    int h = t.hour;
    String ampm = h >= 12 ? "PM" : "AM";
    if (h == 0) h = 12;
    if (h > 12) h -= 12;
    String m = t.minute.toString().padLeft(2, '0');
    return "$h:$m $ampm";
  }

  Widget _buildPeriodSection() {
    if (!_log.isPeriodDay) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Period Day ${_log.periodDayNumber}",
          style: const TextStyle(
            fontFamily: 'Outfit',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: BloomColors.primary,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          "Flow Level",
          style: TextStyle(
            fontFamily: 'Outfit',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D1B14),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _flowOptions.map((opt) {
            final isSel = _log.flow == opt.id;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _log = _log.copyWith(flow: opt.id);
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 70,
                height: 80,
                decoration: BoxDecoration(
                  color: isSel ? const Color(0xFFFFE4EC) : const Color(0xFFF9F6F4),
                  border: Border.all(
                    color: isSel ? BloomColors.primary : const Color(0xFFF0E0DA),
                    width: isSel ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.water_drop_rounded,
                      color: isSel ? BloomColors.primary : const Color(0xFFA89B94),
                      size: opt.size,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      opt.label,
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 12,
                        fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                        color: isSel ? BloomColors.primary : const Color(0xFFA89B94),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Pain Level",
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D1B14),
              ),
            ),
            Text(
              "${_log.painLevel ?? 0}/10",
              style: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: BloomColors.primary,
              ),
            ),
          ],
        ),
        Slider(
          value: (_log.painLevel ?? 0).toDouble(),
          min: 0,
          max: 10,
          activeColor: BloomColors.primary,
          inactiveColor: const Color(0xFFF0E0DA),
          onChanged: (val) {
            setState(() {
              _log = _log.copyWith(painLevel: val.round());
            });
          },
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSymptomsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Symptoms",
          style: TextStyle(
            fontFamily: 'Outfit',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D1B14),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: _availableSymptoms.map((sym) {
            final isSel = _log.symptoms.contains(sym.label);
            return GestureDetector(
              onTap: () {
                setState(() {
                  final newSymptoms = List<String>.from(_log.symptoms);
                  if (isSel) {
                    newSymptoms.remove(sym.label);
                  } else {
                    newSymptoms.add(sym.label);
                  }
                  _log = _log.copyWith(symptoms: newSymptoms);
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSel ? const Color(0xFFFFE4EC) : const Color(0xFFF9F6F4),
                  border: Border.all(
                    color: isSel ? BloomColors.primary : const Color(0xFFF0E0DA),
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      sym.icon,
                      size: 16,
                      color: isSel ? BloomColors.primary : const Color(0xFFA89B94),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      sym.label,
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 13,
                        fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                        color: isSel ? BloomColors.primary : const Color(0xFF2D1B14),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Notes Timeline",
          style: TextStyle(
            fontFamily: 'Outfit',
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D1B14),
          ),
        ),
        const SizedBox(height: 12),
        if (_log.notes.isNotEmpty) ...[
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _log.notes.length,
            itemBuilder: (context, index) {
              final note = _log.notes[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F6F4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF0E0DA)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatTime(note.timestamp),
                      style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: BloomColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        note.text,
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 14,
                          color: Color(0xFF2D1B14),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _removeNote(index),
                      child: const Icon(Icons.close, size: 16, color: Color(0xFFA89B94)),
                    )
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _notesController,
                style: const TextStyle(fontFamily: 'Outfit', fontSize: 14),
                decoration: InputDecoration(
                  hintText: "Add a note for this day...",
                  hintStyle: const TextStyle(color: Color(0xFFA89B94)),
                  filled: true,
                  fillColor: const Color(0xFFF9F6F4),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFF0E0DA)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFF0E0DA)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: BloomColors.primary),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onSubmitted: _addNote,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              decoration: const BoxDecoration(
                color: BloomColors.primary,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: () => _addNote(_notesController.text),
              ),
            )
          ],
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE5D5CE),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 12,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Daily Log (${widget.date})",
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D1B14),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Color(0xFFA89B94)),
                        onPressed: () => Navigator.pop(context),
                      )
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  _buildPeriodSection(),
                  _buildSymptomsSection(),
                  const SizedBox(height: 24),
                  _buildNotesSection(),
                  
                  const SizedBox(height: 40),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _saveLog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BloomColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Save Daily Log",
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SymptomOption {
  final String label;
  final IconData icon;
  const _SymptomOption(this.label, this.icon);
}

class _FlowOption {
  final String id;
  final String label;
  final double size;
  const _FlowOption(this.id, this.label, this.size);
}
