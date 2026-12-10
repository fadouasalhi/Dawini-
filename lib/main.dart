// App entry point: creates the repositories and Cubits, loads them, then starts Dawini.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'cubits/auth/auth_cubit.dart';
import 'cubits/checkin/checkin_cubit.dart';
import 'cubits/doctors/doctors_cubit.dart';
import 'cubits/medicines/medicines_cubit.dart';
import 'cubits/profiles/profiles_cubit.dart';
import 'cubits/settings/settings_cubit.dart';
import 'providers/app_state.dart';
import 'repositories/auth_repository.dart';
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
// The smoke test uses this too, so both start the app the same way.
Future<Widget> createApp() async {
  final settingsCubit = SettingsCubit(SettingsRepository());
  final profilesCubit = ProfilesCubit(ProfileRepository());
  await Future.wait([settingsCubit.load(), profilesCubit.load()]);

  // Created after profiles are loaded so they start on the right profile.
  final medicinesCubit = MedicinesCubit(MedicineRepository(), profilesCubit);
  final checkInCubit = CheckInCubit(CheckInRepository(), profilesCubit);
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
    child: ChangeNotifierProvider(
      create: (_) => AppState(profilesCubit.state.activeProfile),
      child: const DawiniApp(),
    ),
  );
}
