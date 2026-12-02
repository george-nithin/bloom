import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import '../../state/cycle_state.dart';
import '../../state/partner_state.dart';
import '../../theme/bloom_theme.dart';
import '../../models/daily_log.dart';
import '../../widgets/global_gradient_background.dart';
import 'act_mood_checkin.dart';
import 'act_log_success.dart';
import 'package:provider/provider.dart';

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
    required this.items});
}

class _FlowOption {
  final String id;
  final String label;
  final double size;
  const _FlowOption(this.id, this.label, this.size);
}

class DailyHealthLogScreen extends StatefulWidget {
  final DateTime? initialDate;

  const DailyHealthLogScreen({Key? key, this.initialDate}) : super(key: key);

  @override
  State<DailyHealthLogScreen> createState() => _DailyHealthLogScreenState();
}

class _DailyHealthLogScreenState extends State<DailyHealthLogScreen> {
  late DateTime _selectedDate;
  late DailyLog _log;

  final List<_FlowOption> _flowOptions = const [
    _FlowOption("spotting", "Spotting", 22),
    _FlowOption("light", "Light", 28),
    _FlowOption("medium", "Medium", 34),
    _FlowOption("heavy", "Heavy", 40),
  ];

  List<_CategorySection> get _categorySections {
    final sections = [
      if (context.read<BloomState>().isAdult)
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
    return sections;
  }

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _loadLogForDate();
  }

  String get _dateKey =>
      "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";

  void _loadLogForDate() {
    setState(() {
      _log = context.read<BloomState>().getDailyLog(_dateKey);
    });
  }

  void _saveLog() {
    context.read<CycleState>().addOrUpdateDailyLog(
      _log,
      context.read<BloomState>().currentUser?.id,
    );
    try {
      context.read<PartnerState>().broadcastHealthDataUpdated();
    } catch (_) {}
  }

  Widget _buildDateStrip(BuildContext context) {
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
            onTap: () {
              // save before switching
              _saveLog();
              setState(() {
                _selectedDate = date;
              });
              _loadLogForDate();
            },
            child: Container(
              width: 50,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dayName,
                    style: const TextStyle(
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
                      style: TextStyle(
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
            style: const TextStyle(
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

  Widget _buildPeriodSection() {
    if (!_log.isPeriodDay) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F5), // Light pinkish purple to stand out
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFC5C82).withOpacity(0.3), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.water_drop, color: Color(0xFFFC5C82)),
              const SizedBox(width: 8),
              Text(
                "Menstrual Phase (Day ${_log.periodDayNumber})",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFC5C82),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            "Flow Level",
            style: TextStyle(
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
                    color: isSel ? const Color(0xFFFFE4EC) : Colors.white,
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
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D1B14),
                ),
              ),
              Text(
                "${_log.painLevel ?? 0}/10",
                style: const TextStyle(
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
        ],
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap}) {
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
              style: TextStyle(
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

  Widget _buildCategorySection(_CategorySection section) {
    return _buildSectionCard(
      title: section.title,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: section.items.map((item) {
          final isSelected = _log.symptoms.contains(item.label);
          return _buildChip(
            label: item.label,
            icon: item.icon,
            color: section.color,
            isSelected: isSelected,
            onTap: () => setState(() {
              final newSymptoms = List<String>.from(_log.symptoms);
              if (isSelected) {
                newSymptoms.remove(item.label);
              } else {
                newSymptoms.add(item.label);
              }
              _log = _log.copyWith(symptoms: newSymptoms);
            }),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildWaterSection() {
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
                "${_log.waterIntake ?? 0} ml",
                style: const TextStyle(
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
                  () {
                      int current = _log.waterIntake ?? 0;
                      _log = _log.copyWith(waterIntake: (current - 250).clamp(0, 10000));
                  }
                ),
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: Colors.black45,
                ),
              ),
              IconButton(
                onPressed: () => setState(
                  () {
                      int current = _log.waterIntake ?? 0;
                      _log = _log.copyWith(waterIntake: (current + 250).clamp(0, 10000));
                  }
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
    return _buildSectionCard(
      title: "Weight",
      child: GestureDetector(
        onTap: () async {
          final controller = TextEditingController(text: _log.weight?.toString() ?? '');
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
          if (result != null && result.trim().isNotEmpty) {
            setState(() {
              _log = _log.copyWith(weight: double.tryParse(result.trim()));
            });
          }
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _log.weight == null ? "Log your weight" : "${_log.weight} kg",
              style: TextStyle(
                fontSize: 16,
                color: _log.weight == null ? Colors.black38 : Colors.black87,
              ),
            ),
            const Icon(Icons.edit, color: Colors.black45, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPillsSection() {
    return _buildSectionCard(
      title: "Other pills (non-OC)",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Log other pills you take a day",
            style: TextStyle(fontSize: 13, color: Colors.black45),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ..._log.medicines.map(
                (p) => Chip(
                  label: Text(
                    p,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  backgroundColor: const Color(0xFF4FC3F7).withOpacity(0.18),
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () => setState(() {
                    final newMeds = List<String>.from(_log.medicines);
                    newMeds.remove(p);
                    _log = _log.copyWith(medicines: newMeds);
                  }),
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
                    setState(() {
                      final newMeds = List<String>.from(_log.medicines);
                      newMeds.add(result.trim());
                      _log = _log.copyWith(medicines: newMeds);
                    });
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

  Widget _buildApplyButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          _saveLog();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => LogSuccessScreen(),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFC5C82),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ),
        child: const Text(
          "Apply",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
      final state = context.watch<CycleState>();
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
                    const Text(
                      "Log Symptoms",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                          _saveLog();
                          setState(() => _selectedDate = DateTime.now());
                          _loadLogForDate();
                      },
                      child: const Text(
                        "Today",
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFFFC5C82),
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
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildDateStrip(context),
                      const SizedBox(height: 24),

                      // Mood Check-in Button (opens the full carousel mood screen)
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  MoodCheckinScreen(),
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
                                    _log.mood == null
                                        ? "How are you feeling today?"
                                        : "Feeling ${_log.mood}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  if (_log.mood == null)
                                    const Text(
                                      "Log your mood",
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.white,
                                      ),
                                    ),
                                ],
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Dynamic List of Categories
                      _buildPeriodSection(),
                      ..._categorySections.map((s) => _buildCategorySection(s)),

                      _buildWaterSection(),
                      _buildWeightSection(),
                      _buildPillsSection(),

                      const SizedBox(height: 12),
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
