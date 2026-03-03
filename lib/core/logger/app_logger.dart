import 'package:injectable/injectable.dart';
import 'package:logger/logger.dart';

@lazySingleton
class AppLogger {
  AppLogger()
    : _logger = Logger(
        printer: PrettyPrinter(
          methodCount: 0,
          errorMethodCount: 3,
          lineLength: 100,
          colors: false,
          printEmojis: false,
        ),
      );

  final Logger _logger;

  void info(String message, {Map<String, Object?> context = const {}}) {
    _logger.i(_buildMessage(message, context));
  }

  void warn(String message, {Map<String, Object?> context = const {}}) {
    _logger.w(_buildMessage(message, context));
  }

  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) {
    _logger.e(
      _buildMessage(message, context),
      error: error,
      stackTrace: stackTrace,
    );
  }

  String _buildMessage(String message, Map<String, Object?> context) {
    final sanitizedContext = _sanitize(context);
    if (sanitizedContext.isEmpty) {
      return message;
    }

    return '$message | $sanitizedContext';
  }

  Map<String, Object?> _sanitize(Map<String, Object?> context) {
    final sanitized = <String, Object?>{};

    for (final entry in context.entries) {
      if (_isSensitive(entry.key)) {
        continue;
      }

      sanitized[entry.key] = entry.value;
    }

    return sanitized;
  }

  bool _isSensitive(String key) {
    final lowerKey = key.toLowerCase();

    return lowerKey.contains('token') ||
        lowerKey.contains('secret') ||
        lowerKey.contains('password') ||
        lowerKey.contains('authorization') ||
        lowerKey == 'apikey' ||
        lowerKey == 'api_key';
  }
}
