import 'dart:convert';

class DoctorAppointment {
  final String id;
  final String doctorName;
  final String hospitalName;
  final DateTime dateTime;
  final String? notes;

  DoctorAppointment({
    required this.id,
    required this.doctorName,
    required this.hospitalName,
    required this.dateTime,
    this.notes,
  });

  bool get isUpcoming => dateTime.isAfter(DateTime.now());

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'doctorName': doctorName,
      'hospitalName': hospitalName,
      'dateTime': dateTime.toIso8601String(),
      'notes': notes,
    };
  }

  factory DoctorAppointment.fromMap(Map<String, dynamic> map) {
    return DoctorAppointment(
      id: map['id'] ?? '',
      doctorName: map['doctorName'] ?? '',
      hospitalName: map['hospitalName'] ?? '',
      dateTime: DateTime.parse(map['dateTime']),
      notes: map['notes'],
    );
  }

  String toJson() => json.encode(toMap());

  factory DoctorAppointment.fromJson(String source) => DoctorAppointment.fromMap(json.decode(source));
}
