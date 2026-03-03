import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/localization/app_locale_controller.dart';
import 'package:my_travel_box/core/routing/app_router.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/l10n/app_localizations.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_cubit.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = getIt<DSThemeController>();
    final localeController = getIt<AppLocaleController>();
    final authCubit = getIt<AuthCubit>();

    return BlocProvider<AuthCubit>.value(
      value: authCubit,
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeController,
        builder: (context, themeMode, _) {
          return ValueListenableBuilder<Locale?>(
            valueListenable: localeController,
            builder: (context, locale, _) {
              return MaterialApp.router(
                theme: DSTheme.lightTheme,
                darkTheme: DSTheme.darkTheme,
                themeMode: themeMode,
                locale: locale,
                routerConfig: appRouter,
                debugShowCheckedModeBanner: false,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
              );
            },
          );
        },
      ),
    );
  }
}
