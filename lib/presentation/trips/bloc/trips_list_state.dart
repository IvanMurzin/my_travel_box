import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/domain/trips/entity/trip_entity.dart';

part 'trips_list_state.freezed.dart';

enum TripsListStatus { loading, success, error }

@freezed
sealed class TripsListState with _$TripsListState {
  const factory TripsListState({
    @Default(TripsListStatus.loading) TripsListStatus status,
    @Default(false) bool includeArchived,
    @Default(<TripEntity>[]) List<TripEntity> trips,
    String? errorMessage,
    String? actionErrorMessage,
    String? actionSuccessMessage,
    @Default(false) bool isMutating,
  }) = _TripsListState;
}
