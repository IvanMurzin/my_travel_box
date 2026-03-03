import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/meta/entity/category_entity.dart';
import 'package:my_travel_box/domain/meta/entity/currency_entity.dart';
import 'package:my_travel_box/presentation/meta/bloc/meta_cubit.dart';
import 'package:my_travel_box/presentation/meta/bloc/meta_state.dart';
import 'package:my_travel_box/presentation/meta/widget/category_picker_sheet.dart';
import 'package:my_travel_box/presentation/meta/widget/currency_picker_sheet.dart';

class CurrentPage extends StatefulWidget {
  const CurrentPage({super.key});

  @override
  State<CurrentPage> createState() => _CurrentPageState();
}

class _CurrentPageState extends State<CurrentPage> {
  CurrencyEntity? _selectedCurrency;
  CategoryEntity? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return BlocListener<MetaCubit, MetaState>(
      listenWhen: (previous, current) {
        return previous.categoriesErrorMessage !=
                current.categoriesErrorMessage ||
            previous.currenciesErrorMessage != current.currenciesErrorMessage;
      },
      listener: (context, state) {
        if (state.categoriesErrorMessage != null) {
          DSSnackbar.show(
            context,
            message: state.categoriesErrorMessage!,
            tone: DSSnackbarTone.error,
          );
          context.read<MetaCubit>().clearCategoriesError();
        }
        if (state.currenciesErrorMessage != null) {
          DSSnackbar.show(
            context,
            message: state.currenciesErrorMessage!,
            tone: DSSnackbarTone.error,
          );
          context.read<MetaCubit>().clearCurrenciesError();
        }
      },
      child: DSScaffold(
        appBar: const DSAppBar(title: 'Current Trip'),
        body: BlocBuilder<MetaCubit, MetaState>(
          builder: (context, state) {
            final hasCurrencies = state.currencies.isNotEmpty;
            final hasCategories = state.categories.isNotEmpty;

            if (!hasCurrencies && !hasCategories) {
              final isLoading =
                  state.currenciesStatus == MetaStatus.loading ||
                  state.categoriesStatus == MetaStatus.loading;
              if (isLoading) {
                return const Center(child: DSLoading());
              }

              return Center(
                child: SizedBox(
                  width: 360,
                  child: DSEmptyState(
                    icon: Icons.sync_problem_outlined,
                    title: 'Meta data is unavailable',
                    description:
                        'Failed to load categories and currencies. Retry to continue.',
                    primaryButtonLabel: 'Retry',
                    onPrimaryPressed: () {
                      context.read<MetaCubit>().reloadCategories();
                      context.read<MetaCubit>().refreshCurrencies();
                    },
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DSCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DSSelectField(
                          label: 'Currency',
                          hintText: 'Select currency',
                          value: _selectedCurrency == null
                              ? null
                              : '${_selectedCurrency!.code} · ${_selectedCurrency!.name}',
                          onTap: hasCurrencies
                              ? () {
                                  _openCurrencyPicker(
                                    context,
                                    state.currencies,
                                  );
                                }
                              : null,
                        ),
                        SizedBox(height: tokens.spacing.s),
                        DSSelectField(
                          label: 'Category',
                          hintText: 'Select category',
                          value: _selectedCategory?.title,
                          onTap: hasCategories
                              ? () {
                                  _openCategoryPicker(
                                    context,
                                    state.categories,
                                  );
                                }
                              : null,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: tokens.spacing.l),
                  DSCard(
                    child: Column(
                      children: [
                        DSListItem(
                          title: 'Currencies loaded',
                          subtitle: '${state.currencies.length}',
                        ),
                        Divider(height: 1, color: tokens.colors.divider),
                        DSListItem(
                          title: 'Categories loaded',
                          subtitle: '${state.categories.length}',
                        ),
                        if (state.lastCurrenciesUpdatedAt != null) ...[
                          Divider(height: 1, color: tokens.colors.divider),
                          DSListItem(
                            title: 'Rates updated at',
                            subtitle: state.lastCurrenciesUpdatedAt!
                                .toIso8601String(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: tokens.spacing.l),
                  DSButton(
                    label: 'Refresh rates now',
                    variant: DSButtonVariant.secondary,
                    onPressed: () {
                      context.read<MetaCubit>().refreshCurrencies();
                    },
                  ),
                  SizedBox(height: tokens.spacing.s),
                  DSButton(
                    label: 'Reload categories',
                    variant: DSButtonVariant.ghost,
                    onPressed: () {
                      context.read<MetaCubit>().reloadCategories();
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _openCurrencyPicker(
    BuildContext context,
    List<CurrencyEntity> currencies,
  ) async {
    final selected = await CurrencyPickerSheet.show(
      context,
      currencies: currencies,
      selectedCurrencyCode: _selectedCurrency?.code,
    );

    if (!mounted || selected == null) {
      return;
    }

    setState(() {
      _selectedCurrency = selected;
    });
  }

  Future<void> _openCategoryPicker(
    BuildContext context,
    List<CategoryEntity> categories,
  ) async {
    final selected = await CategoryPickerSheet.show(
      context,
      categories: categories,
      selectedCategoryId: _selectedCategory?.id,
    );

    if (!mounted || selected == null) {
      return;
    }

    setState(() {
      _selectedCategory = selected;
    });
  }
}
