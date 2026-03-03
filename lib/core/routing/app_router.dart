import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/di/get_it.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core/routing/auth_router_refresh_notifier.dart';
import 'package:my_travel_box/core_ui/preview/ds_preview_page.dart';
import 'package:my_travel_box/presentation/app/page/app_bootstrap_page.dart';
import 'package:my_travel_box/presentation/app/page/app_shell_page.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_cubit.dart';
import 'package:my_travel_box/presentation/auth/bloc/auth_state.dart';
import 'package:my_travel_box/presentation/auth/page/login_page.dart';
import 'package:my_travel_box/presentation/auth/page/signup_page.dart';
import 'package:my_travel_box/presentation/current/page/current_page.dart';
import 'package:my_travel_box/presentation/profile/page/profile_page.dart';
import 'package:my_travel_box/presentation/trips/page/trip_invite_page.dart';
import 'package:my_travel_box/presentation/trips/page/trip_page.dart';
import 'package:my_travel_box/presentation/trips/page/trip_settings_page.dart';
import 'package:my_travel_box/presentation/trips/page/trips_list_page.dart';

final AuthCubit _authCubit = getIt<AuthCubit>();
final AuthRouterRefreshNotifier _authRouterRefreshNotifier =
    AuthRouterRefreshNotifier(_authCubit.stream);
final bool _isDesignSystemEnabled = kDebugMode;

final appRouter = GoRouter(
  initialLocation: AppRoutes.root,
  refreshListenable: _authRouterRefreshNotifier,
  redirect: (context, state) {
    final location = state.uri.path;
    final isSplash =
        location == AppRoutes.root || location == AppRoutes.bootstrap;
    final isAuthFlow =
        location == AppRoutes.login || location == AppRoutes.signup;
    final isDesignSystem =
        _isDesignSystemEnabled && location == AppRoutes.designSystem;

    if (!_isDesignSystemEnabled && location == AppRoutes.designSystem) {
      return switch (_authCubit.state) {
        AuthLoading() || AuthBootstrapError() => AppRoutes.bootstrap,
        AuthUnauthenticated() => AppRoutes.login,
        AuthAuthenticated() => AppRoutes.trips,
      };
    }

    return switch (_authCubit.state) {
      AuthLoading() ||
      AuthBootstrapError() => isSplash ? null : AppRoutes.bootstrap,
      AuthUnauthenticated() =>
        isAuthFlow || isDesignSystem ? null : AppRoutes.login,
      AuthAuthenticated() => isSplash || isAuthFlow ? AppRoutes.trips : null,
    };
  },
  routes: [
    GoRoute(
      path: AppRoutes.root,
      name: AppRoutes.rootName,
      builder: (context, state) => const AppBootstrapPage(),
    ),
    GoRoute(
      path: AppRoutes.bootstrap,
      name: AppRoutes.bootstrapName,
      builder: (context, state) => const AppBootstrapPage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      name: AppRoutes.loginName,
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: AppRoutes.signup,
      name: AppRoutes.signupName,
      builder: (context, state) => const SignupPage(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShellPage(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.trips,
              name: AppRoutes.tripsName,
              builder: (context, state) => const TripsListPage(),
              routes: [
                GoRoute(
                  path: ':tripId',
                  name: AppRoutes.tripName,
                  builder: (context, state) {
                    final tripId = state.pathParameters['tripId'] ?? '';
                    return TripPage(tripId: tripId);
                  },
                  routes: [
                    GoRoute(
                      path: 'settings',
                      name: AppRoutes.tripSettingsName,
                      builder: (context, state) {
                        final tripId = state.pathParameters['tripId'] ?? '';
                        return TripSettingsPage(tripId: tripId);
                      },
                    ),
                    GoRoute(
                      path: 'invite',
                      name: AppRoutes.tripInviteName,
                      builder: (context, state) {
                        final tripId = state.pathParameters['tripId'] ?? '';
                        return TripInvitePage(tripId: tripId);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.current,
              name: AppRoutes.currentName,
              builder: (context, state) => const CurrentPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              name: AppRoutes.profileName,
              builder: (context, state) => const ProfilePage(),
            ),
          ],
        ),
      ],
    ),
    if (_isDesignSystemEnabled)
      GoRoute(
        path: AppRoutes.designSystem,
        name: AppRoutes.designSystemName,
        builder: (context, state) => const DSPreviewPage(),
      ),
  ],
);
