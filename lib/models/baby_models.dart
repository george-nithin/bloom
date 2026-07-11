import 'dart:convert';

enum FeedingType { leftBreast, rightBreast, bottle, pumping }

class FeedingLog {
  final String id;
  final DateTime timestamp;
  final FeedingType type;
  final int durationMinutes;
  final int? amountMl; // optional for breast
  final String? notes;

  FeedingLog({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.durationMinutes,
    this.amountMl,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'type': type.name,
      'durationMinutes': durationMinutes,
      'amountMl': amountMl,
      'notes': notes,
    };
  }

  factory FeedingLog.fromMap(Map<String, dynamic> map) {
    return FeedingLog(
      id: map['id'] ?? '',
      timestamp: DateTime.parse(map['timestamp']),
      type: FeedingType.values.firstWhere((e) => e.name == map['type'], orElse: () => FeedingType.leftBreast),
      durationMinutes: map['durationMinutes']?.toInt() ?? 0,
      amountMl: map['amountMl']?.toInt(),
      notes: map['notes'],
    );
  }

  String toJson() => json.encode(toMap());
  factory FeedingLog.fromJson(String source) => FeedingLog.fromMap(json.decode(source));
}

enum DiaperType { wet, dirty, mixed }

class DiaperLog {
  final String id;
  final DateTime timestamp;
  final DiaperType type;

  DiaperLog({
    required this.id,
    required this.timestamp,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'type': type.name,
    };
  }

  factory DiaperLog.fromMap(Map<String, dynamic> map) {
    return DiaperLog(
      id: map['id'] ?? '',
      timestamp: DateTime.parse(map['timestamp']),
      type: DiaperType.values.firstWhere((e) => e.name == map['type'], orElse: () => DiaperType.wet),
    );
  }

  String toJson() => json.encode(toMap());
  factory DiaperLog.fromJson(String source) => DiaperLog.fromMap(json.decode(source));
}

class BabySleepLog {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;

  BabySleepLog({
    required this.id,
    required this.startTime,
    this.endTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
    };
  }

  factory BabySleepLog.fromMap(Map<String, dynamic> map) {
    return BabySleepLog(
      id: map['id'] ?? '',
      startTime: DateTime.parse(map['startTime']),
      endTime: map['endTime'] != null ? DateTime.parse(map['endTime']) : null,
    );
  }

  String toJson() => json.encode(toMap());
  factory BabySleepLog.fromJson(String source) => BabySleepLog.fromMap(json.decode(source));
}
