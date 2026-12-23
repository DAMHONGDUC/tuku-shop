import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/home/presentation/home_screen.dart';
import 'package:tuku_shop/src/features/product/presentation/search_screen/search_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class HomeStack {
  static final List<GoRoute> routes = [
    AppGoRoute(
      path: HomeRoutes.home.path,
      name: HomeRoutes.home.name,
      builder: (BuildContext context, GoRouterState state) {
        return const HomeScreen();
      },
      routes: <RouteBase>[
        AppGoRoute(
          path: HomeRoutes.search.path,
          name: HomeRoutes.search.name,
          parentNavigatorKey: kRootNavigatorKey,
          builder: (BuildContext context, GoRouterState state) {
            return SearchScreen(
              openFilters: state.uri.queryParameters['filters'] == '1',
              categoryId: state.uri.queryParameters['category'],
            );
          },
        ),
      ],
    ),
  ];
}
