import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class TripTabs extends StatelessWidget {
  const TripTabs({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DSTabBar(
      tabs: const ['Transactions', 'Analytics'],
      currentIndex: currentIndex,
      onTap: onChanged,
    );
  }
}
