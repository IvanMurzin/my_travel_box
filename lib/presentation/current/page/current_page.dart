import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/presentation/current/bloc/current_cubit.dart';
import 'package:my_travel_box/presentation/current/bloc/current_state.dart';
import 'package:my_travel_box/presentation/trips/page/create_trip_page.dart';
import 'package:my_travel_box/presentation/trips/page/trip_page.dart';
import 'package:my_travel_box/presentation/trips/widget/join_trip_sheet.dart';

class CurrentPage extends StatelessWidget {
  const CurrentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CurrentCubit>(),
      child: const _CurrentView(),
    );
  }
}

class _CurrentView extends StatelessWidget {
  const _CurrentView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<CurrentCubit, CurrentState>(
      listenWhen: (previous, current) {
        return previous.actionErrorMessage != current.actionErrorMessage;
      },
      listener: (context, state) {
        if (state.actionErrorMessage == null) {
          return;
        }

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
        context.read<CurrentCubit>().clearActionError();
      },
      child: BlocBuilder<CurrentCubit, CurrentState>(
        builder: (context, state) {
          if (state.status == CurrentStatus.loading) {
            return const DSScaffold(
              appBar: DSAppBar(title: 'Текущее'),
              body: Center(child: DSLoading()),
            );
          }

          if (state.status == CurrentStatus.error) {
            return DSScaffold(
              appBar: const DSAppBar(title: 'Текущее'),
              body: Center(
                child: SizedBox(
                  width: 360,
                  child: DSEmptyState(
                    icon: Icons.sync_problem_outlined,
                    title: 'Не удалось загрузить данные',
                    description: state.errorMessage ?? 'Попробуйте снова',
                    primaryButtonLabel: 'Повторить',
                    onPrimaryPressed: () {
                      context.read<CurrentCubit>().load();
                    },
                  ),
                ),
              ),
            );
          }

          final activeTripId = state.activeTripId;
          if (activeTripId == null || !state.hasTrips) {
            return DSScaffold(
              appBar: const DSAppBar(title: 'Текущее'),
              body: Center(
                child: SizedBox(
                  width: 360,
                  child: DSEmptyState(
                    icon: Icons.wallet_travel_outlined,
                    title: 'Нет активного путешествия',
                    description:
                        'Создайте путешествие или присоединитесь по коду.',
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
            );
          }

          return TripPage(key: ValueKey(activeTripId), tripId: activeTripId);
        },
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

    final trip = await context.read<CurrentCubit>().createTrip(input);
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

    final trip = await context.read<CurrentCubit>().joinByCode(code);
    if (!context.mounted || trip == null) {
      return;
    }

    context.push(AppRoutes.tripPath(trip.id));
  }
}
