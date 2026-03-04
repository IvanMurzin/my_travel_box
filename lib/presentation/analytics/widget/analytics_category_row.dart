import 'package:flutter/material.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

class AnalyticsCategoryRow extends StatelessWidget {
  const AnalyticsCategoryRow({
    super.key,
    required this.categoryId,
    required this.title,
    required this.amountLabel,
    required this.percentLabel,
    required this.percent,
    required this.onTap,
  });

  final int categoryId;
  final String title;
  final String amountLabel;
  final String percentLabel;
  final double percent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final accentColor = DSCategoryColorResolver.resolve(context, categoryId);

    return DSCard(
      contentPadding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: tokens.radii.m,
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: accentColor.withAlpha(14),
              borderRadius: tokens.radii.m,
            ),
            padding: EdgeInsets.all(tokens.spacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: tokens.spacing.x2l + tokens.spacing.s,
                      height: tokens.spacing.x2l + tokens.spacing.s,
                      decoration: BoxDecoration(
                        color: accentColor.withAlpha(36),
                        borderRadius: tokens.radii.s,
                        border: Border.all(color: accentColor.withAlpha(84)),
                      ),
                      child: Icon(
                        DSCategoryIconResolver.resolve(categoryId),
                        color: accentColor,
                        size: tokens.spacing.l + tokens.spacing.xs,
                      ),
                    ),
                    SizedBox(width: tokens.spacing.s),
                    Expanded(
                      child: Text(
                        DSLocalizer.tr(context, title),
                        style: tokens.typography.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: tokens.spacing.s),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(amountLabel, style: tokens.typography.button),
                        SizedBox(height: tokens.spacing.xs),
                        Text(percentLabel, style: tokens.typography.caption),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: tokens.spacing.s),
                _AnalyticsProgressBar(percent: percent, color: accentColor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnalyticsProgressBar extends StatelessWidget {
  const _AnalyticsProgressBar({required this.percent, required this.color});

  final double percent;
  final Color color;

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
              height: tokens.spacing.xs,
              decoration: BoxDecoration(
                color: tokens.colors.surfaceAlt,
                borderRadius: tokens.radii.l,
                border: Border.all(color: tokens.colors.borderSubtle),
              ),
            ),
            Container(
              width: width,
              height: tokens.spacing.xs,
              decoration: BoxDecoration(
                color: color,
                borderRadius: tokens.radii.l,
              ),
            ),
          ],
        );
      },
    );
  }
}
