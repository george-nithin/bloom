import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../state/bloom_state.dart';
import '../../models/pregnancy_models.dart';
import '../../utils/calendar_utils.dart';
import '../../widgets/bloom_dialog.dart';
import 'act_doctor_details.dart';
import 'package:provider/provider.dart';

class DoctorListScreen extends StatefulWidget {
  const DoctorListScreen({Key? key}) : super(key: key);

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  void _syncToGoogleCalendar(DoctorAppointment appt) async {
    final title = "Doctor Appointment: ${appt.title}";
    final description =
        "Doctor: ${appt.doctorName ?? 'Unknown'}\nHospital: ${appt.hospitalName ?? 'Unknown'}\nNotes: ${appt.notes ?? ''}";
    final location = appt.hospitalName;
    final dateTime = appt.date;

    await CalendarUtils.syncEvent(
      title: title,
      description: description,
      startDate: dateTime,
      endDate: dateTime.add(const Duration(hours: 1)),
      location: location,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    // Group appointments by doctor
    final Map<String, List<DoctorAppointment>> groupedAppts = {};
    for (var appt in context.read<BloomState>().doctorAppointments) {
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
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: doctorNames.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.medical_services_outlined,
                    size: 80,
                    color: Color(0xFF6BCB9B),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "No Doctors Added Yet",
                    style: TextStyle(fontSize: 20, color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Tap the + button to add an appointment.",
                    style: TextStyle(fontSize: 16, color: Colors.grey[500]),
                  ),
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
                final hospitalName =
                    appts.first.hospitalName ?? "Hospital not specified";

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor: const Color(0xFF6BCB9B).withOpacity(0.2),
                      child: const Icon(Icons.person, color: Color(0xFF6BCB9B)),
                    ),
                    title: Text(
                      docName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Text(
                      hospitalName,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DoctorDetailsScreen(
                            doctorName: docName,
                            hospitalName: hospitalName,
                          ),
                        ),
                      ).then((_) {
                        if (mounted) setState(() {});
                      });
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddAppointmentDialog(context),
        backgroundColor: const Color(0xFF6BCB9B),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          "New Appointment",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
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
            return BloomDialog(
              icon: Icons.calendar_month_rounded,
              iconColor: const Color(0xFFC752A5),
              title: "Add Appointment",
              description: "Schedule a medical visit or prenatal check-up.",
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _doctorController,
                    decoration: const InputDecoration(
                      hintText: "Doctor Name (e.g. Dr. Smith)",
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _hospitalController,
                    decoration: const InputDecoration(
                      hintText: "Hospital/Clinic Name",
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      hintText: "Reason/Title (e.g. Ultrasound)",
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      hintText: "Remarks / Notes",
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.date_range),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC752A5),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    label: Text(
                      _apptDate == null
                          ? "Select Date & Time"
                          : DateFormat('MMM d, h:mm a').format(_apptDate!),
                    ),
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now().subtract(
                          const Duration(days: 365),
                        ),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        if (!mounted || !context.mounted) return;
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.now(),
                        );
                        if (time != null) {
                          if (!mounted || !context.mounted) return;
                          setState(() {
                            _apptDate = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      }
                    },
                  ),
                ],
              ),
              secondaryButtonLabel: "Cancel",
              onSecondaryPressed: () => Navigator.pop(context),
              primaryButtonLabel: "Save",
              onPrimaryPressed: () async {
                if (_titleController.text.isNotEmpty &&
                    _apptDate != null &&
                    _doctorController.text.isNotEmpty) {
                  final title = _titleController.text;
                  final doctor = _doctorController.text;
                  final hospital = _hospitalController.text;
                  final notes = _notesController.text;
                  final bloomState = context.read<BloomState>();
                  final appointmentUserId =
                      bloomState.currentUser?.id ?? "unknown";
                  final appointmentDate = _apptDate!;
                  await bloomState.addDoctorAppointment(
                    appointmentDate,
                    title,
                    doctor,
                    hospital,
                    notes,
                  );
                  if (!mounted || !context.mounted) return;
                  this.setState(() {});
                  Navigator.pop(context);

                  _syncToGoogleCalendar(
                    DoctorAppointment(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      userId: appointmentUserId,
                      date: appointmentDate,
                      title: title,
                      doctorName: doctor,
                      hospitalName: hospital,
                      notes: notes,
                    ),
                  );
                }
              },
            );
          },
        );
      },
    );
  }
}
