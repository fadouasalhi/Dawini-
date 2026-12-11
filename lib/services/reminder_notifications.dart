// Real phone reminders for the doses, with Taken and Skip buttons.
// Everything stays on the phone (flutter_local_notifications), no server.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/strings.dart';
import '../models/db_format.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';
import '../models/profile.dart';

// Which dose a notification is about, and what the user pressed
// (action is null when they tapped the notification itself).
class ReminderResponse {
  final String medicineId;
  final DateTime date;
  final String time; // "HH:mm"
  final String? action;

  const ReminderResponse(this.medicineId, this.date, this.time, this.action);

  static const takenAction = 'taken';
  static const skipAction = 'skip';

  // Payload format: "medicineId|yyyy-mm-dd|HH:mm"
  static ReminderResponse? parse(String? payload, String? action) {
    final parts = payload?.split('|');
    if (parts == null || parts.length != 3) return null;
    return ReminderResponse(parts[0], dayFromText(parts[1]), parts[2], action);
  }
}

abstract class ReminderNotifications {
  // Called when the user taps a reminder or one of its buttons.
  void Function(ReminderResponse response)? onResponse;

  Future<void> init();

  // Replaces all planned reminders with the doses of the next days.
  Future<void> reschedule({
    required List<Medicine> medicines,
    required List<DoseLog> doseLogs,
    required List<Profile> profiles,
    required String langCode,
  });

  // Shows a message right now (a push that arrives while the app is open).
  Future<void> showNow(String title, String body);
}

// Used on desktop, web and in the tests: no phone notifications there.
class NoReminderNotifications extends ReminderNotifications {
  @override
  Future<void> init() async {}

  @override
  Future<void> reschedule({
    required List<Medicine> medicines,
    required List<DoseLog> doseLogs,
    required List<Profile> profiles,
    required String langCode,
  }) async {}

  @override
  Future<void> showNow(String title, String body) async {}
}

class LocalReminderNotifications extends ReminderNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();

  // Android limits how many alarms an app can keep, one week is plenty
  // because the list is rebuilt every time the app opens.
  static const _daysAhead = 7;
  static const _maxReminders = 60;

  AndroidScheduleMode _mode = AndroidScheduleMode.inexactAllowWhileIdle;
  ReminderResponse? _launchResponse;

  @override
  set onResponse(void Function(ReminderResponse response)? callback) {
    super.onResponse = callback;
    // The app was opened by tapping a reminder: handle it once the
    // callback is ready.
    final pending = _launchResponse;
    if (callback != null && pending != null) {
      _launchResponse = null;
      callback(pending);
    }
  }

  @override
  Future<void> init() async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (r) => _handle(r),
    );

    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch != null && launch.didNotificationLaunchApp) {
      final r = launch.notificationResponse;
      if (r != null) {
        _launchResponse = ReminderResponse.parse(r.payload, r.actionId);
      }
    }

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      // Android 13+ asks the user once.
      await android.requestNotificationsPermission();
      // Exact time if the phone allows it, otherwise Android may delay a bit.
      if (await android.canScheduleExactNotifications() ?? false) {
        _mode = AndroidScheduleMode.exactAllowWhileIdle;
      }
    }
  }

  void _handle(NotificationResponse r) {
    final response = ReminderResponse.parse(r.payload, r.actionId);
    if (response == null) return;
    final callback = onResponse;
    if (callback == null) {
      _launchResponse = response;
    } else {
      callback(response);
    }
  }

  // Ids from 1000 so they never replace a dose reminder.
  int _messageId = 1000;

  @override
  Future<void> showNow(String title, String body) async {
    await _plugin.show(
      id: _messageId++,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'messages',
          'Dawini',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  @override
  Future<void> reschedule({
    required List<Medicine> medicines,
    required List<DoseLog> doseLogs,
    required List<Profile> profiles,
    required String langCode,
  }) async {
    try {
      await _plugin.cancelAllPendingNotifications();

      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          'dose_reminders',
          translate('notif_title', langCode),
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          actions: [
            AndroidNotificationAction(
              ReminderResponse.takenAction,
              translate('reminder_taken_btn', langCode),
              showsUserInterface: true,
            ),
            AndroidNotificationAction(
              ReminderResponse.skipAction,
              translate('reminder_skip', langCode),
              showsUserInterface: true,
            ),
          ],
        ),
        iOS: const DarwinNotificationDetails(),
      );

      var id = 0;
      for (final dose in upcomingDoses(medicines, doseLogs, DateTime.now())) {
        if (id >= _maxReminders) break;
        final m = dose.medicine;
        final profile = profiles.where((p) => p.id == m.profileId).firstOrNull;
        final body = translate(
          'notif_body',
          langCode,
          args: {'name': m.name, 'dose': m.dose},
        );
        await _plugin.zonedSchedule(
          id: id++,
          // UTC is enough here: it is the same moment, and we never need
          // to repeat by local time because the list is rebuilt often.
          scheduledDate: tz.TZDateTime.from(dose.at, tz.UTC),
          notificationDetails: details,
          androidScheduleMode: _mode,
          title: profile == null
              ? translate('notif_title', langCode)
              : translate(
                  'notif_header_for',
                  langCode,
                  args: {'name': profile.name},
                ),
          body: body,
          payload: '${m.id}|${dayToText(dose.at)}|${timeToText(dose.time)}',
        );
      }
    } catch (e) {
      // A refused permission must not break the app, only the reminders.
      debugPrint('Could not schedule reminders: $e');
    }
  }
}

// The doses still to come in the next days, sorted by time.
// Doses already taken or skipped (early) get no reminder.
@visibleForTesting
List<({Medicine medicine, DateTime at, TimeOfDay time})> upcomingDoses(
  List<Medicine> medicines,
  List<DoseLog> logs,
  DateTime now, {
  int days = LocalReminderNotifications._daysAhead,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final result = <({Medicine medicine, DateTime at, TimeOfDay time})>[];
  for (var i = 0; i < days; i++) {
    final day = today.add(Duration(days: i));
    for (final m in medicines) {
      if (!m.weekdays[day.weekday - 1]) continue;
      for (final t in m.times) {
        final at = DateTime(day.year, day.month, day.day, t.hour, t.minute);
        if (!at.isAfter(now)) continue;
        final answered = logs.any(
          (l) => l.isSameSlot(m.id, t, day) && l.status != DoseStatus.pending,
        );
        if (!answered) result.add((medicine: m, at: at, time: t));
      }
    }
  }
  result.sort((a, b) => a.at.compareTo(b.at));
  return result;
}
