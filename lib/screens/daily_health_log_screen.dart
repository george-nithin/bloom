import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../state/bloom_state.dart';
import '../widgets/weight_modal.dart';
import '../widgets/global_gradient_background.dart';
import 'mood_checkin_screen.dart';

class DailyHealthLogScreen extends StatefulWidget {
  final BloomState state;

  const DailyHealthLogScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<DailyHealthLogScreen> createState() => _DailyHealthLogScreenState();
}

class _DailyHealthLogScreenState extends State<DailyHealthLogScreen> {
  DateTime _selectedDate = DateTime.now();
  
  // New State variables
  String? _flow;
  String? _color;
  String? _clots;
  String? _loggedMood;

  Widget _buildDateStrip() {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: 14,
        itemBuilder: (context, index) {
          final date = DateTime.now().subtract(Duration(days: 7 - index));
          final isSelected = date.day == _selectedDate.day && date.month == _selectedDate.month;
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
                      color: isSelected ? const Color(0xFFFC5C82) : Colors.transparent,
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
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, spreadRadius: 2),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87),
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
                  border: isSelected ? Border.all(color: const Color(0xFFFC5C82), width: 2) : null,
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
                    child: const Icon(Icons.check, color: Colors.white, size: 12),
                  ),
                )
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.outfit(
              fontSize: 14,
              color: Colors.black87,
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlobalGradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Text(
                      "Log Symptoms",
                      style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        "Today",
                        style: GoogleFonts.outfit(fontSize: 16, color: const Color(0xFFFC5C82), fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "October",
                        style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87),
                      ),
                      const SizedBox(height: 12),
                      _buildDateStrip(),
                      const SizedBox(height: 24),

                      // Mood Check-in Button
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MoodCheckinScreen(
                                state: widget.state,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 24),
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFFEAB2E9), Color(0xFFFFB1CD)]),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _loggedMood == null ? "How are you feeling today?" : "Feeling $_loggedMood",
                                    style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                  ),
                                  if (_loggedMood == null)
                                    Text(
                                      "Tap to check in",
                                      style: GoogleFonts.outfit(fontSize: 14, color: Colors.white70),
                                    ),
                                ],
                              ),
                              const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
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
                              iconWidget: const Icon(Icons.water_drop, color: Colors.white, size: 32),
                              isSelected: _flow == "Light",
                              onTap: () => setState(() => _flow = "Light"),
                            ),
                            _buildCircleToggle(
                              label: "Medium",
                              iconWidget: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.water_drop, color: Colors.white, size: 24),
                                  Icon(Icons.water_drop, color: Colors.white, size: 24),
                                ],
                              ),
                              isSelected: _flow == "Medium",
                              onTap: () => setState(() => _flow = "Medium"),
                            ),
                            _buildCircleToggle(
                              label: "Heavy",
                              iconWidget: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.water_drop, color: Colors.white, size: 20),
                                  Icon(Icons.water_drop, color: Colors.white, size: 20),
                                  Icon(Icons.water_drop, color: Colors.white, size: 20),
                                ],
                              ),
                              isSelected: _flow == "Heavy",
                              onTap: () => setState(() => _flow = "Heavy"),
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
                              _buildCircleToggle(label: "Pink", iconWidget: Icon(Icons.opacity, color: Colors.pink[200], size: 32), isSelected: _color == "Pink", onTap: () => setState(() => _color = "Pink")),
                              const SizedBox(width: 16),
                              _buildCircleToggle(label: "Big Red", iconWidget: Icon(Icons.opacity, color: Colors.redAccent, size: 32), isSelected: _color == "Big Red", onTap: () => setState(() => _color = "Big Red")),
                              const SizedBox(width: 16),
                              _buildCircleToggle(label: "Dark Red", iconWidget: Icon(Icons.opacity, color: Colors.red[900], size: 32), isSelected: _color == "Dark Red", onTap: () => setState(() => _color = "Dark Red")),
                              const SizedBox(width: 16),
                              _buildCircleToggle(label: "Orange", iconWidget: Icon(Icons.opacity, color: Colors.orange, size: 32), isSelected: _color == "Orange", onTap: () => setState(() => _color = "Orange")),
                              const SizedBox(width: 16),
                              _buildCircleToggle(label: "Brown", iconWidget: Icon(Icons.opacity, color: Colors.brown, size: 32), isSelected: _color == "Brown", onTap: () => setState(() => _color = "Brown")),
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
                              iconWidget: const Icon(Icons.fiber_manual_record_outlined, color: Colors.white, size: 32),
                              isSelected: _clots == "None",
                              onTap: () => setState(() => _clots = "None"),
                            ),
                            _buildCircleToggle(
                              label: "Small",
                              iconWidget: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.fiber_manual_record, color: Colors.white, size: 12),
                                  SizedBox(width: 4),
                                  Icon(Icons.fiber_manual_record, color: Colors.white, size: 12),
                                ],
                              ),
                              isSelected: _clots == "Small",
                              onTap: () => setState(() => _clots = "Small"),
                            ),
                            _buildCircleToggle(
                              label: "Large",
                              iconWidget: const Icon(Icons.fiber_manual_record, color: Colors.white, size: 24),
                              isSelected: _clots == "Large",
                              onTap: () => setState(() => _clots = "Large"),
                            ),
                          ],
                        ),
                      ),
                      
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

