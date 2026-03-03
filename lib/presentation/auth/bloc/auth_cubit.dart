import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/config/app_durations.dart';
import 'package:my_travel_box/core/logger/app_logger.dart';
import 'package:my_travel_box/core/types/app_error_code.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/auth/repository/i_auth_repository.dart';
import 'package:my_travel_box/domain/profile/entity/profile_entity.dart';
import 'package:my_travel_box/domain/profile/repository/i_profile_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import 'auth_state.dart';

@lazySingleton
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(
    this._client,
    this._profileRepository,
    this._authRepository,
    this._logger,
  ) : super(const AuthState.loading()) {
    unawaited(bootstrap());
  }

  final SupabaseClient _client;
  final IProfileRepository _profileRepository;
  final IAuthRepository _authRepository;
  final AppLogger _logger;

  bool _isBootstrapping = false;

  Future<void> bootstrap({bool forceRefresh = false}) async {
    if (_isBootstrapping) {
      return;
    }

    final session = _client.auth.currentSession;
    if (!forceRefresh &&
        state is AuthAuthenticated &&
        session != null &&
        session.accessToken.isNotEmpty) {
      return;
    }

    _isBootstrapping = true;
    emit(const AuthState.loading());

    try {
      if (session == null || session.accessToken.isEmpty) {
        emit(const AuthState.unauthenticated());
        return;
      }

      final result = await _profileRepository.me().timeout(
        AppDurations.authBootstrapTimeout,
      );

      switch (result) {
        case Success<ProfileEntity>(value: final profile):
          if (profile.isDeleted) {
            await _setUnauthenticated(
              clearSession: true,
              noticeMessage: 'Аккаунт удален',
            );
            return;
          }
          emit(AuthState.authenticated(profile));
        case FailureResult<ProfileEntity>(failure: final failure):
          _logger.warn(
            'auth_bootstrap_profile_failed',
            context: {'message': failure.message, 'code': failure.codeValue},
          );

          if (_shouldShowBootstrapError(failure.code)) {
            emit(
              AuthState.bootstrapError(
                message: failure.message.isEmpty
                    ? 'Не удалось подключиться. Проверьте интернет и повторите.'
                    : failure.message,
              ),
            );
            return;
          }

          await _setUnauthenticated(clearSession: true);
      }
    } on TimeoutException catch (error, stackTrace) {
      _logger.error(
        'auth_bootstrap_timeout',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        const AuthState.bootstrapError(
          message: 'Не удалось подключиться. Проверьте интернет и повторите.',
        ),
      );
    } catch (error, stackTrace) {
      _logger.error(
        'auth_bootstrap_failed',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        const AuthState.bootstrapError(
          message: 'Ошибка запуска. Повторите попытку.',
        ),
      );
    } finally {
      _isBootstrapping = false;
    }
  }

  Future<void> signOut() async {
    final result = await _authRepository.signOut();
    result.when(
      success: (_) {},
      failure: (failure) {
        _logger.warn(
          'auth_sign_out_failed',
          context: {'message': failure.message, 'code': failure.codeValue},
        );
      },
    );

    emit(const AuthState.unauthenticated());
  }

  void setProfile(ProfileEntity profile) {
    if (state is! AuthAuthenticated) {
      return;
    }

    emit(AuthState.authenticated(profile));
  }

  void clearNoticeMessage() {
    final current = state;
    if (current is! AuthUnauthenticated || current.noticeMessage == null) {
      return;
    }

    emit(const AuthState.unauthenticated());
  }

  bool _shouldShowBootstrapError(AppErrorCode code) {
    return code == AppErrorCode.network ||
        code == AppErrorCode.server ||
        code == AppErrorCode.unexpected;
  }

  Future<void> _setUnauthenticated({
    required bool clearSession,
    String? noticeMessage,
  }) async {
    if (clearSession) {
      await _authRepository.signOut();
    }

    emit(AuthState.unauthenticated(noticeMessage: noticeMessage));
  }
}
