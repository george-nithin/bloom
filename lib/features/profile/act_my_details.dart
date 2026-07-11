import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import '../../theme/bloom_theme.dart';

class MyDetailsScreen extends StatefulWidget {
  final BloomState state;

  const MyDetailsScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<MyDetailsScreen> createState() => _MyDetailsScreenState();
}

class _MyDetailsScreenState extends State<MyDetailsScreen> {
  void _showEditDialog({
    required String title,
    required String currentValue,
    required TextInputType keyboardType,
    required void Function(String) onSave,
  }) {
    final TextEditingController controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: Text(title, style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, fontSize: 18)),
          content: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(fontFamily: 'Outfit', fontSize: 16),
            decoration: InputDecoration(
              filled: true,
              fillColor: BloomColors.scaffoldBg,
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Color(0xFFF0E0DA), width: 1.5),
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: BloomColors.primary, width: 1.5),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(fontFamily: 'Outfit', color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: BloomColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                onSave(controller.text);
                Navigator.pop(context);
                setState(() {}); // refresh the UI to show updated values
              },
              child: const Text("Save", style: TextStyle(fontFamily: 'Outfit', color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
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
            color: BloomColors.primary.withOpacity(0.04),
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
            color: iconColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Outfit',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF2D1B14),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontFamily: 'Outfit',
            fontSize: 12,
            color: Color(0xFFA89B94),
          ),
        ),
        trailing: const Icon(Icons.edit, size: 16, color: Color(0xFFD0C0C0)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            fontFamily: 'Outfit',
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
            subtitle: "${widget.state.pLen} days",
            onTap: () {
              _showEditDialog(
                title: "Period Length (Days)",
                currentValue: widget.state.pLen.toString(),
                keyboardType: TextInputType.number,
                onSave: (val) {
                  final intVal = int.tryParse(val);
                  if (intVal != null) widget.state.updateCyclePreferences(intVal);
                }
              );
            },
          ),
          _buildDetailItem(
            icon: Icons.height,
            iconColor: const Color(0xFF6BCB9B),
            title: "Height",
            subtitle: widget.state.height != null ? "${widget.state.height} cm" : "Not set",
            onTap: () {
              _showEditDialog(
                title: "Height (cm)",
                currentValue: widget.state.height?.toString() ?? "",
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onSave: (val) {
                  final doubleVal = double.tryParse(val);
                  if (doubleVal != null) widget.state.updateHeightWeight(doubleVal, null);
                }
              );
            },
          ),
          _buildDetailItem(
            icon: Icons.monitor_weight,
            iconColor: const Color(0xFFB07FD4),
            title: "Weight",
            subtitle: widget.state.weight != null ? "${widget.state.weight} kg" : "Not set",
            onTap: () {
              _showEditDialog(
                title: "Weight (kg)",
                currentValue: widget.state.weight?.toString() ?? "",
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onSave: (val) {
                  final doubleVal = double.tryParse(val);
                  if (doubleVal != null) widget.state.updateHeightWeight(null, doubleVal);
                }
              );
            },
          ),
          _buildDetailItem(
            icon: Icons.self_improvement,
            iconColor: const Color(0xFF3B82F6),
            title: "Stress Level",
            subtitle: "Level ${widget.state.stressLevel}",
            onTap: () {
              _showEditDialog(
                title: "Stress Level (0-4)",
                currentValue: widget.state.stressLevel.toString(),
                keyboardType: TextInputType.number,
                onSave: (val) {
                  final intVal = int.tryParse(val);
                  if (intVal != null && intVal >= 0 && intVal <= 4) widget.state.updateStressLevel(intVal);
                }
              );
            },
          ),
        ],
      ),
    );
  }
}
