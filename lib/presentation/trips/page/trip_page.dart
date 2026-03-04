import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/trips/entity/trip_entity.dart';
import 'package:my_travel_box/presentation/analytics/bloc/analytics_cubit.dart';
import 'package:my_travel_box/presentation/analytics/widget/analytics_tab.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_cubit.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_state.dart';
import 'package:my_travel_box/presentation/meta/bloc/meta_cubit.dart';
import 'package:my_travel_box/presentation/transactions/bloc/tx_list_cubit.dart';
import 'package:my_travel_box/presentation/transactions/bloc/tx_list_state.dart';
import 'package:my_travel_box/presentation/transactions/page/create_tx_page.dart';
import 'package:my_travel_box/presentation/transactions/widget/tx_list_tab.dart';
import 'package:my_travel_box/presentation/trips/bloc/trip_cubit.dart';
import 'package:my_travel_box/presentation/trips/bloc/trip_state.dart';
import 'package:my_travel_box/presentation/trips/widget/trip_header.dart';
import 'package:my_travel_box/presentation/trips/widget/trip_tabs.dart';

class TripPage extends StatelessWidget {
  const TripPage({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<TripCubit>()..load(tripId)),
        BlocProvider(create: (_) => getIt<TxListCubit>()..load(tripId)),
        BlocProvider(
          create: (_) => getIt<AnalyticsCubit>()..loadInitial(tripId),
        ),
      ],
      child: const _TripView(),
    );
  }
}

class _TripView extends StatelessWidget {
  const _TripView();

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<TripCubit, TripState>(
          listenWhen: (previous, current) {
            return previous.actionErrorMessage != current.actionErrorMessage ||
                previous.actionSuccessMessage != current.actionSuccessMessage;
          },
          listener: (context, state) {
            if (state.actionErrorMessage != null) {
              DSSnackbar.show(
                context,
                message: state.actionErrorMessage!,
                tone: DSSnackbarTone.error,
              );
              context.read<TripCubit>().clearActionFeedback();
            }
            if (state.actionSuccessMessage != null) {
              DSSnackbar.show(context, message: state.actionSuccessMessage!);
              context.read<TripCubit>().clearActionFeedback();
            }
          },
        ),
        BlocListener<TripCubit, TripState>(
          listenWhen: (previous, current) {
            final becameReady =
                previous.status != TripStatus.success &&
                current.status == TripStatus.success;
            final membersNotLoaded =
                current.membersStatus == TripMembersStatus.initial;
            return becameReady && membersNotLoaded;
          },
          listener: (context, state) {
            final trip = state.trip;
            if (trip == null) {
              return;
            }

            context.read<TripCubit>().loadMembers(trip.id);
          },
        ),
        BlocListener<TxListCubit, TxListState>(
          listenWhen: (previous, current) {
            return previous.tripTotal != current.tripTotal &&
                current.tripTotal != null;
          },
          listener: (context, state) {
            final total = state.tripTotal;
            if (total == null) {
              return;
            }

            context.read<TripCubit>().setTotalSpent(total);
            context.read<AnalyticsCubit>().reload();
          },
        ),
      ],
      child: BlocBuilder<TripCubit, TripState>(
        builder: (context, state) {
          final trip = state.trip;

          return DSScaffold(
            appBar: DSAppBar(
              title: trip?.name ?? 'Путешествие',
              actions: [
                DSIconButton(
                  icon: Icons.settings_outlined,
                  variant: DSIconButtonVariant.ghost,
                  onPressed: trip == null
                      ? null
                      : () {
                          context.push(AppRoutes.tripSettingsPath(trip.id));
                        },
                ),
                DSIconButton(
                  icon: Icons.group_outlined,
                  variant: DSIconButtonVariant.ghost,
                  onPressed: trip == null
                      ? null
                      : () {
                          context.push(AppRoutes.tripInvitePath(trip.id));
                        },
                ),
              ],
            ),
            body: switch (state.status) {
              TripStatus.loading => const Center(child: DSLoading()),
              TripStatus.error => Center(
                child: SizedBox(
                  width: 360,
                  child: DSEmptyState(
                    icon: Icons.sync_problem_outlined,
                    title: 'Не удалось открыть путешествие',
                    description: state.errorMessage ?? 'Попробуйте снова',
                    primaryButtonLabel: 'Повторить',
                    onPrimaryPressed: () {
                      final value = state.tripId;
                      if (value == null) {
                        return;
                      }
                      context.read<TripCubit>().load(value);
                      context.read<TxListCubit>().load(value);
                      context.read<AnalyticsCubit>().loadInitial(value);
                    },
                  ),
                ),
              ),
              TripStatus.success =>
                trip == null
                    ? const SizedBox.shrink()
                    : RefreshIndicator(
                        onRefresh: () {
                          return _handleRefresh(
                            context,
                            trip.id,
                            state.tabIndex,
                          );
                        },
                        notificationPredicate: _shouldHandleRefreshNotification,
                        child: NestedScrollView(
                          headerSliverBuilder: (context, innerBoxIsScrolled) {
                            return [
                              SliverToBoxAdapter(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    TripHeader(trip: trip),
                                    SizedBox(height: tokens.spacing.m),
                                    TripTabs(
                                      currentIndex: state.tabIndex,
                                      onChanged: (value) {
                                        context.read<TripCubit>().setTabIndex(
                                          value,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ];
                          },
                          body: state.tabIndex == 0
                              ? TxListTab(
                                  tripId: trip.id,
                                  tripCurrencyCode: trip.baseCurrencyCode,
                                  members: state.members,
                                  onAddTransaction: () {
                                    _handleAddTransaction(context, trip, state);
                                  },
                                )
                              : AnalyticsTab(tripId: trip.id),
                        ),
                      ),
            },
          );
        },
      ),
    );
  }

  Future<void> _handleAddTransaction(
    BuildContext context,
    TripEntity trip,
    TripState tripState,
  ) async {
    final metaState = context.read<MetaCubit>().state;
    if (metaState.categories.isEmpty || metaState.currencies.isEmpty) {
      DSSnackbar.show(
        context,
        message: 'Справочники не загружены',
        tone: DSSnackbarTone.error,
      );
      return;
    }

    final authState = context.read<AuthCubit>().state;
    final currentUserId = switch (authState) {
      AuthAuthenticated(profile: final profile) => profile.id,
      _ => null,
    };

    final input = await CreateTxPage.show(
      context,
      tripId: trip.id,
      defaultCurrencyCode: trip.baseCurrencyCode,
      currencies: metaState.currencies,
      categories: metaState.categories,
      members: tripState.members,
      currentUserId: currentUserId,
    );

    if (!context.mounted || input == null) {
      return;
    }

    final error = await context.read<TxListCubit>().createTx(input);
    if (!context.mounted) {
      return;
    }

    if (error != null) {
      DSSnackbar.show(context, message: error, tone: DSSnackbarTone.error);
      return;
    }

    DSSnackbar.show(context, message: 'Транзакция добавлена');
  }

  Future<void> _handleRefresh(
    BuildContext context,
    String tripId,
    int tabIndex,
  ) async {
    final tripCubit = context.read<TripCubit>();
    final txCubit = context.read<TxListCubit>();
    final analyticsCubit = context.read<AnalyticsCubit>();
    await tripCubit.refresh();
    if (tabIndex == 0) {
      await txCubit.reload();
      return;
    }
    await analyticsCubit.reload();
    await tripCubit.loadMembers(tripId);
  }

  bool _shouldHandleRefreshNotification(ScrollNotification notification) {
    if (notification.depth == 0) {
      return false;
    }
    if (notification.metrics.axis != Axis.vertical) {
      return false;
    }
    return notification.metrics.extentBefore <= 0.5;
  }
}
