// lib/main.dart
// ─────────────────────────────────────────────────────────────────────────────
// Dawini – entry point
//
// Sets up the ChangeNotifierProvider for AppState and launches DawiniApp.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'app.dart';

void main() {
  // Ensure Flutter bindings are ready before we do any platform work.
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    // ChangeNotifierProvider creates AppState once and makes it available
    // to the entire widget tree.  Any widget can call:
    //   context.watch<AppState>()   – listen for changes
    //   context.read<AppState>()    – read without listening
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const DawiniApp(),
    ),
  );
}
