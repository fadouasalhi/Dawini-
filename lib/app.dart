// lib/app.dart
// ─────────────────────────────────────────────────────────────────────────────
// DawiniApp – the root MaterialApp widget.
//
// Responsibilities:
//  • Wraps the entire widget tree with ChangeNotifierProvider<AppState>.
//  • Applies Material 3 theme from AppTheme.
//  • Reads locale and textScaleFactor from AppState.
//  • Wraps MediaQuery to inject the user-chosen text scale.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/language_screen.dart';

/// The root widget of Dawini.
///
/// Wrap this in [ChangeNotifierProvider] in [main.dart] so that
/// [AppState] is accessible anywhere in the tree via [context.watch].
class DawiniApp extends StatelessWidget {
  const DawiniApp({super.key});

  @override
  Widget build(BuildContext context) {
    // We watch AppState so the MaterialApp rebuilds when locale or
    // textSize changes (e.g. from Settings screen).
    final state = context.watch<AppState>();

    return MaterialApp(
      // ── App metadata ───────────────────────────────────────────────────────
      title: 'Dawini',
      debugShowCheckedModeBanner: false,

      // ── Material 3 theme ───────────────────────────────────────────────────
      theme: AppTheme.light,

      // ── Locale & RTL ───────────────────────────────────────────────────────
      locale: state.locale,
      // supportedLocales tells Flutter which locales the app handles.
      supportedLocales: const [
        Locale('en'), // English – LTR
        Locale('ar'), // Arabic  – RTL
      ],
      // localizationsDelegates provides built-in Material, Widgets (RTL),
      // and Cupertino translations for Arabic & English, including
      // AppBar, showDatePicker, and showTimePicker.
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // ── Root widget & global builder ───────────────────────────────────────
      // GlobalWidgetsLocalizations handles RTL/LTR directionality automatically
      // from `locale`. Here we apply the user's chosen textScaler to all routes.
      builder: (innerContext, child) {
        final mq = MediaQuery.of(innerContext);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: TextScaler.linear(state.textSize.scaleFactor),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const LanguageScreen(),
    );
  }
}
