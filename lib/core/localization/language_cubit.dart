import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';

import 'package:shwe_tin/core/localization/app_language.dart';

/// App-wide language controller.
///
/// Reads the persisted choice from `app_settings_box` synchronously (Hive
/// boxes are opened before DI) and writes back on every change. The box is
/// optional so widget tests can use the cubit without touching disk.
class LanguageCubit extends Cubit<AppLanguage> {
  LanguageCubit([Box<dynamic>? settingsBox])
    : _settingsBox = settingsBox,
      super(_readSaved(settingsBox));

  /// Key inside `HiveBoxes.appSettings`.
  static const String storageKey = 'language_code';

  final Box<dynamic>? _settingsBox;

  Locale get locale => state.locale;

  bool get isEnglish => state == AppLanguage.en;

  void setLanguage(AppLanguage language) {
    if (state == language) return;
    emit(language);
    _settingsBox?.put(storageKey, language.code);
  }

  void toggle() {
    setLanguage(state == AppLanguage.en ? AppLanguage.my : AppLanguage.en);
  }

  static AppLanguage _readSaved(Box<dynamic>? settingsBox) {
    if (settingsBox == null) return AppLanguage.en;
    return AppLanguage.fromCode(settingsBox.get(storageKey) as String?);
  }
}
