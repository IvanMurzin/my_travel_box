import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/trips/entity/trip_entity.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_cubit.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_state.dart';
import 'package:my_travel_box/presentation/trips/bloc/trips_list_cubit.dart';
import 'package:my_travel_box/presentation/trips/bloc/trips_list_state.dart';
import 'package:my_travel_box/presentation/trips/page/create_trip_page.dart';
import 'package:my_travel_box/presentation/trips/widget/join_trip_sheet.dart';
import 'package:my_travel_box/presentation/trips/widget/trip_card.dart';
import 'package:my_travel_box/presentation/trips/widget/trip_context_sheet.dart';
import 'package:my_travel_box/presentation/trips/widget/trips_archive_toggle.dart';

class TripsListPage extends StatelessWidget {
  const TripsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TripsListCubit>(),
      child: const _TripsListView(),
    );
  }
}

class _TripsListView extends StatelessWidget {
  const _TripsListView();

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<TripsListCubit, TripsListState>(
          listenWhen: (previous, current) {
            return previous.actionErrorMessage != current.actionErrorMessage ||
                previous.actionSuccessMessage != current.actionSuccessMessage;
          },
          listener: (context, state) {
            if (state.actionErrorMessage != null) {
              final message = state.actionErrorMessage!;
              if (_isAlreadyParticipantMessage(message)) {
                DSDialog.show<void>(
                  context,
                  title: 'Вы уже участник',
                  description: message,
                  confirmText: 'Открыть',
                  cancelText: 'Закрыть',
                  onConfirm: () {
                    context.go(AppRoutes.trips);
                  },
                );
              } else {
                DSSnackbar.show(
                  context,
                  message: message,
                  tone: DSSnackbarTone.error,
                );
              }
              context.read<TripsListCubit>().clearActionFeedback();
            }
            if (state.actionSuccessMessage != null) {
              DSSnackbar.show(context, message: state.actionSuccessMessage!);
              context.read<TripsListCubit>().clearActionFeedback();
            }
          },
        ),
      ],
      child: DSScaffold(
        appBar: DSAppBar(
          title: 'Мои путешествия',
          actions: [
            DSIconButton(
              icon: Icons.add,
              variant: DSIconButtonVariant.ghost,
              onPressed: () {
                _handleCreate(context);
              },
            ),
            DSIconButton(
              icon: Icons.confirmation_number_outlined,
              variant: DSIconButtonVariant.ghost,
              onPressed: () {
                _handleJoin(context);
              },
            ),
          ],
        ),
        body: BlocBuilder<TripsListCubit, TripsListState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TripsArchiveToggle(
                  includeArchived: state.includeArchived,
                  onChanged: (value) {
                    context.read<TripsListCubit>().setIncludeArchived(value);
                  },
                ),
                SizedBox(height: tokens.spacing.m),
                Expanded(
                  child: BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, authState) {
                      final activeTripId = switch (authState) {
                        AuthAuthenticated(profile: final profile) =>
                          profile.activeTripId,
                        _ => null,
                      };

                      if (state.status == TripsListStatus.loading &&
                          state.trips.isEmpty) {
                        return const Center(child: DSLoading());
                      }

                      if (state.status == TripsListStatus.error &&
                          state.trips.isEmpty) {
                        return RefreshIndicator(
                          onRefresh: () =>
                              context.read<TripsListCubit>().load(),
                          child: CustomScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            slivers: [
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(
                                  child: SizedBox(
                                    width: 360,
                                    child: DSEmptyState(
                                      icon: Icons.sync_problem_outlined,
                                      title: 'Не удалось загрузить поездки',
                                      description:
                                          state.errorMessage ??
                                          'Попробуйте снова',
                                      primaryButtonLabel: 'Повторить',
                                      onPrimaryPressed: () {
                                        context.read<TripsListCubit>().load();
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      if (state.trips.isEmpty) {
                        return RefreshIndicator(
                          onRefresh: () =>
                              context.read<TripsListCubit>().load(),
                          child: CustomScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            slivers: [
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(
                                  child: SizedBox(
                                    width: 360,
                                    child: DSEmptyState(
                                      icon: Icons.luggage_outlined,
                                      title: state.includeArchived
                                          ? 'В архиве пока пусто'
                                          : 'Путешествий пока нет',
                                      description: state.includeArchived
                                          ? 'Здесь будут архивные путешествия.'
                                          : 'Создайте поездку или присоединитесь по коду.',
                                      primaryButtonLabel: 'Создать путешествие',
                                      onPrimaryPressed: () {
                                        _handleCreate(context);
                                      },
                                      secondaryButtonLabel: 'Присоединиться',
                                      onSecondaryPressed: () {
                                        _handleJoin(context);
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: () => context.read<TripsListCubit>().load(),
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: state.trips.length,
                          separatorBuilder: (context, index) =>
                              SizedBox(height: tokens.spacing.s),
                          itemBuilder: (context, index) {
                            final trip = state.trips[index];

                            return TripCard(
                              trip: trip,
                              isActive: trip.id == activeTripId,
                              onTap: () {
                                context.push(AppRoutes.tripPath(trip.id));
                              },
                              onLongPress: () {
                                _handleTripContext(
                                  context,
                                  trip,
                                  isActive: trip.id == activeTripId,
                                );
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  bool _isAlreadyParticipantMessage(String message) {
    final normalized = message.toLowerCase();
    return normalized.contains('уже участник') ||
        normalized.contains('already member') ||
        normalized.contains('already joined');
  }

  Future<void> _handleCreate(BuildContext context) async {
    final input = await CreateTripPage.show(context);
    if (!context.mounted || input == null) {
      return;
    }

    final trip = await context.read<TripsListCubit>().createTrip(input);
    if (!context.mounted || trip == null) {
      return;
    }

    context.push(AppRoutes.tripPath(trip.id));
  }

  Future<void> _handleJoin(BuildContext context) async {
    final code = await JoinTripSheet.show(context);
    if (!context.mounted || code == null) {
      return;
    }

    final trip = await context.read<TripsListCubit>().joinByCode(code);
    if (!context.mounted || trip == null) {
      return;
    }

    context.push(AppRoutes.tripPath(trip.id));
  }

  Future<void> _handleTripContext(
    BuildContext context,
    TripEntity trip, {
    required bool isActive,
  }) async {
    final action = await TripContextSheet.show(
      context,
      isArchived: trip.isArchived,
      isActive: isActive,
    );

    if (!context.mounted || action == null) {
      return;
    }

    switch (action) {
      case TripContextAction.open:
        context.push(AppRoutes.tripPath(trip.id));
        break;
      case TripContextAction.makeActive:
        await context.read<TripsListCubit>().setActive(trip.id);
        break;
      case TripContextAction.archiveToggle:
        await context.read<TripsListCubit>().archiveToggle(
          tripId: trip.id,
          isArchived: !trip.isArchived,
        );
        break;
      case TripContextAction.delete:
        DSDialog.show<void>(
          context,
          title: 'Удалить путешествие?',
          description: 'Это действие нельзя отменить.',
          confirmText: 'Удалить',
          cancelText: 'Отмена',
          destructive: true,
          onConfirm: () {
            context.read<TripsListCubit>().delete(trip.id);
          },
        );
        break;
    }
  }
}
