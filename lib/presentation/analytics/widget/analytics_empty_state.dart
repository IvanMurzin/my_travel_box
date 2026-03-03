import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class AnalyticsEmptyState extends StatelessWidget {
  const AnalyticsEmptyState({super.key, required this.onReload});

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 360,
        child: DSEmptyState(
          icon: Icons.analytics_outlined,
          title: 'Пока нет данных',
          description: 'Добавьте транзакции, чтобы увидеть аналитику.',
          primaryButtonLabel: 'Обновить',
          onPrimaryPressed: onReload,
        ),
      ),
    );
  }
}
