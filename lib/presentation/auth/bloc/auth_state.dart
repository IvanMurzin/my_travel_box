import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/domain/profile/entity/profile_entity.dart';

part 'auth_state.freezed.dart';

@freezed
sealed class AuthState with _$AuthState {
  const factory AuthState.loading() = AuthLoading;

  const factory AuthState.bootstrapError({required String message}) =
      AuthBootstrapError;

  const factory AuthState.unauthenticated({String? noticeMessage}) =
      AuthUnauthenticated;

  const factory AuthState.authenticated(ProfileEntity profile) =
      AuthAuthenticated;
}
