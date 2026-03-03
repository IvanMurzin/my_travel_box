import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/local_storage/locale_storage.dart';

@lazySingleton
class AppLocaleController extends ValueNotifier<Locale?> {
  AppLocaleController(this._localeStorage) : super(null) {
    _restore();
  }

  final LocaleStorage _localeStorage;

  static const Set<String> _supportedCodes = {'en', 'ru'};

  String get localeCode {
    final current = value;
    if (current == null) {
      return 'system';
    }
    return current.languageCode;
  }

  Future<void> setPreference(String? localeCode) async {
    if (localeCode == null || localeCode.isEmpty || localeCode == 'system') {
      value = null;
      await _localeStorage.writeLocaleCode('system');
      return;
    }

    final normalized = localeCode.toLowerCase();
    if (_supportedCodes.contains(normalized)) {
      value = Locale(normalized);
      await _localeStorage.writeLocaleCode(normalized);
      return;
    }

    value = null;
    await _localeStorage.writeLocaleCode('system');
  }

  Future<void> _restore() async {
    final stored = await _localeStorage.readLocaleCode();
    if (stored == null || stored.isEmpty || stored == 'system') {
      value = null;
      return;
    }

    final normalized = stored.toLowerCase();
    if (_supportedCodes.contains(normalized)) {
      value = Locale(normalized);
      return;
    }

    value = null;
  }
}
