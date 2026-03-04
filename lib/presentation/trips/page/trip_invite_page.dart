import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/trips/entity/trip_member_entity.dart';
import 'package:my_travel_box/presentation/trips/bloc/trip_cubit.dart';
import 'package:my_travel_box/presentation/trips/bloc/trip_state.dart';

class TripInvitePage extends StatelessWidget {
  const TripInvitePage({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<TripCubit>()
        ..load(tripId)
        ..loadMembers(tripId),
      child: _TripInviteView(tripId: tripId),
    );
  }
}

class _TripInviteView extends StatelessWidget {
  const _TripInviteView({required this.tripId});

  final String tripId;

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
          context.go(AppRoutes.trips);
        }
      },
      child: BlocBuilder<TripCubit, TripState>(
        builder: (context, state) {
          final trip = state.trip;

          return DSScaffold(
            appBar: const DSAppBar(title: 'Участники'),
            body: switch (state.status) {
              TripStatus.loading => const Center(child: DSLoading()),
              TripStatus.error => RefreshIndicator(
                onRefresh: () => _refresh(context),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: tokens.spacing.x3l),
                    Center(
                      child: SizedBox(
                        width: 360,
                        child: DSEmptyState(
                          icon: Icons.sync_problem_outlined,
                          title: 'Не удалось загрузить данные',
                          description: state.errorMessage ?? 'Попробуйте снова',
                          primaryButtonLabel: 'Повторить',
                          onPrimaryPressed: () {
                            _refresh(context);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TripStatus.success =>
                trip == null
                    ? const SizedBox.shrink()
                    : RefreshIndicator(
                        onRefresh: () => _refresh(context),
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            DSCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Код приглашения',
                                    style: tokens.typography.caption,
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: tokens.spacing.s),
                                  Text(
                                    trip.inviteCode,
                                    style: tokens.typography.display,
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: tokens.spacing.s),
                                  Text(
                                    'Отправьте код другу — он присоединится и сможет добавлять траты.',
                                    style: tokens.typography.bodyMuted,
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: tokens.spacing.m),
                                  DSButton(
                                    label: 'Копировать',
                                    variant: DSButtonVariant.secondary,
                                    onPressed: () async {
                                      await Clipboard.setData(
                                        ClipboardData(text: trip.inviteCode),
                                      );
                                      if (!context.mounted) {
                                        return;
                                      }
                                      DSSnackbar.show(
                                        context,
                                        message: 'Код скопирован',
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: tokens.spacing.l),
                            Text(
                              DSLocalizer.tr(context, 'Участники'),
                              style: tokens.typography.h2,
                            ),
                            SizedBox(height: tokens.spacing.s),
                            _TripMembersList(
                              state: state,
                              onRetry: () {
                                context.read<TripCubit>().loadMembers(tripId);
                              },
                            ),
                            SizedBox(height: tokens.spacing.l),
                            DSButton(
                              label: 'Покинуть путешествие',
                              variant: DSButtonVariant.destructiveGhost,
                              isLoading: state.isSubmitting,
                              onPressed: state.isSubmitting
                                  ? null
                                  : () {
                                      DSDialog.show<void>(
                                        context,
                                        title: 'Покинуть путешествие?',
                                        description:
                                            'Вы перестанете видеть это путешествие в списке.',
                                        confirmText: 'Покинуть',
                                        cancelText: 'Отмена',
                                        destructive: true,
                                        onConfirm: () {
                                          context.read<TripCubit>().leaveTrip(
                                            tripId,
                                          );
                                        },
                                      );
                                    },
                            ),
                            SizedBox(height: tokens.spacing.l),
                          ],
                        ),
                      ),
            },
          );
        },
      ),
    );
  }

  Future<void> _refresh(BuildContext context) async {
    final tripCubit = context.read<TripCubit>();
    await tripCubit.load(tripId);
    await tripCubit.loadMembers(tripId);
  }
}

class _TripMembersList extends StatelessWidget {
  const _TripMembersList({required this.state, required this.onRetry});

  final TripState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return switch (state.membersStatus) {
      TripMembersStatus.initial ||
      TripMembersStatus.loading => const Center(child: DSLoading()),
      TripMembersStatus.error => DSEmptyState(
        icon: Icons.sync_problem_outlined,
        title: 'Не удалось загрузить участников',
        description: state.membersErrorMessage ?? 'Попробуйте снова',
        primaryButtonLabel: 'Повторить',
        onPrimaryPressed: onRetry,
      ),
      TripMembersStatus.success =>
        state.members.isEmpty
            ? DSEmptyState(
                icon: Icons.group_outlined,
                title: 'Участников пока нет',
                description: 'Пригласите участников по коду.',
                primaryButtonLabel: 'Обновить',
                onPrimaryPressed: onRetry,
              )
            : DSCard(
                contentPadding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (
                      var index = 0;
                      index < state.members.length;
                      index++
                    ) ...[
                      _MemberRow(member: state.members[index]),
                      if (index < state.members.length - 1)
                        Divider(height: 1, color: tokens.colors.divider),
                    ],
                  ],
                ),
              ),
    };
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member});

  final TripMemberEntity member;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSListItem(
      variant: DSListItemVariant.compact,
      leading: CircleAvatar(
        radius: tokens.spacing.l,
        backgroundColor: tokens.colors.surfaceAlt,
        child: Text(
          _avatar(member.name),
          style: tokens.typography.caption.copyWith(
            color: tokens.colors.textPrimary,
          ),
        ),
      ),
      title: member.name,
      subtitle: member.isCreator ? 'Создатель' : 'Участник',
    );
  }

  String _avatar(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return '?';
    }
    return normalized.characters.first.toUpperCase();
  }
}
