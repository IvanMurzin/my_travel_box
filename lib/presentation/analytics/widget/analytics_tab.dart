import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:my_travel_box/core/utils/app_dates.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/analytics/entity/analytics_summary_entity.dart';
import 'package:my_travel_box/presentation/analytics/bloc/analytics_cubit.dart';
import 'package:my_travel_box/presentation/analytics/bloc/analytics_state.dart';
import 'package:my_travel_box/presentation/analytics/widget/analytics_category_row.dart';
import 'package:my_travel_box/presentation/analytics/widget/analytics_chart.dart';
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
        if (state.status == AnalyticsStatus.empty) {
          return LayoutBuilder(
            builder: (context, constraints) {
              return ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: tokens.spacing.m),
                    AnalyticsPeriodChips(
                      selectedPreset: state.preset,
                      onSelected: (preset) {
                        _handlePresetTap(context, state, preset);
                      },
                    ),
                    if (state.from != null && state.to != null) ...[
                      SizedBox(height: tokens.spacing.m),
                      _AnalyticsRangeRow(from: state.from!, to: state.to!),
                    ],
                    SizedBox(height: tokens.spacing.m),
                    Expanded(
                      child: AnalyticsEmptyState(
                        onReload: () {
                          context.read<AnalyticsCubit>().reload();
                        },
                      ),
                    ),
                    SizedBox(height: tokens.spacing.m),
                  ],
                ),
              );
            },
          );
        }

        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: tokens.spacing.m),
            AnalyticsPeriodChips(
              selectedPreset: state.preset,
              onSelected: (preset) {
                _handlePresetTap(context, state, preset);
              },
            ),
            if (state.from != null && state.to != null) ...[
              SizedBox(height: tokens.spacing.m),
              _AnalyticsRangeRow(from: state.from!, to: state.to!),
            ],
            SizedBox(height: tokens.spacing.m),
            switch (state.status) {
              AnalyticsStatus.loading => Padding(
                padding: EdgeInsets.all(tokens.spacing.x2l),
                child: const Center(child: DSLoading()),
              ),
              AnalyticsStatus.error => _AnalyticsErrorState(
                message: state.errorMessage ?? 'Не удалось загрузить аналитику',
              ),
              AnalyticsStatus.empty => const SizedBox.shrink(),
              AnalyticsStatus.success => _AnalyticsSummaryList(
                tripId: tripId,
                summary: state.summary!,
              ),
            },
            SizedBox(height: tokens.spacing.m),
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
    final formatter = DateFormat('dd.MM.yyyy', locale);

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
        final chartSegments = _buildChartSegments(context, categoryTitles);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: tokens.spacing.s),
            AnalyticsChart(
              segments: chartSegments,
              centerLabel: DSMoneys.format(
                summary.totalSpent,
                currencyCode: summary.currencyCode,
              ),
            ),
            SizedBox(height: tokens.spacing.l),
            Text(DSLocalizer.tr(context, 'Типы'), style: tokens.typography.h2),
            SizedBox(height: tokens.spacing.m),
            for (final item in summary.items) ...[
              AnalyticsCategoryRow(
                categoryId: item.categoryId,
                title:
                    categoryTitles[item.categoryId] ??
                    'Категория #${item.categoryId}',
                amountLabel: DSMoneys.format(
                  item.amount,
                  currencyCode: summary.currencyCode,
                ),
                percentLabel: _formatPercent(item.percent.value),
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
              SizedBox(height: tokens.spacing.m),
            ],
          ],
        );
      },
    );
  }

  List<AnalyticsChartSegment> _buildChartSegments(
    BuildContext context,
    Map<int, String> categoryTitles,
  ) {
    final sorted = [...summary.items];
    sorted.sort((left, right) {
      final l = double.tryParse(left.amount.value) ?? 0;
      final r = double.tryParse(right.amount.value) ?? 0;
      return r.compareTo(l);
    });

    final top = sorted.take(6).toList(growable: false);
    final rest = sorted.skip(6).toList(growable: false);
    final segments = <AnalyticsChartSegment>[
      for (final item in top)
        AnalyticsChartSegment(
          value: double.tryParse(item.amount.value) ?? 0,
          color: DSCategoryColorResolver.resolve(context, item.categoryId),
          label: categoryTitles[item.categoryId] ?? 'Категория',
          icon: DSCategoryIconResolver.resolve(item.categoryId),
        ),
    ];

    if (rest.isNotEmpty) {
      final restValue = rest.fold<double>(0, (sum, item) {
        return sum + (double.tryParse(item.amount.value) ?? 0);
      });
      if (restValue > 0) {
        segments.add(
          AnalyticsChartSegment(
            value: restValue,
            color: DSTokens.of(context).colors.navInactive,
            label: 'Остальное',
            icon: Icons.more_horiz,
          ),
        );
      }
    }

    return segments;
  }

  String _formatPercent(String source) {
    final parsed = double.tryParse(source);
    if (parsed == null) {
      return '0%';
    }

    final normalized = parsed.clamp(0, 100).toDouble();
    final roundedToInt = normalized.roundToDouble();
    if ((normalized - roundedToInt).abs() < 0.05) {
      return '${roundedToInt.toInt()}%';
    }
    return '${normalized.toStringAsFixed(1)}%';
  }
}
