// Root MaterialApp with theme, English/Arabic localization, and text scaling.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'cubits/profiles/profiles_cubit.dart';
import 'cubits/profiles/profiles_state.dart';
import 'cubits/settings/settings_cubit.dart';
import 'cubits/settings/settings_state.dart';
import 'providers/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/language_screen.dart';

class DawiniApp extends StatelessWidget {
  const DawiniApp({super.key});

  @override
  Widget build(BuildContext context) {
    // When the user picks another profile, tell the parts that still live in
    // AppState so they filter medicines and check-ins for the right person.
    return BlocListener<ProfilesCubit, ProfilesState>(
      listenWhen: (prev, curr) => prev.activeProfile != curr.activeProfile,
      listener: (context, profiles) =>
          context.read<AppState>().setActiveProfile(profiles.activeProfile),
      child: _buildApp(),
    );
  }

  // Rebuild the whole app when the language or text size changes.
  Widget _buildApp() {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settings) {
        return MaterialApp(
          title: 'Dawini',
          debugShowCheckedModeBanner: false,

          theme: AppTheme.light,

          locale: settings.locale,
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
                textScaler: TextScaler.linear(settings.textSize.scaleFactor),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const LanguageScreen(),
        );
      },
    );
  }
}
