import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/meta/entity/category_entity.dart';

class CategoryPickerPage extends StatefulWidget {
  const CategoryPickerPage({
    super.key,
    required this.categories,
    this.selectedCategoryId,
  });

  final List<CategoryEntity> categories;
  final int? selectedCategoryId;

  static Future<CategoryEntity?> show(
    BuildContext context, {
    required List<CategoryEntity> categories,
    int? selectedCategoryId,
  }) {
    return Navigator.of(context).push<CategoryEntity>(
      MaterialPageRoute(
        builder: (_) => CategoryPickerPage(
          categories: categories,
          selectedCategoryId: selectedCategoryId,
        ),
      ),
    );
  }

  @override
  State<CategoryPickerPage> createState() => _CategoryPickerPageState();
}

class _CategoryPickerPageState extends State<CategoryPickerPage> {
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
    final items = _buildFilteredCategories(widget.categories, _query);

    return DSPickerPage(
      title: 'Категория',
      searchController: _searchController,
      searchHintText: 'Поиск категории',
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
                final selected = widget.selectedCategoryId == item.id;
                final badgeColor = DSCategoryColorResolver.resolve(
                  context,
                  item.id,
                );

                return DSCard(
                  child: DSListItem(
                    variant: DSListItemVariant.compact,
                    leading: CircleAvatar(
                      radius: tokens.spacing.l,
                      backgroundColor: badgeColor.withAlpha(36),
                      child: Icon(
                        DSCategoryIconResolver.resolve(item.id),
                        color: badgeColor,
                        size: tokens.spacing.l,
                      ),
                    ),
                    title: item.title,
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

  List<CategoryEntity> _buildFilteredCategories(
    List<CategoryEntity> categories,
    String query,
  ) {
    final normalizedQuery = query.trim().toLowerCase();
    final filtered = categories
        .where((category) {
          if (normalizedQuery.isEmpty) {
            return true;
          }
          return category.title.toLowerCase().contains(normalizedQuery);
        })
        .toList(growable: false);

    final sorted = [...filtered];
    sorted.sort((left, right) {
      final bySortOrder = left.sortOrder.compareTo(right.sortOrder);
      if (bySortOrder != 0) {
        return bySortOrder;
      }
      return left.id.compareTo(right.id);
    });

    return sorted;
  }
}
