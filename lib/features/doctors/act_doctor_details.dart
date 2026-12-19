import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../state/bloom_state.dart';
import '../../models/pregnancy_models.dart';
import '../../utils/calendar_utils.dart';
import '../../widgets/bloom_dialog.dart';
import 'package:provider/provider.dart';

class DoctorDetailsScreen extends StatefulWidget {
  final String doctorName;
  final String hospitalName;

  const DoctorDetailsScreen({
    Key? key,
    required this.doctorName,
    required this.hospitalName,
  }) : super(key: key);

  @override
  State<DoctorDetailsScreen> createState() => _DoctorDetailsScreenState();
}

class _DoctorDetailsScreenState extends State<DoctorDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<BloomState>();
    final appts = context
        .read<BloomState>()
        .doctorAppointments
        .where((a) => (a.doctorName ?? "Unknown Doctor") == widget.doctorName)
        .toList();
    appts.sort((a, b) => b.date.compareTo(a.date)); // Newest first

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Visit History",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Doctor Info Header
          Container(
            padding: const EdgeInsets.all(12),
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0E6),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: const Color(0xFF6BCB9B).withOpacity(0.2),
                  child: const Icon(
                    Icons.person,
                    size: 40,
                    color: Color(0xFF6BCB9B),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.doctorName,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.hospitalName,
                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // History List
          Expanded(
            child: appts.isEmpty
                ? Center(
                    child: Text(
                      "No history found.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: appts.length,
                    itemBuilder: (context, index) {
                      final appt = appts[index];
                      return _buildHistoryCard(appt);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddAppointmentDialog(context),
        backgroundColor: const Color(0xFF6BCB9B),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          "Add Visit",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _syncToGoogleCalendar(DoctorAppointment appt) async {
    final title = "Doctor Appointment: ${appt.title}";
    final description =
        "Doctor: ${appt.doctorName ?? widget.doctorName}\nHospital: ${appt.hospitalName ?? widget.hospitalName}\nNotes: ${appt.notes ?? ''}";
    final location = appt.hospitalName ?? widget.hospitalName;
    final dateTime = appt.date;

    await CalendarUtils.syncEvent(
      title: title,
      description: description,
      startDate: dateTime,
      endDate: dateTime.add(const Duration(hours: 1)),
      location: location,
    );
  }

  Widget _buildHistoryCard(DoctorAppointment appt) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMM d, yyyy').format(appt.date),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: const Color(0xFF6BCB9B),
                  ),
                ),
                Text(
                  DateFormat('h:mm a').format(appt.date),
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    appt.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _syncToGoogleCalendar(appt),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(
                    Icons.calendar_month,
                    size: 16,
                    color: Color(0xFF6BCB9B),
                  ),
                  label: const Text(
                    "Add to Calendar",
                    style: TextStyle(
                      color: Color(0xFF6BCB9B),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (appt.notes != null && appt.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                appt.notes!,
                style: TextStyle(color: Colors.grey[800], height: 1.4),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showAddAppointmentDialog(BuildContext context) async {
    final TextEditingController _titleController = TextEditingController();
    final TextEditingController _notesController = TextEditingController();
    DateTime? _apptDate;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return BloomDialog(
              icon: Icons.calendar_today_rounded,
              iconColor: const Color(0xFFC752A5),
              title: "Add Visit",
              description: "Schedule a appointment for ${widget.doctorName}",
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      hintText: "Reason/Title (e.g. Checkup)",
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
                if (_titleController.text.isNotEmpty && _apptDate != null) {
                  final title = _titleController.text;
                  final notes = _notesController.text;
                  final bloomState = context.read<BloomState>();
                  final appointmentUserId =
                      bloomState.currentUser?.id ?? "unknown";
                  final appointmentDate = _apptDate!;
                  await bloomState.addDoctorAppointment(
                    appointmentDate,
                    title,
                    widget.doctorName,
                    widget.hospitalName,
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
                      doctorName: widget.doctorName,
                      hospitalName: widget.hospitalName,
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
