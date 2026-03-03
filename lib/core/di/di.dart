import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import 'injectable.dart';

Future<void> configureDependencies() async {
  final appConfig = AppConfig.fromEnvironment();

  await Supabase.initialize(
    url: appConfig.supabaseUrl,
    anonKey: appConfig.supabaseAnonKey,
  );

  initDependencies();
}
