import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/logger/app_logger.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/profile/entity/profile_entity.dart';
import 'package:my_travel_box/domain/profile/repository/i_profile_repository.dart';
import 'package:my_travel_box/domain/trips/entity/create_trip_input.dart';
import 'package:my_travel_box/domain/trips/entity/trip_entity.dart';
import 'package:my_travel_box/domain/trips/repository/i_trips_repository.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_cubit.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_state.dart';

import 'current_state.dart';

@injectable
class CurrentCubit extends Cubit<CurrentState> {
  CurrentCubit(
    this._tripsRepository,
    this._profileRepository,
    this._authCubit,
    this._logger,
  ) : super(const CurrentState()) {
    _authSubscription = _authCubit.stream.listen((_) {
      final activeTripId = _readActiveTripId();
      if (activeTripId != state.activeTripId) {
        emit(state.copyWith(activeTripId: activeTripId));
      }
    });
    unawaited(load());
  }

  final ITripsRepository _tripsRepository;
  final IProfileRepository _profileRepository;
  final AuthCubit _authCubit;
  final AppLogger _logger;

  StreamSubscription<AuthState>? _authSubscription;
  bool _isLoading = false;

  Future<void> load() async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;
    emit(
      state.copyWith(
        status: CurrentStatus.loading,
        errorMessage: null,
        actionErrorMessage: null,
      ),
    );

    final result = await _tripsRepository.list(includeArchived: true);
    switch (result) {
      case Success<List<TripEntity>>(value: final trips):
        var activeTripId = _readActiveTripId();
        if (activeTripId != null &&
            trips.every((trip) => trip.id != activeTripId)) {
          activeTripId = null;
        }

        emit(
          state.copyWith(
            status: CurrentStatus.success,
            hasTrips: trips.isNotEmpty,
            activeTripId: activeTripId,
            errorMessage: null,
          ),
        );
      case FailureResult<List<TripEntity>>(failure: final failure):
        emit(
          state.copyWith(
            status: CurrentStatus.error,
            errorMessage: failure.message,
          ),
        );
    }

    _isLoading = false;
  }

  void clearActionError() {
    emit(state.copyWith(actionErrorMessage: null));
  }

  Future<TripEntity?> createTrip(CreateTripInput input) async {
    if (state.isMutating) {
      return null;
    }

    emit(state.copyWith(isMutating: true, actionErrorMessage: null));

    final result = await _tripsRepository.create(input);
    switch (result) {
      case Success<TripEntity>(value: final trip):
        await _syncProfile();
        await load();
        emit(state.copyWith(isMutating: false));
        return trip;
      case FailureResult<TripEntity>(failure: final failure):
        emit(
          state.copyWith(
            isMutating: false,
            actionErrorMessage: failure.message,
          ),
        );
        return null;
    }
  }

  Future<TripEntity?> joinByCode(String code) async {
    if (state.isMutating) {
      return null;
    }

    emit(state.copyWith(isMutating: true, actionErrorMessage: null));

    final result = await _tripsRepository.joinByCode(code: code);
    switch (result) {
      case Success<TripEntity>(value: final trip):
        await _syncProfile();
        await load();
        emit(state.copyWith(isMutating: false));
        return trip;
      case FailureResult<TripEntity>(failure: final failure):
        emit(
          state.copyWith(
            isMutating: false,
            actionErrorMessage: failure.message,
          ),
        );
        return null;
    }
  }

  String? _readActiveTripId() {
    final authState = _authCubit.state;

    return switch (authState) {
      AuthAuthenticated(profile: final profile) => profile.activeTripId,
      _ => null,
    };
  }

  Future<void> _syncProfile() async {
    final result = await _profileRepository.me();

    switch (result) {
      case Success<ProfileEntity>(value: final profile):
        _authCubit.setProfile(profile);
      case FailureResult<ProfileEntity>(failure: final failure):
        _logger.warn(
          'current_sync_profile_failed',
          context: {'message': failure.message, 'code': failure.codeValue},
        );
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }
}
