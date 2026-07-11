import '../../theme/bloom_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../state/bloom_state.dart';
import '../../widgets/notification_promo_dialog.dart';
import '../../widgets/weight_modal.dart';

class AnalysisTab extends StatelessWidget {
  final BloomState state;

  const AnalysisTab({Key? key, required this.state}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ci = state.cycInfo();
    
    // Mock calculations for display
    int avgCycle = state.cyLen;
    int avgPeriod = state.pLen;
    int cycleDay = ci.day;
    String pregnancyChance = ci.phase == "Ovulation" ? "HIGH" : "LOW";

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Bar
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.settings_outlined, size: 28, color: Color(0xFF2D1B14)),
                  onPressed: () {},
                ),
                Text(
                  "Analysis",
                  style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14)),
                ),
                IconButton(
                  icon: const Icon(Icons.notifications_none_outlined, size: 28, color: Color(0xFF2D1B14)),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => NotificationPromoDialog(onTurnOn: () {}),
                    );
                  },
                ),
              ],
            ),
          ),

          // Main Current Cycle Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Today - Cycle Day $cycleDay",
                      style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF5312F7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "Demo Data",
                        style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  "$pregnancyChance - Chance of getting pregnant",
                  style: GoogleFonts.outfit(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 32),
                
                // Timeline Visualization
                Stack(
                  alignment: Alignment.centerLeft,
                  clipBehavior: Clip.none,
                  children: [
                    // Base track
                    Container(
                      height: 12,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F0F2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    // Period track (Pink)
                    Container(
                      height: 12,
                      width: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFC5C82),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    // Fertile window track (Yellow)
                    Positioned(
                      left: 100,
                      child: Container(
                        height: 12,
                        width: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD166),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                    // Today indicator
                    Positioned(
                      left: 20,
                      top: -14,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: const Color(0xFF1B0B4B), width: 2),
                              shape: BoxShape.circle,
                            ),
                            child: Text("Today", style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFF1B0B4B))),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),

          // Cycle Analysis Averages
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Cycle analysis",
                style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14)),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFF2D1B14)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            "Based on last 6 cycles",
            style: GoogleFonts.outfit(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE4EC),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Align(
                        alignment: Alignment.topRight,
                        child: Icon(Icons.water_drop, color: Color(0xFFFC5C82), size: 28),
                      ),
                      const SizedBox(height: 16),
                      Text("$avgPeriod Days", style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFFFC5C82))),
                      Text("Average period", style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFFFC5C82))),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF5D1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Align(
                        alignment: Alignment.topRight,
                        child: Icon(Icons.data_usage, color: BloomColors.gradientBottom, size: 28),
                      ),
                      const SizedBox(height: 16),
                      Text("$avgCycle Days", style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF9E6535))),
                      Text("Average cycle", style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFF9E6535))),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Health Tracking Options (Weight & Temperature)
          _buildHealthTrackerCard(
            title: "Weight",
            value: "-- kg",
            icon: Icons.monitor_weight,
            iconColor: Colors.deepPurple,
            buttonText: "Add weight",
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => WeightModal(
                  onSave: (val) {},
                ),
              );
            },
          ),
          
          const SizedBox(height: 16),

          _buildHealthTrackerCard(
            title: "Temperature",
            value: "-- °C",
            icon: Icons.thermostat,
            iconColor: const Color(0xFFFC5C82),
            buttonText: "Add temperature",
            onTap: () {},
          ),
          
          const SizedBox(height: 16),
          
          // Timeline Option
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.history, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 16),
                Text("Timeline", style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
                const Spacer(),
                const Icon(Icons.chevron_right, color: Color(0xFF2D1B14)),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHealthTrackerCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Text(title, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
              const Spacer(),
              const Icon(Icons.chevron_right, color: Color(0xFF2D1B14)),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14))),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF6F5FC),
                foregroundColor: const Color(0xFF38148E),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(buttonText, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
