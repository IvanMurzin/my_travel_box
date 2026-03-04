import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/meta/entity/currency_entity.dart';

class CurrencyPickerSheet extends StatefulWidget {
  const CurrencyPickerSheet({
    super.key,
    required this.currencies,
    this.selectedCurrencyCode,
  });

  final List<CurrencyEntity> currencies;
  final String? selectedCurrencyCode;

  static Future<CurrencyEntity?> show(
    BuildContext context, {
    required List<CurrencyEntity> currencies,
    String? selectedCurrencyCode,
  }) {
    return showModalBottomSheet<CurrencyEntity>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return FractionallySizedBox(
          heightFactor: 0.94,
          child: CurrencyPickerSheet(
            currencies: currencies,
            selectedCurrencyCode: selectedCurrencyCode,
          ),
        );
      },
    );
  }

  @override
  State<CurrencyPickerSheet> createState() => _CurrencyPickerSheetState();
}

class _CurrencyPickerSheetState extends State<CurrencyPickerSheet> {
  late final TextEditingController _searchController;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final items = _buildFilteredCurrencies(widget.currencies, _query);

    return DSBottomSheet(
      title: 'Валюта',
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.m,
        tokens.spacing.s,
        tokens.spacing.m,
        tokens.spacing.m,
      ),
      search: DSTextField(
        controller: _searchController,
        hintText: 'Поиск по коду или названию',
        variant: DSTextFieldVariant.search,
        onChanged: (value) {
          setState(() {
            _query = value;
          });
        },
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.66,
        child: _CurrencyPickerList(
          currencies: items,
          selectedCurrencyCode: widget.selectedCurrencyCode,
        ),
      ),
    );
  }

  List<CurrencyEntity> _buildFilteredCurrencies(
    List<CurrencyEntity> currencies,
    String query,
  ) {
    final normalizedQuery = query.trim().toLowerCase();
    final filtered = currencies
        .where((currency) {
          if (normalizedQuery.isEmpty) {
            return true;
          }

          final code = currency.code.toLowerCase();
          final name = currency.name.toLowerCase();
          return code.contains(normalizedQuery) ||
              name.contains(normalizedQuery);
        })
        .toList(growable: false);

    final sorted = [...filtered];
    sorted.sort((left, right) {
      final byRank = left.rank.compareTo(right.rank);
      if (byRank != 0) {
        return byRank;
      }
      return left.code.compareTo(right.code);
    });

    return sorted;
  }
}

class _CurrencyPickerList extends StatelessWidget {
  const _CurrencyPickerList({
    required this.currencies,
    required this.selectedCurrencyCode,
  });

  final List<CurrencyEntity> currencies;
  final String? selectedCurrencyCode;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final tintColor = tokens.colors.accentA;

    if (currencies.isEmpty) {
      return DSEmptyState(
        icon: Icons.search_off,
        title: 'Ничего не найдено',
        description: 'Попробуйте изменить запрос.',
        primaryButtonLabel: 'Закрыть',
        onPrimaryPressed: () {
          Navigator.of(context).pop();
        },
      );
    }

    return ListView.separated(
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + tokens.spacing.x2l,
      ),
      itemCount: currencies.length,
      separatorBuilder: (context, index) => SizedBox(height: tokens.spacing.s),
      itemBuilder: (context, index) {
        final item = currencies[index];
        final selected = selectedCurrencyCode == item.code;

        return DSCard(
          contentPadding: EdgeInsets.zero,
          child: Container(
            decoration: BoxDecoration(color: tintColor.withAlpha(14)),
            child: DSListItem(
              variant: DSListItemVariant.compact,
              leading: CircleAvatar(
                radius: tokens.spacing.xl,
                backgroundColor: tintColor.withAlpha(40),
                child: Icon(
                  Icons.currency_exchange,
                  size: tokens.spacing.xl,
                  color: tintColor,
                ),
              ),
              title: item.name,
              subtitle: item.code,
              trailing: selected
                  ? Icon(Icons.check, color: tokens.colors.accentA)
                  : null,
              onTap: () {
                Navigator.of(context).pop(item);
              },
            ),
          ),
        );
      },
    );
  }
}
