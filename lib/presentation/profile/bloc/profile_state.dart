import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/core/types/app_theme_mode.dart';

part 'profile_state.freezed.dart';

@freezed
sealed class ProfileState with _$ProfileState {
  const factory ProfileState({
    @Default(AppThemeMode.system) AppThemeMode themeMode,
    @Default('system') String localeCode,
  }) = _ProfileState;
}
