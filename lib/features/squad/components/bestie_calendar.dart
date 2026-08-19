import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../theme/bloom_theme.dart';
import '../../../state/bloom_state.dart';
import 'package:provider/provider.dart';

class BestieCalendarView extends StatefulWidget {

  const BestieCalendarView({
    Key? key}) : super(key: key);

  @override
  State<BestieCalendarView> createState() => _BestieCalendarViewState();
}

class _BestieCalendarViewState extends State<BestieCalendarView> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  bool _creatingEvent = false;

  // Form Controllers
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locController = TextEditingController();
  DateTime _eventDate = DateTime.now();
  TimeOfDay _eventTime = TimeOfDay.now();

  // Mock Events
  final List<Map<String, dynamic>> _events = [
    {
      "id": "e1",
      "title": "🍿 Movie Night Out",
      "desc": "Watching the new blockbuster release together!",
      "location": "Central Cinema, NYC",
      "date": DateTime.now().add(const Duration(days: 1)),
      "time": "7:00 PM",
      "creator": "Nancy",
      "rsvp": {
        "yes": ["Nancy", "Ashley", "Sara", "Nithin", "John"],
        "no": ["Mia"],
        "maybe": ["Zara"],
        "pending": ["Lily"]
      }
    },
    {
      "id": "e2",
      "title": "☕ Weekend Brunch & Chat",
      "desc": "Brunch date to catch up on everything.",
      "location": "Aesthetic Cafe, Downtown",
      "date": DateTime.now().add(const Duration(days: 3)),
      "time": "11:00 AM",
      "creator": "Ashley",
      "rsvp": {
        "yes": ["Ashley", "Sara", "Nithin"],
        "no": ["Nancy"],
        "maybe": ["John"],
        "pending": []
      }
    }
  ];

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    if (_creatingEvent) {
      return _buildCreateEventView();
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "SHARED CALENDAR",
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFA89B94), letterSpacing: 1.2),
              ),
              ElevatedButton.icon(
                onPressed: () => setState(() => _creatingEvent = true),
                icon: const Icon(Icons.add, size: 14),
                label: const Text("New Event", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: BloomColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Custom visual calendar mockup
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFF0E0DA)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat('MMMM yyyy').format(_focusedDay),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left),
                          onPressed: () => setState(() => _focusedDay = DateTime(_focusedDay.year, _focusedDay.month - 1)),
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right),
                          onPressed: () => setState(() => _focusedDay = DateTime(_focusedDay.year, _focusedDay.month + 1)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: const ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
                      .map((d) => Text(d, style: const TextStyle(color: Color(0xFFA89B94), fontWeight: FontWeight.bold, fontSize: 12)))
                      .toList(),
                ),
                const SizedBox(height: 10),
                // Render calendar grid days mockup
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 35,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 6, crossAxisSpacing: 6),
                  itemBuilder: (context, idx) {
                    final dayNum = (idx - 3) + 1;
                    final isValid = dayNum > 0 && dayNum <= 31;
                    final isToday = isValid && dayNum == DateTime.now().day && _focusedDay.month == DateTime.now().month;
                    final hasEvent = isValid && _events.any((e) => e["date"].day == dayNum && e["date"].month == _focusedDay.month);

                    return Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isToday ? const Color(0xFFFFE4EC) : Colors.transparent,
                        shape: BoxShape.circle,
                        border: hasEvent ? Border.all(color: BloomColors.primary, width: 1.5) : null,
                      ),
                      child: Text(
                        isValid ? "$dayNum" : "",
                        style: TextStyle(
                          fontWeight: (isToday || hasEvent) ? FontWeight.bold : FontWeight.normal,
                          color: isToday ? BloomColors.primary : (isValid ? const Color(0xFF2D1B14) : Colors.grey[300]),
                          fontSize: 13,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Events Feed
          const Text("Upcoming Events", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF2D1B14))),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _events.length,
            itemBuilder: (context, idx) {
              final ev = _events[idx];
              return _buildEventCard(ev);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(Map<String, dynamic> ev) {
    final rsvp = ev["rsvp"];
    final yesCount = (rsvp["yes"] as List).length;
    final noCount = (rsvp["no"] as List).length;
    final maybeCount = (rsvp["maybe"] as List).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0E0DA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('EEEE, h:mm a').format(ev["date"]),
                style: const TextStyle(fontWeight: FontWeight.bold, color: BloomColors.primary, fontSize: 13),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFFFF0E6), borderRadius: BorderRadius.circular(6)),
                child: Text("By ${ev["creator"]}", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFF4A261))),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(ev["title"], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF2D1B14))),
          Text(ev["desc"], style: const TextStyle(fontSize: 12, color: Color(0xFFA89B94))),
          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text(ev["location"], style: const TextStyle(fontSize: 12, color: Color(0xFFA89B94))),
            ],
          ),
          const Divider(height: 24, color: Color(0xFFF0E0DA)),

          // RSVP Overview
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _rsvpTag("✅ $yesCount Yes", const Color(0xFFE6F5F0), const Color(0xFF6BCB9B)),
                  const SizedBox(width: 6),
                  _rsvpTag("❌ $noCount No", const Color(0xFFFDE8E8), const Color(0xFFD94F4F)),
                  const SizedBox(width: 6),
                  _rsvpTag("🤔 $maybeCount Maybe", const Color(0xFFFFF0E6), const Color(0xFFF4A261)),
                ],
              ),
              // RSVP Action dropdown/popup
              PopupMenuButton<String>(
                onSelected: (val) {
                  setState(() {
                    // Reset user RSVP
                    rsvp["yes"].remove("Nithin");
                    rsvp["no"].remove("Nithin");
                    rsvp["maybe"].remove("Nithin");
                    rsvp[val].add("Nithin");
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: BloomColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text("Coming?", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                itemBuilder: (context) => [
                  const PopupMenuItem(value: "yes", child: Text("Yes, I'm coming! ✅")),
                  const PopupMenuItem(value: "no", child: Text("No, I can't ❌")),
                  const PopupMenuItem(value: "maybe", child: Text("Maybe 🤔")),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _rsvpTag(String label, Color bg, Color text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: text)),
    );
  }

  Widget _buildCreateEventView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _creatingEvent = false),
              ),
              const SizedBox(width: 8),
              const Text("Create Event", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14))),
            ],
          ),
          const SizedBox(height: 24),

          // Fields
          TextField(controller: _titleController, decoration: const InputDecoration(labelText: "Event Title")),
          const SizedBox(height: 12),
          TextField(controller: _descController, decoration: const InputDecoration(labelText: "Description")),
          const SizedBox(height: 12),
          TextField(controller: _locController, decoration: const InputDecoration(labelText: "Location (Google Maps)")),
          const SizedBox(height: 20),

          // Pick Date & Time Row
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final d = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
                    if (d != null) setState(() => _eventDate = d);
                  },
                  icon: const Icon(Icons.date_range_rounded),
                  label: Text(DateFormat('MMM d, yyyy').format(_eventDate)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                    if (t != null) setState(() => _eventTime = t);
                  },
                  icon: const Icon(Icons.schedule_rounded),
                  label: Text(_eventTime.format(context)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),

          ElevatedButton(
            onPressed: () {
              final t = _titleController.text.trim();
              if (t.isNotEmpty) {
                setState(() {
                  _events.add({
                    "id": DateTime.now().millisecondsSinceEpoch.toString(),
                    "title": t,
                    "desc": _descController.text.trim(),
                    "location": _locController.text.trim().isEmpty ? "TBD" : _locController.text.trim(),
                    "date": DateTime(_eventDate.year, _eventDate.month, _eventDate.day, _eventTime.hour, _eventTime.minute),
                    "time": _eventTime.format(context),
                    "creator": "Nithin",
                    "rsvp": {
                      "yes": ["Nithin"],
                      "no": [],
                      "maybe": [],
                      "pending": ["Nancy", "Ashley", "Sara", "John", "Mia", "Zara", "Lily"]
                    }
                  });
                  _creatingEvent = false;
                  _titleController.clear();
                  _descController.clear();
                  _locController.clear();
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
            child: const Text("Create Event", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
