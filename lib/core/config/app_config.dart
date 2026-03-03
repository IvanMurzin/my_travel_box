class AppConfig {
  const AppConfig({
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.envName,
    required this.oauthRedirectUrl,
  });

  final String supabaseUrl;
  final String supabaseAnonKey;
  final String envName;
  final String oauthRedirectUrl;

  factory AppConfig.fromEnvironment() {
    const supabaseUrl = String.fromEnvironment('supabaseUrl');
    const supabaseAnonKey = String.fromEnvironment('supabaseAnonKey');
    const envName = String.fromEnvironment('envName', defaultValue: 'dev');
    const oauthRedirectUrl = String.fromEnvironment(
      'oauthRedirectUrl',
      defaultValue: 'io.supabase.flutter://login-callback/',
    );

    if (supabaseUrl.isEmpty ||
        supabaseAnonKey.isEmpty ||
        oauthRedirectUrl.isEmpty) {
      throw StateError(
        'Missing dart defines. Run with --dart-define-from-file=.config.dev.json',
      );
    }

    return const AppConfig(
      supabaseUrl: supabaseUrl,
      supabaseAnonKey: supabaseAnonKey,
      envName: envName,
      oauthRedirectUrl: oauthRedirectUrl,
    );
  }
}
