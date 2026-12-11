// Which doses get a phone reminder.

import 'package:dawini/models/dose_log.dart';
import 'package:dawini/models/medicine.dart';
import 'package:dawini/services/reminder_notifications.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Thursday 10 Dec 2026, 12:00
  final now = DateTime(2026, 12, 10, 12);

  Medicine med({List<bool>? weekdays}) => Medicine(
    id: 'm1',
    profileId: 'p1',
    name: 'Metformin',
    dose: '500 mg',
    pillsPerDose: 1,
    times: const [
      TimeOfDay(hour: 8, minute: 0),
      TimeOfDay(hour: 20, minute: 0),
    ],
    weekdays: weekdays ?? List.filled(7, true),
    expiryDate: DateTime(2027),
    pillsLeft: 30,
  );

  test('only future doses, sorted, for the asked number of days', () {
    final doses = upcomingDoses([med()], const [], now, days: 2);
    expect(doses.map((d) => d.at), [
      DateTime(2026, 12, 10, 20), // 08:00 today is already past
      DateTime(2026, 12, 11, 8),
      DateTime(2026, 12, 11, 20),
    ]);
  });

  test('a dose already taken early gets no reminder', () {
    final taken = DoseLog(
      medicineId: 'm1',
      scheduledTime: const TimeOfDay(hour: 20, minute: 0),
      status: DoseStatus.taken,
      date: DateTime(2026, 12, 10),
    );
    final doses = upcomingDoses([med()], [taken], now, days: 1);
    expect(doses, isEmpty);
  });

  test('days off in the schedule are skipped', () {
    // Friday off (index 4), so tomorrow has nothing.
    final weekdays = List.filled(7, true)..[4] = false;
    final doses = upcomingDoses(
      [med(weekdays: weekdays)],
      const [],
      now,
      days: 2,
    );
    expect(doses.map((d) => d.at), [DateTime(2026, 12, 10, 20)]);
  });

  test('payload goes back to the same dose', () {
    final r = ReminderResponse.parse('m1|2026-12-11|20:00', 'taken');
    expect(r!.medicineId, 'm1');
    expect(r.date, DateTime(2026, 12, 11));
    expect(r.time, '20:00');
    expect(r.action, ReminderResponse.takenAction);
    expect(ReminderResponse.parse('broken', null), isNull);
  });
}
