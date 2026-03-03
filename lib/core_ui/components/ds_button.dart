import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';
import 'ds_loading.dart';

enum DSButtonVariant { primary, secondary, ghost, destructive }

class DSButton extends StatelessWidget {
  const DSButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = DSButtonVariant.primary,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final DSButtonVariant variant;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final enabled = onPressed != null && !isLoading;

    final decoration = switch (variant) {
      DSButtonVariant.primary => BoxDecoration(
        gradient: tokens.gradients.primary,
        borderRadius: tokens.radii.m,
        boxShadow: enabled ? tokens.effects.primaryGlow : const [],
      ),
      DSButtonVariant.secondary => BoxDecoration(
        color: tokens.colors.surfaceAlt,
        borderRadius: tokens.radii.m,
        border: Border.all(color: tokens.colors.borderSubtle),
      ),
      DSButtonVariant.ghost => BoxDecoration(
        color: Colors.transparent,
        borderRadius: tokens.radii.m,
      ),
      DSButtonVariant.destructive => BoxDecoration(
        color: tokens.colors.error,
        borderRadius: tokens.radii.m,
      ),
    };
    final textColor = switch (variant) {
      DSButtonVariant.primary => tokens.colors.textOnAccent,
      DSButtonVariant.destructive => tokens.colors.textOnAccent,
      DSButtonVariant.secondary ||
      DSButtonVariant.ghost => tokens.colors.textPrimary,
    };

    final content = AnimatedOpacity(
      duration: tokens.motion.fast,
      opacity: enabled ? 1 : 0.45,
      curve: tokens.motion.standard,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: tokens.radii.m,
          onTap: enabled ? onPressed : null,
          child: AnimatedContainer(
            duration: tokens.motion.fast,
            curve: tokens.motion.standard,
            height: 52,
            decoration: decoration,
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.xl),
            alignment: Alignment.center,
            child: isLoading
                ? DSLoading(size: 18, color: textColor)
                : Text(
                    label,
                    style: tokens.typography.button.copyWith(color: textColor),
                  ),
          ),
        ),
      ),
    );

    if (expand) {
      return SizedBox(width: double.infinity, child: content);
    }

    return content;
  }
}
