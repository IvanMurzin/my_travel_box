import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile_delete_state.freezed.dart';

@freezed
sealed class ProfileDeleteState with _$ProfileDeleteState {
  const factory ProfileDeleteState.idle() = ProfileDeleteIdle;

  const factory ProfileDeleteState.loading() = ProfileDeleteLoading;

  const factory ProfileDeleteState.success() = ProfileDeleteSuccess;

  const factory ProfileDeleteState.error(String message) = ProfileDeleteError;
}
