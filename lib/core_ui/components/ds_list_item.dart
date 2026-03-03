import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';

class DSListItem extends StatelessWidget {
  const DSListItem({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: tokens.radii.m,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.spacing.l,
            vertical: tokens.spacing.m,
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                SizedBox(width: tokens.spacing.m),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: tokens.typography.h2),
                    if (subtitle != null) ...[
                      SizedBox(height: tokens.spacing.xs),
                      Text(subtitle!, style: tokens.typography.caption),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                SizedBox(width: tokens.spacing.m),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
