import 'package:freezed_annotation/freezed_annotation.dart';

part 'signup_state.freezed.dart';

@freezed
sealed class SignupState with _$SignupState {
  const factory SignupState({
    @Default('') String name,
    @Default('') String email,
    @Default('') String password,
    String? nameError,
    String? emailError,
    String? passwordError,
    String? failureMessage,
    @Default(false) bool isLoading,
    @Default(false) bool isSuccess,
  }) = _SignupState;
}
