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
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/nav_shell.dart';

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
      // localizationsDelegates includes the Material widgets delegate so that
      // built-in widgets (DatePicker, etc.) also respect the locale.
      localizationsDelegates: const [
        // We use our own strings.dart instead of generated ARB files,
        // so no AppLocalizations delegate is needed here.
        // DefaultMaterialLocalizations is included automatically.
      ],

      // ── Root widget ────────────────────────────────────────────────────────
      // We wrap the NavShell in a Builder + MediaQuery override so that the
      // user's text-size preference scales all text in the app.
      home: Builder(
        builder: (innerContext) {
          final mq = MediaQuery.of(innerContext);
          return MediaQuery(
            // Override the system text scale with the user's chosen scale.
            data: mq.copyWith(
              textScaler: TextScaler.linear(state.textSize.scaleFactor),
            ),
            child: const NavShell(),
          );
        },
      ),
    );
  }
}
