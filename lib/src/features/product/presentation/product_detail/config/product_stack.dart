import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/product/presentation/category_products/category_products_args.dart';
import 'package:tuku_shop/src/features/product/presentation/category_products/category_products_screen.dart';

import '../../product_reviews/product_reviews_screen.dart';
import '../../shop_detail/shop_detail_screen.dart';
import '../product_detail_args.dart';
import '../product_detail_screen.dart';

class ProductStack {
  static final List<GoRoute> routes = [
    AppGoRoute(
      path: ProductRoutes.productDetail.path,
      name: ProductRoutes.productDetail.name,
      parentNavigatorKey: kRootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) {
        final args =
            state.extra as ProductDetailArgs? ??
            ProductDetailArgs(productId: state.uri.queryParameters['id']!);
        return ProductDetailScreen(args: args);
      },
    ),
    AppGoRoute(
      path: ProductRoutes.productReviews.path,
      name: ProductRoutes.productReviews.name,
      parentNavigatorKey: kRootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) {
        return ProductReviewsScreen(
          productId: state.uri.queryParameters['id'] ?? '',
        );
      },
    ),
    AppGoRoute(
      path: ShopRoutes.shop.path,
      name: ShopRoutes.shop.name,
      parentNavigatorKey: kRootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) {
        return ShopDetailScreen(
          sellerId: state.uri.queryParameters['id'] ?? '',
        );
      },
    ),
    AppGoRoute(
      path: ProductRoutes.productList.path,
      name: ProductRoutes.productList.name,
      parentNavigatorKey: kRootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) {
        return CategoryProductsScreen(
          args: CategoryProductsArgs.fromQuery(state.uri.queryParameters),
        );
      },
    ),
  ];
}
