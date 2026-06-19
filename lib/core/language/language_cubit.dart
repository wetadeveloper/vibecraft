import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

part 'language_state.dart';

class LanguageCubit extends Cubit<LanguageState> {
  final SharedPreferences _prefs;
  static const String _systemValue = 'system';

  LanguageCubit(this._prefs) : super(LanguageState.initial()) {
    _load();
  }

  void _load() {
    final stored = _prefs.getString(StorageConstants.languageCode);
    if (stored == null || stored == _systemValue) return;
    emit(state.copyWith(locale: Locale(stored), isSystemDefault: false));
  }

  Future<void> changeLanguage(Locale locale) async {
    await _prefs.setString(StorageConstants.languageCode, locale.languageCode);
    emit(state.copyWith(locale: locale, isSystemDefault: false));
  }

  Future<void> setSystemDefault() async {
    await _prefs.setString(StorageConstants.languageCode, _systemValue);
    final code = PlatformDispatcher.instance.locale.languageCode;
    final fallback = (code == 'tr' || code == 'en') ? Locale(code) : const Locale('en');
    emit(state.copyWith(locale: fallback, isSystemDefault: true));
  }

  Future<void> setTurkish() => changeLanguage(const Locale('tr'));
  Future<void> setEnglish() => changeLanguage(const Locale('en'));

  Future<void> toggleLanguage() async {
    state.isTurkish ? await setEnglish() : await setTurkish();
  }
}
