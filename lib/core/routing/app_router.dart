import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/preview/ds_preview_page.dart';
import 'package:my_travel_box/presentation/app/page/app_bootstrap_page.dart';
import 'package:my_travel_box/presentation/app/page/app_shell_page.dart';
import 'package:my_travel_box/presentation/auth/page/login_page.dart';
import 'package:my_travel_box/presentation/auth/page/signup_page.dart';
import 'package:my_travel_box/presentation/current/page/current_page.dart';
import 'package:my_travel_box/presentation/profile/page/profile_page.dart';
import 'package:my_travel_box/presentation/trips/page/trips_list_page.dart';

final appRouter = GoRouter(
  initialLocation: AppRoutes.root,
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
    GoRoute(
      path: AppRoutes.designSystem,
      name: AppRoutes.designSystemName,
      builder: (context, state) => const DSPreviewPage(),
    ),
  ],
);
