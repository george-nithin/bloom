import 'package:flutter/material.dart';
import '../../state/bloom_state.dart';
import 'package:provider/provider.dart';

class PregnancyInfoScreen extends StatelessWidget {
  const PregnancyInfoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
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
          "Pregnancy Awareness",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info Section 1
                    _buildInfoSection(
                      title: "How to Take a Pregnancy Test",
                      icon: Icons.science,
                      color: const Color(0xFFF4A261),
                      content:
                          "Most pregnancy tests are designed to detect hCG (human chorionic gonadotropin), a hormone produced during pregnancy. Follow the instructions on the package carefully. Typically, you hold the stick in your urine stream or dip it in a cup for a few seconds. Wait the specified time (usually 3-5 minutes) before reading the result.",
                    ),
                    const SizedBox(height: 24),

                    // Info Section 2
                    _buildInfoSection(
                      title: "When is the Best Time to Test?",
                      icon: Icons.access_time,
                      color: const Color(0xFFB07FD4),
                      content:
                          "For the most accurate results, wait until the first day of your missed period. If you test too early, your hCG levels might be too low to detect, leading to a false negative. Testing first thing in the morning when your urine is most concentrated is also highly recommended.",
                    ),
                    const SizedBox(height: 24),

                    // Info Section 3
                    _buildInfoSection(
                      title: "Understanding the Results",
                      icon: Icons.visibility,
                      color: const Color(0xFF6BCB9B),
                      content:
                          "A positive result usually shows a plus sign, two lines, or says 'pregnant' on digital tests, even if the line is faint. A negative result shows one line or a minus sign. If you get a negative result but still miss your period, test again in a few days or consult your doctor.",
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Action Area
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () => _handleIAmPregnantClick(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF7E98), // Brand pink
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  "I am Pregnant",
                  style: TextStyle(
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
    );
  }

  Widget _buildInfoSection({
    required String title,
    required IconData icon,
    required Color color,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            content,
            style: TextStyle(fontSize: 15, color: Colors.black54, height: 1.5),
          ),
        ],
      ),
    );
  }

  Future<void> _handleIAmPregnantClick(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 300)),
      lastDate: DateTime.now(),
      helpText: 'Select First Day of Last Period',
      cancelText: 'CANCEL',
      confirmText: 'CONFIRM',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFFF7E98), // header bg color
              onPrimary: Colors.white, // header text color
              onSurface: Colors.black, // body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFFF7E98), // button text color
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      if (!context.mounted) return;
      await context.read<BloomState>().updatePregnancyState(true, pickedDate);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Congratulations! Pregnancy mode activated. 🌸'),
          ),
        );
        Navigator.pop(context); // Go back to Home tab
      }
    }
  }
}
