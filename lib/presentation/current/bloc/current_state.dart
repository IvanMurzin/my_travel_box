import 'package:freezed_annotation/freezed_annotation.dart';

part 'current_state.freezed.dart';

enum CurrentStatus { loading, success, error }

@freezed
sealed class CurrentState with _$CurrentState {
  const factory CurrentState({
    @Default(CurrentStatus.loading) CurrentStatus status,
    @Default(false) bool hasTrips,
    String? activeTripId,
    String? errorMessage,
    String? actionErrorMessage,
    @Default(false) bool isMutating,
  }) = _CurrentState;
}
