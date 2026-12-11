// Small helpers to turn times and dates into text for the database
// ("08:30" and "2026-12-10"), so rows are easy to read in a DB viewer.

import 'package:flutter/material.dart';

String timeToText(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

TimeOfDay timeFromText(String text) {
  final parts = text.split(':');
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

String dayToText(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime dayFromText(String text) {
  final parts = text.split('-').map(int.parse).toList();
  return DateTime(parts[0], parts[1], parts[2]);
}
