import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/local_database.dart';
import '../models/check_in.dart';
import '../models/chat_message.dart';
import '../models/consultation.dart';
import '../models/doctor.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';
import '../models/profile.dart';
import 'app_state.dart';

class AppCubit extends Cubit<AppState> {
  AppCubit({AppLocalRepository? database})
      : _database = database ?? LocalDatabase(),
        super(AppState()) {
    state.setChangeCallback(_publishState);
  }

  final AppLocalRepository _database;
  Future<void> _writeQueue = Future<void>.value();
  bool _databaseReady = false;

  void switchProfile(Profile profile) => state.switchProfile(profile);
  void addProfile(Profile profile) => state.addProfile(profile);
  void setConsent(String profileId, bool hasConsent) =>
      state.setConsent(profileId, hasConsent);
  void addMedicine(Medicine medicine) => state.addMedicine(medicine);
  void updateMedicine(Medicine medicine) => state.updateMedicine(medicine);
  void deleteMedicine(String medicineId) => state.deleteMedicine(medicineId);
  void markDoseTaken({
    required String medicineId,
    required TimeOfDay scheduledTime,
    required DateTime date,
  }) =>
      state.markDoseTaken(
        medicineId: medicineId,
        scheduledTime: scheduledTime,
        date: date,
      );
  void skipDose({
    required String medicineId,
    required TimeOfDay scheduledTime,
    required DateTime date,
  }) =>
      state.skipDose(
        medicineId: medicineId,
        scheduledTime: scheduledTime,
        date: date,
      );
  void addCheckIn(CheckIn checkIn) => state.addCheckIn(checkIn);
  void setLocale(Locale locale) => state.setLocale(locale);
  void setTextSize(TextSizeOption size) => state.setTextSize(size);
  String? loginDoctor(String licenseNumber, String code) =>
      state.loginDoctor(licenseNumber, code);
  void logoutDoctor() => state.logoutDoctor();
  void updateDoctorProfile({
    String? specialty,
    String? bio,
    double? consultationPrice,
    List<String>? languages,
    bool? isAvailable,
  }) =>
      state.updateDoctorProfile(
        specialty: specialty,
        bio: bio,
        consultationPrice: consultationPrice,
        languages: languages,
        isAvailable: isAvailable,
      );
  Consultation startConsultation(String doctorId) =>
      state.startConsultation(doctorId);
  void sendMessage(String consultationId, String text, SenderRole senderRole) =>
      state.sendMessage(consultationId, text, senderRole);
  void closeConsultation(String consultationId) =>
      state.closeConsultation(consultationId);

  Future<void> initialize() async {
    _databaseReady = false;
    state.beginInitialization();
    try {
      final stored = await _database.load();
      state.hydrate(
        profiles: stored.profiles,
        medicines: stored.medicines,
        doseLogs: stored.doseLogs,
        checkIns: stored.checkIns,
        settings: stored.settings,
      );
      _databaseReady = true;
    } on LocalStorageException catch (error) {
      state.failStartup(error.message);
    }
  }

  void _publishState() {
    if (isClosed) return;
    final nextState = state.copyForCubit();
    nextState.setChangeCallback(_publishState);
    emit(nextState);
    if (_databaseReady) _queuePersistence(nextState);
  }

  void _queuePersistence(AppState snapshot) {
    _writeQueue = _writeQueue.then((_) async {
      try {
        await _database.save(_storedData(snapshot));
        if (state.storageError != null) {
          final savedState = state.copyForCubit(clearStorageError: true);
          savedState.setChangeCallback(_publishState);
          emit(savedState);
        }
      } on LocalStorageException catch (error) {
        final failedState = state.copyForCubit(storageError: error.message);
        failedState.setChangeCallback(_publishState);
        emit(failedState);
      }
    });
  }

  StoredAppData _storedData(AppState appState) => StoredAppData(
        profiles: appState.profiles,
        medicines: appState.medicines,
        doseLogs: appState.doseLogs,
        checkIns: appState.checkIns,
        settings: {
          'active_profile_id': appState.activeProfile.id,
          'locale': appState.locale.languageCode,
          'text_size': appState.textSize.name,
        },
      );

  @override
  Future<void> close() async {
    await _writeQueue;
    await _database.close();
    await super.close();
  }
}
