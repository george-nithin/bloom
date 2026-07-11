import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../widgets/weight_modal.dart';
import '../../widgets/global_gradient_background.dart';
import 'act_mood_checkin.dart';

/// -----------------------------------------------------------------------
/// DATA MODELS
/// To add a new option to any category, just append a `_CategoryItem` to
/// that section's `items` list in `_categorySections` below — no other
/// widget changes needed.
/// -----------------------------------------------------------------------

class _CategoryItem {
  final String label;
  final IconData icon;
  const _CategoryItem(this.label, this.icon);
}

class _CategorySection {
  final String title;
  final Color color;
  final List<_CategoryItem> items;
  const _CategorySection({
    required this.title,
    required this.color,
    required this.items,
  });
}

/// Everything logged for a single calendar day lives in one of these.
class _DayLog {
  String? flow;
  String? color;
  String? clots;
  String? loggedMood;
  double water;
  String? weight;
  String? notes;
  final List<String> pills;
  final Map<String, Set<String>> categories;

  _DayLog() : water = 0, pills = [], categories = {};

  Set<String> selectionsFor(String categoryTitle) {
    return categories.putIfAbsent(categoryTitle, () => <String>{});
  }
}

class DailyHealthLogScreen extends StatefulWidget {
  final BloomState state;

  const DailyHealthLogScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<DailyHealthLogScreen> createState() => _DailyHealthLogScreenState();
}

class _DailyHealthLogScreenState extends State<DailyHealthLogScreen> {
  DateTime _selectedDate = DateTime.now();

  // One log per calendar day, keyed by "yyyy-M-d".
  final Map<String, _DayLog> _logs = {};

  String get _dateKey =>
      "${_selectedDate.year}-${_selectedDate.month}-${_selectedDate.day}";

  _DayLog get _currentLog => _logs.putIfAbsent(_dateKey, () => _DayLog());

  // ---------------------------------------------------------------------
  // CATEGORY DEFINITIONS (append-only — see note above)
  // ---------------------------------------------------------------------

  static final List<_CategorySection> _categorySections = [
    _CategorySection(
      title: "Sex and sex drive",
      color: const Color(0xFFFC5C82),
      items: const [
        _CategoryItem("Didn't have sex", Icons.block),
        _CategoryItem("Protected sex", Icons.shield),
        _CategoryItem("Unprotected sex", Icons.lock_open),
        _CategoryItem("Masturbation", Icons.spa),
        _CategoryItem("High sex drive", Icons.favorite),
        _CategoryItem("Low sex drive", Icons.favorite_border),
      ],
    ),
    _CategorySection(
      title: "Mood",
      color: const Color(0xFFFFA751),
      items: const [
        _CategoryItem("Calm", Icons.sentiment_satisfied),
        _CategoryItem("Happy", Icons.sentiment_very_satisfied),
        _CategoryItem("Energetic", Icons.bolt),
        _CategoryItem("Frisky", Icons.emoji_emotions),
        _CategoryItem("Mood swings", Icons.swap_vert),
        _CategoryItem("Irritated", Icons.sentiment_dissatisfied),
        _CategoryItem("Sad", Icons.sentiment_dissatisfied_outlined),
        _CategoryItem("Anxious", Icons.psychology_alt),
        _CategoryItem("Depressed", Icons.mood_bad),
        _CategoryItem("Feeling guilty", Icons.sentiment_neutral),
        _CategoryItem("Obsessive thoughts", Icons.cloud),
        _CategoryItem("Low energy", Icons.battery_1_bar),
        _CategoryItem("Apathetic", Icons.remove_circle_outline),
        _CategoryItem("Confused", Icons.help_outline),
        _CategoryItem("Very self-critical", Icons.priority_high),
      ],
    ),
    _CategorySection(
      title: "Symptoms",
      color: const Color(0xFFE05C97),
      items: const [
        _CategoryItem("Everything is fine", Icons.thumb_up),
        _CategoryItem("Cramps", Icons.blur_circular),
        _CategoryItem("Tender breasts", Icons.favorite_border),
        _CategoryItem("Headache", Icons.sick),
        _CategoryItem("Acne", Icons.face_retouching_natural),
        _CategoryItem("Backache", Icons.accessibility_new),
        _CategoryItem("Fatigue", Icons.battery_alert),
        _CategoryItem("Cravings", Icons.fastfood),
        _CategoryItem("Insomnia", Icons.bedtime),
        _CategoryItem("Abdominal pain", Icons.healing),
        _CategoryItem("Sleepiness", Icons.bedtime_outlined),
        _CategoryItem("Milky nipple discharge", Icons.opacity),
        _CategoryItem("Frequent urination", Icons.wc),
        _CategoryItem("Leg cramps", Icons.directions_walk),
        _CategoryItem("Bleeding gums", Icons.medical_services),
      ],
    ),
    _CategorySection(
      title: "Vaginal discharge",
      color: const Color(0xFF9575CD),
      items: const [
        _CategoryItem("No discharge", Icons.block),
        _CategoryItem("Creamy", Icons.water_drop),
        _CategoryItem("Sticky", Icons.opacity),
        _CategoryItem("Increased discharge", Icons.water),
        _CategoryItem("Spotting", Icons.circle),
        _CategoryItem("Unusual", Icons.warning_amber),
      ],
    ),
    _CategorySection(
      title: "Appetite",
      color: const Color(0xFFEC7EA6),
      items: const [
        _CategoryItem("Food aversions", Icons.no_food),
        _CategoryItem("Increased appetite", Icons.arrow_upward),
        _CategoryItem("Decreased appetite", Icons.arrow_downward),
      ],
    ),
    _CategorySection(
      title: "Digestion and stool",
      color: const Color(0xFFD0699A),
      items: const [
        _CategoryItem("Nausea", Icons.sick),
        _CategoryItem("Heartburn", Icons.local_fire_department),
        _CategoryItem("Vomiting", Icons.sick_outlined),
        _CategoryItem("Bloating", Icons.circle),
        _CategoryItem("Constipation", Icons.lock),
        _CategoryItem("Diarrhea", Icons.water),
        _CategoryItem("Normal digestion", Icons.check_circle),
        _CategoryItem("Normal stool", Icons.check_circle_outline),
      ],
    ),
    _CategorySection(
      title: "Swelling",
      color: const Color(0xFF4FC3F7),
      items: const [
        _CategoryItem("Limbs swelling", Icons.accessibility),
        _CategoryItem("Face swelling", Icons.face),
        _CategoryItem("Nasal congestion", Icons.air),
      ],
    ),
    _CategorySection(
      title: "Other",
      color: const Color(0xFFFFA751),
      items: const [
        _CategoryItem("Travel", Icons.flight),
        _CategoryItem("Stress", Icons.bolt),
        _CategoryItem("Disease or injury", Icons.local_hospital),
        _CategoryItem("Alcohol", Icons.local_bar),
      ],
    ),
    _CategorySection(
      title: "Physical activity",
      color: const Color(0xFF66BB6A),
      items: const [
        _CategoryItem("Didn't exercise", Icons.do_not_disturb),
        _CategoryItem("Yoga", Icons.self_improvement),
        _CategoryItem("Gym", Icons.fitness_center),
        _CategoryItem("Aerobics & dancing", Icons.music_note),
        _CategoryItem("Swimming", Icons.pool),
        _CategoryItem("Team sports", Icons.sports_basketball),
        _CategoryItem("Running", Icons.directions_run),
        _CategoryItem("Cycling", Icons.directions_bike),
        _CategoryItem("Walking", Icons.directions_walk),
      ],
    ),
  ];

  // ---------------------------------------------------------------------
  // SHARED UI PIECES
  // ---------------------------------------------------------------------

  Widget _buildDateStrip() {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: 14,
        itemBuilder: (context, index) {
          final date = DateTime.now().subtract(Duration(days: 7 - index));
          final isSelected =
              date.day == _selectedDate.day &&
              date.month == _selectedDate.month;
          final dayName = ["S", "M", "T", "W", "T", "F", "S"][date.weekday % 7];

          return GestureDetector(
            onTap: () => setState(() => _selectedDate = date),
            child: Container(
              width: 50,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dayName,
                    style: GoogleFonts.outfit(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? const Color(0xFFFC5C82)
                          : Colors.transparent,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      "${date.day < 10 ? '0' : ''}${date.day}",
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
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

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildCircleToggle({
    required String label,
    required Widget iconWidget,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFFB1CD).withOpacity(0.4),
                  border: isSelected
                      ? Border.all(color: const Color(0xFFFC5C82), width: 2)
                      : null,
                ),
                alignment: Alignment.center,
                child: iconWidget,
              ),
              if (isSelected)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(4),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 12,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.outfit(fontSize: 14, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  /// Multi-select pill chip used by every category section below.
  Widget _buildChip({
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.only(left: 6, right: 16, top: 6, bottom: 6),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: color.withOpacity(isSelected ? 1 : 0.3),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? Colors.white.withOpacity(0.25)
                    : color.withOpacity(0.18),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.white : color,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Renders one full category section (title card + wrap of chips) and
  /// wires its selections into `_currentLog`, so switching dates via the
  /// strip automatically swaps in that day's picks.
  Widget _buildCategorySection(_CategorySection section) {
    final selected = _currentLog.selectionsFor(section.title);
    return _buildSectionCard(
      title: section.title,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: section.items.map((item) {
          final isSelected = selected.contains(item.label);
          return _buildChip(
            label: item.label,
            icon: item.icon,
            color: section.color,
            isSelected: isSelected,
            onTap: () => setState(() {
              if (isSelected) {
                selected.remove(item.label);
              } else {
                selected.add(item.label);
              }
            }),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildWaterSection() {
    final log = _currentLog;
    return _buildSectionCard(
      title: "Water",
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.local_drink, color: Color(0xFF4FC3F7), size: 26),
              const SizedBox(width: 10),
              Text(
                "${log.water.toStringAsFixed(0)} / 72 fl oz",
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                onPressed: () => setState(
                  () => log.water = (log.water - 8).clamp(0, 200).toDouble(),
                ),
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: Colors.black45,
                ),
              ),
              IconButton(
                onPressed: () => setState(
                  () => log.water = (log.water + 8).clamp(0, 200).toDouble(),
                ),
                icon: const Icon(Icons.add_circle, color: Color(0xFFFC5C82)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeightSection() {
    final log = _currentLog;
    return _buildSectionCard(
      title: "Weight",
      child: GestureDetector(
        onTap: () async {
          final controller = TextEditingController(text: log.weight ?? '');
          final result = await showDialog<String>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text("Log your weight"),
              content: TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                autofocus: true,
                decoration: const InputDecoration(suffixText: "kg"),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, controller.text),
                  child: const Text("Save"),
                ),
              ],
            ),
          );
          if (result != null)
            setState(
              () => log.weight = result.trim().isEmpty ? null : result.trim(),
            );
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              log.weight == null ? "Log your weight" : "${log.weight} kg",
              style: GoogleFonts.outfit(
                fontSize: 16,
                color: log.weight == null ? Colors.black38 : Colors.black87,
              ),
            ),
            const Icon(Icons.edit, color: Colors.black45, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPillsSection() {
    final pills = _currentLog.pills;
    return _buildSectionCard(
      title: "Other pills (non-OC)",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Log other pills you take a day",
            style: GoogleFonts.outfit(fontSize: 13, color: Colors.black45),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ...pills.map(
                (p) => Chip(
                  label: Text(
                    p,
                    style: GoogleFonts.outfit(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  backgroundColor: const Color(0xFF4FC3F7).withOpacity(0.18),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () => setState(() => pills.remove(p)),
                ),
              ),
              GestureDetector(
                onTap: () async {
                  final controller = TextEditingController();
                  final result = await showDialog<String>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text("Add pill"),
                      content: TextField(
                        controller: controller,
                        autofocus: true,
                        decoration: const InputDecoration(
                          hintText: "Pill name",
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, controller.text),
                          child: const Text("Add"),
                        ),
                      ],
                    ),
                  );
                  if (result != null && result.trim().isNotEmpty) {
                    setState(() => pills.add(result.trim()));
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4FC3F7).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: const Color(0xFF4FC3F7).withOpacity(0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.medication,
                        size: 18,
                        color: Color(0xFF0288D1),
                      ),
                      SizedBox(width: 6),
                      Text("Add pill"),
                      SizedBox(width: 4),
                      Icon(
                        Icons.add_circle,
                        size: 18,
                        color: Color(0xFF0288D1),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    return _buildSectionCard(
      title: "Notes",
      child: TextFormField(
        // Rebuilds with fresh initial text whenever the selected date changes.
        key: ValueKey('notes_$_dateKey'),
        initialValue: _currentLog.notes ?? '',
        maxLines: 3,
        style: GoogleFonts.outfit(fontSize: 14, color: Colors.black87),
        decoration: InputDecoration(
          hintText:
              "Add notes, any extra symptoms, or how you've been feeling.",
          hintStyle: GoogleFonts.outfit(fontSize: 14, color: Colors.black38),
          border: InputBorder.none,
          isCollapsed: true,
        ),
        onChanged: (value) => _currentLog.notes = value,
      ),
    );
  }

  Widget _buildApplyButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          // TODO: wire this up to BloomState / Supabase once the real data
          // model for daily logs exists — for now `_logs[_dateKey]` holds
          // everything selected for the day.
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Saved log for $_dateKey")));
          Navigator.of(context).pop();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFC5C82),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
        child: Text(
          "Apply",
          style: GoogleFonts.outfit(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final log = _currentLog;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlobalGradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 12.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.black87,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Text(
                      "Log Symptoms",
                      style: GoogleFonts.outfit(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _selectedDate = DateTime.now()),
                      child: Text(
                        "Today",
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          color: const Color(0xFFFC5C82),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${_selectedDate.month}/${_selectedDate.year}",
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildDateStrip(),
                      const SizedBox(height: 24),

                      // Mood Check-in Button (opens the full carousel mood screen)
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  MoodCheckinScreen(state: widget.state),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 24),
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFEAB2E9), Color(0xFFFFB1CD)],
                            ),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    log.loggedMood == null
                                        ? "How are you feeling today?"
                                        : "Feeling ${log.loggedMood}",
                                    style: GoogleFonts.outfit(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  if (log.loggedMood == null)
                                    Text(
                                      "Tap to check in",
                                      style: GoogleFonts.outfit(
                                        fontSize: 14,
                                        color: Colors.white70,
                                      ),
                                    ),
                                ],
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.white,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Flow Section
                      _buildSectionCard(
                        title: "Flow",
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildCircleToggle(
                              label: "Light",
                              iconWidget: const Icon(
                                Icons.water_drop,
                                color: Colors.white,
                                size: 32,
                              ),
                              isSelected: log.flow == "Light",
                              onTap: () => setState(() => log.flow = "Light"),
                            ),
                            _buildCircleToggle(
                              label: "Medium",
                              iconWidget: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.water_drop,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                  Icon(
                                    Icons.water_drop,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ],
                              ),
                              isSelected: log.flow == "Medium",
                              onTap: () => setState(() => log.flow = "Medium"),
                            ),
                            _buildCircleToggle(
                              label: "Heavy",
                              iconWidget: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.water_drop,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  Icon(
                                    Icons.water_drop,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  Icon(
                                    Icons.water_drop,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ],
                              ),
                              isSelected: log.flow == "Heavy",
                              onTap: () => setState(() => log.flow = "Heavy"),
                            ),
                          ],
                        ),
                      ),

                      // Color Section
                      _buildSectionCard(
                        title: "Color",
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: [
                              _buildCircleToggle(
                                label: "Pink",
                                iconWidget: Icon(
                                  Icons.opacity,
                                  color: Colors.pink[200],
                                  size: 32,
                                ),
                                isSelected: log.color == "Pink",
                                onTap: () => setState(() => log.color = "Pink"),
                              ),
                              const SizedBox(width: 16),
                              _buildCircleToggle(
                                label: "Big Red",
                                iconWidget: Icon(
                                  Icons.opacity,
                                  color: Colors.redAccent,
                                  size: 32,
                                ),
                                isSelected: log.color == "Big Red",
                                onTap: () =>
                                    setState(() => log.color = "Big Red"),
                              ),
                              const SizedBox(width: 16),
                              _buildCircleToggle(
                                label: "Dark Red",
                                iconWidget: Icon(
                                  Icons.opacity,
                                  color: Colors.red[900],
                                  size: 32,
                                ),
                                isSelected: log.color == "Dark Red",
                                onTap: () =>
                                    setState(() => log.color = "Dark Red"),
                              ),
                              const SizedBox(width: 16),
                              _buildCircleToggle(
                                label: "Orange",
                                iconWidget: Icon(
                                  Icons.opacity,
                                  color: Colors.orange,
                                  size: 32,
                                ),
                                isSelected: log.color == "Orange",
                                onTap: () =>
                                    setState(() => log.color = "Orange"),
                              ),
                              const SizedBox(width: 16),
                              _buildCircleToggle(
                                label: "Brown",
                                iconWidget: Icon(
                                  Icons.opacity,
                                  color: Colors.brown,
                                  size: 32,
                                ),
                                isSelected: log.color == "Brown",
                                onTap: () =>
                                    setState(() => log.color = "Brown"),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Clots Section
                      _buildSectionCard(
                        title: "Clots",
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildCircleToggle(
                              label: "None",
                              iconWidget: const Icon(
                                Icons.fiber_manual_record_outlined,
                                color: Colors.white,
                                size: 32,
                              ),
                              isSelected: log.clots == "None",
                              onTap: () => setState(() => log.clots = "None"),
                            ),
                            _buildCircleToggle(
                              label: "Small",
                              iconWidget: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.fiber_manual_record,
                                    color: Colors.white,
                                    size: 12,
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.fiber_manual_record,
                                    color: Colors.white,
                                    size: 12,
                                  ),
                                ],
                              ),
                              isSelected: log.clots == "Small",
                              onTap: () => setState(() => log.clots = "Small"),
                            ),
                            _buildCircleToggle(
                              label: "Large",
                              iconWidget: const Icon(
                                Icons.fiber_manual_record,
                                color: Colors.white,
                                size: 24,
                              ),
                              isSelected: log.clots == "Large",
                              onTap: () => setState(() => log.clots = "Large"),
                            ),
                          ],
                        ),
                      ),

                      // All Flo-style categories — data-driven, just append
                      // to `_categorySections` to add more.
                      ..._categorySections.map(_buildCategorySection),

                      _buildPillsSection(),
                      _buildWaterSection(),
                      _buildWeightSection(),
                      _buildNotesSection(),

                      const SizedBox(height: 16),
                      _buildApplyButton(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
