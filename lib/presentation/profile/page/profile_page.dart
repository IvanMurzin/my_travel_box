import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core/types/app_theme_mode.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/profile/entity/profile_entity.dart';
import 'package:my_travel_box/presentation/profile/bloc/profile_cubit.dart';
import 'package:my_travel_box/presentation/profile/bloc/profile_state.dart';
import 'package:my_travel_box/presentation/profile/widget/edit_name_sheet.dart';
import 'package:my_travel_box/presentation/profile/widget/profile_option_sheet.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return BlocProvider(
      create: (_) => getIt<ProfileCubit>()..load(),
      child: BlocListener<ProfileCubit, ProfileState>(
        listenWhen: (previous, current) {
          return previous.errorMessage != current.errorMessage ||
              previous.signedOut != current.signedOut;
        },
        listener: (context, state) {
          if (state.errorMessage != null) {
            DSSnackbar.show(
              context,
              message: state.errorMessage!,
              tone: DSSnackbarTone.error,
            );
            context.read<ProfileCubit>().clearError();
          }

          if (state.signedOut) {
            context.go(AppRoutes.root);
          }
        },
        child: DSScaffold(
          appBar: const DSAppBar(title: 'Profile'),
          body: BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) {
              final profile = state.profile;

              if (state.isLoading && profile == null) {
                return const Center(child: DSLoading());
              }

              if (profile == null) {
                return Center(
                  child: SizedBox(
                    width: 360,
                    child: DSEmptyState(
                      icon: Icons.person_outline,
                      title: 'Profile is unavailable',
                      description: 'Unable to load profile data',
                      primaryButtonLabel: 'Retry',
                      onPrimaryPressed: () {
                        context.read<ProfileCubit>().load();
                      },
                    ),
                  ),
                );
              }

              final isBusy = state.isUpdating || state.isDeleting;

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
                          Divider(height: 1, color: tokens.colors.divider),
                          DSListItem(title: profile.email, subtitle: 'Email'),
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
                                    _openThemeMode(context, state.themeMode);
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
                                    _openLocale(context, state.localeCode);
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
                              context.read<ProfileCubit>().signOut();
                            },
                    ),
                    SizedBox(height: tokens.spacing.s),
                    DSButton(
                      label: 'Delete account',
                      variant: DSButtonVariant.destructive,
                      isLoading: state.isDeleting,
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
                                  context.read<ProfileCubit>().deleteAccount();
                                },
                              );
                            },
                    ),
                  ],
                ),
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

    context.read<ProfileCubit>().updateName(value);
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
}
