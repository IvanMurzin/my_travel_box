import 'package:freezed_annotation/freezed_annotation.dart';

part 'login_state.freezed.dart';

@freezed
sealed class LoginState with _$LoginState {
  const factory LoginState({
    @Default('') String email,
    @Default('') String password,
    String? emailError,
    String? passwordError,
    String? failureMessage,
    @Default(false) bool isLoading,
    @Default(false) bool isSuccess,
  }) = _LoginState;
}
