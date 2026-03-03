import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/domain/profile/entity/profile_entity.dart';

part 'profile_update_state.freezed.dart';

@freezed
sealed class ProfileUpdateState with _$ProfileUpdateState {
  const factory ProfileUpdateState.idle() = ProfileUpdateIdle;

  const factory ProfileUpdateState.loading() = ProfileUpdateLoading;

  const factory ProfileUpdateState.success(ProfileEntity profile) =
      ProfileUpdateSuccess;

  const factory ProfileUpdateState.error(String message) = ProfileUpdateError;
}
