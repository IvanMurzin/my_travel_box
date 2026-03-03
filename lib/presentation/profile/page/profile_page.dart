import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/core/types/app_theme_mode.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/profile/entity/profile_entity.dart';
import 'package:my_travel_box/domain/profile/repository/i_profile_repository.dart';
import 'package:my_travel_box/domain/trips/entity/trip_entity.dart';
import 'package:my_travel_box/domain/trips/repository/i_trips_repository.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_cubit.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_state.dart';
import 'package:my_travel_box/presentation/profile/bloc/profile_cubit.dart';
import 'package:my_travel_box/presentation/profile/bloc/profile_delete_cubit.dart';
import 'package:my_travel_box/presentation/profile/bloc/profile_delete_state.dart';
import 'package:my_travel_box/presentation/profile/bloc/profile_state.dart';
import 'package:my_travel_box/presentation/profile/bloc/profile_update_cubit.dart';
import 'package:my_travel_box/presentation/profile/bloc/profile_update_state.dart';
import 'package:my_travel_box/presentation/profile/widget/edit_name_sheet.dart';
import 'package:my_travel_box/presentation/profile/widget/profile_option_sheet.dart';
import 'package:my_travel_box/presentation/trips/widget/create_trip_sheet.dart';
import 'package:my_travel_box/presentation/trips/widget/join_trip_sheet.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ProfileCubit>()),
        BlocProvider(create: (_) => getIt<ProfileUpdateCubit>()),
        BlocProvider(create: (_) => getIt<ProfileDeleteCubit>()),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<ProfileUpdateCubit, ProfileUpdateState>(
            listener: (context, state) {
              switch (state) {
                case ProfileUpdateError(message: final message):
                  DSSnackbar.show(
                    context,
                    message: message,
                    tone: DSSnackbarTone.error,
                  );
                case ProfileUpdateSuccess():
                  DSSnackbar.show(context, message: 'Profile updated');
                default:
                  break;
              }
            },
          ),
          BlocListener<ProfileDeleteCubit, ProfileDeleteState>(
            listener: (context, state) {
              if (state case ProfileDeleteError(message: final message)) {
                DSSnackbar.show(
                  context,
                  message: message,
                  tone: DSSnackbarTone.error,
                );
              }
            },
          ),
        ],
        child: DSScaffold(
          appBar: const DSAppBar(title: 'Profile'),
          body: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, authState) {
              return authState.when(
                loading: () => const Center(child: DSLoading()),
                bootstrapError: (_) => const Center(child: DSLoading()),
                unauthenticated: (_) => const Center(child: DSLoading()),
                authenticated: (profile) {
                  return BlocBuilder<ProfileCubit, ProfileState>(
                    builder: (context, state) {
                      final isUpdating =
                          context.watch<ProfileUpdateCubit>().state
                              is ProfileUpdateLoading;
                      final isDeleting =
                          context.watch<ProfileDeleteCubit>().state
                              is ProfileDeleteLoading;
                      final isBusy = isUpdating || isDeleting;

                      return SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DSCard(
                              child: Column(
                                children: [
                                  DSListItem(
                                    title: profile.name,
                                    subtitle: 'Name',
                                    trailing: Icon(
                                      Icons.edit_outlined,
                                      color: tokens.colors.textSecondary,
                                    ),
                                    onTap: isBusy
                                        ? null
                                        : () {
                                            _openEditName(context, profile);
                                          },
                                  ),
                                  Divider(
                                    height: 1,
                                    color: tokens.colors.divider,
                                  ),
                                  DSListItem(
                                    title: profile.email,
                                    subtitle: 'Email',
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: tokens.spacing.l),
                            DSCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  DSSelectField(
                                    label: 'Theme',
                                    hintText: 'Select theme',
                                    value: _themeLabel(state.themeMode),
                                    onTap: isBusy
                                        ? null
                                        : () {
                                            _openThemeMode(
                                              context,
                                              state.themeMode,
                                            );
                                          },
                                  ),
                                  SizedBox(height: tokens.spacing.s),
                                  DSSelectField(
                                    label: 'Language',
                                    hintText: 'Select language',
                                    value: _localeLabel(state.localeCode),
                                    onTap: isBusy
                                        ? null
                                        : () {
                                            _openLocale(
                                              context,
                                              state.localeCode,
                                            );
                                          },
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: tokens.spacing.l),
                            DSCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  DSButton(
                                    label: 'Create trip',
                                    onPressed: isBusy
                                        ? null
                                        : () {
                                            _createTripFromProfile(context);
                                          },
                                  ),
                                  SizedBox(height: tokens.spacing.s),
                                  DSButton(
                                    label: 'Join by code',
                                    variant: DSButtonVariant.secondary,
                                    onPressed: isBusy
                                        ? null
                                        : () {
                                            _joinTripFromProfile(context);
                                          },
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: tokens.spacing.l),
                            DSButton(
                              label: 'Log out',
                              variant: DSButtonVariant.secondary,
                              onPressed: isBusy
                                  ? null
                                  : () {
                                      context.read<AuthCubit>().signOut();
                                    },
                            ),
                            SizedBox(height: tokens.spacing.s),
                            DSButton(
                              label: 'Delete account',
                              variant: DSButtonVariant.destructive,
                              isLoading: isDeleting,
                              onPressed: isBusy
                                  ? null
                                  : () {
                                      DSDialog.show<void>(
                                        context,
                                        title: 'Delete account?',
                                        description:
                                            'Your profile will be marked as deleted and access will be removed.',
                                        confirmText: 'Delete',
                                        cancelText: 'Cancel',
                                        destructive: true,
                                        onConfirm: () {
                                          context
                                              .read<ProfileDeleteCubit>()
                                              .deleteAccount();
                                        },
                                      );
                                    },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openEditName(
    BuildContext context,
    ProfileEntity profile,
  ) async {
    final nextName = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return EditNameSheet(initialName: profile.name);
      },
    );

    if (!context.mounted || nextName == null) {
      return;
    }

    final value = nextName.trim();
    if (value.isEmpty || value == profile.name) {
      return;
    }

    context.read<ProfileUpdateCubit>().updateName(value);
  }

  Future<void> _openThemeMode(
    BuildContext context,
    AppThemeMode selectedMode,
  ) async {
    final selectedValue = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return ProfileOptionSheet(
          title: 'Theme',
          selectedValue: selectedMode.value,
          options: const [
            ProfileOptionItem(label: 'System default', value: 'system'),
            ProfileOptionItem(label: 'Light', value: 'light'),
            ProfileOptionItem(label: 'Dark', value: 'dark'),
          ],
        );
      },
    );

    if (!context.mounted || selectedValue == null) {
      return;
    }

    final mode = AppThemeMode.fromValue(selectedValue);
    if (mode == null) {
      return;
    }

    context.read<ProfileCubit>().updateThemeMode(mode);
  }

  Future<void> _openLocale(BuildContext context, String selectedLocale) async {
    final selectedValue = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return ProfileOptionSheet(
          title: 'Language',
          selectedValue: selectedLocale,
          options: const [
            ProfileOptionItem(label: 'System default', value: 'system'),
            ProfileOptionItem(label: 'English', value: 'en'),
            ProfileOptionItem(label: 'Russian', value: 'ru'),
          ],
        );
      },
    );

    if (!context.mounted || selectedValue == null) {
      return;
    }

    context.read<ProfileCubit>().updateLocaleCode(selectedValue);
  }

  String _themeLabel(AppThemeMode mode) {
    return switch (mode) {
      AppThemeMode.system => 'System default',
      AppThemeMode.light => 'Light',
      AppThemeMode.dark => 'Dark',
    };
  }

  String _localeLabel(String localeCode) {
    final normalized = localeCode.toLowerCase();

    return switch (normalized) {
      'system' => 'System default',
      'en' => 'English',
      'ru' => 'Russian',
      _ => normalized,
    };
  }

  Future<void> _createTripFromProfile(BuildContext context) async {
    final input = await CreateTripSheet.show(context);
    if (!context.mounted || input == null) {
      return;
    }

    final result = await getIt<ITripsRepository>().create(input);
    switch (result) {
      case Success<TripEntity>(value: final trip):
        await _syncAuthProfile();
        if (!context.mounted) {
          return;
        }
        context.push(AppRoutes.tripPath(trip.id));
      case FailureResult<TripEntity>(failure: final failure):
        if (!context.mounted) {
          return;
        }
        DSSnackbar.show(
          context,
          message: failure.message,
          tone: DSSnackbarTone.error,
        );
    }
  }

  Future<void> _joinTripFromProfile(BuildContext context) async {
    final code = await JoinTripSheet.show(context);
    if (!context.mounted || code == null) {
      return;
    }

    final result = await getIt<ITripsRepository>().joinByCode(code: code);
    switch (result) {
      case Success<TripEntity>(value: final trip):
        await _syncAuthProfile();
        if (!context.mounted) {
          return;
        }
        context.push(AppRoutes.tripPath(trip.id));
      case FailureResult<TripEntity>(failure: final failure):
        if (!context.mounted) {
          return;
        }
        DSSnackbar.show(
          context,
          message: failure.message,
          tone: DSSnackbarTone.error,
        );
    }
  }

  Future<void> _syncAuthProfile() async {
    final result = await getIt<IProfileRepository>().me();
    switch (result) {
      case Success<ProfileEntity>(value: final profile):
        getIt<AuthCubit>().setProfile(profile);
      case FailureResult<ProfileEntity>():
        break;
    }
  }
}
