// App entry point: creates the repositories and Cubits, loads them, then starts Dawini.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'cubits/settings/settings_cubit.dart';
import 'providers/app_state.dart';
import 'repositories/settings_repository.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load before runApp so the first frame already has the right language.
  final settingsCubit = SettingsCubit(SettingsRepository());
  await settingsCubit.load();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: settingsCubit),
      ],
      child: ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const DawiniApp(),
      ),
    ),
  );
}
