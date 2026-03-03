import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:my_travel_box/core/types/failure.dart';

part 'app_bootstrap_state.freezed.dart';

@freezed
sealed class AppBootstrapState with _$AppBootstrapState {
  const factory AppBootstrapState.loading() = AppBootstrapLoading;

  const factory AppBootstrapState.unauthorized() = AppBootstrapUnauthorized;

  const factory AppBootstrapState.authorized() = AppBootstrapAuthorized;

  const factory AppBootstrapState.error(Failure failure) = AppBootstrapError;
}
