import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/domain/auth/repository/i_auth_repository.dart';

import 'signup_state.dart';

@injectable
class SignupCubit extends Cubit<SignupState> {
  SignupCubit(this._authRepository) : super(const SignupState());

  final IAuthRepository _authRepository;

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  void setName(String value) {
    emit(
      state.copyWith(
        name: value,
        nameError: null,
        failureMessage: null,
        isSuccess: false,
      ),
    );
  }

  void setEmail(String value) {
    emit(
      state.copyWith(
        email: value,
        emailError: null,
        failureMessage: null,
        isSuccess: false,
      ),
    );
  }

  void setPassword(String value) {
    emit(
      state.copyWith(
        password: value,
        passwordError: null,
        failureMessage: null,
        isSuccess: false,
      ),
    );
  }

  void clearFailure() {
    emit(state.copyWith(failureMessage: null));
  }

  Future<void> signUpEmail() async {
    if (state.isLoading) {
      return;
    }

    final name = state.name.trim();
    final email = state.email.trim();
    final password = state.password;

    final nameError = _validateName(name);
    final emailError = _validateEmail(email);
    final passwordError = _validatePassword(password);

    if (nameError != null || emailError != null || passwordError != null) {
      emit(
        state.copyWith(
          nameError: nameError,
          emailError: emailError,
          passwordError: passwordError,
          failureMessage: null,
          isSuccess: false,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isLoading: true,
        nameError: null,
        emailError: null,
        passwordError: null,
        failureMessage: null,
        isSuccess: false,
      ),
    );

    final result = await _authRepository.signUpEmail(name, email, password);
    result.when(
      success: (_) {
        emit(state.copyWith(isLoading: false, isSuccess: true));
      },
      failure: (failure) {
        emit(
          state.copyWith(
            isLoading: false,
            failureMessage: failure.message,
            isSuccess: false,
          ),
        );
      },
    );
  }

  Future<void> signInGoogle() {
    return _signInOAuth(_authRepository.signInGoogle);
  }

  Future<void> signInApple() {
    return _signInOAuth(_authRepository.signInApple);
  }

  Future<void> _signInOAuth(Future<Result<void>> Function() run) async {
    if (state.isLoading) {
      return;
    }

    emit(
      state.copyWith(isLoading: true, failureMessage: null, isSuccess: false),
    );

    final result = await run();
    result.when(
      success: (_) {
        emit(state.copyWith(isLoading: false, isSuccess: true));
      },
      failure: (failure) {
        emit(
          state.copyWith(
            isLoading: false,
            failureMessage: failure.message,
            isSuccess: false,
          ),
        );
      },
    );
  }

  String? _validateName(String value) {
    if (value.isEmpty) {
      return 'Name is required';
    }

    if (value.length > 64) {
      return 'Name must be 64 characters or less';
    }

    return null;
  }

  String? _validateEmail(String value) {
    if (value.isEmpty) {
      return 'Email is required';
    }

    if (!_emailRegex.hasMatch(value)) {
      return 'Enter a valid email';
    }

    return null;
  }

  String? _validatePassword(String value) {
    if (value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null;
  }
}
