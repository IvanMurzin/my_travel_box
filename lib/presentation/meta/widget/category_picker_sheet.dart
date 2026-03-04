import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/domain/meta/entity/category_entity.dart';

class CategoryPickerSheet extends StatefulWidget {
  const CategoryPickerSheet({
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
    return showModalBottomSheet<CategoryEntity>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return FractionallySizedBox(
          heightFactor: 0.94,
          child: CategoryPickerSheet(
            categories: categories,
            selectedCategoryId: selectedCategoryId,
          ),
        );
      },
    );
  }

  @override
  State<CategoryPickerSheet> createState() => _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends State<CategoryPickerSheet> {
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

    return DSBottomSheet(
      title: 'Категория',
      padding: EdgeInsets.fromLTRB(
        tokens.spacing.m,
        tokens.spacing.s,
        tokens.spacing.m,
        tokens.spacing.m,
      ),
      search: DSTextField(
        controller: _searchController,
        hintText: 'Поиск категории',
        variant: DSTextFieldVariant.search,
        onChanged: (value) {
          setState(() {
            _query = value;
          });
        },
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.66,
        child: _CategoryPickerList(
          categories: items,
          selectedCategoryId: widget.selectedCategoryId,
        ),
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

class _CategoryPickerList extends StatelessWidget {
  const _CategoryPickerList({
    required this.categories,
    required this.selectedCategoryId,
  });

  final List<CategoryEntity> categories;
  final int? selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    if (categories.isEmpty) {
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
      itemCount: categories.length,
      separatorBuilder: (context, index) => SizedBox(height: tokens.spacing.s),
      itemBuilder: (context, index) {
        final item = categories[index];
        final selected = selectedCategoryId == item.id;
        final badgeColor = DSCategoryColorResolver.resolve(context, item.id);

        return DSCard(
          contentPadding: EdgeInsets.zero,
          child: Container(
            decoration: BoxDecoration(color: badgeColor.withAlpha(16)),
            child: DSListItem(
              variant: DSListItemVariant.compact,
              leading: CircleAvatar(
                radius: tokens.spacing.xl,
                backgroundColor: badgeColor.withAlpha(44),
                child: Icon(
                  DSCategoryIconResolver.resolve(item.id),
                  color: badgeColor,
                  size: tokens.spacing.xl,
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
          ),
        );
      },
    );
  }
}
