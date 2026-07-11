import os

hub_code = """import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../state/bloom_state.dart';
import '../models/pregnancy_models.dart';
import 'pregnancy_session_details_screen.dart';

class PregnancyHubScreen extends StatefulWidget {
  final BloomState state;
  const PregnancyHubScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<PregnancyHubScreen> createState() => _PregnancyHubScreenState();
}

class _PregnancyHubScreenState extends State<PregnancyHubScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Fetch latest data if needed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.state.fetchPregnancyDataFromSupabase();
    });
  }

  int _calculatePregnancyWeek() {
    if (widget.state.pregnancyStartDate == null) return 0;
    final diff = _selectedDate.difference(widget.state.pregnancyStartDate!).inDays;
    return diff >= 0 ? (diff ~/ 7) : 0;
  }

  int _calculatePregnancyDay() {
    if (widget.state.pregnancyStartDate == null) return 0;
    final diff = _selectedDate.difference(widget.state.pregnancyStartDate!).inDays;
    return diff >= 0 ? (diff % 7) : 0;
  }

  @override
  Widget build(BuildContext context) {
    bool isPregnant = widget.state.isPregnant;
    int week = _calculatePregnancyWeek();
    int day = _calculatePregnancyDay();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0E6), // Soft peach background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Pregnancy Hub",
          style: GoogleFonts.outfit(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          Switch(
            value: isPregnant,
            activeColor: const Color(0xFFFF7E98),
            onChanged: (val) async {
              if (val) {
                final DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now().subtract(const Duration(days: 300)),
                  lastDate: DateTime.now(),
                  helpText: 'Select First Day of Last Period',
                );
                if (pickedDate != null) {
                  await widget.state.updatePregnancyState(true, pickedDate);
                }
              } else {
                await widget.state.updatePregnancyState(false, null);
              }
              setState(() {});
            },
          )
        ],
      ),
      body: !isPregnant
          ? _buildNotPregnantState()
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildCalendarStrip(),
                  const SizedBox(height: 20),
                  _buildBabyGrowthInfo(week, day),
                  const SizedBox(height: 24),
                  _buildActionCards(context),
                  const SizedBox(height: 24),
                  _buildKnowledgeBase(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildNotPregnantState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.favorite_border, size: 80, color: Color(0xFFFF7E98)),
          const SizedBox(height: 16),
          Text(
            "Pregnancy Tracker is Off",
            style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            "Toggle the switch above if you are expecting!",
            style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarStrip() {
    return Container(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 14,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          final date = DateTime.now().subtract(Duration(days: 7 - index));
          bool isSelected = date.year == _selectedDate.year &&
              date.month == _selectedDate.month &&
              date.day == _selectedDate.day;

          return GestureDetector(
            onTap: () => setState(() => _selectedDate = date),
            child: Container(
              width: 50,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFF7E98) : Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: isSelected ? Colors.transparent : Colors.grey[300]!),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('E').format(date)[0],
                    style: GoogleFonts.outfit(
                      color: isSelected ? Colors.white : Colors.grey[500],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${date.day}",
                    style: GoogleFonts.outfit(
                      color: isSelected ? Colors.white : Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBabyGrowthInfo(int week, int day) {
    return Column(
      children: [
        // Placeholder for the 3D baby image (a common feature in these apps)
        Container(
          height: 200,
          width: 200,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.5),
          ),
          child: const Center(
            child: Icon(Icons.child_care, size: 100, color: Color(0xFFFF7E98)),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "$week weeks, $day days",
          style: GoogleFonts.outfit(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () {}, // Future details view
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFF7E98),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: Text("Details", style: GoogleFonts.outfit(color: Colors.white)),
        )
      ],
    );
  }

  Widget _buildActionCards(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _ActionCard(
              title: "Log Symptoms",
              icon: Icons.add_circle,
              color: const Color(0xFFF4A261),
              onTap: () => _showLogSymptomDialog(context),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _ActionCard(
              title: "Appointments",
              icon: Icons.calendar_today,
              color: const Color(0xFF6BCB9B),
              onTap: () => _showAddAppointmentDialog(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKnowledgeBase() {
    final sessions = widget.state.pregnancySessions;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Pregnancy Knowledge",
            style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          sessions.isEmpty
              ? Text("No sessions available yet.", style: GoogleFonts.outfit(color: Colors.grey))
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: sessions.length,
                  itemBuilder: (context, index) {
                    final session = sessions[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFFB07FD4).withOpacity(0.2),
                          child: const Icon(Icons.book, color: Color(0xFFB07FD4)),
                        ),
                        title: Text(session.title, style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                        subtitle: Text(session.category ?? 'General', style: GoogleFonts.outfit(color: Colors.grey[600], fontSize: 12)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PregnancySessionDetailsScreen(
                                state: widget.state,
                                session: session,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                )
        ],
      ),
    );
  }

  Future<void> _showLogSymptomDialog(BuildContext context) async {
    final TextEditingController _notesController = TextEditingController();
    List<String> _selectedSymptoms = [];
    final availableSymptoms = ['Nausea', 'Fatigue', 'Backache', 'Cramping', 'Headache', 'Cravings'];

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text("Log Symptoms for ${_selectedDate.day}/${_selectedDate.month}"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Wrap(
                      spacing: 8,
                      children: availableSymptoms.map((sym) {
                        bool isSel = _selectedSymptoms.contains(sym);
                        return ChoiceChip(
                          label: Text(sym),
                          selected: isSel,
                          onSelected: (val) {
                            setState(() {
                              if (val) _selectedSymptoms.add(sym);
                              else _selectedSymptoms.remove(sym);
                            });
                          },
                          selectedColor: const Color(0xFFFF7E98).withOpacity(0.3),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        hintText: "Additional notes...",
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    )
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
                ElevatedButton(
                  onPressed: () {
                    widget.state.addPregnancySymptom(_selectedDate, _selectedSymptoms, _notesController.text);
                    Navigator.pop(context);
                  },
                  child: const Text("SAVE"),
                )
              ],
            );
          }
        );
      }
    );
  }

  Future<void> _showAddAppointmentDialog(BuildContext context) async {
    final TextEditingController _titleController = TextEditingController();
    DateTime? _apptDate;
    
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text("Add Doctor Appointment"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(hintText: "Appointment Title (e.g. Ultrasound)"),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.date_range),
                    label: Text(_apptDate == null ? "Select Date & Time" : DateFormat('MMM d, h:mm a').format(_apptDate!)),
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                        if (time != null) {
                          setState(() {
                            _apptDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                          });
                        }
                      }
                    },
                  )
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
                ElevatedButton(
                  onPressed: () {
                    if (_titleController.text.isNotEmpty && _apptDate != null) {
                      widget.state.addDoctorAppointment(_apptDate!, _titleController.text, null);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("SAVE"),
                )
              ],
            );
          }
        );
      }
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.2),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
            )
          ],
        ),
      ),
    );
  }
}
"""

details_code = """import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../state/bloom_state.dart';
import '../models/pregnancy_models.dart';

class PregnancySessionDetailsScreen extends StatelessWidget {
  final BloomState state;
  final PregnancySession session;

  const PregnancySessionDetailsScreen({
    Key? key,
    required this.state,
    required this.session,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final chapters = state.pregnancyChapters.where((c) => c.sessionId == session.id).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          session.title,
          style: GoogleFonts.outfit(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (session.description != null) ...[
              Text(
                session.description!,
                style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[700], height: 1.5),
              ),
              const SizedBox(height: 24),
            ],
            Text(
              "Chapters",
              style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (chapters.isEmpty)
              Text("No chapters available.", style: GoogleFonts.outfit(color: Colors.grey)),
            ...chapters.map((chap) => _buildChapterCard(context, chap)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildChapterCard(BuildContext context, PregnancyChapter chapter) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            chapter.title,
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                chapter.content ?? "No content provided.",
                style: GoogleFonts.outfit(fontSize: 15, color: Colors.black87, height: 1.5),
              ),
            )
          ],
        ),
      ),
    );
  }
}
"""

with open("lib/screens/pregnancy_hub_screen.dart", "w") as f:
    f.write(hub_code)

with open("lib/screens/pregnancy_session_details_screen.dart", "w") as f:
    f.write(details_code)

print("Screens created successfully.")
