import 'app_error_code.dart';

class Failure {
  const Failure._({required this.code, required this.message, this.statusCode});

  final AppErrorCode code;
  final String message;
  final int? statusCode;

  String get codeValue => code.value;

  factory Failure.unauthorized([String message = 'Unauthorized']) {
    return Failure._(
      code: AppErrorCode.unauthorized,
      message: message,
      statusCode: 401,
    );
  }

  factory Failure.forbidden([String message = 'Forbidden']) {
    return Failure._(
      code: AppErrorCode.forbidden,
      message: message,
      statusCode: 403,
    );
  }

  factory Failure.notFound([String message = 'Not found']) {
    return Failure._(
      code: AppErrorCode.notFound,
      message: message,
      statusCode: 404,
    );
  }

  factory Failure.validation([String message = 'Validation error']) {
    return Failure._(
      code: AppErrorCode.validation,
      message: message,
      statusCode: 422,
    );
  }

  factory Failure.network([String message = 'Network error']) {
    return Failure._(code: AppErrorCode.network, message: message);
  }

  factory Failure.server([String message = 'Server error']) {
    return Failure._(code: AppErrorCode.server, message: message);
  }

  factory Failure.unexpected([String message = 'Unexpected error']) {
    return Failure._(code: AppErrorCode.unexpected, message: message);
  }

  factory Failure.fromStatusCode(int statusCode, {String? message}) {
    final normalizedMessage = message ?? 'Request failed';

    if (statusCode == 401) {
      return Failure.unauthorized(normalizedMessage);
    }
    if (statusCode == 403) {
      return Failure.forbidden(normalizedMessage);
    }
    if (statusCode == 404) {
      return Failure.notFound(normalizedMessage);
    }
    if (statusCode == 422) {
      return Failure.validation(normalizedMessage);
    }
    if (statusCode >= 500 && statusCode < 600) {
      return Failure.server(normalizedMessage);
    }

    return Failure.unexpected(normalizedMessage);
  }

  factory Failure.fromCode(
    String code, {
    required String message,
    int? statusCode,
  }) {
    final normalizedCode = code.toLowerCase();

    if (normalizedCode == AppErrorCode.unauthorized.value) {
      return Failure.unauthorized(message);
    }
    if (normalizedCode == AppErrorCode.forbidden.value) {
      return Failure.forbidden(message);
    }
    if (normalizedCode == AppErrorCode.notFound.value) {
      return Failure.notFound(message);
    }
    if (normalizedCode == AppErrorCode.validation.value) {
      return Failure.validation(message);
    }
    if (normalizedCode == AppErrorCode.network.value) {
      return Failure.network(message);
    }
    if (normalizedCode == AppErrorCode.server.value) {
      return Failure.server(message);
    }
    if (normalizedCode == 'server_error' ||
        normalizedCode == 'upstream_error') {
      return Failure.server(message);
    }
    if (normalizedCode == 'invalid_secret') {
      return Failure.unauthorized(message);
    }
    if (statusCode != null) {
      return Failure.fromStatusCode(statusCode, message: message);
    }

    return Failure.unexpected(message);
  }
}
