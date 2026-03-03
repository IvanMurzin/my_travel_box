import 'dart:async';

import 'package:flutter/material.dart';
import 'package:my_travel_box/app.dart';
import 'package:my_travel_box/core/di/di.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/logger/app_logger.dart';

Future<void> main() async {
  AppLogger? appLogger;

  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await configureDependencies();
      appLogger = getIt<AppLogger>();

      FlutterError.onError = (details) {
        appLogger?.error(
          'flutter_error',
          error: details.exception,
          stackTrace: details.stack,
        );
        FlutterError.presentError(details);
      };

      runApp(const App());
    },
    (error, stackTrace) {
      appLogger?.error(
        'unhandled_exception',
        error: error,
        stackTrace: stackTrace,
      );
    },
  );
}
