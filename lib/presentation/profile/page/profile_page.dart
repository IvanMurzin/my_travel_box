import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core/types/app_theme_mode.dart';
import 'package:my_travel_box/core/types/result.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/profile/entity/profile_entity.dart';
import 'package:my_travel_box/domain/profile/repository/i_profile_repository.dart';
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
import 'package:my_travel_box/presentation/trips/widget/join_trip_sheet.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final sectionTitleStyle = tokens.typography.bodyMuted;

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
                  DSSnackbar.show(context, message: 'Профиль обновлен');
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
          appBar: const DSAppBar(title: 'Профиль'),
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

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  DSCard(
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: tokens.radii.m,
                                        onTap: isBusy
                                            ? null
                                            : () {
                                                _openEditName(context, profile);
                                              },
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: tokens.spacing.m,
                                            vertical: tokens.spacing.s,
                                          ),
                                          child: Row(
                                            children: [
                                              CircleAvatar(
                                                radius: tokens.spacing.x2l,
                                                backgroundColor:
                                                    tokens.colors.accentMuted,
                                                child: Text(
                                                  _avatarText(profile.name),
                                                  style: tokens.typography.h1
                                                      .copyWith(
                                                        color: tokens
                                                            .colors
                                                            .accentA,
                                                      ),
                                                ),
                                              ),
                                              SizedBox(width: tokens.spacing.m),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      profile.name,
                                                      style:
                                                          tokens.typography.h1,
                                                    ),
                                                    SizedBox(
                                                      height: tokens.spacing.xs,
                                                    ),
                                                    Text(
                                                      profile.email,
                                                      style: tokens
                                                          .typography
                                                          .bodyMuted,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(width: tokens.spacing.s),
                                              Icon(
                                                Icons.edit_outlined,
                                                size: tokens.spacing.l,
                                                color:
                                                    tokens.colors.textSecondary,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: tokens.spacing.m),
                                  Text(
                                    DSLocalizer.tr(context, 'Настройки'),
                                    style: sectionTitleStyle,
                                  ),
                                  SizedBox(height: tokens.spacing.m),
                                  DSCard(
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: tokens.spacing.xs,
                                      vertical: tokens.spacing.xs,
                                    ),
                                    child: Column(
                                      children: [
                                        DSListItem(
                                          variant: DSListItemVariant.compact,
                                          leading: Icon(
                                            Icons.palette_outlined,
                                            size: tokens.spacing.x2l,
                                            color: tokens.colors.textSecondary,
                                          ),
                                          title: 'Тема',
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                DSLocalizer.tr(
                                                  context,
                                                  _themeLabel(state.themeMode),
                                                ),
                                                style: tokens.typography.body,
                                              ),
                                              SizedBox(width: tokens.spacing.s),
                                              Icon(
                                                Icons.chevron_right,
                                                size: tokens.spacing.l,
                                                color:
                                                    tokens.colors.textSecondary,
                                              ),
                                            ],
                                          ),
                                          onTap: isBusy
                                              ? null
                                              : () {
                                                  _openThemeMode(
                                                    context,
                                                    state.themeMode,
                                                  );
                                                },
                                        ),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: tokens.spacing.m,
                                            vertical: tokens.spacing.xs,
                                          ),
                                          child: Divider(
                                            height: 1,
                                            color: tokens.colors.divider,
                                          ),
                                        ),
                                        DSListItem(
                                          variant: DSListItemVariant.compact,
                                          leading: Icon(
                                            Icons.language,
                                            size: tokens.spacing.x2l,
                                            color: tokens.colors.textSecondary,
                                          ),
                                          title: 'Язык',
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                DSLocalizer.tr(
                                                  context,
                                                  _localeLabel(
                                                    state.localeCode,
                                                  ),
                                                ),
                                                style: tokens.typography.body,
                                              ),
                                              SizedBox(width: tokens.spacing.s),
                                              Icon(
                                                Icons.chevron_right,
                                                size: tokens.spacing.l,
                                                color:
                                                    tokens.colors.textSecondary,
                                              ),
                                            ],
                                          ),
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
                                  SizedBox(height: tokens.spacing.m),
                                  Text(
                                    DSLocalizer.tr(context, 'Путешествие'),
                                    style: sectionTitleStyle,
                                  ),
                                  SizedBox(height: tokens.spacing.m),
                                  DSCard(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text(
                                          'Присоединиться по коду',
                                          style: tokens.typography.h2,
                                        ),
                                        SizedBox(height: tokens.spacing.xs),
                                        Text(
                                          'Введите код приглашения, который вам прислали, чтобы войти в существующее путешествие.',
                                          style: tokens.typography.caption,
                                        ),
                                        SizedBox(height: tokens.spacing.l),
                                        DSButton(
                                          label: 'Ввести код приглашения',
                                          onPressed: isBusy
                                              ? null
                                              : () {
                                                  _joinTripFromProfile(context);
                                                },
                                        ),
                                        SizedBox(height: tokens.spacing.s),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: tokens.spacing.l),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: tokens.spacing.s),
                          DSButton(
                            label: 'Выйти',
                            variant: DSButtonVariant.ghost,
                            onPressed: isBusy
                                ? null
                                : () {
                                    context.read<AuthCubit>().signOut();
                                  },
                          ),
                          SizedBox(height: tokens.spacing.s),
                          DSButton(
                            label: 'Удалить аккаунт',
                            variant: DSButtonVariant.destructiveGhost,
                            isLoading: isDeleting,
                            onPressed: isBusy
                                ? null
                                : () {
                                    DSDialog.show<void>(
                                      context,
                                      title: 'Удалить аккаунт?',
                                      description:
                                          'Профиль будет удален без возможности восстановления.',
                                      confirmText: 'Удалить',
                                      cancelText: 'Отмена',
                                      destructive: true,
                                      onConfirm: () {
                                        context
                                            .read<ProfileDeleteCubit>()
                                            .deleteAccount();
                                      },
                                    );
                                  },
                          ),
                          SizedBox(height: tokens.spacing.l),
                        ],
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
    final nextName = await EditNameSheet.show(
      context,
      initialName: profile.name,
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
    final selectedValue = await ProfileOptionSheet.show(
      context,
      title: 'Тема',
      selectedValue: selectedMode.value,
      options: const [
        ProfileOptionItem(
          label: 'Системная',
          value: 'system',
          subtitle: 'Следовать настройке устройства',
          leadingIcon: Icons.settings_suggest_outlined,
        ),
        ProfileOptionItem(
          label: 'Светлая',
          value: 'light',
          subtitle: 'Яркий интерфейс',
          leadingIcon: Icons.light_mode_outlined,
        ),
        ProfileOptionItem(
          label: 'Темная',
          value: 'dark',
          subtitle: 'Снижает яркость в темноте',
          leadingIcon: Icons.dark_mode_outlined,
        ),
      ],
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
    final selectedValue = await ProfileOptionSheet.show(
      context,
      title: 'Язык',
      selectedValue: selectedLocale,
      options: const [
        ProfileOptionItem(
          label: 'Системный',
          value: 'system',
          subtitle: 'Использовать язык устройства',
          leadingIcon: Icons.settings_suggest_outlined,
        ),
        ProfileOptionItem(
          label: 'English',
          value: 'en',
          subtitle: 'English interface',
          leadingIcon: Icons.language_outlined,
        ),
        ProfileOptionItem(
          label: 'Русский',
          value: 'ru',
          subtitle: 'Русский интерфейс',
          leadingIcon: Icons.translate_outlined,
        ),
      ],
    );

    if (!context.mounted || selectedValue == null) {
      return;
    }

    context.read<ProfileCubit>().updateLocaleCode(selectedValue);
  }

  String _themeLabel(AppThemeMode mode) {
    return switch (mode) {
      AppThemeMode.system => 'Системная',
      AppThemeMode.light => 'Светлая',
      AppThemeMode.dark => 'Темная',
    };
  }

  String _localeLabel(String localeCode) {
    final normalized = localeCode.toLowerCase();

    return switch (normalized) {
      'system' => 'Системный',
      'en' => 'English',
      'ru' => 'Русский',
      _ => normalized,
    };
  }

  String _avatarText(String name) {
    final normalized = name.trim();
    if (normalized.isEmpty) {
      return '?';
    }

    return normalized.characters.first.toUpperCase();
  }

  Future<void> _joinTripFromProfile(BuildContext context) async {
    final code = await JoinTripSheet.show(context);
    if (!context.mounted || code == null) {
      return;
    }

    final result = await getIt<ITripsRepository>().joinByCode(code: code);
    switch (result) {
      case Success(value: final trip):
        await _syncAuthProfile();
        if (!context.mounted) {
          return;
        }
        context.push(AppRoutes.tripPath(trip.id));
      case FailureResult(failure: final failure):
        if (!context.mounted) {
          return;
        }
        if (_isAlreadyParticipantMessage(failure.message)) {
          DSDialog.show<void>(
            context,
            title: 'Вы уже участник',
            description: failure.message,
            confirmText: 'Открыть',
            cancelText: 'Закрыть',
            onConfirm: () {
              context.go(AppRoutes.trips);
            },
          );
        } else {
          DSSnackbar.show(
            context,
            message: failure.message,
            tone: DSSnackbarTone.error,
          );
        }
    }
  }

  bool _isAlreadyParticipantMessage(String message) {
    final normalized = message.toLowerCase();
    return normalized.contains('уже участник') ||
        normalized.contains('already member') ||
        normalized.contains('already joined');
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
