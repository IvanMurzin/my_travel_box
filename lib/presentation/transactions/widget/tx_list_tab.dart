import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:my_travel_box/core/types/decimal.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/meta/entity/category_entity.dart';
import 'package:my_travel_box/domain/meta/entity/currency_entity.dart';
import 'package:my_travel_box/domain/transactions/entity/transaction_entity.dart';
import 'package:my_travel_box/domain/trips/entity/trip_member_entity.dart';
import 'package:my_travel_box/presentation/meta/bloc/meta_cubit.dart';
import 'package:my_travel_box/presentation/meta/bloc/meta_state.dart';
import 'package:my_travel_box/presentation/transactions/bloc/tx_list_cubit.dart';
import 'package:my_travel_box/presentation/transactions/bloc/tx_list_state.dart';
import 'package:my_travel_box/presentation/transactions/page/edit_tx_page.dart';
import 'package:my_travel_box/presentation/transactions/widget/tx_context_sheet.dart';
import 'package:my_travel_box/presentation/transactions/widget/tx_list_item.dart';
import 'package:my_travel_box/presentation/transactions/widget/tx_month_section.dart';

class TxListTab extends StatefulWidget {
  const TxListTab({
    super.key,
    required this.tripId,
    required this.tripCurrencyCode,
    required this.members,
    required this.onAddTransaction,
  });

  final String tripId;
  final String tripCurrencyCode;
  final List<TripMemberEntity> members;
  final VoidCallback onAddTransaction;

  @override
  State<TxListTab> createState() => _TxListTabState();
}

class _TxListTabState extends State<TxListTab> {
  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return BlocBuilder<TxListCubit, TxListState>(
      builder: (context, state) {
        return switch (state.status) {
          TxListStatus.loading => const Center(child: DSLoading()),
          TxListStatus.error => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(height: tokens.spacing.x2l),
              Center(
                child: SizedBox(
                  width: 360,
                  child: DSEmptyState(
                    icon: Icons.sync_problem_outlined,
                    title: 'Не удалось загрузить транзакции',
                    description: state.errorMessage ?? 'Попробуйте снова',
                    primaryButtonLabel: 'Повторить',
                    onPrimaryPressed: () {
                      context.read<TxListCubit>().reload();
                    },
                  ),
                ),
              ),
            ],
          ),
          TxListStatus.empty => LayoutBuilder(
            builder: (context, constraints) {
              return ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: SizedBox(
                    width: 360,
                    child: DSEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'Добавьте первую транзакцию',
                      description: 'Расходы появятся здесь после добавления.',
                      primaryButtonLabel: 'Добавить транзакцию',
                      onPrimaryPressed: widget.onAddTransaction,
                    ),
                  ),
                ),
              );
            },
          ),
          TxListStatus.success => BlocBuilder<MetaCubit, MetaState>(
            builder: (context, metaState) {
              final categoryTitles = {
                for (final category in metaState.categories)
                  category.id: category.title,
              };
              final authorTitles = {
                for (final member in widget.members) member.userId: member.name,
              };
              final currencyByCode = {
                for (final currency in metaState.currencies)
                  currency.code: currency,
              };
              final groups = _buildMonthGroups(context, state.items);

              return NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  final remaining =
                      notification.metrics.maxScrollExtent -
                      notification.metrics.pixels;
                  if (remaining <= 240) {
                    context.read<TxListCubit>().loadMore();
                  }
                  return false;
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(height: tokens.spacing.m),
                    DSButton(
                      label: 'Добавить транзакцию',
                      onPressed: widget.onAddTransaction,
                    ),
                    SizedBox(height: tokens.spacing.m),
                    for (
                      var groupIndex = 0;
                      groupIndex < groups.length;
                      groupIndex++
                    ) ...[
                      TxMonthSection(
                        title: groups[groupIndex].title,
                        children: groups[groupIndex].items
                            .map(
                              (item) => TxListItem(
                                transaction: item,
                                categoryTitle:
                                    categoryTitles[item.categoryId] ??
                                    'Категория ${item.categoryId}',
                                authorTitle: item.isShared
                                    ? 'Совместно'
                                    : (authorTitles[item.authorUserId] ??
                                          'Личное'),
                                convertedAmountLabel: _buildConvertedLabel(
                                  item,
                                  currencyByCode,
                                  widget.tripCurrencyCode,
                                ),
                                onLongPress: () {
                                  _handleContextAction(
                                    item,
                                    metaState.currencies,
                                    metaState.categories,
                                  );
                                },
                              ),
                            )
                            .toList(growable: false),
                      ),
                      if (groupIndex < groups.length - 1)
                        SizedBox(height: tokens.spacing.m),
                    ],
                    if (state.isLoadingMore) ...[
                      SizedBox(height: tokens.spacing.m),
                      const Center(child: DSLoading()),
                    ],
                    if (state.loadMoreError != null) ...[
                      SizedBox(height: tokens.spacing.m),
                      DSCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.loadMoreError!,
                              style: tokens.typography.bodyMuted,
                            ),
                            SizedBox(height: tokens.spacing.m),
                            DSButton(
                              label: 'Повторить',
                              variant: DSButtonVariant.secondary,
                              onPressed: () {
                                context.read<TxListCubit>().loadMore();
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: tokens.spacing.m),
                  ],
                ),
              );
            },
          ),
        };
      },
    );
  }

  Future<void> _handleContextAction(
    TransactionEntity transaction,
    List<CurrencyEntity> currencies,
    List<CategoryEntity> categories,
  ) async {
    final action = await TxContextSheet.show(context);
    if (!mounted || action == null) {
      return;
    }

    switch (action) {
      case TxContextAction.edit:
        await _handleEdit(transaction, currencies, categories);
      case TxContextAction.delete:
        await _handleDelete(transaction.id);
    }
  }

  Future<void> _handleEdit(
    TransactionEntity transaction,
    List<CurrencyEntity> currencies,
    List<CategoryEntity> categories,
  ) async {
    if (currencies.isEmpty || categories.isEmpty) {
      DSSnackbar.show(
        context,
        message: 'Справочники не загружены',
        tone: DSSnackbarTone.error,
      );
      return;
    }

    final input = await EditTxPage.show(
      context,
      tripId: widget.tripId,
      transaction: transaction,
      currencies: currencies,
      categories: categories,
      members: widget.members,
    );

    if (!mounted || input == null) {
      return;
    }

    final cubit = context.read<TxListCubit>();
    final error = await cubit.updateTx(input);
    if (!mounted) {
      return;
    }

    if (error != null) {
      DSSnackbar.show(context, message: error, tone: DSSnackbarTone.error);
      return;
    }

    DSSnackbar.show(context, message: 'Транзакция обновлена');
  }

  Future<void> _handleDelete(String txId) async {
    DSDialog.show<void>(
      context,
      title: 'Удалить транзакцию?',
      description: 'Это действие нельзя отменить.',
      confirmText: 'Удалить',
      cancelText: 'Отмена',
      destructive: true,
      onConfirm: () async {
        final cubit = context.read<TxListCubit>();
        final error = await cubit.deleteTx(tripId: widget.tripId, txId: txId);

        if (!mounted) {
          return;
        }

        if (error != null) {
          DSSnackbar.show(context, message: error, tone: DSSnackbarTone.error);
          return;
        }

        DSSnackbar.show(context, message: 'Транзакция удалена');
      },
    );
  }

  List<_TxMonthGroup> _buildMonthGroups(
    BuildContext context,
    List<TransactionEntity> items,
  ) {
    final groupsMap = <int, List<TransactionEntity>>{};

    for (final item in items) {
      final localDate = item.occurredAt.toLocal();
      final key = localDate.year * 100 + localDate.month;
      groupsMap.putIfAbsent(key, () => <TransactionEntity>[]).add(item);
    }

    final locale = Localizations.localeOf(context).toString();

    return groupsMap.entries
        .map((entry) {
          final year = entry.key ~/ 100;
          final month = entry.key % 100;
          final date = DateTime(year, month);
          final title = DateFormat('MMM yyyy', locale).format(date);
          return _TxMonthGroup(title: title, items: entry.value);
        })
        .toList(growable: false);
  }

  String? _buildConvertedLabel(
    TransactionEntity transaction,
    Map<String, CurrencyEntity> currencyByCode,
    String tripCurrencyCode,
  ) {
    final sourceCurrency = currencyByCode[transaction.currencyCode];
    final tripCurrency = currencyByCode[tripCurrencyCode];
    if (sourceCurrency == null || tripCurrency == null) {
      return null;
    }

    final amount = double.tryParse(transaction.amount.value);
    final sourceUsdRate = double.tryParse(sourceCurrency.usdRate.value);
    final tripUsdRate = double.tryParse(tripCurrency.usdRate.value);
    if (amount == null || sourceUsdRate == null || tripUsdRate == null) {
      return null;
    }
    if (tripUsdRate == 0) {
      return null;
    }

    final amountUsd = amount * sourceUsdRate;
    final amountTrip = amountUsd / tripUsdRate;
    final normalized = Decimal.parse(amountTrip.toStringAsFixed(6));

    return '≈ ${DSMoneys.format(normalized, currencyCode: tripCurrencyCode)}';
  }
}

class _TxMonthGroup {
  const _TxMonthGroup({required this.title, required this.items});

  final String title;
  final List<TransactionEntity> items;
}
