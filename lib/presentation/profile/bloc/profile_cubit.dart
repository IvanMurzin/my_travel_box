import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/localization/app_locale_controller.dart';
import 'package:my_travel_box/core/types/app_theme_mode.dart';
import 'package:my_travel_box/core_ui/theme/ds_theme_controller.dart';
import 'package:my_travel_box/domain/auth/repository/i_auth_repository.dart';
import 'package:my_travel_box/domain/profile/repository/i_profile_repository.dart';

import 'profile_state.dart';

@injectable
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(
    this._profileRepository,
    this._authRepository,
    this._themeController,
    this._localeController,
  ) : super(
        ProfileState(
          themeMode: _themeController.mode,
          localeCode: _localeController.localeCode,
        ),
      );

  final IProfileRepository _profileRepository;
  final IAuthRepository _authRepository;
  final DSThemeController _themeController;
  final AppLocaleController _localeController;

  Future<void> load() async {
    if (state.isLoading) {
      return;
    }

    emit(
      state.copyWith(
        isLoading: true,
        errorMessage: null,
        themeMode: _themeController.mode,
        localeCode: _localeController.localeCode,
      ),
    );

    final result = await _profileRepository.me();
    result.when(
      success: (profile) {
        emit(
          state.copyWith(
            isLoading: false,
            profile: profile,
            themeMode: _themeController.mode,
            localeCode: _localeController.localeCode,
          ),
        );
      },
      failure: (failure) {
        emit(state.copyWith(isLoading: false, errorMessage: failure.message));
      },
    );
  }

  void clearError() {
    emit(state.copyWith(errorMessage: null));
  }

  Future<void> updateThemeMode(AppThemeMode mode) async {
    await _themeController.setMode(mode);
    emit(state.copyWith(themeMode: _themeController.mode));
  }

  Future<void> updateLocaleCode(String code) async {
    await _localeController.setPreference(code);
    emit(state.copyWith(localeCode: _localeController.localeCode));
  }

  Future<void> updateName(String name) async {
    if (state.isUpdating || state.isDeleting) {
      return;
    }

    final profile = state.profile;
    if (profile == null) {
      return;
    }

    emit(state.copyWith(isUpdating: true, errorMessage: null));

    final result = await _profileRepository.update(name: name);
    result.when(
      success: (updatedProfile) {
        emit(state.copyWith(isUpdating: false, profile: updatedProfile));
      },
      failure: (failure) {
        emit(state.copyWith(isUpdating: false, errorMessage: failure.message));
      },
    );
  }

  Future<void> signOut() async {
    if (state.isUpdating || state.isDeleting) {
      return;
    }

    emit(state.copyWith(isUpdating: true, errorMessage: null));

    final result = await _authRepository.signOut();
    result.when(
      success: (_) {
        emit(state.copyWith(isUpdating: false, signedOut: true, profile: null));
      },
      failure: (failure) {
        emit(state.copyWith(isUpdating: false, errorMessage: failure.message));
      },
    );
  }

  Future<void> deleteAccount() async {
    if (state.isDeleting) {
      return;
    }

    emit(state.copyWith(isDeleting: true, errorMessage: null));

    final deleteResult = await _profileRepository.deleteAccount();
    deleteResult.when(
      success: (_) {},
      failure: (failure) {
        emit(state.copyWith(isDeleting: false, errorMessage: failure.message));
      },
    );

    if (!state.isDeleting) {
      return;
    }

    await _authRepository.signOut();

    emit(
      state.copyWith(
        isDeleting: false,
        accountDeleted: true,
        signedOut: true,
        profile: null,
      ),
    );
  }
}
