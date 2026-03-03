enum AppThemeMode {
  system('system'),
  light('light'),
  dark('dark');

  const AppThemeMode(this.value);

  final String value;

  static AppThemeMode? fromValue(String? value) {
    if (value == null) {
      return null;
    }

    for (final mode in AppThemeMode.values) {
      if (mode.value == value) {
        return mode;
      }
    }

    return null;
  }
}
