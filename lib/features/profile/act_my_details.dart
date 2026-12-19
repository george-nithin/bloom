import 'package:bloom/state/cycle_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';
import '../../widgets/bloom_controls.dart';
import 'package:provider/provider.dart';

class MyDetailsScreen extends StatefulWidget {
  const MyDetailsScreen({Key? key}) : super(key: key);

  @override
  State<MyDetailsScreen> createState() => _MyDetailsScreenState();
}

class _MyDetailsScreenState extends State<MyDetailsScreen> {
  static const _stressMoods = [
    {'label': 'Extreme', 'emoji': '🤯', 'color': Color(0xFFFF6B6B)},
    {'label': 'High', 'emoji': '😣', 'color': Color(0xFFFF9F43)},
    {'label': 'Moderate', 'emoji': '😐', 'color': Color(0xFFFECA57)},
    {'label': 'Mild', 'emoji': '😊', 'color': Color(0xFF1DD1A1)},
    {'label': 'Calm', 'emoji': '😌', 'color': Color(0xFF48DBFB)},
  ];

  String _getStressLabel(int level) {
    final clamped = level.clamp(0, 4);
    final item = _stressMoods[clamped];
    return "${item['label']} ${item['emoji']}";
  }

  void _showPeriodLengthEdit() {
    int selected = context.read<BloomState>().pLen;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Period Length",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: BloomColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 200,
                    child: ArcDial(
                      value: selected,
                      min: 1,
                      max: 15,
                      pulseAnim: const AlwaysStoppedAnimation(1.0),
                      onChanged: (val) {
                        setSheetState(() => selected = val);
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BloomColors.primary,
                      minimumSize: const Size(double.infinity, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      context.read<BloomState>().updateCyclePreferences(
                        selected,
                      );
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Period length updated!')),
                      );
                    },
                    child: const Text(
                      'Save',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCycleLengthEdit() {
    int selected = context.read<BloomState>().cyLen;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Cycle Length",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: BloomColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 200,
                    child: ArcDial(
                      value: selected,
                      min: 15,
                      max: 45,
                      pulseAnim: const AlwaysStoppedAnimation(1.0),
                      onChanged: (val) {
                        setSheetState(() => selected = val);
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BloomColors.primary,
                      minimumSize: const Size(double.infinity, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () {
                      context.read<CycleState>().updateCycleLength(selected);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Cycle length updated!')),
                      );
                    },
                    child: const Text(
                      'Save',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showHeightEdit() {
    double selected = context.read<BloomState>().height ?? 165.0;
    final ScrollController scrollCtrl = ScrollController(
      initialScrollOffset: ((selected - 100) / 1) * 44.0,
    );

    bool isDialogActive = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            scrollCtrl.addListener(() {
              if (!isDialogActive) return;
              double newVal =
                  100 + (scrollCtrl.offset / 44.0).roundToDouble() * 1;
              newVal = newVal.clamp(100, 220);
              if (newVal != selected) {
                setSheetState(() => selected = newVal);
              }
            });

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Height",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: BloomColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 20),
                    BubbleRulerCard(
                      label: 'HEIGHT',
                      displayValue: '${selected.toStringAsFixed(0)} cm',
                      bgColor: const Color(
                        0xFF6BCB9B,
                      ), // Solid vibrant green matching onboarding
                      scrollController: scrollCtrl,
                      itemCount: 121,
                      itemExtent: 44.0,
                      itemBuilder: (i) {
                        final val = 100 + i;
                        return HorizontalRulerTick(
                          label: val % 10 == 0 ? '${val.toInt()}' : null,
                          isMajor: val % 10 == 0,
                          isMid: val % 5 == 0,
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BloomColors.primary,
                        minimumSize: const Size(double.infinity, 54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        isDialogActive = false;
                        context.read<BloomState>().updateHeightWeight(
                          selected,
                          null,
                        );
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Height updated!')),
                        );
                      },
                      child: const Text(
                        'Save',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).then((_) => isDialogActive = false);
  }

  void _showWeightEdit() {
    double selected = context.read<BloomState>().weight ?? 60.0;
    final ScrollController scrollCtrl = ScrollController(
      initialScrollOffset: ((selected - 30) / 0.5) * 44.0,
    );

    bool isDialogActive = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            scrollCtrl.addListener(() {
              if (!isDialogActive) return;
              double newVal =
                  30 + (scrollCtrl.offset / 44.0).roundToDouble() * 0.5;
              newVal = newVal.clamp(30, 200);
              if (newVal != selected) {
                setSheetState(() => selected = newVal);
              }
            });

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Weight",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: BloomColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 20),
                    BubbleRulerCard(
                      label: 'WEIGHT',
                      displayValue: '${selected.toStringAsFixed(1)} kg',
                      bgColor: const Color(
                        0xFFB07FD4,
                      ), // Solid vibrant purple matching onboarding
                      scrollController: scrollCtrl,
                      itemCount: 341,
                      itemExtent: 44.0,
                      itemBuilder: (i) {
                        final val = 30 + i * 0.5;
                        return HorizontalRulerTick(
                          label: val % 1 == 0 ? '${val.toInt()}' : null,
                          isMajor: val % 1 == 0,
                          isMid: val % 0.5 == 0,
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BloomColors.primary,
                        minimumSize: const Size(double.infinity, 54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        isDialogActive = false;
                        context.read<BloomState>().updateHeightWeight(
                          null,
                          selected,
                        );
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Weight updated!')),
                        );
                      },
                      child: const Text(
                        'Save',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).then((_) => isDialogActive = false);
  }

  void _showStressLevelEdit() {
    int selected = context.read<BloomState>().stressLevel.clamp(0, 4);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Stress Level",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: BloomColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Stress impacts cycle regularity and symptom intensity.",
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        color: const Color(0xFFA89B94),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    Column(
                      children: List.generate(_stressMoods.length, (i) {
                        final m = _stressMoods[i];
                        final isSel = i == selected;
                        final color = m['color'] as Color;

                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setSheetState(() => selected = i);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isSel
                                  ? Colors.white
                                  : const Color(0xFFF9F7F5),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSel ? color : Colors.transparent,
                                width: 2,
                              ),
                              boxShadow: isSel
                                  ? [
                                      BoxShadow(
                                        color: color.withValues(alpha: 0.25),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Row(
                              children: [
                                Text(
                                  m['emoji'] as String,
                                  style: const TextStyle(fontSize: 26),
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  m['label'] as String,
                                  style: GoogleFonts.roboto(
                                    fontSize: 16,
                                    fontWeight: isSel
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: const Color(0xFF191822),
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSel ? color : Colors.transparent,
                                    border: Border.all(
                                      color: isSel
                                          ? color
                                          : const Color(0xFFD0C0C0),
                                      width: 2,
                                    ),
                                  ),
                                  child: isSel
                                      ? const Icon(
                                          Icons.check,
                                          size: 14,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BloomColors.primary,
                        minimumSize: const Size(double.infinity, 54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        context.read<BloomState>().updateStressLevel(selected);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Stress level updated!'),
                          ),
                        );
                      },
                      child: const Text(
                        'Save',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showDobEdit() async {
    DateTime initialDate = DateTime.now().subtract(
      const Duration(days: 365 * 25),
    );
    if (context.read<BloomState>().dob != null) {
      try {
        initialDate = DateTime.parse(context.read<BloomState>().dob!);
      } catch (_) {}
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: BloomColors.primary,
              onPrimary: Colors.white,
              onSurface: BloomColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      if (!mounted) return;
      context.read<BloomState>().updateDob(
        picked.toIso8601String().split('T')[0],
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Date of birth updated!')));
    }
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = BloomColors.primary,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: BloomColors.primary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF2D1B14),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Color(0xFFA89B94)),
        ),
        trailing: const Icon(Icons.edit, size: 16, color: Color(0xFFD0C0C0)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    return Scaffold(
      backgroundColor: BloomColors.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D1B14)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "My Details",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2D1B14),
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        children: [
          _buildDetailItem(
            icon: Icons.calendar_month,
            iconColor: const Color(0xFFF4A261),
            title: "Period Length",
            subtitle: "${state.pLen} days",
            onTap: _showPeriodLengthEdit,
          ),
          _buildDetailItem(
            icon: Icons.sync,
            iconColor: const Color(0xFF2A9D8F),
            title: "Cycle Length",
            subtitle: "${state.cyLen} days",
            onTap: _showCycleLengthEdit,
          ),
          _buildDetailItem(
            icon: Icons.cake,
            iconColor: const Color(0xFFE76F51),
            title: "Date of Birth",
            subtitle: state.dob != null ? state.dob! : "Not set",
            onTap: _showDobEdit,
          ),
          _buildDetailItem(
            icon: Icons.height,
            iconColor: const Color(0xFF6BCB9B),
            title: "Height",
            subtitle: state.height != null
                ? "${state.height!.toStringAsFixed(0)} cm"
                : "Not set",
            onTap: _showHeightEdit,
          ),
          _buildDetailItem(
            icon: Icons.monitor_weight,
            iconColor: const Color(0xFFB07FD4),
            title: "Weight",
            subtitle: state.weight != null
                ? "${state.weight!.toStringAsFixed(1)} kg"
                : "Not set",
            onTap: _showWeightEdit,
          ),
          _buildDetailItem(
            icon: Icons.self_improvement,
            iconColor: const Color(0xFF3B82F6),
            title: "Stress Level",
            subtitle: _getStressLabel(state.stressLevel),
            onTap: _showStressLevelEdit,
          ),
        ],
      ),
    );
  }
}
