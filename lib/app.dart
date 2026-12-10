// Root MaterialApp with theme, English/Arabic localization, and text scaling.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'providers/app_cubit.dart';
import 'providers/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/language_screen.dart';

class DawiniApp extends StatelessWidget {
  const DawiniApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppCubit>().state;

    return MaterialApp(
      title: 'Dawini',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.light,

      locale: state.locale,
      supportedLocales: const [
        Locale('en'), // English – LTR
        Locale('ar'), // Arabic  – RTL
      ],
      // localizationsDelegates provides built-in Material, Widgets (RTL),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // GlobalWidgetsLocalizations handles RTL/LTR directionality automatically
      // from `locale`. Here we apply the user's chosen textScaler to all routes.
      builder: (innerContext, child) {
        final mq = MediaQuery.of(innerContext);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: TextScaler.linear(state.textSize.scaleFactor),
          ),
          child: Column(
            children: [
              if (state.storageError != null)
                Material(
                  color: Colors.red.shade50,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.storageError!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Expanded(child: child ?? const SizedBox.shrink()),
            ],
          ),
        );
      },
      home: const _StartupGate(),
    );
  }
}

class _StartupGate extends StatelessWidget {
  const _StartupGate();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppCubit>().state;
    if (state.isInitializing) return const _StartupScreen();
    final error = state.startupError;
    if (error != null) return _StartupErrorScreen(message: error);
    return const LanguageScreen();
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
}

class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.storage_rounded, size: 48),
                const SizedBox(height: 16),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.read<AppCubit>().initialize(),
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      );
}
