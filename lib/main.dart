// App entry point: creates the repositories and Cubits, loads them, then starts Dawini.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubits/auth/auth_cubit.dart';
import 'cubits/checkin/checkin_cubit.dart';
import 'cubits/doctors/doctors_cubit.dart';
import 'cubits/medicines/medicines_cubit.dart';
import 'cubits/profiles/profiles_cubit.dart';
import 'cubits/settings/settings_cubit.dart';
import 'data/memory_store.dart';
import 'database/app_database.dart';
import 'repositories/auth_repository.dart';
import 'repositories/demo_data_repository.dart';
import 'repositories/checkin_repository.dart';
import 'repositories/doctor_repository.dart';
import 'repositories/medicine_repository.dart';
import 'repositories/profile_repository.dart';
import 'repositories/settings_repository.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(await createApp());
}

// Builds every Cubit and loads its data before the first frame.
// sqflite does not run in the browser, so on Chrome (and in the unit tests)
// the same repositories work on an in-memory copy of the demo data instead.
Future<Widget> createApp({bool inMemory = kIsWeb}) async {
  final ProfileRepository profileRepository;
  final MedicineRepository medicineRepository;
  final CheckInRepository checkInRepository;
  final DemoDataRepository demoDataRepository;
  if (inMemory) {
    final store = MemoryStore();
    profileRepository = MemoryProfileRepository(store);
    medicineRepository = MemoryMedicineRepository(store);
    checkInRepository = MemoryCheckInRepository(store);
    demoDataRepository = MemoryDemoDataRepository(store);
  } else {
    final db = AppDatabase();
    profileRepository = SqliteProfileRepository(db);
    medicineRepository = SqliteMedicineRepository(db);
    checkInRepository = SqliteCheckInRepository(db);
    demoDataRepository = SqliteDemoDataRepository(db);
  }

  final settingsCubit = SettingsCubit(SettingsRepository(), demoDataRepository);
  final profilesCubit = ProfilesCubit(profileRepository);
  await Future.wait([settingsCubit.load(), profilesCubit.load()]);

  // Created after profiles are loaded so they start on the right profile.
  final medicinesCubit = MedicinesCubit(medicineRepository, profilesCubit);
  final checkInCubit = CheckInCubit(checkInRepository, profilesCubit);
  await Future.wait([medicinesCubit.load(), checkInCubit.load()]);

  final doctorRepository = DoctorRepository();
  final doctorsCubit = DoctorsCubit(doctorRepository);
  final authCubit = AuthCubit(AuthRepository(doctorRepository));
  await doctorsCubit.load();

  return MultiBlocProvider(
    providers: [
      BlocProvider.value(value: settingsCubit),
      BlocProvider.value(value: profilesCubit),
      BlocProvider.value(value: medicinesCubit),
      BlocProvider.value(value: checkInCubit),
      BlocProvider.value(value: doctorsCubit),
      BlocProvider.value(value: authCubit),
    ],
    child: const DawiniApp(),
  );
}
