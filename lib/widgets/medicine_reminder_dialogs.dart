import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ChooseMedicineDialog extends StatelessWidget {
  const ChooseMedicineDialog({Key? key}) : super(key: key);

  void _selectMedicine(BuildContext context, String type) {
    Navigator.of(context).pop();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddMedicineFormDialog(medicineType: type),
    );
  }

  Widget _buildMedicineOption(BuildContext context, String text, IconData icon) {
    return GestureDetector(
      onTap: () => _selectMedicine(context, text),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F5FF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF6B9BFA), size: 24),
            const SizedBox(width: 16),
            Text(
              text,
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2D1B14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Choose Your Medicine",
                style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF2D1B14)),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildMedicineOption(context, "Contraceptive pill", Icons.medication),
          _buildMedicineOption(context, "V-Ring", Icons.radio_button_unchecked),
          _buildMedicineOption(context, "Patch", Icons.branding_watermark_outlined),
          _buildMedicineOption(context, "Injection", Icons.vaccines_outlined),
          _buildMedicineOption(context, "IUD", Icons.accessibility_new_outlined),
          _buildMedicineOption(context, "Implant", Icons.horizontal_rule),
          
          GestureDetector(
            onTap: () => _selectMedicine(context, "Other Medicine"),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF6B9BFA)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add, color: Color(0xFF6B9BFA), size: 24),
                  const SizedBox(width: 16),
                  Text(
                    "Other Medicine",
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2D1B14),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AddMedicineFormDialog extends StatefulWidget {
  final String medicineType;

  const AddMedicineFormDialog({Key? key, required this.medicineType}) : super(key: key);

  @override
  State<AddMedicineFormDialog> createState() => _AddMedicineFormDialogState();
}

class _AddMedicineFormDialogState extends State<AddMedicineFormDialog> {
  final _methodController = TextEditingController();
  final _doctorController = TextEditingController();
  final _hospitalController = TextEditingController();
  
  DateTime _reminderDate = DateTime.now();
  TimeOfDay _reminderTime = TimeOfDay.now();

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _reminderDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFFFC5C82)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _reminderDate = picked);
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFFFC5C82)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _reminderTime = picked);
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.outfit(color: Colors.grey),
          prefixIcon: Icon(icon, color: const Color(0xFF6B9BFA)),
          filled: true,
          fillColor: const Color(0xFFF0F5FF),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF6B9BFA))),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Text(
                  "Set Reminder",
                  style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () {
                    // Save reminder logic here
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFC5C82),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.check, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: const Color(0xFFFFE4EC), borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      widget.medicineType,
                      style: GoogleFonts.outfit(color: const Color(0xFFFC5C82), fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  _buildTextField("How to be consumed (e.g., 1 pill daily)", _methodController, Icons.medication_liquid),
                  _buildTextField("Prescribing Doctor", _doctorController, Icons.person_outline),
                  _buildTextField("Hospital / Clinic", _hospitalController, Icons.local_hospital_outlined),
                  
                  const SizedBox(height: 12),
                  Text("Reminder Schedule", style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _selectDate,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9F0F2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today, color: Color(0xFFFC5C82), size: 20),
                                const SizedBox(width: 12),
                                Text(
                                  "${_reminderDate.day}/${_reminderDate.month}/${_reminderDate.year}",
                                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GestureDetector(
                          onTap: _selectTime,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9F0F2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.access_time, color: Color(0xFFFC5C82), size: 20),
                                const SizedBox(width: 12),
                                Text(
                                  _reminderTime.format(context),
                                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
