import 'package:go_router/go_router.dart';
import 'package:my_travel_box/core/routing/app_routes.dart';
import 'package:my_travel_box/core_ui/preview/ds_preview_page.dart';
import 'package:my_travel_box/presentation/home/page/home_page.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: AppRoutes.designSystem,
      builder: (context, state) => const DSPreviewPage(),
    ),
  ],
);
