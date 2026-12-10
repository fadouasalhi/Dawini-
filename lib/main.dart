// App entry point that configures Cubit state and launches Dawini.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'providers/app_cubit.dart';
import 'providers/firebase_cubit.dart';
import 'providers/supabase_cubit.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Supabase.initialize(
      url: 'https://trhdkyisqjhvmwjgogqd.supabase.co',
      anonKey: 'sb_publishable_ILeWEZyIoNy0y3u6Xcpl2g_GY90cebB',
    );
  } catch (_) {
    // The app and local SQLite database remain usable if Supabase cannot initialize.
  }

  final appCubit = AppCubit();
  final firebaseCubit = FirebaseCubit();
  final supabaseCubit = SupabaseCubit();
  runApp(MultiBlocProvider(
    providers: [
      BlocProvider.value(value: appCubit),
      BlocProvider.value(value: firebaseCubit),
      BlocProvider.value(value: supabaseCubit),
    ],
    child: const DawiniApp(),
  ));
  unawaited(appCubit.initialize());
  unawaited(firebaseCubit.initialize());
  unawaited(supabaseCubit.initialize());
}
