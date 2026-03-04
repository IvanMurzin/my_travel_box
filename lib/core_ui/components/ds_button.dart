import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';
import '../utils/ds_localizer.dart';
import 'ds_loading.dart';

enum DSButtonVariant {
  primary,
  secondary,
  ghost,
  destructive,
  destructiveGhost,
}

class DSButton extends StatelessWidget {
  const DSButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = DSButtonVariant.primary,
    this.isLoading = false,
    this.expand = true,
    this.leadingIcon,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final DSButtonVariant variant;
  final bool isLoading;
  final bool expand;
  final IconData? leadingIcon;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final localizedLabel = DSLocalizer.tr(context, label);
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
      DSButtonVariant.destructiveGhost => BoxDecoration(
        color: Colors.transparent,
        borderRadius: tokens.radii.m,
      ),
    };
    final textColor = switch (variant) {
      DSButtonVariant.primary => tokens.colors.textOnAccent,
      DSButtonVariant.destructive => tokens.colors.textOnAccent,
      DSButtonVariant.destructiveGhost => tokens.colors.error,
      DSButtonVariant.secondary ||
      DSButtonVariant.ghost => tokens.colors.textPrimary,
    };
    final interactionColor = switch (variant) {
      DSButtonVariant.primary => tokens.colors.accentA.withAlpha(56),
      DSButtonVariant.secondary => tokens.colors.accentA.withAlpha(28),
      DSButtonVariant.ghost => tokens.colors.accentA.withAlpha(28),
      DSButtonVariant.destructive => tokens.colors.error.withAlpha(56),
      DSButtonVariant.destructiveGhost => tokens.colors.error.withAlpha(36),
    };

    final labelWidget = Text(
      localizedLabel,
      style: tokens.typography.button.copyWith(color: textColor),
    );

    final buttonChild = switch ((leadingIcon, trailingIcon)) {
      (null, null) => labelWidget,
      _ => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: tokens.spacing.l, color: textColor),
            SizedBox(width: tokens.spacing.s),
          ],
          labelWidget,
          if (trailingIcon != null) ...[
            SizedBox(width: tokens.spacing.s),
            Icon(trailingIcon, size: tokens.spacing.l, color: textColor),
          ],
        ],
      ),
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
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused)) {
              return interactionColor;
            }
            return Colors.transparent;
          }),
          child: AnimatedContainer(
            duration: tokens.motion.fast,
            curve: tokens.motion.standard,
            height: 48,
            decoration: decoration,
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.l),
            alignment: Alignment.center,
            child: isLoading
                ? DSLoading(size: 18, color: textColor)
                : buttonChild,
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
