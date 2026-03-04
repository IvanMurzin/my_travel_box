import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';
import '../utils/ds_localizer.dart';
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
    final localizedTitle = DSLocalizer.tr(context, title);
    final localizedDescription = DSLocalizer.tr(context, description);
    final localizedSecondary = secondaryButtonLabel == null
        ? null
        : DSLocalizer.tr(context, secondaryButtonLabel!);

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
        Text(
          localizedTitle,
          style: tokens.typography.h2,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: tokens.spacing.s),
        Text(
          localizedDescription,
          style: tokens.typography.bodyMuted,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: tokens.spacing.xl),
        DSButton(label: primaryButtonLabel, onPressed: onPrimaryPressed),
        if (secondaryButtonLabel != null && onSecondaryPressed != null) ...[
          SizedBox(height: tokens.spacing.s),
          DSButton(
            label: localizedSecondary!,
            variant: DSButtonVariant.secondary,
            onPressed: onSecondaryPressed,
          ),
        ],
      ],
    );
  }
}
