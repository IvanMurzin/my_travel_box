import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:my_travel_box/core/utils/app_dates.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/analytics/entity/analytics_summary_entity.dart';
import 'package:my_travel_box/presentation/analytics/bloc/analytics_cubit.dart';
import 'package:my_travel_box/presentation/analytics/bloc/analytics_state.dart';
import 'package:my_travel_box/presentation/analytics/widget/analytics_category_row.dart';
import 'package:my_travel_box/presentation/analytics/widget/analytics_empty_state.dart';
import 'package:my_travel_box/presentation/analytics/widget/analytics_period_chips.dart';
import 'package:my_travel_box/presentation/analytics/widget/category_transactions_sheet.dart';
import 'package:my_travel_box/presentation/meta/bloc/meta_cubit.dart';
import 'package:my_travel_box/presentation/meta/bloc/meta_state.dart';

class AnalyticsTab extends StatelessWidget {
  const AnalyticsTab({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return BlocBuilder<AnalyticsCubit, AnalyticsState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnalyticsPeriodChips(
              selectedPreset: state.preset,
              onSelected: (preset) {
                _handlePresetTap(context, state, preset);
              },
            ),
            if (state.from != null && state.to != null) ...[
              SizedBox(height: tokens.spacing.s),
              _AnalyticsRangeRow(from: state.from!, to: state.to!),
            ],
            SizedBox(height: tokens.spacing.m),
            Expanded(
              child: switch (state.status) {
                AnalyticsStatus.loading => const Center(child: DSLoading()),
                AnalyticsStatus.error => _AnalyticsErrorState(
                  message:
                      state.errorMessage ?? 'Не удалось загрузить аналитику',
                ),
                AnalyticsStatus.empty => AnalyticsEmptyState(
                  onReload: () {
                    context.read<AnalyticsCubit>().reload();
                  },
                ),
                AnalyticsStatus.success => _AnalyticsSummaryList(
                  tripId: tripId,
                  summary: state.summary!,
                ),
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _handlePresetTap(
    BuildContext context,
    AnalyticsState state,
    AnalyticsPreset preset,
  ) async {
    final cubit = context.read<AnalyticsCubit>();

    if (preset != AnalyticsPreset.custom) {
      await cubit.setPreset(preset);
      return;
    }

    await cubit.setPreset(AnalyticsPreset.custom);
    if (!context.mounted) {
      return;
    }

    final now = DateTime.now();
    final start = state.from ?? AppDates.subtractDays(now, 7);
    final end = state.to ?? now;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: AppDates.pickerFirstDate(now),
      lastDate: AppDates.pickerLastDate(now),
      initialDateRange: DateTimeRange(start: start, end: end),
    );

    if (!context.mounted || picked == null) {
      return;
    }

    await cubit.setCustomRange(picked);
  }
}

class _AnalyticsRangeRow extends StatelessWidget {
  const _AnalyticsRangeRow({required this.from, required this.to});

  final DateTime from;
  final DateTime to;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final locale = Localizations.localeOf(context).toString();
    final formatter = DateFormat('dd MMM yyyy', locale);

    return Text(
      '${formatter.format(from.toLocal())} - ${formatter.format(to.toLocal())}',
      style: tokens.typography.caption,
    );
  }
}

class _AnalyticsErrorState extends StatelessWidget {
  const _AnalyticsErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 360,
        child: DSEmptyState(
          icon: Icons.sync_problem_outlined,
          title: 'Не удалось загрузить аналитику',
          description: message,
          primaryButtonLabel: 'Повторить',
          onPrimaryPressed: () {
            context.read<AnalyticsCubit>().reload();
          },
        ),
      ),
    );
  }
}

class _AnalyticsSummaryList extends StatelessWidget {
  const _AnalyticsSummaryList({required this.tripId, required this.summary});

  final String tripId;
  final AnalyticsSummaryEntity summary;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return BlocBuilder<MetaCubit, MetaState>(
      builder: (context, metaState) {
        final categoryTitles = {
          for (final category in metaState.categories)
            category.id: category.title,
        };

        return ListView(
          children: [
            DSCard(
              variant: DSCardVariant.highlight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Потрачено', style: tokens.typography.caption),
                  SizedBox(height: tokens.spacing.s),
                  Text(
                    '${summary.totalSpent.value} ${summary.currencyCode}',
                    style: tokens.typography.display,
                  ),
                ],
              ),
            ),
            SizedBox(height: tokens.spacing.m),
            for (final item in summary.items) ...[
              AnalyticsCategoryRow(
                title:
                    categoryTitles[item.categoryId] ??
                    'Категория #${item.categoryId}',
                amountLabel: '${item.amount.value} ${summary.currencyCode}',
                percentLabel: '${item.percent.value}%',
                percent: double.tryParse(item.percent.value) ?? 0,
                onTap: () {
                  CategoryTransactionsSheet.show(
                    context,
                    tripId: tripId,
                    categoryId: item.categoryId,
                    categoryTitle:
                        categoryTitles[item.categoryId] ??
                        'Категория #${item.categoryId}',
                    from: summary.from,
                    to: summary.to,
                  );
                },
              ),
              SizedBox(height: tokens.spacing.s),
            ],
            SizedBox(height: tokens.spacing.s),
          ],
        );
      },
    );
  }
}
