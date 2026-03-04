import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';

enum DSCardVariant { standard, highlight }

class DSCard extends StatelessWidget {
  const DSCard({
    super.key,
    required this.child,
    this.variant = DSCardVariant.standard,
    this.contentPadding,
  });

  final Widget child;
  final DSCardVariant variant;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    final backgroundColor = switch (variant) {
      DSCardVariant.standard => tokens.colors.surface,
      DSCardVariant.highlight => tokens.colors.surfaceAlt,
    };

    return ClipRRect(
      borderRadius: tokens.radii.m,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: tokens.radii.m,
          border: Border.all(color: tokens.colors.borderSubtle),
        ),
        child: Stack(
          children: [
            Padding(
              padding: contentPadding ?? EdgeInsets.all(tokens.spacing.l),
              child: child,
            ),
            if (variant == DSCardVariant.highlight)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: tokens.gradients.primary,
                    borderRadius: BorderRadius.vertical(
                      bottom: tokens.radii.m.bottomLeft,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
