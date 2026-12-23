import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../splash_screen.dart';

import 'package:tuku_shop/src/core/navigation/app_go_route.dart';
import 'package:tuku_shop/src/core/navigation/routes/splash_routes.dart';

class SplashStack {
  static final routes = [
    AppGoRoute(
      path: SplashRoutes.splash.path,
      name: SplashRoutes.splash.name,
      builder: (BuildContext context, GoRouterState state) {
        return const SplashScreen();
      },
    ),
  ];
}
