// lib/models/dose_log.dart
// ─────────────────────────────────────────────────────────────────────────────
// DoseLog model – records whether a scheduled dose was taken, missed, etc.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

/// The outcome for a single scheduled dose.
enum DoseStatus {
  /// The patient took the medicine on time.
  taken,

  /// The medicine was taken, but late (past the reminder window).
  late,

  /// The dose time passed without any action.
  missed,

  /// The patient deliberately skipped this dose.
  skipped,

  /// The reminder is in the future – not yet actionable.
  pending,
}

/// Extension helpers for display / colour coding.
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

  /// Emoji shorthand for compact display.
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

/// A single dose event log entry.
///
/// [medicineId]    – foreign key → Medicine.id
/// [scheduledTime] – the [TimeOfDay] at which the dose was due
/// [status]        – what happened (taken / missed / …)
/// [date]          – the calendar date for which this log entry applies
class DoseLog {
  final String medicineId;
  final TimeOfDay scheduledTime;
  DoseStatus status;        // mutable so AppState can update it in-place
  final DateTime date;

  DoseLog({
    required this.medicineId,
    required this.scheduledTime,
    required this.status,
    required this.date,
  });

  /// Convenience: returns the full scheduled DateTime (date + time).
  DateTime get scheduledDateTime => DateTime(
        date.year,
        date.month,
        date.day,
        scheduledTime.hour,
        scheduledTime.minute,
      );

  /// True when this log entry matches a given medicine on a given date.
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
