import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/logger/app_logger.dart';
import 'package:my_travel_box/core/types/failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_bootstrap_state.dart';

@injectable
class AppBootstrapCubit extends Cubit<AppBootstrapState> {
  AppBootstrapCubit(this._client, this._logger)
    : super(const AppBootstrapState.loading());

  final SupabaseClient _client;
  final AppLogger _logger;

  Future<void> bootstrap() async {
    emit(const AppBootstrapState.loading());

    try {
      final session = _client.auth.currentSession;
      if (session == null || session.accessToken.isEmpty) {
        emit(const AppBootstrapState.unauthorized());
        return;
      }

      emit(const AppBootstrapState.authorized());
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
