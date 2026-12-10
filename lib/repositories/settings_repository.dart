// Saves the language and text size with shared_preferences,
// so the choice is still there after the app is closed.

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cubits/settings/settings_state.dart';

class SettingsRepository {
  static const _localeKey = 'locale';
  static const _textSizeKey = 'text_size';

  Future<Locale> loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    return Locale(prefs.getString(_localeKey) ?? 'en');
  }

  Future<TextSizeOption> loadTextSize() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_textSizeKey);
    return TextSizeOption.values.where((o) => o.name == name).firstOrNull ??
        TextSizeOption.standard;
  }

  Future<void> saveLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
  }

  Future<void> saveTextSize(TextSizeOption size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_textSizeKey, size.name);
  }
}
