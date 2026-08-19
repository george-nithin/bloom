import 'package:flutter/material.dart';
import '../../../theme/bloom_theme.dart';
import '../../../state/bloom_state.dart';
import 'package:provider/provider.dart';

class BestieLocationView extends StatefulWidget {

  const BestieLocationView({
    Key? key}) : super(key: key);

  @override
  State<BestieLocationView> createState() => _BestieLocationViewState();
}

class _BestieLocationViewState extends State<BestieLocationView> {
  bool _isSharing = false;
  String _shareDuration = "1 Hour";
  final List<String> _durations = ["15 Minutes", "30 Minutes", "1 Hour", "Until I Stop"];

  // Mock Members Location Pins
  final List<Map<String, dynamic>> _pins = [
    {"name": "Nancy", "lat": 150.0, "lng": 180.0, "status": "Nearby • 3m ETA", "color": 0xFFE85D75},
    {"name": "Ashley", "lat": 80.0, "lng": 250.0, "status": "2.5 km away", "color": 0xFFF4A261},
    {"name": "Sara", "lat": 220.0, "lng": 90.0, "status": "1.2 km away", "color": 0xFFB07FD4},
  ];

  @override
  Widget build(BuildContext context) {
      final state = context.watch<BloomState>();
    return Column(
      children: [
        // Permission & Status Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Color(0xFFF0E0DA))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Share My Live Location", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2D1B14))),
                  Switch(
                    value: _isSharing,
                    activeThumbColor: BloomColors.primary,
                    onChanged: (v) {
                      if (v) {
                        _showPermissionDialog(context);
                      } else {
                        setState(() => _isSharing = false);
                      }
                    },
                  ),
                ],
              ),
              if (_isSharing) ...[
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Sharing duration:", style: TextStyle(fontSize: 12, color: Color(0xFFA89B94))),
                    DropdownButton<String>(
                      value: _shareDuration,
                      underline: const SizedBox(),
                      items: _durations.map((d) {
                        return DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: BloomColors.primary)));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _shareDuration = val);
                      },
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // Map Canvas Mockup
        Expanded(
          child: Stack(
            children: [
              // Custom map mockup drawing
              Container(
                color: const Color(0xFFE8F0F8),
                width: double.infinity,
                height: double.infinity,
                child: CustomPaint(
                  painter: _MapGridPainter(),
                ),
              ),

              // Roster of Pins
              ..._pins.map((pin) {
                return Positioned(
                  left: pin["lng"],
                  top: pin["lat"],
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                        ),
                        child: Text(
                          "${pin["name"]}\n${pin["status"]}",
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF2D1B14)),
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: BloomColors.primary, size: 14),
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: Color(pin["color"]),
                        child: Text(
                          pin["name"].substring(0, 2).toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),

              // User self pin
              if (_isSharing)
                Positioned(
                  left: 170.0,
                  top: 140.0,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: BloomColors.primary,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                        ),
                        child: const Text(
                          "You\nSharing Live",
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: BloomColors.primary, size: 14),
                      const CircleAvatar(
                        radius: 14,
                        backgroundColor: BloomColors.primary,
                        child: Icon(Icons.person, color: Colors.white, size: 12),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _showPermissionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Allow Location Sharing?", style: TextStyle(fontWeight: FontWeight.bold)),
          content: const Text("Allow Bloom to share your live location with Bestie Circle members?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() => _isSharing = false);
              },
              child: const Text("Deny", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() => _isSharing = true);
              },
              style: ElevatedButton.styleFrom(backgroundColor: BloomColors.primary),
              child: const Text("Allow", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..strokeWidth = 2;

    // Draw grid lines to represent mockup map roads
    canvas.drawLine(const Offset(50, 0), Offset(50, size.height), paint);
    canvas.drawLine(const Offset(150, 0), Offset(150, size.height), paint);
    canvas.drawLine(const Offset(250, 0), Offset(250, size.height), paint);

    canvas.drawLine(const Offset(0, 100), Offset(size.width, 100), paint);
    canvas.drawLine(const Offset(0, 200), Offset(size.width, 200), paint);
    canvas.drawLine(const Offset(0, 300), Offset(size.width, 300), paint);

    // Draw some green spaces
    final greenPaint = Paint()..color = const Color(0xFFE6F5F0);
    canvas.drawRRect(RRect.fromLTRBR(60, 10, 140, 90, const Radius.circular(8)), greenPaint);
    canvas.drawRRect(RRect.fromLTRBR(160, 210, 240, 290, const Radius.circular(8)), greenPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
