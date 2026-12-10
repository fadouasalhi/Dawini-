import 'package:dawini/data/dummy_data.dart';
import 'package:dawini/data/local_database.dart';
import 'package:dawini/data/supabase_backend.dart';
import 'package:dawini/models/check_in.dart';
import 'package:dawini/models/dose_log.dart';
import 'package:dawini/models/medicine.dart';
import 'package:dawini/models/profile.dart';
import 'package:dawini/providers/app_state.dart';
import 'package:dawini/providers/supabase_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Supabase Cubit exposes connectivity and remote record counts', () async {
    final backend = _MemorySupabaseBackend();
    final cubit = SupabaseCubit(backend: backend);

    await cubit.initialize();
    expect(cubit.state.status, SupabaseStatus.ready);
    expect(cubit.state.userId, 'test-user');

    final appState = AppState();
    await cubit.syncLocalData(appState);

    expect(cubit.state.lastSyncAt, isNotNull);
    expect(cubit.state.profileCount, seedProfiles.length);
    expect(cubit.state.medicineCount, seedMedicines.length);
    expect(cubit.state.doseLogCount, seedDoseLogs.length);
    expect(cubit.state.checkInCount, seedCheckIns.length);
    expect(backend.synced, isTrue);

    await cubit.close();
  });

  test('Supabase sync reports a network or backend failure', () async {
    final backend = _FailingSupabaseBackend();
    final cubit = SupabaseCubit(backend: backend);

    await cubit.initialize();
    await cubit.syncLocalData(AppState());

    expect(cubit.state.status, SupabaseStatus.ready);
    expect(cubit.state.error, contains('Network unavailable'));
    expect(cubit.state.lastSyncAt, isNull);

    await cubit.close();
  });
}

class _FailingSupabaseBackend extends _MemorySupabaseBackend {
  @override
  Future<void> syncAppData(StoredAppData data) async {
    throw const SupabaseBackendException('Network unavailable');
  }
}

class _MemorySupabaseBackend implements SupabaseBackend {
  bool synced = false;

  @override
  Future<void> connect() async {}

  @override
  Future<String> get userId async => 'test-user';

  @override
  Future<bool> testConnectivity() async => true;

  @override
  Future<void> syncAppData(StoredAppData data) async {
    synced = true;
  }

  @override
  Future<List<Profile>> readProfiles() async =>
      List<Profile>.of(seedProfiles);

  @override
  Future<List<Medicine>> readMedicines() async =>
      List<Medicine>.of(seedMedicines);

  @override
  Future<List<DoseLog>> readDoseLogs() async =>
      List<DoseLog>.of(seedDoseLogs);

  @override
  Future<List<CheckIn>> readCheckIns() async =>
      List<CheckIn>.of(seedCheckIns);

  @override
  Future<void> createProfile(Profile profile) async {}

  @override
  Future<void> updateProfile(Profile profile) async {}

  @override
  Future<void> deleteProfile(String id) async {}

  @override
  Future<void> createMedicine(Medicine medicine) async {}

  @override
  Future<void> updateMedicine(Medicine medicine) async {}

  @override
  Future<void> deleteMedicine(String id) async {}

  @override
  Future<void> createDoseLog(DoseLog log) async {}

  @override
  Future<void> updateDoseLog(DoseLog log) async {}

  @override
  Future<void> deleteDoseLog(String id) async {}

  @override
  Future<void> createCheckIn(CheckIn checkIn) async {}

  @override
  Future<void> updateCheckIn(CheckIn checkIn) async {}

  @override
  Future<void> deleteCheckIn(String id) async {}
}
