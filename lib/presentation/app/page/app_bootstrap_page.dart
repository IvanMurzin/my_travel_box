import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';

import '../bloc/app_bootstrap_cubit.dart';
import '../bloc/app_bootstrap_state.dart';

class AppBootstrapPage extends StatelessWidget {
  const AppBootstrapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AppBootstrapCubit>()..bootstrap(),
      child: BlocConsumer<AppBootstrapCubit, AppBootstrapState>(
        listener: (context, state) {
          state.whenOrNull(
            unauthorized: () => context.go(AppRoutes.login),
            authorized: (_) => context.go(AppRoutes.trips),
          );
        },
        builder: (context, state) {
          return state.maybeWhen(
            error: (failure) {
              return DSScaffold(
                appBar: const DSAppBar(title: 'Bootstrap'),
                body: Center(
                  child: SizedBox(
                    width: 360,
                    child: DSEmptyState(
                      icon: Icons.error_outline,
                      title: 'Startup failed',
                      description: failure.message,
                      primaryButtonLabel: 'Retry',
                      onPrimaryPressed: () {
                        context.read<AppBootstrapCubit>().bootstrap();
                      },
                      secondaryButtonLabel: 'Open login',
                      onSecondaryPressed: () {
                        context.go(AppRoutes.login);
                      },
                    ),
                  ),
                ),
              );
            },
            orElse: () {
              return const DSScaffold(body: Center(child: DSLoading()));
            },
          );
        },
      ),
    );
  }
}
