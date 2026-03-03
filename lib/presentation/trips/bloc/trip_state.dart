import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/domain/trips/entity/trip_entity.dart';
import 'package:my_travel_box/domain/trips/entity/trip_member_entity.dart';

part 'trip_state.freezed.dart';

enum TripStatus { loading, success, error }

enum TripMembersStatus { initial, loading, success, error }

@freezed
sealed class TripState with _$TripState {
  const factory TripState({
    String? tripId,
    @Default(TripStatus.loading) TripStatus status,
    TripEntity? trip,
    String? errorMessage,
    @Default(0) int tabIndex,
    @Default(false) bool isSubmitting,
    String? actionErrorMessage,
    String? actionSuccessMessage,
    @Default(TripMembersStatus.initial) TripMembersStatus membersStatus,
    @Default(<TripMemberEntity>[]) List<TripMemberEntity> members,
    String? membersErrorMessage,
  }) = _TripState;
}
