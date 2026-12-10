// models\dose_log.dart

import 'package:flutter/material.dart';

import 'db_format.dart';

enum DoseStatus { taken, late, missed, skipped, pending }

extension DoseStatusLabel on DoseStatus {
  String get label {
    switch (this) {
      case DoseStatus.taken:
        return 'Taken';
      case DoseStatus.late:
        return 'Late';
      case DoseStatus.missed:
        return 'Missed';
      case DoseStatus.skipped:
        return 'Skipped';
      case DoseStatus.pending:
        return 'Pending';
    }
  }
}

class DoseLog {
  final String medicineId;
  final TimeOfDay scheduledTime;
  final DoseStatus status;
  final DateTime date;

  const DoseLog({
    required this.medicineId,
    required this.scheduledTime,
    required this.status,
    required this.date,
  });

  DateTime get scheduledDateTime => DateTime(
    date.year,
    date.month,
    date.day,
    scheduledTime.hour,
    scheduledTime.minute,
  );

  // Same medicine, same day and same time: it is the same dose.
  bool isSameSlot(String medId, TimeOfDay time, DateTime d) =>
      matches(medId, d) &&
      scheduledTime.hour == time.hour &&
      scheduledTime.minute == time.minute;

  // Logs are immutable, taking or skipping a dose makes a new copy.
  DoseLog copyWith({DoseStatus? status}) {
    return DoseLog(
      medicineId: medicineId,
      scheduledTime: scheduledTime,
      status: status ?? this.status,
      date: date,
    );
  }

  // One row per medicine, day and time (the table has a UNIQUE rule on these).
  Map<String, Object?> toMap() => {
    'medicine_id': medicineId,
    'scheduled_date': dayToText(date),
    'scheduled_time': timeToText(scheduledTime),
    'status': status.name,
  };

  factory DoseLog.fromMap(Map<String, Object?> map) => DoseLog(
    medicineId: map['medicine_id'] as String,
    date: dayFromText(map['scheduled_date'] as String),
    scheduledTime: timeFromText(map['scheduled_time'] as String),
    status: DoseStatus.values.byName(map['status'] as String),
  );

  bool matches(String medId, DateTime d) =>
      medicineId == medId &&
      date.year == d.year &&
      date.month == d.month &&
      date.day == d.day;

  @override
  String toString() =>
      'DoseLog($medicineId, ${date.toIso8601String()}, '
      '${scheduledTime.hour}:${scheduledTime.minute.toString().padLeft(2, '0')}, '
      '$status)';
}
