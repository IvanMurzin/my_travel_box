import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';
import '../utils/ds_localizer.dart';

class DSBottomSheet extends StatelessWidget {
  const DSBottomSheet({
    super.key,
    required this.title,
    required this.child,
    this.search,
    this.padding,
  });

  final String title;
  final Widget child;
  final Widget? search;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: tokens.motion.base,
      curve: tokens.motion.standard,
      padding: EdgeInsets.only(bottom: viewInsetsBottom),
      child: Container(
        decoration: BoxDecoration(
          color: tokens.colors.bgElevated,
          borderRadius: BorderRadius.vertical(top: tokens.radii.l.topLeft),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Padding(
              padding:
                  padding ??
                  EdgeInsets.fromLTRB(
                    tokens.spacing.l,
                    tokens.spacing.s,
                    tokens.spacing.l,
                    tokens.spacing.l,
                  ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 4,
                      decoration: BoxDecoration(
                        color: tokens.colors.borderSubtle,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  SizedBox(height: tokens.spacing.l),
                  Text(
                    DSLocalizer.tr(context, title),
                    style: tokens.typography.h2,
                  ),
                  if (search != null) ...[
                    SizedBox(height: tokens.spacing.l),
                    search!,
                  ],
                  SizedBox(height: tokens.spacing.l),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
