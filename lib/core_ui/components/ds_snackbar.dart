import 'package:flutter/material.dart';

import '../tokens/ds_tokens.dart';
import '../utils/ds_localizer.dart';

enum DSSnackbarTone { info, success, warning, error }

abstract final class DSSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    DSSnackbarTone tone = DSSnackbarTone.info,
  }) {
    final tokens = DSTokens.of(context);
    final localizedMessage = DSLocalizer.tr(context, message);

    final iconData = switch (tone) {
      DSSnackbarTone.info => Icons.notifications_rounded,
      DSSnackbarTone.success => Icons.check_circle_rounded,
      DSSnackbarTone.warning => Icons.warning_rounded,
      DSSnackbarTone.error => Icons.error_rounded,
    };

    final iconColor = switch (tone) {
      DSSnackbarTone.info => tokens.colors.info,
      DSSnackbarTone.success => tokens.colors.success,
      DSSnackbarTone.warning => tokens.colors.warning,
      DSSnackbarTone.error => tokens.colors.error,
    };

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: tokens.colors.surfaceAlt,
        shape: RoundedRectangleBorder(
          borderRadius: tokens.radii.m,
          side: BorderSide(color: tokens.colors.borderSubtle),
        ),
        content: Row(
          children: [
            Icon(iconData, color: iconColor),
            SizedBox(width: tokens.spacing.s),
            Expanded(
              child: Text(localizedMessage, style: tokens.typography.body),
            ),
          ],
        ),
      ),
    );
  }
}
