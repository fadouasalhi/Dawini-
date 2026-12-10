import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/local_database.dart';
import '../data/supabase_backend.dart';
import '../models/check_in.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';
import '../models/profile.dart';
import 'app_state.dart';

enum SupabaseStatus {
  notInitialized,
  initializing,
  ready,
  error,
}

class SupabaseState {
  const SupabaseState({
    this.status = SupabaseStatus.notInitialized,
    this.userId,
    this.error,
    this.lastConnectedAt,
    this.lastSyncAt,
    this.isSyncing = false,
    this.profileCount = 0,
    this.medicineCount = 0,
    this.doseLogCount = 0,
    this.checkInCount = 0,
  });

  final SupabaseStatus status;
  final String? userId;
  final String? error;
  final DateTime? lastConnectedAt;
  final DateTime? lastSyncAt;
  final bool isSyncing;
  final int profileCount;
  final int medicineCount;
  final int doseLogCount;
  final int checkInCount;
}

class SupabaseCubit extends Cubit<SupabaseState> {
  SupabaseCubit({SupabaseBackend? backend})
      : _backend = backend ?? SupabaseRepository(),
        super(const SupabaseState());

  final SupabaseBackend _backend;

  Future<void> initialize() async {
    if (state.status == SupabaseStatus.ready ||
        state.status == SupabaseStatus.initializing) {
      return;
    }
    emit(const SupabaseState(status: SupabaseStatus.initializing));
    try {
      await _backend.connect();
      final connected = await _backend.testConnectivity();
      final uid = await _backend.userId;
      emit(SupabaseState(
        status: connected ? SupabaseStatus.ready : SupabaseStatus.error,
        userId: uid,
        lastConnectedAt: DateTime.now(),
      ));
    } on AuthException catch (error) {
      emit(SupabaseState(
        status: SupabaseStatus.error,
        error: error.message,
      ));
    } on PostgrestException catch (error) {
      emit(SupabaseState(
        status: SupabaseStatus.error,
        error: error.message,
      ));
    } on SupabaseBackendException catch (error) {
      emit(SupabaseState(
        status: SupabaseStatus.error,
        error: error.message,
      ));
    } on Exception catch (error) {
      emit(SupabaseState(
        status: SupabaseStatus.error,
        error: error.toString(),
      ));
    }
  }

  Future<void> testConnection() => initialize();

  Future<void> syncLocalData(AppState appState) async {
    if (state.status != SupabaseStatus.ready) await initialize();
    if (state.status != SupabaseStatus.ready) return;

    emit(SupabaseState(
      status: SupabaseStatus.ready,
      userId: state.userId,
      lastConnectedAt: state.lastConnectedAt,
      lastSyncAt: state.lastSyncAt,
      isSyncing: true,
      profileCount: state.profileCount,
      medicineCount: state.medicineCount,
      doseLogCount: state.doseLogCount,
      checkInCount: state.checkInCount,
    ));
    try {
      await _backend.syncAppData(_storedData(appState));
      final counts = await readRecordCounts();
      emit(SupabaseState(
        status: SupabaseStatus.ready,
        userId: state.userId,
        lastConnectedAt: state.lastConnectedAt,
        lastSyncAt: DateTime.now(),
        profileCount: counts.$1,
        medicineCount: counts.$2,
        doseLogCount: counts.$3,
        checkInCount: counts.$4,
      ));
    } on AuthException catch (error) {
      _emitSyncError(error.message);
    } on PostgrestException catch (error) {
      _emitSyncError(error.message);
    } on SupabaseBackendException catch (error) {
      _emitSyncError(error.message);
    } on Exception catch (error) {
      _emitSyncError(error.toString());
    }
  }

  void _emitSyncError(String error) {
    emit(SupabaseState(
      status: SupabaseStatus.ready,
      userId: state.userId,
      error: error,
      lastConnectedAt: state.lastConnectedAt,
      lastSyncAt: state.lastSyncAt,
      profileCount: state.profileCount,
      medicineCount: state.medicineCount,
      doseLogCount: state.doseLogCount,
      checkInCount: state.checkInCount,
    ));
  }

  Future<(int, int, int, int)> readRecordCounts() async {
    final profiles = await _backend.readProfiles();
    final medicines = await _backend.readMedicines();
    final doseLogs = await _backend.readDoseLogs();
    final checkIns = await _backend.readCheckIns();
    return (
      profiles.length,
      medicines.length,
      doseLogs.length,
      checkIns.length,
    );
  }

  Future<List<Profile>> readProfiles() => _backend.readProfiles();
  Future<void> createProfile(Profile profile) =>
      _backend.createProfile(profile);
  Future<void> updateProfile(Profile profile) =>
      _backend.updateProfile(profile);
  Future<void> deleteProfile(String id) => _backend.deleteProfile(id);

  Future<List<Medicine>> readMedicines() => _backend.readMedicines();
  Future<void> createMedicine(Medicine medicine) =>
      _backend.createMedicine(medicine);
  Future<void> updateMedicine(Medicine medicine) =>
      _backend.updateMedicine(medicine);
  Future<void> deleteMedicine(String id) => _backend.deleteMedicine(id);

  Future<List<DoseLog>> readDoseLogs() => _backend.readDoseLogs();
  Future<void> createDoseLog(DoseLog log) => _backend.createDoseLog(log);
  Future<void> updateDoseLog(DoseLog log) => _backend.updateDoseLog(log);
  Future<void> deleteDoseLog(String id) => _backend.deleteDoseLog(id);

  Future<List<CheckIn>> readCheckIns() => _backend.readCheckIns();
  Future<void> createCheckIn(CheckIn checkIn) =>
      _backend.createCheckIn(checkIn);
  Future<void> updateCheckIn(CheckIn checkIn) =>
      _backend.updateCheckIn(checkIn);
  Future<void> deleteCheckIn(String id) => _backend.deleteCheckIn(id);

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
}
