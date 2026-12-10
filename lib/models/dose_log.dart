// models\dose_log.dart

import 'package:flutter/material.dart';

enum DoseStatus {
  taken,

  late,

  missed,

  skipped,

  pending,
}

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

  String get emoji {
    switch (this) {
      case DoseStatus.taken:
        return '✅';
      case DoseStatus.late:
        return '⏰';
      case DoseStatus.missed:
        return '❌';
      case DoseStatus.skipped:
        return '⏭️';
      case DoseStatus.pending:
        return '🕐';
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
