import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/ds_tokens.dart';
import '../utils/ds_localizer.dart';

class DSAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DSAppBar({
    super.key,
    required this.title,
    this.actions,
    this.centerTitle = false,
    this.backgroundColor,
  });

  final String title;
  final List<Widget>? actions;
  final bool centerTitle;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final tokens = DSTokens.of(context);
    final localizedTitle = DSLocalizer.tr(context, title);
    final appBarBackground = backgroundColor ?? tokens.colors.bgBase;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      backgroundColor: appBarBackground,
      foregroundColor: tokens.colors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: appBarBackground,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      centerTitle: centerTitle,
      title: Text(localizedTitle, style: tokens.typography.h1),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
