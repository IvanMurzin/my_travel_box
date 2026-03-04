import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';

abstract final class DSCategoryIconResolver {
  static IconData resolve(int categoryId) {
    final index = categoryId.abs() % _icons.length;
    return _icons[index];
  }

  static const List<IconData> _icons = [
    Icons.flight_takeoff_outlined,
    Icons.hotel_outlined,
    Icons.restaurant_outlined,
    Icons.directions_car_outlined,
    Icons.train_outlined,
    Icons.local_taxi_outlined,
    Icons.local_activity_outlined,
    Icons.shopping_bag_outlined,
    Icons.local_grocery_store_outlined,
    Icons.medical_services_outlined,
    Icons.receipt_long_outlined,
    Icons.category_outlined,
  ];
}

abstract final class DSCategoryColorResolver {
  static Color resolve(BuildContext context, int categoryId) {
    final tokens = DSTokens.of(context);
    final palette = <Color>[
      tokens.colors.accentA,
      tokens.colors.accentB,
      tokens.colors.success,
      tokens.colors.warning,
      tokens.colors.info,
      tokens.colors.error,
      tokens.colors.navInactive,
      tokens.colors.textTertiary,
    ];

    final index = categoryId.abs() % palette.length;
    return palette[index];
  }
}
