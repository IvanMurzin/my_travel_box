import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@lazySingleton
class LocaleStorage {
  static const _key = 'app_locale';

  Future<String?> readLocaleCode() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  Future<void> writeLocaleCode(String? localeCode) async {
    final prefs = await SharedPreferences.getInstance();

    if (localeCode == null || localeCode.isEmpty || localeCode == 'system') {
      await prefs.remove(_key);
      return;
    }

    await prefs.setString(_key, localeCode);
  }
}
