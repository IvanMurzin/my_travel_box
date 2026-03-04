import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/transactions/entity/transaction_entity.dart';
import 'package:my_travel_box/presentation/analytics/bloc/category_tx_cubit.dart';
import 'package:my_travel_box/presentation/analytics/bloc/category_tx_state.dart';

class CategoryTransactionsSheet extends StatelessWidget {
  const CategoryTransactionsSheet({
    super.key,
    required this.categoryTitle,
    required this.from,
    required this.to,
  });

  final String categoryTitle;
  final DateTime? from;
  final DateTime? to;

  static Future<void> show(
    BuildContext context, {
    required String tripId,
    required int categoryId,
    required String categoryTitle,
    required DateTime? from,
    required DateTime? to,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return BlocProvider(
          create: (_) => getIt<CategoryTxCubit>()
            ..load(tripId: tripId, categoryId: categoryId, from: from, to: to),
          child: CategoryTransactionsSheet(
            categoryTitle: categoryTitle,
            from: from,
            to: to,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSBottomSheet(
      title: categoryTitle,
      child: SizedBox(
        height: 540,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_rangeLabel(context), style: tokens.typography.caption),
            SizedBox(height: tokens.spacing.m),
            Expanded(
              child: BlocBuilder<CategoryTxCubit, CategoryTxState>(
                builder: (context, state) {
                  return switch (state.status) {
                    CategoryTxStatus.loading => const Center(
                      child: DSLoading(),
                    ),
                    CategoryTxStatus.error => _CategoryTxError(
                      message:
                          state.errorMessage ??
                          'Не удалось загрузить транзакции',
                    ),
                    CategoryTxStatus.empty => const _CategoryTxEmpty(),
                    CategoryTxStatus.success => _CategoryTxList(state: state),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _rangeLabel(BuildContext context) {
    if (from == null || to == null) {
      return 'За весь период';
    }

    final locale = Localizations.localeOf(context).toString();
    final formatter = DateFormat('dd MMM yyyy', locale);
    return '${formatter.format(from!.toLocal())} - ${formatter.format(to!.toLocal())}';
  }
}

class _CategoryTxList extends StatelessWidget {
  const _CategoryTxList({required this.state});

  final CategoryTxState state;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        final remaining =
            notification.metrics.maxScrollExtent - notification.metrics.pixels;
        if (remaining <= 240) {
          context.read<CategoryTxCubit>().loadMore();
        }
        return false;
      },
      child: ListView(
        children: [
          for (final item in state.items) ...[
            _CategoryTxListItem(transaction: item),
            SizedBox(height: tokens.spacing.s),
          ],
          if (state.isLoadingMore) ...[
            SizedBox(height: tokens.spacing.s),
            const Center(child: DSLoading()),
          ],
          if (state.loadMoreError != null) ...[
            SizedBox(height: tokens.spacing.s),
            DSCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.loadMoreError!,
                    style: tokens.typography.bodyMuted,
                  ),
                  SizedBox(height: tokens.spacing.s),
                  DSButton(
                    label: 'Повторить',
                    variant: DSButtonVariant.secondary,
                    onPressed: () {
                      context.read<CategoryTxCubit>().loadMore();
                    },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryTxListItem extends StatelessWidget {
  const _CategoryTxListItem({required this.transaction});

  final TransactionEntity transaction;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final locale = Localizations.localeOf(context).toString();
    final formatter = DateFormat('dd MMM yyyy, HH:mm', locale);
    final subtitle = formatter.format(transaction.occurredAt.toLocal());

    return DSCard(
      child: DSListItem(
        variant: DSListItemVariant.compact,
        title: transaction.title,
        subtitle: subtitle,
        trailing: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              DSMoneys.format(
                transaction.amount,
                currencyCode: transaction.currencyCode,
              ),
              style: tokens.typography.button,
            ),
            SizedBox(height: tokens.spacing.xs),
            Text(
              transaction.isShared ? 'Совместно' : 'Личное',
              style: tokens.typography.caption,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTxError extends StatelessWidget {
  const _CategoryTxError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 360,
        child: DSEmptyState(
          icon: Icons.sync_problem_outlined,
          title: 'Не удалось загрузить транзакции',
          description: message,
          primaryButtonLabel: 'Повторить',
          onPrimaryPressed: () {
            context.read<CategoryTxCubit>().reload();
          },
        ),
      ),
    );
  }
}

class _CategoryTxEmpty extends StatelessWidget {
  const _CategoryTxEmpty();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 360,
        child: DSEmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Транзакции не найдены',
          description: 'Для этой категории нет операций в выбранном периоде.',
          primaryButtonLabel: 'Закрыть',
          onPrimaryPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}
