// Keeps the language and text size choice.
// For now it only remembers them in memory, shared_preferences comes later.

import 'package:flutter/widgets.dart';

import '../cubits/settings/settings_state.dart';

class SettingsRepository {
  Locale _locale = const Locale('en');
  TextSizeOption _textSize = TextSizeOption.standard;

  Future<Locale> loadLocale() async => _locale;

  Future<TextSizeOption> loadTextSize() async => _textSize;

  Future<void> saveLocale(Locale locale) async => _locale = locale;

  Future<void> saveTextSize(TextSizeOption size) async => _textSize = size;
}
