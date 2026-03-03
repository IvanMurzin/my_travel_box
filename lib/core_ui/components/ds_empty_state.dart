import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';
import 'ds_button.dart';

class DSEmptyState extends StatelessWidget {
  const DSEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.primaryButtonLabel,
    required this.onPrimaryPressed,
    this.secondaryButtonLabel,
    this.onSecondaryPressed,
  });

  final IconData icon;
  final String title;
  final String description;
  final String primaryButtonLabel;
  final VoidCallback onPrimaryPressed;
  final String? secondaryButtonLabel;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: tokens.colors.surfaceAlt,
            borderRadius: tokens.radii.m,
            border: Border.all(color: tokens.colors.borderSubtle),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 30, color: tokens.colors.textSecondary),
        ),
        SizedBox(height: tokens.spacing.l),
        Text(title, style: tokens.typography.h2, textAlign: TextAlign.center),
        SizedBox(height: tokens.spacing.s),
        Text(
          description,
          style: tokens.typography.bodyMuted,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: tokens.spacing.xl),
        DSButton(label: primaryButtonLabel, onPressed: onPrimaryPressed),
        if (secondaryButtonLabel != null && onSecondaryPressed != null) ...[
          SizedBox(height: tokens.spacing.s),
          DSButton(
            label: secondaryButtonLabel!,
            variant: DSButtonVariant.secondary,
            onPressed: onSecondaryPressed,
          ),
        ],
      ],
    );
  }
}
