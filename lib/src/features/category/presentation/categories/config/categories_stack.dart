import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:tuku_shop/src/core/core.dart';

import '../categories_screen.dart';

class CategoriesStack {
  static final List<GoRoute> routes = [
    AppGoRoute(
      path: CategoriesRoutes.categories.path,
      name: CategoriesRoutes.categories.name,
      builder: (BuildContext context, GoRouterState state) {
        return const CategoriesScreen();
      },
    ),
  ];
}
