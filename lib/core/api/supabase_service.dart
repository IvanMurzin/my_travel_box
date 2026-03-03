import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../logger/app_logger.dart';
import '../types/failure.dart';
import '../types/result.dart';
import 'api_envelope.dart';

typedef ApiDataMapper<T> = T Function(Object? data);

@lazySingleton
class SupabaseService {
  SupabaseService(this._client, this._logger);

  final SupabaseClient _client;
  final AppLogger _logger;
  final Random _random = Random.secure();

  Future<Result<T>> call<T>({
    required String functionName,
    HttpMethod method = HttpMethod.post,
    Map<String, dynamic>? query,
    Object? body,
    ApiDataMapper<T>? dataMapper,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final requestId = _buildRequestId();
    final accessToken = _client.auth.currentSession?.accessToken;
    final headers = <String, String>{
      'x-request-id': requestId,
      if (accessToken != null && accessToken.isNotEmpty)
        'Authorization': 'Bearer $accessToken',
    };

    _logger.info(
      'edge_request',
      context: {
        'functionName': functionName,
        'method': method.name.toUpperCase(),
        'status': 'request_started',
        'requestId': requestId,
        'hasQuery': query?.isNotEmpty ?? false,
        'hasBody': body != null,
      },
    );

    try {
      final response = await _client.functions
          .invoke(
            functionName,
            method: method,
            queryParameters: query,
            body: body,
            headers: headers,
          )
          .timeout(timeout);

      final statusCode = response.status;

      _logger.info(
        'edge_response',
        context: {
          'functionName': functionName,
          'method': method.name.toUpperCase(),
          'status': 'response_received',
          'statusCode': statusCode,
          'requestId': requestId,
        },
      );

      if (response.data is! Map<String, dynamic>) {
        return FailureResult<T>(
          Failure.unexpected('Edge function returned unexpected payload'),
        );
      }

      final responseData = response.data as Map<String, dynamic>;
      if (!responseData.containsKey('data') ||
          !responseData.containsKey('error') ||
          !responseData.containsKey('meta')) {
        return FailureResult<T>(
          Failure.unexpected('Edge function response is not an API envelope'),
        );
      }

      final envelope = ApiEnvelope<Object?>.fromJson(
        responseData,
        (value) => value,
      );

      if (envelope.error != null) {
        return FailureResult<T>(
          Failure.fromCode(
            envelope.error!.code,
            message: envelope.error!.message,
            statusCode: statusCode,
          ),
        );
      }

      if (statusCode >= 400) {
        return FailureResult<T>(
          Failure.fromStatusCode(statusCode, message: 'Request failed'),
        );
      }

      final data = envelope.data;
      if (dataMapper == null) {
        if (data is T) {
          return Success<T>(data);
        }
        return FailureResult<T>(
          Failure.unexpected('Response data does not match expected type'),
        );
      }

      return Success<T>(dataMapper(data));
    } on TimeoutException catch (error, stackTrace) {
      _logger.error(
        'edge_timeout',
        error: error,
        stackTrace: stackTrace,
        context: {
          'functionName': functionName,
          'method': method.name.toUpperCase(),
          'status': 'timeout',
          'requestId': requestId,
        },
      );
      return FailureResult<T>(
        Failure.network('Request timeout while calling edge function'),
      );
    } on SocketException catch (error, stackTrace) {
      _logger.error(
        'edge_network_error',
        error: error,
        stackTrace: stackTrace,
        context: {
          'functionName': functionName,
          'method': method.name.toUpperCase(),
          'status': 'network_error',
          'requestId': requestId,
        },
      );
      return FailureResult<T>(
        Failure.network('Network error while calling edge function'),
      );
    } catch (error, stackTrace) {
      final statusCode = _extractStatusCode(error);

      _logger.error(
        'edge_exception',
        error: error,
        stackTrace: stackTrace,
        context: {
          'functionName': functionName,
          'method': method.name.toUpperCase(),
          'status': 'exception',
          'statusCode': statusCode,
          'requestId': requestId,
        },
      );

      if (statusCode != null) {
        return FailureResult<T>(
          Failure.fromStatusCode(
            statusCode,
            message: _extractMessage(error) ?? 'Request failed',
          ),
        );
      }

      return FailureResult<T>(
        Failure.unexpected(
          _extractMessage(error) ?? 'Unexpected edge call error',
        ),
      );
    }
  }

  String _buildRequestId() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    final hex = bytes
        .map((value) => value.toRadixString(16).padLeft(2, '0'))
        .toList();
    return '${hex[0]}${hex[1]}${hex[2]}${hex[3]}-'
        '${hex[4]}${hex[5]}-'
        '${hex[6]}${hex[7]}-'
        '${hex[8]}${hex[9]}-'
        '${hex[10]}${hex[11]}${hex[12]}${hex[13]}${hex[14]}${hex[15]}';
  }

  int? _extractStatusCode(Object error) {
    try {
      final dynamic dynamicError = error;
      final status = dynamicError.status;
      if (status is int) {
        return status;
      }
    } catch (_) {}

    return null;
  }

  String? _extractMessage(Object error) {
    try {
      final dynamic dynamicError = error;
      final message = dynamicError.message;
      if (message is String && message.isNotEmpty) {
        return message;
      }
    } catch (_) {}

    final fallback = error.toString();
    if (fallback.isNotEmpty) {
      return fallback;
    }

    return null;
  }
}
