import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';
import '../utils/ds_localizer.dart';

class DSSelectField extends StatelessWidget {
  const DSSelectField({
    super.key,
    required this.hintText,
    this.label,
    this.value,
    this.onTap,
  });

  final String hintText;
  final String? label;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final localizedLabel = label == null
        ? null
        : DSLocalizer.tr(context, label!);
    final localizedHint = DSLocalizer.tr(context, hintText);
    final localizedValue = value == null
        ? null
        : DSLocalizer.tr(context, value!);

    final field = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: tokens.radii.m,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: tokens.colors.surface,
            borderRadius: tokens.radii.m,
            border: Border.all(color: tokens.colors.borderSubtle),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.l,
            vertical: tokens.spacing.m,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  localizedValue ?? localizedHint,
                  style: (localizedValue == null)
                      ? tokens.typography.body.copyWith(
                          color: tokens.colors.textTertiary,
                        )
                      : tokens.typography.body,
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down,
                color: tokens.colors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );

    if (label == null) {
      return field;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(localizedLabel!, style: tokens.typography.caption),
        SizedBox(height: tokens.spacing.s),
        field,
      ],
    );
  }
}
