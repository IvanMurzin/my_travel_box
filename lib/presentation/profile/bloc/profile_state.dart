import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/core/types/app_theme_mode.dart';
import 'package:my_travel_box/domain/profile/entity/profile_entity.dart';

part 'profile_state.freezed.dart';

@freezed
sealed class ProfileState with _$ProfileState {
  const factory ProfileState({
    @Default(false) bool isLoading,
    @Default(false) bool isUpdating,
    @Default(false) bool isDeleting,
    @Default(false) bool signedOut,
    @Default(false) bool accountDeleted,
    @Default(AppThemeMode.system) AppThemeMode themeMode,
    @Default('system') String localeCode,
    ProfileEntity? profile,
    String? errorMessage,
  }) = _ProfileState;
}
