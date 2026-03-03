import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class AnalyticsCategoryRow extends StatelessWidget {
  const AnalyticsCategoryRow({
    super.key,
    required this.title,
    required this.amountLabel,
    required this.percentLabel,
    required this.percent,
    required this.onTap,
  });

  final String title;
  final String amountLabel;
  final String percentLabel;
  final double percent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return DSCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DSListItem(
            title: title,
            trailing: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(amountLabel, style: tokens.typography.h2),
                SizedBox(height: tokens.spacing.xs),
                Text(percentLabel, style: tokens.typography.caption),
              ],
            ),
            onTap: onTap,
          ),
          SizedBox(height: tokens.spacing.s),
          _AnalyticsProgressBar(percent: percent),
        ],
      ),
    );
  }
}

class _AnalyticsProgressBar extends StatelessWidget {
  const _AnalyticsProgressBar({required this.percent});

  final double percent;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final normalized = percent.clamp(0, 100).toDouble();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth * normalized / 100;

        return Stack(
          children: [
            Container(
              height: 8,
              decoration: BoxDecoration(
                color: tokens.colors.surfaceAlt,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: tokens.colors.borderSubtle),
              ),
            ),
            Container(
              width: width,
              height: 8,
              decoration: BoxDecoration(
                gradient: tokens.gradients.primary,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ],
        );
      },
    );
  }
}
