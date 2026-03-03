import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/config/app_config.dart';
import 'package:my_travel_box/core/logger/app_logger.dart';
import 'package:my_travel_box/core/types/failure.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/auth/repository/i_auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

@LazySingleton(as: IAuthRepository)
class AuthRepository implements IAuthRepository {
  AuthRepository(this._client, this._appConfig, this._logger);

  final SupabaseClient _client;
  final AppConfig _appConfig;
  final AppLogger _logger;

  @override
  Future<Result<void>> signInEmail(String email, String password) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
      return const Success<void>(null);
    } on AuthException catch (error, stackTrace) {
      _logger.warn(
        'auth_sign_in_email_failed',
        context: {'error': error.toString()},
      );
      _logger.error(
        'auth_sign_in_email_exception',
        error: error,
        stackTrace: stackTrace,
      );
      return FailureResult<void>(_mapAuthFailure(error));
    } on SocketException {
      return FailureResult<void>(
        Failure.network('Network error while signing in'),
      );
    } catch (error, stackTrace) {
      _logger.error(
        'auth_sign_in_email_exception',
        error: error,
        stackTrace: stackTrace,
      );
      return FailureResult<void>(
        Failure.unexpected('Failed to sign in with email'),
      );
    }
  }

  @override
  Future<Result<void>> signUpEmail(
    String name,
    String email,
    String password,
  ) async {
    try {
      await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );
      return const Success<void>(null);
    } on AuthException catch (error, stackTrace) {
      _logger.warn(
        'auth_sign_up_email_failed',
        context: {'error': error.toString()},
      );
      _logger.error(
        'auth_sign_up_email_exception',
        error: error,
        stackTrace: stackTrace,
      );
      return FailureResult<void>(_mapAuthFailure(error));
    } on SocketException {
      return FailureResult<void>(
        Failure.network('Network error while signing up'),
      );
    } catch (error, stackTrace) {
      _logger.error(
        'auth_sign_up_email_exception',
        error: error,
        stackTrace: stackTrace,
      );
      return FailureResult<void>(
        Failure.unexpected('Failed to sign up with email'),
      );
    }
  }

  @override
  Future<Result<void>> signInGoogle() {
    return _signInOAuth(OAuthProvider.google);
  }

  @override
  Future<Result<void>> signInApple() {
    return _signInOAuth(OAuthProvider.apple);
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _client.auth.signOut();
      return const Success<void>(null);
    } on AuthException catch (error) {
      return FailureResult<void>(_mapAuthFailure(error));
    } on SocketException {
      return FailureResult<void>(
        Failure.network('Network error while signing out'),
      );
    } catch (_) {
      return FailureResult<void>(Failure.unexpected('Failed to sign out'));
    }
  }

  Future<Result<void>> _signInOAuth(OAuthProvider provider) async {
    try {
      final launched = await _client.auth.signInWithOAuth(
        provider,
        redirectTo: _appConfig.oauthRedirectUrl,
      );

      if (!launched) {
        return FailureResult<void>(
          Failure.unexpected('Failed to launch OAuth provider'),
        );
      }

      return const Success<void>(null);
    } on AuthException catch (error) {
      return FailureResult<void>(_mapAuthFailure(error));
    } on SocketException {
      return FailureResult<void>(
        Failure.network('Network error while starting OAuth flow'),
      );
    } catch (_) {
      return FailureResult<void>(
        Failure.unexpected('Failed to start OAuth flow'),
      );
    }
  }

  Failure _mapAuthFailure(AuthException error) {
    final statusCode = int.tryParse(error.statusCode ?? '');

    if (statusCode != null) {
      return Failure.fromStatusCode(statusCode, message: error.message);
    }

    if (error.code != null && error.code!.isNotEmpty) {
      return Failure.fromCode(error.code!, message: error.message);
    }

    return Failure.unexpected(error.message);
  }
}
