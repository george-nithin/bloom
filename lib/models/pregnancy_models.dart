class PregnancySession {
  final String id;
  final String title;
  final String? category;
  final String? description;
  final int orderIndex;

  PregnancySession({
    required this.id,
    required this.title,
    this.category,
    this.description,
    this.orderIndex = 0,
  });

  factory PregnancySession.fromJson(Map<String, dynamic> json) {
    return PregnancySession(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String?,
      description: json['description'] as String?,
      orderIndex: json['order_index'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'description': description,
      'order_index': orderIndex,
    };
  }
}

class PregnancyChapter {
  final String id;
  final String sessionId;
  final String title;
  final String? content;
  final int orderIndex;

  PregnancyChapter({
    required this.id,
    required this.sessionId,
    required this.title,
    this.content,
    this.orderIndex = 0,
  });

  factory PregnancyChapter.fromJson(Map<String, dynamic> json) {
    return PregnancyChapter(
      id: json['id'] as String,
      sessionId: json['session_id'] as String,
      title: json['title'] as String,
      content: json['content'] as String?,
      orderIndex: json['order_index'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'session_id': sessionId,
      'title': title,
      'content': content,
      'order_index': orderIndex,
    };
  }
}

class PregnancySymptom {
  final String id;
  final String userId;
  final DateTime date;
  final List<String> symptoms;
  final String? notes;

  PregnancySymptom({
    required this.id,
    required this.userId,
    required this.date,
    required this.symptoms,
    this.notes,
  });

  factory PregnancySymptom.fromJson(Map<String, dynamic> json) {
    List<String> parsedSymptoms = [];
    if (json['symptoms'] != null) {
      if (json['symptoms'] is List) {
        parsedSymptoms = List<String>.from(json['symptoms']);
      } else if (json['symptoms'] is String) {
         // handle if it is a stringified JSON
      }
    }

    return PregnancySymptom(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      date: DateTime.parse(json['date'] as String),
      symptoms: parsedSymptoms,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'date': date.toIso8601String().split('T')[0], // YYYY-MM-DD
      'symptoms': symptoms,
      'notes': notes,
    };
  }
}

class DoctorAppointment {
  final String id;
  final String userId;
  final DateTime date;
  final String title;
  final String? doctorName;
  final String? hospitalName;
  final String? notes;
  final bool reminderSet;

  DoctorAppointment({
    required this.id,
    required this.userId,
    required this.date,
    required this.title,
    this.doctorName,
    this.hospitalName,
    this.notes,
    this.reminderSet = true,
  });

  factory DoctorAppointment.fromJson(Map<String, dynamic> json) {
    return DoctorAppointment(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      date: DateTime.parse(json['date'] as String),
      title: json['title'] as String,
      doctorName: json['doctor_name'] as String?,
      hospitalName: json['hospital_name'] as String?,
      notes: json['notes'] as String?,
      reminderSet: json['reminder_set'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'date': date.toIso8601String(),
      'title': title,
      'doctor_name': doctorName,
      'hospital_name': hospitalName,
      'notes': notes,
      'reminder_set': reminderSet,
    };
  }
}
