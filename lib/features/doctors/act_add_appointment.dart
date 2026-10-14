import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:url_launcher/url_launcher.dart';
import 'services/appointment_service.dart';
import 'models/appointment.dart';
import '../../theme/bloom_theme.dart';

class ActAddAppointment extends StatefulWidget {
  const ActAddAppointment({Key? key}) : super(key: key);

  @override
  State<ActAddAppointment> createState() => _ActAddAppointmentState();
}

class _ActAddAppointmentState extends State<ActAddAppointment> {
  final TextEditingController _doctorController = TextEditingController();
  final TextEditingController _hospitalController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  
  // Generate hours for time selection pill
  final List<TimeOfDay> _availableTimes = List.generate(
    14, (index) => TimeOfDay(hour: 8 + index, minute: 0),
  );

  @override
  void dispose() {
    _doctorController.dispose();
    _hospitalController.dispose();
    super.dispose();
  }

  Future<void> _saveAppointment() async {
    if (_doctorController.text.trim().isEmpty || _hospitalController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide doctor and hospital names')),
      );
      return;
    }

    final combinedDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final newAppointment = DoctorAppointment(
      id: const Uuid().v4(),
      doctorName: _doctorController.text.trim(),
      hospitalName: _hospitalController.text.trim(),
      dateTime: combinedDateTime,
    );

    // Save locally
    await context.read<AppointmentService>().saveAppointment(newAppointment);

    // Launch Google Calendar
    final urlStr = _getCalendarUrl(newAppointment);
    final url = Uri.parse(urlStr);
    
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
    
    if (mounted) {
      Navigator.pop(context); // Go back to the list page
    }
  }

  String _getCalendarUrl(DoctorAppointment appt) {
    final startStr = DateFormat("yyyyMMdd'T'HHmmss'Z'").format(appt.dateTime.toUtc());
    final endStr = DateFormat("yyyyMMdd'T'HHmmss'Z'").format(appt.dateTime.add(const Duration(hours: 1)).toUtc());
    final text = 'Doctor Appointment - ${appt.doctorName}';
    final location = appt.hospitalName;
    return 'https://calendar.google.com/calendar/render?action=TEMPLATE&text=${Uri.encodeComponent(text)}&dates=$startStr/$endStr&location=${Uri.encodeComponent(location)}';
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<AppointmentService>();
    
    return Scaffold(
      backgroundColor: BloomTheme.background,
      appBar: AppBar(
        backgroundColor: BloomTheme.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: BloomTheme.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Add Appointment',
          style: TextStyle(
            color: BloomTheme.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAutocompleteField(
              'Doctor\'s Name',
              'Enter or select doctor',
              _doctorController,
              service.uniqueDoctors,
            ),
            const SizedBox(height: 24),
            _buildAutocompleteField(
              'Hospital Name',
              'Enter or select hospital',
              _hospitalController,
              service.uniqueHospitals,
            ),
            const SizedBox(height: 32),
            const Text(
              'Select a Date & Time',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: BloomTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Choose a date and time that works for you',
              style: TextStyle(
                fontSize: 14,
                color: BloomTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            _buildCustomDatePicker(),
            const SizedBox(height: 24),
            const Text(
              'Select a Time',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: BloomTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _buildTimePicker(),
            const SizedBox(height: 100), // spacing for bottom button
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _saveAppointment,
            style: ElevatedButton.styleFrom(
              backgroundColor: BloomTheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Book Appointment',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAutocompleteField(String label, String hint, TextEditingController controller, List<String> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: BloomTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Autocomplete<String>(
          optionsBuilder: (TextEditingValue textEditingValue) {
            if (textEditingValue.text.isEmpty) {
              return const Iterable<String>.empty();
            }
            return options.where((String option) {
              return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
            });
          },
          onSelected: (String selection) {
            controller.text = selection;
          },
          fieldViewBuilder: (context, fieldController, focusNode, onEditingComplete) {
            // Keep our main controller in sync if needed, or just use fieldController
            fieldController.addListener(() {
              if (controller.text != fieldController.text) {
                controller.text = fieldController.text;
              }
            });
            // Also update field controller if main controller changes
            controller.addListener(() {
              if (fieldController.text != controller.text) {
                fieldController.text = controller.text;
              }
            });
            return TextField(
              controller: fieldController,
              focusNode: focusNode,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(color: BloomTheme.textSecondary.withOpacity(0.5)),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: BloomTheme.primary),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCustomDatePicker() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: CalendarDatePicker(
        initialDate: _selectedDate,
        firstDate: DateTime.now().subtract(const Duration(days: 365)),
        lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
        onDateChanged: (DateTime newDate) {
          setState(() {
            _selectedDate = newDate;
          });
        },
      ),
    );
  }

  Widget _buildTimePicker() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _availableTimes.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final time = _availableTimes[index];
          final isSelected = _selectedTime.hour == time.hour && _selectedTime.minute == time.minute;
          
          final timeString = time.format(context); // e.g. "10:00 AM"

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedTime = time;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isSelected ? BloomTheme.primary : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isSelected ? BloomTheme.primary : Colors.grey.withOpacity(0.2),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                timeString,
                style: TextStyle(
                  color: isSelected ? Colors.white : BloomTheme.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
