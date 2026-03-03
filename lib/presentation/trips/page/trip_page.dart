import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/presentation/trips/bloc/trip_cubit.dart';
import 'package:my_travel_box/presentation/trips/bloc/trip_state.dart';
import 'package:my_travel_box/presentation/trips/widget/trip_header.dart';
import 'package:my_travel_box/presentation/trips/widget/trip_tabs.dart';

class TripPage extends StatelessWidget {
  const TripPage({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TripCubit>()..load(tripId),
      child: const _TripView(),
    );
  }
}

class _TripView extends StatelessWidget {
  const _TripView();

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return BlocListener<TripCubit, TripState>(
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
                    },
                  ),
                ),
              ),
              TripStatus.success =>
                trip == null
                    ? const SizedBox.shrink()
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TripHeader(trip: trip),
                            SizedBox(height: tokens.spacing.l),
                            DSButton(
                              label: 'Добавить транзакцию',
                              onPressed: () {
                                _showComingSoon(context);
                              },
                            ),
                            SizedBox(height: tokens.spacing.l),
                            TripTabs(
                              currentIndex: state.tabIndex,
                              onChanged: (value) {
                                context.read<TripCubit>().setTabIndex(value);
                              },
                            ),
                            SizedBox(height: tokens.spacing.m),
                            _TripTabPlaceholder(index: state.tabIndex),
                          ],
                        ),
                      ),
            },
          );
        },
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return DSBottomSheet(
          title: 'Скоро',
          child: const Text('Создание транзакций появится в FEAT-0006'),
        );
      },
    );
  }
}

class _TripTabPlaceholder extends StatelessWidget {
  const _TripTabPlaceholder({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            index == 0 ? 'Transactions' : 'Analytics',
            style: tokens.typography.h2,
          ),
          SizedBox(height: tokens.spacing.s),
          Text(
            index == 0
                ? 'Раздел транзакций будет добавлен в FEAT-0006.'
                : 'Раздел аналитики будет добавлен в FEAT-0007.',
            style: tokens.typography.bodyMuted,
          ),
        ],
      ),
    );
  }
}
