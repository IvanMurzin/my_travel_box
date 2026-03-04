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

import 'trips_list_state.dart';

@injectable
class TripsListCubit extends Cubit<TripsListState> {
  TripsListCubit(
    this._tripsRepository,
    this._profileRepository,
    this._authCubit,
    this._logger,
  ) : super(const TripsListState()) {
    unawaited(load());
  }

  final ITripsRepository _tripsRepository;
  final IProfileRepository _profileRepository;
  final AuthCubit _authCubit;
  final AppLogger _logger;

  bool _isLoading = false;
  bool _pendingLoad = false;
  bool _pendingShowLoading = false;

  Future<void> load({bool showLoading = true}) async {
    if (_isLoading) {
      _pendingLoad = true;
      _pendingShowLoading = _pendingShowLoading || showLoading;
      return;
    }

    _isLoading = true;
    if (showLoading) {
      emit(
        state.copyWith(
          status: TripsListStatus.loading,
          errorMessage: null,
          actionErrorMessage: null,
          actionSuccessMessage: null,
        ),
      );
    }

    final result = await _tripsRepository.list(
      includeArchived: state.includeArchived,
    );

    switch (result) {
      case Success<List<TripEntity>>(value: final trips):
        final filtered = _filterTrips(trips, state.includeArchived);
        emit(
          state.copyWith(
            status: TripsListStatus.success,
            trips: filtered,
            errorMessage: null,
          ),
        );
      case FailureResult<List<TripEntity>>(failure: final failure):
        emit(
          state.copyWith(
            status: TripsListStatus.error,
            errorMessage: failure.message,
          ),
        );
    }

    _isLoading = false;
    if (_pendingLoad) {
      final pendingShowLoading = _pendingShowLoading;
      _pendingLoad = false;
      _pendingShowLoading = false;
      await load(showLoading: pendingShowLoading);
    }
  }

  Future<void> setIncludeArchived(bool value) async {
    if (value == state.includeArchived) {
      return;
    }

    emit(
      state.copyWith(
        includeArchived: value,
        status: TripsListStatus.success,
        trips: _filterTrips(state.trips, value),
        errorMessage: null,
      ),
    );
    await load(showLoading: false);
  }

  void clearActionFeedback() {
    emit(state.copyWith(actionErrorMessage: null, actionSuccessMessage: null));
  }

  Future<TripEntity?> createTrip(CreateTripInput input) async {
    if (state.isMutating) {
      return null;
    }

    emit(
      state.copyWith(
        isMutating: true,
        actionErrorMessage: null,
        actionSuccessMessage: null,
      ),
    );

    final result = await _tripsRepository.create(input);
    switch (result) {
      case Success<TripEntity>(value: final trip):
        await _syncProfile();
        await _refreshWithoutLoading();
        emit(
          state.copyWith(
            isMutating: false,
            actionSuccessMessage: 'Путешествие создано',
            actionErrorMessage: null,
          ),
        );
        return trip;
      case FailureResult<TripEntity>(failure: final failure):
        emit(
          state.copyWith(
            isMutating: false,
            actionErrorMessage: failure.message,
            actionSuccessMessage: null,
          ),
        );
        return null;
    }
  }

  Future<TripEntity?> joinByCode(String code) async {
    if (state.isMutating) {
      return null;
    }

    emit(
      state.copyWith(
        isMutating: true,
        actionErrorMessage: null,
        actionSuccessMessage: null,
      ),
    );

    final result = await _tripsRepository.joinByCode(code: code);
    switch (result) {
      case Success<TripEntity>(value: final trip):
        await _syncProfile();
        await _refreshWithoutLoading();
        emit(
          state.copyWith(
            isMutating: false,
            actionSuccessMessage: 'Вы присоединились к путешествию',
            actionErrorMessage: null,
          ),
        );
        return trip;
      case FailureResult<TripEntity>(failure: final failure):
        emit(
          state.copyWith(
            isMutating: false,
            actionErrorMessage: failure.message,
            actionSuccessMessage: null,
          ),
        );
        return null;
    }
  }

  Future<bool> setActive(String tripId) async {
    return _runVoidMutation(
      run: () => _tripsRepository.setActive(tripId: tripId),
      successMessage: 'Активное путешествие обновлено',
    );
  }

  Future<bool> archiveToggle({
    required String tripId,
    required bool isArchived,
  }) async {
    return _runVoidMutation(
      run: () => _tripsRepository.archiveToggle(
        tripId: tripId,
        isArchived: isArchived,
      ),
      successMessage: isArchived ? 'Путешествие архивировано' : 'Архив снят',
    );
  }

  Future<bool> delete(String tripId) async {
    return _runVoidMutation(
      run: () => _tripsRepository.delete(tripId: tripId),
      successMessage: 'Путешествие удалено',
    );
  }

  Future<bool> _runVoidMutation({
    required Future<Result<void>> Function() run,
    required String successMessage,
  }) async {
    if (state.isMutating) {
      return false;
    }

    emit(
      state.copyWith(
        isMutating: true,
        actionErrorMessage: null,
        actionSuccessMessage: null,
      ),
    );

    final result = await run();
    switch (result) {
      case Success<void>():
        await _syncProfile();
        await _refreshWithoutLoading();
        emit(
          state.copyWith(
            isMutating: false,
            actionSuccessMessage: successMessage,
            actionErrorMessage: null,
          ),
        );
        return true;
      case FailureResult<void>(failure: final failure):
        emit(
          state.copyWith(
            isMutating: false,
            actionErrorMessage: failure.message,
            actionSuccessMessage: null,
          ),
        );
        return false;
    }
  }

  Future<void> _refreshWithoutLoading() async {
    final result = await _tripsRepository.list(
      includeArchived: state.includeArchived,
    );

    switch (result) {
      case Success<List<TripEntity>>(value: final trips):
        final filtered = _filterTrips(trips, state.includeArchived);
        emit(
          state.copyWith(
            status: TripsListStatus.success,
            trips: filtered,
            errorMessage: null,
          ),
        );
      case FailureResult<List<TripEntity>>(failure: final failure):
        emit(
          state.copyWith(
            status: TripsListStatus.error,
            errorMessage: failure.message,
          ),
        );
    }
  }

  Future<void> _syncProfile() async {
    final result = await _profileRepository.me();

    switch (result) {
      case Success<ProfileEntity>(value: final profile):
        _authCubit.setProfile(profile);
      case FailureResult<ProfileEntity>(failure: final failure):
        _logger.warn(
          'trips_sync_profile_failed',
          context: {'message': failure.message, 'code': failure.codeValue},
        );
    }
  }

  List<TripEntity> _filterTrips(List<TripEntity> trips, bool includeArchived) {
    return trips
        .where((trip) => includeArchived ? trip.isArchived : !trip.isArchived)
        .toList(growable: false);
  }
}
