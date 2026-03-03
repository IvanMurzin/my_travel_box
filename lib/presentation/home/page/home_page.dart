import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/core/types/app_theme_mode.dart';
import 'package:my_travel_box/l10n/app_localizations.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeController = getIt<DSThemeController>();

    return DSScaffold(
      appBar: DSAppBar(
        title: l10n.homeTitle,
        actions: [
          ValueListenableBuilder<ThemeMode>(
            valueListenable: themeController,
            builder: (context, state, _) {
              return DSIconButton(
                icon: state == ThemeMode.dark
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
                variant: DSIconButtonVariant.ghost,
                onPressed: () {
                  if (state == ThemeMode.dark) {
                    themeController.setMode(AppThemeMode.light);
                    return;
                  }
                  themeController.setMode(AppThemeMode.dark);
                },
              );
            },
          ),
        ],
      ),
      body: Center(
        child: kDebugMode
            ? SizedBox(
                width: 280,
                child: DSButton(
                  label: l10n.homeOpenDesignSystem,
                  onPressed: () => context.go(AppRoutes.designSystem),
                ),
              )
            : SizedBox(
                width: 280,
                child: Text(l10n.homeTitle, textAlign: TextAlign.center),
              ),
      ),
    );
  }
}
