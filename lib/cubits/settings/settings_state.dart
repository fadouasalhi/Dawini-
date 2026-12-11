// App-wide settings: language and text size.

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

enum TextSizeOption { standard, large, extraLarge }

extension TextSizeValue on TextSizeOption {
  double get scaleFactor {
    switch (this) {
      case TextSizeOption.standard:
        return 1.0;
      case TextSizeOption.large:
        return 1.2;
      case TextSizeOption.extraLarge:
        return 1.4;
    }
  }
}

class SettingsState extends Equatable {
  final Locale locale;
  final TextSizeOption textSize;

  const SettingsState({
    this.locale = const Locale('en'),
    this.textSize = TextSizeOption.standard,
  });

  SettingsState copyWith({Locale? locale, TextSizeOption? textSize}) {
    return SettingsState(
      locale: locale ?? this.locale,
      textSize: textSize ?? this.textSize,
    );
  }

  @override
  List<Object?> get props => [locale, textSize];
}
