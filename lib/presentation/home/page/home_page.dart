import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_travel_box/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/core_ui/theme/theme_mode_cubit.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return DSScaffold(
      appBar: DSAppBar(
        title: l10n.homeTitle,
        actions: [
          BlocBuilder<ThemeModeCubit, ThemeMode>(
            builder: (context, state) {
              return DSIconButton(
                icon: state == ThemeMode.dark
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
                variant: DSIconButtonVariant.ghost,
                onPressed: () => context.read<ThemeModeCubit>().toggle(),
              );
            },
          ),
        ],
      ),
      heroBackground: true,
      body: Center(
        child: SizedBox(
          width: 280,
          child: DSButton(
            label: l10n.homeOpenDesignSystem,
            onPressed: () => context.go(AppRoutes.designSystem),
          ),
        ),
      ),
    );
  }
}
