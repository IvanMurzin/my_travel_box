import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';

enum DSIconButtonVariant { standard, ghost, destructive }

class DSIconButton extends StatelessWidget {
  const DSIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.variant = DSIconButtonVariant.standard,
    this.size = 44,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final DSIconButtonVariant variant;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final enabled = onPressed != null;

    final backgroundColor = switch (variant) {
      DSIconButtonVariant.standard => tokens.colors.surfaceAlt,
      DSIconButtonVariant.ghost => Colors.transparent,
      DSIconButtonVariant.destructive => tokens.colors.error,
    };
    final iconColor = switch (variant) {
      DSIconButtonVariant.destructive => tokens.colors.textOnAccent,
      DSIconButtonVariant.standard ||
      DSIconButtonVariant.ghost => tokens.colors.textPrimary,
    };
    final border = switch (variant) {
      DSIconButtonVariant.standard => Border.all(
        color: tokens.colors.borderSubtle,
      ),
      DSIconButtonVariant.ghost || DSIconButtonVariant.destructive => null,
    };

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: tokens.radii.s,
          onTap: onPressed,
          child: Container(
            width: size < 44 ? 44 : size,
            height: size < 44 ? 44 : size,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: tokens.radii.s,
              border: border,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 20, color: iconColor),
          ),
        ),
      ),
    );
  }
}
