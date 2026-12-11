// Changes the language and text size. MaterialApp rebuilds from this state.

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/demo_data_repository.dart';
import '../../repositories/settings_repository.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final SettingsRepository _repository;
  final DemoDataRepository _demoData;

  SettingsCubit(this._repository, this._demoData)
    : super(const SettingsState());

  // Called once in main() before the first frame.
  Future<void> load() async {
    final locale = await _repository.loadLocale();
    final textSize = await _repository.loadTextSize();
    emit(SettingsState(locale: locale, textSize: textSize));
  }

  Future<void> setLocale(Locale locale) async {
    emit(state.copyWith(locale: locale));
    await _repository.saveLocale(locale);
  }

  Future<void> setTextSize(TextSizeOption size) async {
    emit(state.copyWith(textSize: size));
    await _repository.saveTextSize(size);
  }

  // Language and text size are kept, only the health data goes back to the seed.
  // The Settings screen reloads the other Cubits afterwards.
  Future<void> resetDemoData() => _demoData.resetToSeed();
}
