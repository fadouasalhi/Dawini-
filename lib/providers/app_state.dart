// providers\app_state.dart

import 'dart:async';
import 'package:flutter/material.dart';
import '../models/profile.dart';
import '../models/check_in.dart';
import '../models/doctor.dart';
import '../models/chat_message.dart';
import '../models/consultation.dart';
import '../data/dummy_data.dart';

enum AppUserRole { patient, doctor }

class AppState extends ChangeNotifier {

  final List<CheckIn> _checkIns = List.from(seedCheckIns);

  final List<Doctor> _doctors = List.from(seedDoctors);
  final List<Consultation> _consultations = List.from(seedConsultations);
  AppUserRole _role = AppUserRole.patient;
  Doctor? _currentDoctor;

  // Temporary copy of the active profile, kept in sync by a BlocListener in
  // app.dart until medicines, check-ins and consultations move to Cubits.
  Profile _activeProfile;

  AppState(this._activeProfile);

  List<CheckIn>  get checkIns   => List.unmodifiable(_checkIns);
  AppUserRole    get role       => _role;
  Doctor?        get currentDoctor => _currentDoctor;
  List<Doctor>   get doctors    => List.unmodifiable(_doctors);
  List<Consultation> get consultations => List.unmodifiable(_consultations);

  List<CheckIn> get activeCheckIns =>
      _checkIns.where((c) => c.profileId == _activeProfile.id).toList();

  void setActiveProfile(Profile profile) {
    _activeProfile = profile;
    notifyListeners();
  }

  void addCheckIn(CheckIn checkIn) {
    _checkIns.removeWhere(
      (c) =>
          c.profileId == checkIn.profileId &&
          c.date.year == checkIn.date.year &&
          c.date.month == checkIn.date.month &&
          c.date.day == checkIn.date.day,
    );
    _checkIns.add(checkIn);
    _checkIns.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  List<CheckIn> checkInsForPeriod(int days) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final list =
        activeCheckIns.where((c) => c.date.isAfter(cutoff)).toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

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

  void logoutDoctor() {
    _currentDoctor = null;
    _role = AppUserRole.patient;
    notifyListeners();
  }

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

  void closeConsultation(String consultationId) {
    final idx = _consultations.indexWhere((c) => c.id == consultationId);
    if (idx == -1) return;
    _consultations[idx] =
        _consultations[idx].copyWith(status: ConsultationStatus.closed);
    notifyListeners();
  }

  List<Consultation> consultationsForDoctor(String doctorId) =>
      _consultations.where((c) => c.doctorId == doctorId).toList();

  List<Consultation> consultationsForPatient(String profileId) =>
      _consultations.where((c) => c.patientProfileId == profileId).toList();
}
