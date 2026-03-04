import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';
import '../utils/ds_localizer.dart';

enum DSListItemVariant { regular, compact }

class DSListItem extends StatelessWidget {
  const DSListItem({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.variant = DSListItemVariant.regular,
    this.compact,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final DSListItemVariant variant;
  final bool? compact;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final localizedTitle = DSLocalizer.tr(context, title);
    final localizedSubtitle = subtitle == null
        ? null
        : DSLocalizer.tr(context, subtitle!);
    final resolvedVariant = compact == true
        ? DSListItemVariant.compact
        : variant;
    final isCompact = resolvedVariant == DSListItemVariant.compact;
    final titleStyle = isCompact
        ? tokens.typography.body
        : tokens.typography.h2;
    final minHeight = isCompact
        ? tokens.spacing.x3l * 2
        : tokens.spacing.x3l * 2.3;
    final verticalPadding = isCompact ? tokens.spacing.s : tokens.spacing.m;
    final subtitleStyle = isCompact
        ? tokens.typography.caption
        : tokens.typography.bodyMuted;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: tokens.radii.m,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spacing.m,
              vertical: verticalPadding,
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  SizedBox(width: tokens.spacing.m),
                ],
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizedTitle,
                        style: titleStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (localizedSubtitle != null) ...[
                        SizedBox(height: tokens.spacing.xs),
                        Text(
                          localizedSubtitle,
                          style: subtitleStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  SizedBox(width: tokens.spacing.m),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: tokens.spacing.x3l * 5,
                    ),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: trailing!,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
