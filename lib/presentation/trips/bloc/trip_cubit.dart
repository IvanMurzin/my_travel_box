import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/logger/app_logger.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/profile/entity/profile_entity.dart';
import 'package:my_travel_box/domain/profile/repository/i_profile_repository.dart';
import 'package:my_travel_box/domain/transactions/entity/trip_total.dart';
import 'package:my_travel_box/domain/trips/entity/trip_entity.dart';
import 'package:my_travel_box/domain/trips/entity/trip_member_entity.dart';
import 'package:my_travel_box/domain/trips/entity/update_trip_input.dart';
import 'package:my_travel_box/domain/trips/repository/i_trips_repository.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_cubit.dart';

import 'trip_state.dart';

@injectable
class TripCubit extends Cubit<TripState> {
  TripCubit(
    this._tripsRepository,
    this._profileRepository,
    this._authCubit,
    this._logger,
  ) : super(const TripState());

  final ITripsRepository _tripsRepository;
  final IProfileRepository _profileRepository;
  final AuthCubit _authCubit;
  final AppLogger _logger;

  Future<void> load(String tripId) async {
    emit(
      state.copyWith(
        tripId: tripId,
        status: TripStatus.loading,
        errorMessage: null,
        actionErrorMessage: null,
      ),
    );

    final result = await _tripsRepository.list(includeArchived: true);
    switch (result) {
      case Success<List<TripEntity>>(value: final trips):
        TripEntity? match;
        for (final trip in trips) {
          if (trip.id == tripId) {
            match = trip;
            break;
          }
        }
        if (match == null) {
          emit(
            state.copyWith(
              status: TripStatus.error,
              errorMessage: 'Путешествие не найдено',
              trip: null,
            ),
          );
          return;
        }

        emit(
          state.copyWith(
            status: TripStatus.success,
            trip: match,
            errorMessage: null,
          ),
        );
      case FailureResult<List<TripEntity>>(failure: final failure):
        emit(
          state.copyWith(
            status: TripStatus.error,
            errorMessage: failure.message,
            trip: null,
          ),
        );
    }
  }

  Future<void> refresh() async {
    final tripId = state.tripId;
    if (tripId == null) {
      return;
    }

    await load(tripId);
  }

  void setTabIndex(int value) {
    if (value < 0 || value > 1 || value == state.tabIndex) {
      return;
    }

    emit(state.copyWith(tabIndex: value));
  }

  void setTotalSpent(TripTotal value) {
    final trip = state.trip;
    if (trip == null) {
      return;
    }

    emit(
      state.copyWith(
        trip: trip.copyWith(
          totalSpent: value.totalSpent,
          totalCurrencyCode: value.currencyCode,
        ),
      ),
    );
  }

  void clearActionFeedback() {
    emit(state.copyWith(actionErrorMessage: null, actionSuccessMessage: null));
  }

  Future<bool> updateTrip(UpdateTripInput input) async {
    if (state.isSubmitting) {
      return false;
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        actionErrorMessage: null,
        actionSuccessMessage: null,
      ),
    );

    final result = await _tripsRepository.update(input);
    switch (result) {
      case Success<TripEntity>(value: final trip):
        emit(
          state.copyWith(
            isSubmitting: false,
            trip: trip,
            status: TripStatus.success,
            actionSuccessMessage: 'Путешествие сохранено',
          ),
        );
        return true;
      case FailureResult<TripEntity>(failure: final failure):
        emit(
          state.copyWith(
            isSubmitting: false,
            actionErrorMessage: failure.message,
          ),
        );
        return false;
    }
  }

  Future<void> loadMembers(String tripId) async {
    emit(
      state.copyWith(
        membersStatus: TripMembersStatus.loading,
        membersErrorMessage: null,
      ),
    );

    final result = await _tripsRepository.members(tripId: tripId);
    switch (result) {
      case Success<List<TripMemberEntity>>(value: final members):
        emit(
          state.copyWith(
            membersStatus: TripMembersStatus.success,
            members: members,
            membersErrorMessage: null,
          ),
        );
      case FailureResult<List<TripMemberEntity>>(failure: final failure):
        emit(
          state.copyWith(
            membersStatus: TripMembersStatus.error,
            membersErrorMessage: failure.message,
          ),
        );
    }
  }

  Future<bool> leaveTrip(String tripId) async {
    if (state.isSubmitting) {
      return false;
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        actionErrorMessage: null,
        actionSuccessMessage: null,
      ),
    );

    final result = await _tripsRepository.leave(tripId: tripId);
    switch (result) {
      case Success<void>():
        await _syncProfile();
        emit(
          state.copyWith(
            isSubmitting: false,
            actionSuccessMessage: 'Вы покинули путешествие',
          ),
        );
        return true;
      case FailureResult<void>(failure: final failure):
        emit(
          state.copyWith(
            isSubmitting: false,
            actionErrorMessage: failure.message,
          ),
        );
        return false;
    }
  }

  Future<void> _syncProfile() async {
    final result = await _profileRepository.me();

    switch (result) {
      case Success<ProfileEntity>(value: final profile):
        _authCubit.setProfile(profile);
      case FailureResult<ProfileEntity>(failure: final failure):
        _logger.warn(
          'trip_sync_profile_failed',
          context: {'message': failure.message, 'code': failure.codeValue},
        );
    }
  }
}
