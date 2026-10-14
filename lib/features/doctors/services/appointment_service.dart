import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../models/appointment.dart';

class AppointmentService extends ChangeNotifier {
  static const String _prefsKey = 'doctor_appointments';
  List<DoctorAppointment> _appointments = [];

  List<DoctorAppointment> get appointments => _appointments;

  List<DoctorAppointment> get upcomingAppointments {
    final upcoming = _appointments.where((a) => a.isUpcoming).toList();
    upcoming.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return upcoming;
  }

  List<DoctorAppointment> get completedAppointments {
    final completed = _appointments.where((a) => !a.isUpcoming).toList();
    completed.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return completed;
  }

  List<String> get uniqueDoctors {
    return _appointments.map((a) => a.doctorName).toSet().toList();
  }

  List<String> get uniqueHospitals {
    return _appointments.map((a) => a.hospitalName).toSet().toList();
  }

  AppointmentService() {
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_prefsKey);
    if (data != null) {
      final List<dynamic> decodedList = json.decode(data);
      _appointments = decodedList.map((item) => DoctorAppointment.fromMap(item)).toList();
      notifyListeners();
    }
  }

  Future<void> saveAppointment(DoctorAppointment appointment) async {
    _appointments.add(appointment);
    await _saveToPrefs();
  }

  Future<void> deleteAppointment(String id) async {
    _appointments.removeWhere((a) => a.id == id);
    await _saveToPrefs();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final String data = json.encode(_appointments.map((a) => a.toMap()).toList());
    await prefs.setString(_prefsKey, data);
    notifyListeners();
  }
}
