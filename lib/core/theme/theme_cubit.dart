import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

part 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  final SharedPreferences _prefs;

  ThemeCubit(this._prefs) : super(const ThemeState()) {
    _loadTheme();
  }

  void _loadTheme() {
    final stored = _prefs.getString(StorageConstants.themeMode);
    if (stored != null) {
      emit(state.copyWith(themeMode: _parse(stored)));
    }
  }

  Future<void> setLight() => _set(ThemeMode.light);
  Future<void> setDark() => _set(ThemeMode.dark);
  Future<void> setSystem() => _set(ThemeMode.system);

  Future<void> toggle() async {
    state.isDark ? await setLight() : await setDark();
  }

  Future<void> _set(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _prefs.setString(StorageConstants.themeMode, mode.name);
  }

  ThemeMode _parse(String value) => switch (value) {
    'dark' => ThemeMode.dark,
    'light' => ThemeMode.light,
    _ => ThemeMode.system,
  };
}
