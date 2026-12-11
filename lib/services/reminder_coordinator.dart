// Keeps the phone reminders in sync with the Cubits, and turns a tap on a
// reminder (or its Taken / Skip button) into the matching Cubit call.

import 'dart:async';

import 'package:flutter/material.dart';

import '../cubits/medicines/medicines_cubit.dart';
import '../cubits/profiles/profiles_cubit.dart';
import '../cubits/settings/settings_cubit.dart';
import '../models/db_format.dart';
import '../models/dose_log.dart';
import '../screens/reminder_screen.dart';
import 'reminder_notifications.dart';

class ReminderCoordinator {
  final ReminderNotifications _notifications;
  final MedicinesCubit _medicines;
  final ProfilesCubit _profiles;
  final SettingsCubit _settings;
  final GlobalKey<NavigatorState> _navigatorKey;

  final _subs = <StreamSubscription>[];
  Timer? _debounce;

  ReminderCoordinator(
    this._notifications,
    this._medicines,
    this._profiles,
    this._settings,
    this._navigatorKey,
  );

  void start() {
    // Taking a dose, editing a medicine or changing the language all change
    // the reminders. Wait a moment so a burst of changes reschedules once.
    _subs
      ..add(_medicines.stream.listen((_) => _scheduleSoon()))
      ..add(_profiles.stream.listen((_) => _scheduleSoon()))
      ..add(_settings.stream.listen((_) => _scheduleSoon()));
    // After the first frame, so the navigator exists when the app was
    // opened by tapping a reminder.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _notifications.onResponse = _onResponse,
    );
    _reschedule();
  }

  void _scheduleSoon() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _reschedule);
  }

  void _reschedule() {
    _notifications.reschedule(
      medicines: _medicines.state.medicines,
      doseLogs: _medicines.state.doseLogs,
      profiles: _profiles.state.profiles,
      langCode: _settings.state.locale.languageCode,
    );
  }

  void _onResponse(ReminderResponse r) {
    final medicine = _medicines.state.medicineById(r.medicineId);
    if (medicine == null) return; // deleted since the reminder was planned
    final time = timeFromText(r.time);

    switch (r.action) {
      case ReminderResponse.takenAction:
        _medicines.markDoseTaken(
          medicineId: medicine.id,
          scheduledTime: time,
          date: r.date,
        );
      case ReminderResponse.skipAction:
        _medicines.skipDose(
          medicineId: medicine.id,
          scheduledTime: time,
          date: r.date,
        );
      default:
        // Tapped: show the full reminder screen for the right person.
        final profile = _profiles.state.profileById(medicine.profileId);
        if (profile != null && profile.id != _profiles.state.activeProfileId) {
          _profiles.switchProfile(profile);
        }
        final log = _medicines.state.doseLogs
            .where((l) => l.isSameSlot(medicine.id, time, r.date))
            .firstOrNull;
        _navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => ReminderScreen(
              medicine: medicine,
              doseLog:
                  log ??
                  DoseLog(
                    medicineId: medicine.id,
                    scheduledTime: time,
                    status: DoseStatus.pending,
                    date: r.date,
                  ),
            ),
          ),
        );
    }
  }

  void dispose() {
    _debounce?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
  }
}
