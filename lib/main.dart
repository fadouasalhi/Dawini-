// App entry point: creates the repositories and Cubits, loads them, then starts Dawini.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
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
import 'repositories/device_token_repository.dart';
import 'repositories/drug_info_repository.dart';
import 'repositories/checkin_repository.dart';
import 'repositories/doctor_repository.dart';
import 'repositories/medicine_repository.dart';
import 'repositories/profile_repository.dart';
import 'repositories/settings_repository.dart';
import 'services/push_notifications.dart';
import 'services/reminder_coordinator.dart';
import 'services/reminder_notifications.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(await createApp());
}

// Builds every Cubit and loads its data before the first frame.
// sqflite does not run in the browser, so on Chrome (and in the unit tests)
// the same repositories work on an in-memory copy of the demo data instead.
// useSupabase is false only in the unit tests (no server there).
// Phone reminders only exist on Android and iOS.
Future<Widget> createApp({
  bool inMemory = kIsWeb,
  bool useSupabase = true,
  ReminderNotifications? reminders,
  PushNotifications? push,
  DrugInfoRepository? drugInfo,
}) async {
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

  // Backend for the teleconsultation only. Supabase.initialize just reads
  // the saved session, it does not need internet.
  final DoctorRepository doctorRepository;
  final AuthRepository authRepository;
  if (useSupabase) {
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabasePublishableKey,
    );
    doctorRepository = SupabaseDoctorRepository();
    authRepository = SupabaseAuthRepository();
  } else {
    doctorRepository = MemoryDoctorRepository();
    authRepository = MemoryAuthRepository();
  }
  final authCubit = AuthCubit(authRepository);
  final doctorsCubit = DoctorsCubit(doctorRepository, authCubit);
  // Not awaited: without internet the app still opens and the medicine
  // features work, only the doctor screens show "can't reach the service".
  unawaited(authCubit.connect());

  final notifications = reminders ?? _platformReminders();
  await notifications.init();
  ReminderCoordinator(
    notifications,
    medicinesCubit,
    profilesCubit,
    settingsCubit,
    appNavigatorKey,
  ).start();

  // Firebase is only for push (FCM). It needs Supabase for saving the token,
  // and google-services.json, which only exists for Android.
  final pushNotifications =
      push ??
      (useSupabase && _isPhone()
          ? FirebasePushNotifications(
              SupabaseDeviceTokenRepository(),
              (title, body) => notifications.showNow(title, body),
            )
          : NoPushNotifications());
  unawaited(pushNotifications.init());
  // Save the token for the patient, and again if a doctor logs in.
  pushNotifications.userChanged(authCubit.state.userId);
  authCubit.stream
      .map((s) => s.userId)
      .distinct()
      .listen(pushNotifications.userChanged);

  return MultiRepositoryProvider(
    providers: [
      RepositoryProvider<DrugInfoRepository>.value(
        value: drugInfo ?? OpenFdaDrugInfoRepository(),
      ),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider.value(value: settingsCubit),
        BlocProvider.value(value: profilesCubit),
        BlocProvider.value(value: medicinesCubit),
        BlocProvider.value(value: checkInCubit),
        BlocProvider.value(value: doctorsCubit),
        BlocProvider.value(value: authCubit),
      ],
      child: const DawiniApp(),
    ),
  );
}

bool _isPhone() =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

ReminderNotifications _platformReminders() =>
    _isPhone() ? LocalReminderNotifications() : NoReminderNotifications();
