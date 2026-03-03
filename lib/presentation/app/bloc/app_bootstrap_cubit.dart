import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/logger/app_logger.dart';
import 'package:my_travel_box/core/types/app_error_code.dart';
import 'package:my_travel_box/core/types/failure.dart';
import 'package:my_travel_box/domain/profile/repository/i_profile_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_bootstrap_state.dart';

@injectable
class AppBootstrapCubit extends Cubit<AppBootstrapState> {
  AppBootstrapCubit(this._client, this._profileRepository, this._logger)
    : super(const AppBootstrapState.loading());

  final SupabaseClient _client;
  final IProfileRepository _profileRepository;
  final AppLogger _logger;

  Future<void> bootstrap() async {
    emit(const AppBootstrapState.loading());

    try {
      final session = _client.auth.currentSession;
      if (session == null || session.accessToken.isEmpty) {
        emit(const AppBootstrapState.unauthorized());
        return;
      }

      final result = await _profileRepository.me();
      result.when(
        success: (profile) {
          if (profile.isDeleted) {
            emit(const AppBootstrapState.unauthorized());
            return;
          }

          emit(AppBootstrapState.authorized(profile));
        },
        failure: (failure) {
          if (failure.code == AppErrorCode.unauthorized) {
            emit(const AppBootstrapState.unauthorized());
            return;
          }

          emit(AppBootstrapState.error(failure));
        },
      );
    } catch (error, stackTrace) {
      _logger.error('bootstrap_failed', error: error, stackTrace: stackTrace);
      emit(
        AppBootstrapState.error(
          Failure.unexpected('Failed to bootstrap application session'),
        ),
      );
    }
  }
}
