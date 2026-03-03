import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/local_storage/theme_mode_storage.dart';
import 'package:my_travel_box/core/types/app_theme_mode.dart';

@lazySingleton
class DSThemeController extends ValueNotifier<ThemeMode> {
  DSThemeController(this._themeModeStorage) : super(ThemeMode.system) {
    _restore();
  }

  final ThemeModeStorage _themeModeStorage;

  AppThemeMode get mode {
    return switch (value) {
      ThemeMode.system => AppThemeMode.system,
      ThemeMode.light => AppThemeMode.light,
      ThemeMode.dark => AppThemeMode.dark,
    };
  }

  Future<void> setMode(AppThemeMode? mode) async {
    final nextMode = switch (mode ?? AppThemeMode.system) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
    };

    value = nextMode;
    await _themeModeStorage.writeThemeMode(nextMode);
  }

  Future<void> _restore() async {
    final stored = await _themeModeStorage.readThemeMode();
    if (stored != null) {
      value = stored;
    }
  }
}
