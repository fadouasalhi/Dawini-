// lib/providers/app_state.dart
// ─────────────────────────────────────────────────────────────────────────────
// Dawini – Central application state (ChangeNotifier / Provider)
//
// This is the single source of truth for all in-memory data.
// Screens call methods here and listen via context.watch<AppState>().
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:async';
import 'package:flutter/material.dart';
import '../models/profile.dart';
import '../models/medicine.dart';
import '../models/dose_log.dart';
import '../models/check_in.dart';
import '../models/doctor.dart';
import '../models/chat_message.dart';
import '../models/consultation.dart';
import '../data/dummy_data.dart';

// ── Text size enum ────────────────────────────────────────────────────────────

/// Three accessibility text-size options (applied via textScaler).
enum TextSizeOption { standard, large, extraLarge }

/// Active app role (patient/caregiver vs doctor).
enum AppUserRole { patient, doctor }

extension TextSizeValue on TextSizeOption {
  /// The scale factor passed to MediaQuery.textScaler.
  double get scaleFactor {
    switch (this) {
      case TextSizeOption.standard:
        return 1.0;
      case TextSizeOption.large:
        return 1.2;
      case TextSizeOption.extraLarge:
        return 1.4;
    }
  }

  String get label {
    switch (this) {
      case TextSizeOption.standard:
        return 'Standard';
      case TextSizeOption.large:
        return 'Large';
      case TextSizeOption.extraLarge:
        return 'Extra Large';
    }
  }
}

// ── AppState ──────────────────────────────────────────────────────────────────

/// The root ChangeNotifier that holds all Dawini state.
///
/// Widgets access it via:
///   `context.watch<AppState>()` – rebuild on change
///   `context.read<AppState>()` – one-shot read / method call
class AppState extends ChangeNotifier {
  // ── Core data lists ────────────────────────────────────────────────────────

  /// All registered profiles (seed: Nadia + Mama).
  final List<Profile> _profiles = List.from(seedProfiles);

  /// All medicines across all profiles.
  final List<Medicine> _medicines = List.from(seedMedicines);

  /// All dose-log entries (30 days of history + today pending).
  final List<DoseLog> _doseLogs = List.from(seedDoseLogs);

  /// All daily check-in entries.
  final List<CheckIn> _checkIns = List.from(seedCheckIns);

  /// Simulated teleconsultation doctors and consultations.
  final List<Doctor> _doctors = List.from(seedDoctors);
  final List<Consultation> _consultations = List.from(seedConsultations);
  AppUserRole _role = AppUserRole.patient;
  Doctor? _currentDoctor;

  // ── App settings ───────────────────────────────────────────────────────────

  /// The currently active profile (defaults to Mama so the demo is rich).
  Profile _activeProfile = seedProfiles[1]; // Mama

  /// UI locale: 'en' (English, LTR) or 'ar' (Arabic, RTL).
  Locale _locale = const Locale('en');

  /// Text-size accessibility setting.
  TextSizeOption _textSize = TextSizeOption.standard;

  // ── Public read-only accessors ─────────────────────────────────────────────

  List<Profile>  get profiles   => List.unmodifiable(_profiles);
  List<Medicine> get medicines  => List.unmodifiable(_medicines);
  List<DoseLog>  get doseLogs   => List.unmodifiable(_doseLogs);
  List<CheckIn>  get checkIns   => List.unmodifiable(_checkIns);
  Profile        get activeProfile => _activeProfile;
  Locale         get locale     => _locale;
  TextSizeOption get textSize   => _textSize;
  AppUserRole    get role       => _role;
  Doctor?        get currentDoctor => _currentDoctor;
  List<Doctor>   get doctors    => List.unmodifiable(_doctors);
  List<Consultation> get consultations => List.unmodifiable(_consultations);

  /// Medicines that belong to the currently active profile.
  List<Medicine> get activeMedicines =>
      _medicines.where((m) => m.profileId == _activeProfile.id).toList();

  /// Dose logs that belong to the currently active profile's medicines.
  List<DoseLog> get activeDoseLogs {
    final ids = activeMedicines.map((m) => m.id).toSet();
    return _doseLogs.where((l) => ids.contains(l.medicineId)).toList();
  }

  /// Check-ins that belong to the currently active profile.
  List<CheckIn> get activeCheckIns =>
      _checkIns.where((c) => c.profileId == _activeProfile.id).toList();

  // ── Profile management ─────────────────────────────────────────────────────

  /// Switch the active profile to [profile].
  void switchProfile(Profile profile) {
    _activeProfile = profile;
    notifyListeners();
  }

  /// Add a brand-new profile.
  void addProfile(Profile profile) {
    _profiles.add(profile);
    notifyListeners();
  }

  /// Update consent status for [profileId].
  void setConsent(String profileId, bool hasConsent) {
    final idx = _profiles.indexWhere((p) => p.id == profileId);
    if (idx != -1) {
      final updated = _profiles[idx].copyWith(hasConsent: hasConsent);
      _profiles[idx] = updated;
      if (_activeProfile.id == profileId) {
        _activeProfile = updated;
      }
      notifyListeners();
    }
  }

  // ── Medicine management ────────────────────────────────────────────────────

  /// Add a new medicine to the list and seed today's pending dose logs.
  void addMedicine(Medicine medicine) {
    _medicines.add(medicine);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // weekday in Dart is 1 (Mon) .. 7 (Sun), index 0 .. 6
    if (medicine.weekdays[today.weekday - 1]) {
      for (final t in medicine.times) {
        _doseLogs.add(DoseLog(
          medicineId: medicine.id,
          scheduledTime: t,
          status: DoseStatus.pending,
          date: today,
        ));
      }
    }
    notifyListeners();
  }

  /// Replace an existing medicine (matched by id) with [updated].
  void updateMedicine(Medicine updated) {
    final idx = _medicines.indexWhere((m) => m.id == updated.id);
    if (idx != -1) {
      _medicines[idx] = updated;
      notifyListeners();
    }
  }

  /// Remove a medicine and its associated dose logs.
  void deleteMedicine(String medicineId) {
    _medicines.removeWhere((m) => m.id == medicineId);
    _doseLogs.removeWhere((l) => l.medicineId == medicineId);
    notifyListeners();
  }

  // ── Dose log management ────────────────────────────────────────────────────

  /// Mark a pending dose as [DoseStatus.taken].
  ///
  /// Also decrements [pillsLeft] on the matching medicine.
  void markDoseTaken({
    required String medicineId,
    required TimeOfDay scheduledTime,
    required DateTime date,
  }) {
    final log = _findOrCreateLog(
      medicineId: medicineId,
      scheduledTime: scheduledTime,
      date: date,
    );
    log.status = DoseStatus.taken;

    // Decrement stock
    final idx = _medicines.indexWhere((m) => m.id == medicineId);
    if (idx != -1) {
      final med = _medicines[idx];
      if (med.pillsLeft > 0) {
        final nextLeft = (med.pillsLeft - med.pillsPerDose).clamp(0, med.pillsLeft);
        _medicines[idx] = med.copyWith(pillsLeft: nextLeft);
      }
    }

    notifyListeners();
  }

  /// Mark a dose as [DoseStatus.skipped].
  void skipDose({
    required String medicineId,
    required TimeOfDay scheduledTime,
    required DateTime date,
  }) {
    final log = _findOrCreateLog(
      medicineId: medicineId,
      scheduledTime: scheduledTime,
      date: date,
    );
    log.status = DoseStatus.skipped;
    notifyListeners();
  }

  /// Find an existing log entry for the given medicine/time/date, or create one.
  DoseLog _findOrCreateLog({
    required String medicineId,
    required TimeOfDay scheduledTime,
    required DateTime date,
  }) {
    final existing = _doseLogs.where((l) {
      return l.medicineId == medicineId &&
          l.scheduledTime.hour == scheduledTime.hour &&
          l.scheduledTime.minute == scheduledTime.minute &&
          l.date.year == date.year &&
          l.date.month == date.month &&
          l.date.day == date.day;
    }).firstOrNull;

    if (existing != null) return existing;

    // Create a new entry on-the-fly (edge case: reminder arrived without a seed log)
    final newLog = DoseLog(
      medicineId: medicineId,
      scheduledTime: scheduledTime,
      status: DoseStatus.pending,
      date: date,
    );
    _doseLogs.add(newLog);
    return newLog;
  }

  // ── Check-in management ────────────────────────────────────────────────────

  /// Add a new daily check-in record.
  ///
  /// Replaces any existing check-in for the same date.
  void addCheckIn(CheckIn checkIn) {
    // Remove old entry for the same profile & date if present
    _checkIns.removeWhere(
      (c) =>
          c.profileId == checkIn.profileId &&
          c.date.year == checkIn.date.year &&
          c.date.month == checkIn.date.month &&
          c.date.day == checkIn.date.day,
    );
    _checkIns.add(checkIn);
    // Sort descending so the latest check-in is first
    _checkIns.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  // ── Locale & text size ─────────────────────────────────────────────────────

  /// Switch the UI language.  Accepts 'en' or 'ar'.
  void setLocale(Locale locale) {
    _locale = locale;
    notifyListeners();
  }

  /// Change the accessibility text-size setting.
  void setTextSize(TextSizeOption size) {
    _textSize = size;
    notifyListeners();
  }

  // ── Convenience queries ────────────────────────────────────────────────────

  /// Today's pending dose logs for the active profile's medicines.
  List<DoseLog> get todayPendingLogs {
    final today = DateTime.now();
    return activeDoseLogs
        .where(
          (l) =>
              l.status == DoseStatus.pending &&
              l.date.year == today.year &&
              l.date.month == today.month &&
              l.date.day == today.day,
        )
        .toList();
  }

  /// All of today's dose logs (pending, taken, skipped, etc.) for the active
  /// profile, sorted chronologically by scheduled time.
  List<DoseLog> get todayDoses {
    final today = DateTime.now();
    final list = activeDoseLogs
        .where(
          (l) =>
              l.date.year == today.year &&
              l.date.month == today.month &&
              l.date.day == today.day,
        )
        .toList();
    list.sort((a, b) {
      final aMins = a.scheduledTime.hour * 60 + a.scheduledTime.minute;
      final bMins = b.scheduledTime.hour * 60 + b.scheduledTime.minute;
      return aMins.compareTo(bMins);
    });
    return list;
  }

  /// The next pending dose for today (or null if none remain).
  DoseLog? get nextPendingDose {
    final pending = todayDoses
        .where((l) => l.status == DoseStatus.pending)
        .toList();
    return pending.isEmpty ? null : pending.first;
  }

  /// Number of doses taken (or taken late) today for the active profile.
  int get todayTakenCount => todayDoses
      .where((l) => l.status == DoseStatus.taken || l.status == DoseStatus.late)
      .length;

  /// Active-profile medicines with [threshold] or fewer pills remaining.
  List<Medicine> lowStockMedicines({int threshold = 10}) =>
      activeMedicines.where((m) => m.pillsLeft <= threshold).toList();

  /// Returns a 7-day summary (oldest -> today) of dose logs for [medicineId].
  List<({DateTime date, int taken, int missed, int total})> last7DaysStatus(
      String medicineId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final result = <({DateTime date, int taken, int missed, int total})>[];

    for (int offset = 6; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      final logs = _doseLogs.where((l) => l.matches(medicineId, day)).toList();
      final taken = logs
          .where(
              (l) => l.status == DoseStatus.taken || l.status == DoseStatus.late)
          .length;
      final missed = logs.where((l) => l.status == DoseStatus.missed).length;
      result.add((date: day, taken: taken, missed: missed, total: logs.length));
    }
    return result;
  }

  /// Medicines that expire within the next [days] days (default 14).
  List<Medicine> expiringSoon({int days = 14}) =>
      activeMedicines.where((m) => m.expiresWithin(days)).toList();

  /// Adherence percentage for the last [days] days (taken + late / total non-pending).
  double adherencePercent({int days = 30}) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final relevant = activeDoseLogs
        .where((l) => l.date.isAfter(cutoff) && l.status != DoseStatus.pending)
        .toList();
    if (relevant.isEmpty) return 0;
    final good = relevant
        .where((l) =>
            l.status == DoseStatus.taken || l.status == DoseStatus.late)
        .length;
    return good / relevant.length * 100;
  }

  /// Taken vs total non-pending doses for the active profile in the last [days].
  ({int taken, int total}) doseStatsForPeriod(int days) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final relevant = activeDoseLogs
        .where((l) => l.date.isAfter(cutoff) && l.status != DoseStatus.pending)
        .toList();
    final taken = relevant
        .where(
            (l) => l.status == DoseStatus.taken || l.status == DoseStatus.late)
        .length;
    return (taken: taken, total: relevant.length);
  }

  /// Daily summary status (oldest -> today) for the active profile over [days].
  /// Returns null status for days with no non-pending doses.
  List<({DateTime date, DoseStatus? status})> dailyStatusForPeriod(int days) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final result = <({DateTime date, DoseStatus? status})>[];

    for (int offset = days - 1; offset >= 0; offset--) {
      final day = today.subtract(Duration(days: offset));
      final logs = activeDoseLogs.where((l) =>
          l.date.year == day.year &&
          l.date.month == day.month &&
          l.date.day == day.day &&
          l.status != DoseStatus.pending);
      DoseStatus? dayStatus;
      if (logs.any((l) => l.status == DoseStatus.missed)) {
        dayStatus = DoseStatus.missed;
      } else if (logs.any((l) => l.status == DoseStatus.late)) {
        dayStatus = DoseStatus.late;
      } else if (logs.any((l) => l.status == DoseStatus.taken)) {
        dayStatus = DoseStatus.taken;
      }
      result.add((date: day, status: dayStatus));
    }
    return result;
  }

  /// Active profile's check-ins within the last [days], sorted oldest -> newest.
  List<CheckIn> checkInsForPeriod(int days) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final list =
        activeCheckIns.where((c) => c.date.isAfter(cutoff)).toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  // ── Teleconsultation (simulated) ───────────────────────────────────────────

  /// Simulated doctor sign-in. Returns null on success or an error string key.
  String? loginDoctor(String licenseNumber, String code) {
    final trimmedLicense = licenseNumber.trim().toUpperCase();
    final expectedCode = seedDoctorCredentials[trimmedLicense];
    if (expectedCode == null || expectedCode != code.trim()) {
      return 'doc_err_invalid';
    }
    final doc = _doctors
        .where((d) => d.licenseNumber.toUpperCase() == trimmedLicense)
        .firstOrNull;
    if (doc == null) return 'doc_err_invalid';
    if (!doc.isVerified) return 'doc_err_pending';

    _currentDoctor = doc;
    _role = AppUserRole.doctor;
    notifyListeners();
    return null;
  }

  /// Sign out the current doctor and return to patient role.
  void logoutDoctor() {
    _currentDoctor = null;
    _role = AppUserRole.patient;
    notifyListeners();
  }

  /// Update the signed-in doctor's profile fields in memory.
  void updateDoctorProfile({
    String? specialty,
    String? bio,
    double? consultationPrice,
    List<String>? languages,
    bool? isAvailable,
  }) {
    final doc = _currentDoctor;
    if (doc == null) return;
    final updated = doc.copyWith(
      specialty: specialty,
      bio: bio,
      consultationPrice: consultationPrice,
      languages: languages,
      isAvailable: isAvailable,
    );
    final idx = _doctors.indexWhere((d) => d.id == doc.id);
    if (idx != -1) _doctors[idx] = updated;
    _currentDoctor = updated;
    notifyListeners();
  }

  /// Start a new active consultation with [doctorId] after simulated payment.
  Consultation startConsultation(String doctorId) {
    final doc = _doctors.firstWhere((d) => d.id == doctorId);
    final consultation = Consultation(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      doctorId: doc.id,
      patientProfileId: _activeProfile.id,
      status: ConsultationStatus.active,
      paidAmount: doc.consultationPrice,
      createdAt: DateTime.now(),
      messages: [
        ChatMessage(
          id: 'm_${DateTime.now().millisecondsSinceEpoch}',
          consultationId: '',
          senderRole: SenderRole.doctor,
          text:
              'Hello ${_activeProfile.name}, I am ${doc.name}. How can I help you today? (Demo)',
          timestamp: DateTime.now(),
        ),
      ],
    );
    _consultations.insert(0, consultation);
    notifyListeners();
    return consultation;
  }

  /// Send a message in [consultationId] as [senderRole].
  /// When a patient sends a message, schedules a canned demo reply in 2s.
  void sendMessage(String consultationId, String text, SenderRole senderRole) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final idx = _consultations.indexWhere((c) => c.id == consultationId);
    if (idx == -1) return;

    final current = _consultations[idx];
    if (current.status == ConsultationStatus.closed) return;

    final newMsg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      consultationId: consultationId,
      senderRole: senderRole,
      text: trimmed,
      timestamp: DateTime.now(),
    );
    _consultations[idx] = current.copyWith(
      messages: [...current.messages, newMsg],
    );
    notifyListeners();

    if (senderRole == SenderRole.patient) {
      Timer(const Duration(seconds: 2), () {
        final i = _consultations.indexWhere((c) => c.id == consultationId);
        if (i == -1) return;
        final c = _consultations[i];
        if (c.status == ConsultationStatus.closed) return;
        final reply = ChatMessage(
          id: 'msg_auto_${DateTime.now().millisecondsSinceEpoch}',
          consultationId: consultationId,
          senderRole: SenderRole.doctor,
          text:
              'Thank you for sharing. Please follow your prescription label and consult a local clinic in an emergency. (Demo reply)',
          timestamp: DateTime.now(),
        );
        _consultations[i] = c.copyWith(messages: [...c.messages, reply]);
        notifyListeners();
      });
    }
  }

  /// Mark [consultationId] as closed.
  void closeConsultation(String consultationId) {
    final idx = _consultations.indexWhere((c) => c.id == consultationId);
    if (idx == -1) return;
    _consultations[idx] =
        _consultations[idx].copyWith(status: ConsultationStatus.closed);
    notifyListeners();
  }

  /// All consultations for [doctorId].
  List<Consultation> consultationsForDoctor(String doctorId) =>
      _consultations.where((c) => c.doctorId == doctorId).toList();

  /// All consultations for [profileId].
  List<Consultation> consultationsForPatient(String profileId) =>
      _consultations.where((c) => c.patientProfileId == profileId).toList();
}
