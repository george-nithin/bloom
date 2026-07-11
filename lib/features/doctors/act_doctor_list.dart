import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../state/bloom_state.dart';
import '../../models/pregnancy_models.dart';
import 'act_doctor_details.dart';

class DoctorListScreen extends StatefulWidget {
  final BloomState state;
  const DoctorListScreen({Key? key, required this.state}) : super(key: key);

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  @override
  Widget build(BuildContext context) {
    // Group appointments by doctor
    final Map<String, List<DoctorAppointment>> groupedAppts = {};
    for (var appt in widget.state.doctorAppointments) {
      final docName = appt.doctorName ?? "Unknown Doctor";
      if (!groupedAppts.containsKey(docName)) {
        groupedAppts[docName] = [];
      }
      groupedAppts[docName]!.add(appt);
    }

    final doctorNames = groupedAppts.keys.toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0E6),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Doctors & Appointments",
          style: GoogleFonts.outfit(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: doctorNames.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.medical_services_outlined, size: 80, color: Color(0xFF6BCB9B)),
                  const SizedBox(height: 16),
                  Text("No Doctors Added Yet", style: GoogleFonts.outfit(fontSize: 20, color: Colors.grey[700])),
                  const SizedBox(height: 8),
                  Text("Tap the + button to add an appointment.", style: GoogleFonts.outfit(fontSize: 16, color: Colors.grey[500])),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: doctorNames.length,
              itemBuilder: (context, index) {
                final docName = doctorNames[index];
                final appts = groupedAppts[docName]!;
                // Sort by date descending (most recent/upcoming first)
                appts.sort((a, b) => b.date.compareTo(a.date));
                final hospitalName = appts.first.hospitalName ?? "Hospital not specified";

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor: const Color(0xFF6BCB9B).withOpacity(0.2),
                      child: const Icon(Icons.person, color: Color(0xFF6BCB9B)),
                    ),
                    title: Text(docName, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18)),
                    subtitle: Text(hospitalName, style: GoogleFonts.outfit(color: Colors.grey[600])),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DoctorDetailsScreen(
                            state: widget.state,
                            doctorName: docName,
                            hospitalName: hospitalName,
                          ),
                        ),
                      ).then((_) => setState(() {}));
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddAppointmentDialog(context),
        backgroundColor: const Color(0xFF6BCB9B),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text("New Appointment", style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Future<void> _showAddAppointmentDialog(BuildContext context) async {
    final TextEditingController _doctorController = TextEditingController();
    final TextEditingController _hospitalController = TextEditingController();
    final TextEditingController _titleController = TextEditingController();
    final TextEditingController _notesController = TextEditingController();
    DateTime? _apptDate;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text("Add Appointment", style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _doctorController,
                      decoration: const InputDecoration(hintText: "Doctor Name (e.g. Dr. Smith)"),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _hospitalController,
                      decoration: const InputDecoration(hintText: "Hospital/Clinic Name"),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(hintText: "Reason/Title (e.g. Ultrasound)"),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesController,
                      decoration: const InputDecoration(hintText: "Remarks / Notes"),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.date_range),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6BCB9B),
                        foregroundColor: Colors.white,
                      ),
                      label: Text(_apptDate == null ? "Select Date & Time" : DateFormat('MMM d, h:mm a').format(_apptDate!)),
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now().subtract(const Duration(days: 365)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) {
                          final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                          if (time != null) {
                            setState(() {
                              _apptDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                            });
                          }
                        }
                      },
                    )
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL", style: TextStyle(color: Colors.grey))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6BCB9B)),
                  onPressed: () async {
                    if (_titleController.text.isNotEmpty && _apptDate != null && _doctorController.text.isNotEmpty) {
                      await widget.state.addDoctorAppointment(
                        _apptDate!,
                        _titleController.text,
                        _doctorController.text,
                        _hospitalController.text,
                        _notesController.text,
                      );
                      Navigator.pop(context);
                      this.setState(() {}); // refresh list
                    }
                  },
                  child: const Text("SAVE", style: TextStyle(color: Colors.white)),
                )
              ],
            );
          }
        );
      }
    );
  }
}
