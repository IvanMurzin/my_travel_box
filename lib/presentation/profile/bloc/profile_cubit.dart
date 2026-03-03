import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:my_travel_box/core/localization/app_locale_controller.dart';
import 'package:my_travel_box/core/types/app_theme_mode.dart';
import 'package:my_travel_box/core_ui/theme/ds_theme_controller.dart';

import 'profile_state.dart';

@injectable
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._themeController, this._localeController)
    : super(
        ProfileState(
          themeMode: _themeController.mode,
          localeCode: _localeController.localeCode,
        ),
      );

  final DSThemeController _themeController;
  final AppLocaleController _localeController;

  Future<void> updateThemeMode(AppThemeMode mode) async {
    await _themeController.setMode(mode);
    emit(state.copyWith(themeMode: _themeController.mode));
  }

  Future<void> updateLocaleCode(String code) async {
    await _localeController.setPreference(code);
    emit(state.copyWith(localeCode: _localeController.localeCode));
  }
}
