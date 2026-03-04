import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core_ui/core_ui.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_cubit.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_state.dart';
import 'package:my_travel_box/presentation/meta/bloc/meta_cubit.dart';

class AppShellPage extends StatefulWidget {
  const AppShellPage({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShellPage> createState() => _AppShellPageState();
}

class _AppShellPageState extends State<AppShellPage> {
  late final MetaCubit _metaCubit;

  @override
  void initState() {
    super.initState();
    _metaCubit = getIt<MetaCubit>()..loadOnAppStart();
  }

  @override
  void dispose() {
    _metaCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MetaCubit>.value(
      value: _metaCubit,
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final isCurrentEnabled =
              authState is AuthAuthenticated &&
              authState.profile.activeTripId != null;

          if (!isCurrentEnabled && widget.navigationShell.currentIndex == 1) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) {
                return;
              }
              widget.navigationShell.goBranch(0);
            });
          }

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: widget.navigationShell,
            bottomNavigationBar: DSBottomNav(
              items: [
                const DSBottomNavItem(
                  icon: Icons.luggage_outlined,
                  label: 'Поездки',
                ),
                DSBottomNavItem(
                  icon: Icons.wallet_travel_outlined,
                  label: 'Текущее',
                  isEnabled: isCurrentEnabled,
                ),
                const DSBottomNavItem(
                  icon: Icons.person_outline,
                  label: 'Профиль',
                ),
              ],
              currentIndex: widget.navigationShell.currentIndex,
              onTap: (index) {
                widget.navigationShell.goBranch(
                  index,
                  initialLocation: index == widget.navigationShell.currentIndex,
                );
              },
            ),
          );
        },
      ),
    );
  }
}
