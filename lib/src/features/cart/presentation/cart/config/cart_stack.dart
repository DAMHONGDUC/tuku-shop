import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:tuku_shop/src/core/core.dart';

import '../cart_screen.dart';

class CartStack {
  static final List<GoRoute> routes = [
    AppGoRoute(
      path: CartRoutes.cart.path,
      parentNavigatorKey: kRootNavigatorKey,
      name: CartRoutes.cart.name,
      builder: (BuildContext context, GoRouterState state) {
        return const CartScreen();
      },
    ),
  ];
}
