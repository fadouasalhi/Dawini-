// App entry point: creates the repositories and Cubits, loads them, then starts Dawini.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'cubits/profiles/profiles_cubit.dart';
import 'cubits/settings/settings_cubit.dart';
import 'providers/app_state.dart';
import 'repositories/profile_repository.dart';
import 'repositories/settings_repository.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load before runApp so the first frame already has the right language.
  final settingsCubit = SettingsCubit(SettingsRepository());
  final profilesCubit = ProfilesCubit(ProfileRepository());
  await Future.wait([settingsCubit.load(), profilesCubit.load()]);

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: settingsCubit),
        BlocProvider.value(value: profilesCubit),
      ],
      child: ChangeNotifierProvider(
        create: (_) => AppState(profilesCubit.state.activeProfile),
        child: const DawiniApp(),
      ),
    ),
  );
}
