import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/meta/entity/currency_entity.dart';

class CurrencyPickerPage extends StatefulWidget {
  const CurrencyPickerPage({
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
    return Navigator.of(context).push<CurrencyEntity>(
      MaterialPageRoute(
        builder: (_) => CurrencyPickerPage(
          currencies: currencies,
          selectedCurrencyCode: selectedCurrencyCode,
        ),
      ),
    );
  }

  @override
  State<CurrencyPickerPage> createState() => _CurrencyPickerPageState();
}

class _CurrencyPickerPageState extends State<CurrencyPickerPage> {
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

    return DSPickerPage(
      title: 'Валюта',
      searchController: _searchController,
      searchHintText: 'Поиск по коду или названию',
      onSearchChanged: (value) {
        setState(() {
          _query = value;
        });
      },
      child: items.isEmpty
          ? DSEmptyState(
              icon: Icons.search_off,
              title: 'Ничего не найдено',
              description: 'Попробуйте изменить запрос.',
              primaryButtonLabel: 'Назад',
              onPrimaryPressed: () {
                Navigator.of(context).pop();
              },
            )
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (context, index) =>
                  SizedBox(height: tokens.spacing.s),
              itemBuilder: (context, index) {
                final item = items[index];
                final selected = widget.selectedCurrencyCode == item.code;

                return DSCard(
                  child: DSListItem(
                    variant: DSListItemVariant.compact,
                    leading: Text(item.code, style: tokens.typography.button),
                    title: item.name,
                    trailing: selected
                        ? Icon(Icons.check, color: tokens.colors.accentA)
                        : null,
                    onTap: () {
                      Navigator.of(context).pop(item);
                    },
                  ),
                );
              },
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
