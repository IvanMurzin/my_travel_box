import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';
import '../utils/ds_localizer.dart';
import 'ds_button.dart';

class DSDialog extends StatelessWidget {
  const DSDialog({
    super.key,
    required this.title,
    required this.description,
    required this.confirmText,
    required this.cancelText,
    this.onConfirm,
    this.onCancel,
    this.destructive = false,
  });

  final String title;
  final String description;
  final String confirmText;
  final String cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final bool destructive;

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required String description,
    required String confirmText,
    required String cancelText,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    bool destructive = false,
  }) {
    return showDialog<T>(
      context: context,
      builder: (dialogContext) {
        return DSDialog(
          title: title,
          description: description,
          confirmText: confirmText,
          cancelText: cancelText,
          onConfirm: onConfirm,
          onCancel: onCancel,
          destructive: destructive,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final localizedTitle = DSLocalizer.tr(context, title);
    final localizedDescription = DSLocalizer.tr(context, description);
    final localizedConfirm = DSLocalizer.tr(context, confirmText);
    final localizedCancel = DSLocalizer.tr(context, cancelText);

    return AlertDialog(
      backgroundColor: tokens.colors.bgElevated,
      shape: RoundedRectangleBorder(borderRadius: tokens.radii.l),
      titlePadding: EdgeInsets.fromLTRB(
        tokens.spacing.xl,
        tokens.spacing.xl,
        tokens.spacing.xl,
        tokens.spacing.s,
      ),
      contentPadding: EdgeInsets.fromLTRB(
        tokens.spacing.xl,
        0,
        tokens.spacing.xl,
        tokens.spacing.l,
      ),
      actionsPadding: EdgeInsets.fromLTRB(
        tokens.spacing.xl,
        0,
        tokens.spacing.xl,
        tokens.spacing.xl,
      ),
      title: Text(localizedTitle, style: tokens.typography.h2),
      content: Text(localizedDescription, style: tokens.typography.bodyMuted),
      actions: [
        Row(
          children: [
            Expanded(
              child: DSButton(
                label: localizedCancel,
                variant: DSButtonVariant.secondary,
                onPressed: () {
                  Navigator.of(context).pop();
                  onCancel?.call();
                },
              ),
            ),
            SizedBox(width: tokens.spacing.s),
            Expanded(
              child: DSButton(
                label: localizedConfirm,
                variant: destructive
                    ? DSButtonVariant.destructive
                    : DSButtonVariant.primary,
                onPressed: () {
                  Navigator.of(context).pop();
                  onConfirm?.call();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
