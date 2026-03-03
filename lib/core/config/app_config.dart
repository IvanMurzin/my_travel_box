class AppConfig {
  const AppConfig({
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.envName,
  });

  final String supabaseUrl;
  final String supabaseAnonKey;
  final String envName;

  factory AppConfig.fromEnvironment() {
    const supabaseUrl = String.fromEnvironment('supabaseUrl');
    const supabaseAnonKey = String.fromEnvironment('supabaseAnonKey');
    const envName = String.fromEnvironment('envName', defaultValue: 'dev');

    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw StateError(
        'Missing dart defines. Run with --dart-define-from-file=.config.dev.json',
      );
    }

    return const AppConfig(
      supabaseUrl: supabaseUrl,
      supabaseAnonKey: supabaseAnonKey,
      envName: envName,
    );
  }
}
