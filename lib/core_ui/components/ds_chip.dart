import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';
import '../utils/ds_localizer.dart';

class DSChip extends StatelessWidget {
  const DSChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final localizedLabel = DSLocalizer.tr(context, label);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: tokens.radii.s,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.l,
            vertical: tokens.spacing.s,
          ),
          decoration: BoxDecoration(
            color: selected ? tokens.colors.accentMuted : tokens.colors.surface,
            borderRadius: tokens.radii.s,
            border: Border.all(color: tokens.colors.borderSubtle),
            boxShadow: selected ? tokens.effects.chipGlow : const [],
          ),
          child: Text(
            localizedLabel,
            style: tokens.typography.caption.copyWith(
              color: selected
                  ? tokens.colors.textPrimary
                  : tokens.colors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
