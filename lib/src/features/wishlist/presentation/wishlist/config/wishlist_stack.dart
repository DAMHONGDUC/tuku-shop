import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:tuku_shop/src/core/core.dart';

import '../wishlist_screen.dart';

class WishlistStack {
  static final List<GoRoute> routes = [
    AppGoRoute(
      path: WishlistRoutes.wishlist.path,
      parentNavigatorKey: kRootNavigatorKey,
      name: WishlistRoutes.wishlist.name,
      builder: (BuildContext context, GoRouterState state) {
        return const WishlistScreen();
      },
    ),
  ];
}
