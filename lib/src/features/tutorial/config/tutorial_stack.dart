import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../tutorial_screen.dart';

import 'package:tuku_shop/src/core/navigation/app_go_route.dart';
import 'package:tuku_shop/src/core/navigation/routes/tutorial_routes.dart';

class TutorialStack {
  static final routes = [
    AppGoRoute(
      path: TutorialRoutes.tutorial.path,
      name: TutorialRoutes.tutorial.name,
      builder: (BuildContext context, GoRouterState state) {
        return const TutorialScreen();
      },
    ),
  ];
}
