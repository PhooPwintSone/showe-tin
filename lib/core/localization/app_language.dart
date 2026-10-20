import 'package:flutter/widgets.dart';

/// The two languages the app ships with.
///
/// English (`en`) is the default so a fresh install matches the bundled Hive
/// fixtures and the existing Material defaults. Once the user taps the AppBar
/// toggle the choice is persisted in `app_settings_box` and restored on the
/// next launch.
enum AppLanguage {
  en(code: 'en', nativeLabel: 'English'),
  my(code: 'my', nativeLabel: 'မြန်မာ');

  const AppLanguage({required this.code, required this.nativeLabel});

  /// Stable code written to Hive (`en` / `my`).
  final String code;

  /// Label shown inside the compact `EN | မြန်မာ` toggle.
  final String nativeLabel;

  /// Locale exposed to the rest of the app.
  Locale get locale => Locale(code);

  bool get isMyanmar => this == AppLanguage.my;

  static AppLanguage fromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return AppLanguage.en;
  }
}
